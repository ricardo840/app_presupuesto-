/// Presupuesto de una opción: en vivo con lo vigente, o congelado desde su
/// instantánea (`docs/MODELO_DE_DATOS.md` §3 y §4). El cálculo sale siempre
/// de `calcularPresupuesto`.
library;

import 'dart:convert';

import 'package:drift/drift.dart';

import '../motor/catalogo/catalogo.dart';
import '../motor/error_motor.dart';
import '../motor/presupuesto.dart';
import '../motor/problema.dart';
import '../motor/recetas/presentacion.dart';
import '../motor/recetas/receta.dart';
import '../motor/recetas/sintaxis.dart';
import 'base.dart';
import 'error_datos.dart';
import 'estados.dart';
import 'modelos/instantanea.dart';
import 'modelos/proyecto.dart';
import 'reloj.dart';
import 'repositorios/ajustes.dart';
import 'repositorios/catalogo.dart';
import 'repositorios/cobro.dart';
import 'repositorios/proyectos.dart';

/// Lo que se muestra de una opción.
class PresupuestoDeOpcion {
  const PresupuestoDeOpcion({
    required this.resultado,
    this.entrada,
    this.presentacion,
    this.congeladoEn,
  });

  /// `null` solo si la receta no existe.
  final EntradaPresupuesto? entrada;
  final ResultadoPresupuesto resultado;

  /// `null` si hay errores.
  final Presentacion? presentacion;

  /// Cuándo se congeló; `null` en un borrador.
  final DateTime? congeladoEn;

  bool get congelado => congeladoEn != null;
}

/// Lo que se escribe en la fila de una opción al congelarla.
class Congelacion {
  const Congelacion({
    required this.instantanea,
    required this.recetaVersion,
    required this.totalCentavos,
    required this.congeladaEn,
  });

  /// `null` si la receta no existe: no hay entrada que guardar.
  final Instantanea? instantanea;
  final int recetaVersion;

  /// `null` si hay errores.
  final int? totalCentavos;
  final DateTime congeladaEn;

  bool get hayErrores => totalCentavos == null;
}

ResultadoPresupuesto _sinReceta(String clave) => ResultadoPresupuesto(
  problemas: [Problema('receta_desconocida', detalle: clave)],
);

PresupuestoDeOpcion _deInstantanea(Instantanea i) => PresupuestoDeOpcion(
  entrada: i.entrada,
  resultado: i.resultado,
  presentacion: i.presentacion,
  congeladoEn: i.congeladaEn,
);

/// Todo texto, a cualquier profundidad.
void _textos(Object? v, Set<String> salida) {
  if (v is String) {
    salida.add(v);
  } else if (v is Map) {
    for (final x in v.values) {
      _textos(x, salida);
    }
  } else if (v is Iterable) {
    for (final x in v) {
      _textos(x, salida);
    }
  }
}

/// Cadenas literales de las fórmulas y condiciones; una fórmula que no se
/// puede leer se salta (el motor ya lo reporta al calcular).
Set<String> _cadenasDeReceta(Receta receta) {
  final salida = <String>{};
  void recorrer(Nodo n) {
    switch (n) {
      case NodoCadena():
        salida.add(n.valor);
      case NodoFuncion():
        for (final a in n.argumentos) {
          recorrer(a);
        }
      case NodoUnario():
        recorrer(n.operando);
      case NodoBinario():
        recorrer(n.izquierdo);
        recorrer(n.derecho);
      case NodoNumero() || NodoBooleano() || NodoVariable():
        break;
    }
  }

  for (final c in receta.conceptos) {
    for (final f in [c.formula, c.condicion]) {
      if (f == null || f.trim().isEmpty) continue;
      try {
        recorrer(analizarFormula(f));
      } on ErrorMotor {
        continue;
      }
    }
  }
  return salida;
}

/// Calcula con lo vigente y arma la instantánea. Lo comparten
/// [ServicioPresupuestos] y `RepositorioProyectos.cambiarEstado`.
class CalculadorOpciones {
  CalculadorOpciones(this._base)
    : _catalogo = RepositorioCatalogo(_base),
      _tarifas = RepositorioTarifas(_base),
      _campos = RepositorioCampos(_base),
      _recetas = RepositorioRecetas(_base),
      _ajustes = RepositorioAjustes(_base);

  final BaseDatos _base;
  final RepositorioCatalogo _catalogo;
  final RepositorioTarifas _tarifas;
  final RepositorioCampos _campos;
  final RepositorioRecetas _recetas;
  final RepositorioAjustes _ajustes;

