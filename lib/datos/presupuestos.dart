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

/// Todo lo que el cálculo necesita de la base, ya leído: el formulario en vivo
/// recalcula en cada tecla sin volver a consultarla.
class ContextoCalculo {
  ContextoCalculo({
    required this.catalogo,
    required Map<String, Object> tarifas,
    required Map<String, Object> iniciales,
    required Map<String, Receta> recetas,
  }) : tarifas = Map.unmodifiable(tarifas),
       iniciales = Map.unmodifiable(iniciales),
       recetas = Map.unmodifiable(recetas);

  /// Con los artículos desactivados y las constantes vigentes.
  final Catalogo catalogo;
  final Map<String, Object> tarifas;

  /// Valor con que empieza cada campo del trabajo.
  final Map<String, Object> iniciales;

  /// Última versión de cada receta, también de las archivadas.
  final Map<String, Receta> recetas;

  /// Presupuesto de [d] con lo vigente. No toca la base.
  PresupuestoDeOpcion calcular(DatosOpcion d) {
    final receta = recetas[d.recetaClave];
    if (receta == null) {
      return PresupuestoDeOpcion(resultado: _sinReceta(d.recetaClave));
    }
    final entrada = EntradaPresupuesto(
      plantilla: d.plantilla,
      parametros: d.parametros,
      datosTrabajo: {
        ...iniciales,
        for (final e in d.datosTrabajo.entries)
          if (iniciales.containsKey(e.key)) e.key: e.value,
      },
      catalogo: catalogo,
      parametrosUsuario: tarifas,
      receta: receta,
      ajustes: d.ajustes,
    );
    final resultado = calcularPresupuesto(entrada);
    final ev = resultado.evaluacion;
    return PresupuestoDeOpcion(
      entrada: entrada,
      resultado: resultado,
      presentacion: (resultado.hayErrores || ev == null)
          ? null
          : presentar(ev, d.presentacion),
    );
  }
}

/// Lee el contexto y arma la instantánea. Lo comparten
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

  Future<ContextoCalculo> contexto() async => ContextoCalculo(
    catalogo: await _catalogo.catalogoDelMotor(await _ajustes.constantes()),
    tarifas: await _tarifas.valores(),
    iniciales: await _campos.valoresIniciales(),
    recetas: {
      for (final r in await _recetas.listar(incluirArchivadas: true))
        r.receta.clave: r.receta,
    },
  );

  /// Con lo vigente. Devuelve también la versión de receta usada.
  Future<({PresupuestoDeOpcion presupuesto, int recetaVersion})> calcular(
    DatosOpcion d,
  ) async {
    final p = (await contexto()).calcular(d);
    return (
      presupuesto: p,
      recetaVersion: p.entrada?.receta.version ?? d.recetaVersion,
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

  /// Con lo vigente.
  Future<PresupuestoDeOpcion> calcular(DatosOpcion datos) async =>
      (await _calculador.calcular(datos)).presupuesto;

  /// El contexto de ahora y uno nuevo cada vez que cambian el catálogo, las
  /// tarifas, los campos, las recetas o los ajustes.
  Stream<ContextoCalculo> observarContexto() => Stream.multi((salida) {
    var leyendo = false;
    var hayCambios = false;
    Future<void> leer() async {
      // Si algo cambia mientras se lee, se vuelve a leer al terminar.
      hayCambios = true;
      if (leyendo) return;
      leyendo = true;
      while (hayCambios && !salida.isClosed) {
        hayCambios = false;
        try {
          final c = await _calculador.contexto();
          if (!salida.isClosed && !hayCambios) salida.add(c);
        } on Object catch (e, pila) {
          if (!salida.isClosed) salida.addError(e, pila);
        }
      }
      leyendo = false;
    }

    final cambios = _base
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _base.articulos,
            _base.parametros,
            _base.camposTrabajo,
            _base.recetas,
            _base.ajustesApp,
          ]),
        )
        .listen((_) => leer());
    salida.onCancel = cambios.cancel;
    leer();
  });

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