  /// Con el catálogo, las tarifas, los campos y la última versión de la receta.
  /// Devuelve también la versión de receta usada.
  Future<({PresupuestoDeOpcion presupuesto, int recetaVersion})> calcular(
    DatosOpcion d,
  ) async {
    final receta = await _recetas.vigente(d.recetaClave);
    if (receta == null) {
      return (
        presupuesto: PresupuestoDeOpcion(resultado: _sinReceta(d.recetaClave)),
        recetaVersion: d.recetaVersion,
      );
    }
    final constantes = await _ajustes.constantes();
    final catalogo = await _catalogo.catalogoDelMotor(constantes);
    final defectos = {
      for (final c in await _campos.listar()) c.clave: c.valorInicial,
    };
    final entrada = EntradaPresupuesto(
      plantilla: d.plantilla,
      parametros: d.parametros,
      datosTrabajo: {
        ...defectos,
        for (final e in d.datosTrabajo.entries)
          if (defectos.containsKey(e.key)) e.key: e.value,
      },
      catalogo: catalogo,
      parametrosUsuario: await _tarifas.valores(),
      receta: receta.receta,
      ajustes: d.ajustes,
    );
    final resultado = calcularPresupuesto(entrada);
    final ev = resultado.evaluacion;
    return (
      presupuesto: PresupuestoDeOpcion(
        entrada: entrada,
        resultado: resultado,
        presentacion: (resultado.hayErrores || ev == null)
            ? null
            : presentar(ev, d.presentacion),
      ),
      recetaVersion: receta.receta.version,
    );
  }

  /// Entrada con solo los artículos que el trabajo necesita.
  EntradaPresupuesto _recortada(EntradaPresupuesto e, ResultadoPresupuesto r) {
    final nombres = <String>{...?r.medicion?.porArticulo.keys};
    _textos(e.parametros, nombres);
    // Un dato del trabajo puede nombrar un artículo: `art_precio(tipo_pintura)`.
    _textos(e.datosTrabajo, nombres);
    _textos(e.parametrosUsuario, nombres);
    _textos(e.ajustes.parametros, nombres);
    nombres.addAll(_cadenasDeReceta(e.receta));
    return e.copyWith(
      catalogo: Catalogo([
        for (final a in e.catalogo.articulos)
          if (nombres.contains(a.clave)) a,
      ], constantes: e.catalogo.constantes),
    );
  }

  /// Calcula y arma la instantánea sin escribir nada. Comprueba que se pueda
  /// reproducir: si no, `instantanea_no_reproducible`.
  Future<Congelacion> preparar(Opcion o, DateTime ahora) async {
    final c = await calcular(o.datos);
    final p = c.presupuesto;
    final entrada = p.entrada;
    if (entrada == null) {
      return Congelacion(
        instantanea: null,
        recetaVersion: c.recetaVersion,
        totalCentavos: null,
        congeladaEn: ahora,
      );
    }
    final inst = Instantanea(
      congeladaEn: ahora,
      entrada: _recortada(entrada, p.resultado),
      resultado: p.resultado,
      presentacion: p.presentacion,
    );
    // Se prueba lo que se va a leer de la base, no lo que hay en memoria.
    final Instantanea leida;
    try {
      leida = Instantanea.fromJson(
        jsonDecode(jsonEncode(inst.toJson())) as Map<String, Object?>,
      );
    } on ErrorDatos catch (e) {
      throw ErrorDatos(
        'instantanea_no_reproducible',
        detalle: 'opcion ${o.id}: ${e.codigo} ${e.detalle ?? ''}'.trim(),
      );
    }
    if (calcularPresupuesto(leida.entrada) != leida.resultado ||
        leida != inst) {
      throw ErrorDatos(
        'instantanea_no_reproducible',
        detalle: 'opcion ${o.id}',
      );
    }
    return Congelacion(
      instantanea: inst,
      recetaVersion: c.recetaVersion,
      totalCentavos: p.resultado.hayErrores
          ? null
          : p.resultado.evaluacion?.total,
      congeladaEn: ahora,
    );
  }

  /// Guarda la congelación en la fila de la opción.
  Future<void> escribir(int opcionId, Congelacion c) =>
      (_base.update(_base.opciones)..where((t) => t.id.equals(opcionId))).write(
        OpcionesCompanion(
          congelada: const Value(true),
          instantaneaJson: Value(c.instantanea?.toJson()),
          recetaVersion: Value(c.recetaVersion),
          totalCentavos: Value(c.totalCentavos),
          actualizadoEn: Value(c.congeladaEn),
        ),
      );
}

class ServicioPresupuestos {
  ServicioPresupuestos(this._base, {Reloj ahora = relojDelSistema})
    : _ahora = ahora, // ignore: prefer_initializing_formals
      _calculador = CalculadorOpciones(_base);

  final BaseDatos _base;
  final Reloj _ahora;
  final CalculadorOpciones _calculador;

  // Perezoso: el repositorio de proyectos también usa un calculador.
  late final RepositorioProyectos _proyectos = RepositorioProyectos(
    _base,
    ahora: _ahora,
  );

  /// Con lo vigente, para el formulario en vivo.
  Future<PresupuestoDeOpcion> calcular(DatosOpcion datos) async =>
      (await _calculador.calcular(datos)).presupuesto;

  /// Una opción congelada se lee de su instantánea y no se recalcula.
  Future<PresupuestoDeOpcion> deOpcion(Opcion opcion) async {
    if (!opcion.congelada) return calcular(opcion.datos);
    final json = opcion.instantanea;
    if (json == null) {
      // Se congeló sin receta: no hay entrada, y no se recalcula.
      return PresupuestoDeOpcion(
        resultado: _sinReceta(opcion.datos.recetaClave),
        congeladoEn: opcion.actualizadoEn,
      );
    }
    return _deInstantanea(Instantanea.fromJson(json));
  }

  /// Opción nueva y editable en el mismo proyecto, con la instantánea fuera.
  Future<int> duplicarOpcion(int opcionId, {String? nombre}) =>
      _base.transaction(() async {
        final o = await _proyectos.opcion(opcionId);
        if (o == null) {
          throw ErrorDatos('no_encontrado', detalle: 'opcion $opcionId');
        }
        final nombre0 = nombre ?? await _nombreCopia(o);
        final datos = await _datosLimpios(o.datos, nombre: nombre0);
        return _proyectos.agregarOpcion(o.proyectoId, datos);
      });

  Future<String> _nombreCopia(Opcion o) async {
    final usados = {
      for (final x in await _proyectos.opciones(o.proyectoId)) x.datos.nombre,
    };
    var candidato = '${o.datos.nombre} (copia)';
    for (var n = 2; usados.contains(candidato); n++) {
      candidato = '${o.datos.nombre} (copia $n)';
    }
    return candidato;
  }

  /// Los datos editables con la versión de receta y el total de hoy.
  Future<DatosOpcion> _datosLimpios(DatosOpcion d, {String? nombre}) async {
    final c = await _calculador.calcular(d);
    final base = d.copyWith(nombre: nombre, recetaVersion: c.recetaVersion);
    final ev = c.presupuesto.resultado;
    final total = ev.hayErrores ? null : ev.evaluacion?.total;
    return total == null
        ? base.copyWith(sinTotal: true)
        : base.copyWith(totalCentavos: total);
  }

  /// Trabajo nuevo en borrador (o modelo) con una copia de las opciones, en
  /// su orden. No copia cliente, notas, fotos, horas ni la elegida.
  Future<Proyecto> usarComoBase(
    int proyectoId, {
    required TipoRegistro tipo,
    String? titulo,
    int? clienteId,
  }) => _base.transaction(() async {
    final origen = await _proyectos.porId(proyectoId);
    if (origen == null) {
      throw ErrorDatos('no_encontrado', detalle: 'proyecto $proyectoId');
    }
    final opciones = await _proyectos.opciones(proyectoId);
    final copia = await _proyectos.crear(
      titulo: titulo ?? origen.titulo,
      tipo: tipo,
      clienteId: clienteId,
      opcion: await _datosLimpios(opciones.first.datos),
    );
    for (final o in opciones.skip(1)) {
      await _proyectos.agregarOpcion(copia.id, await _datosLimpios(o.datos));
    }
    return (await _proyectos.porId(copia.id))!;
  });

  /// Recalcula `total_centavos` de las opciones no congeladas.
  Future<void> refrescarTotales(int proyectoId) => _base.transaction(() async {
    for (final o in await _proyectos.opciones(proyectoId)) {
      if (o.congelada) continue;
      final r = (await _calculador.calcular(o.datos)).presupuesto.resultado;
      final total = r.hayErrores ? null : r.evaluacion?.total;
      await (_base.update(_base.opciones)..where((t) => t.id.equals(o.id)))
          .write(OpcionesCompanion(totalCentavos: Value(total)));
    }
  });
}
