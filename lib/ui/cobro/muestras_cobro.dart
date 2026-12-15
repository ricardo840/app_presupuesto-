/// Trabajos de muestra para ver cómo cobra una forma de cobrar, y su cálculo
/// con el contexto de la app (nunca a mano).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/proyecto.dart';
import '../../motor/plantillas/plantilla.dart' show TipoParametro;
import '../../datos/presupuestos.dart';
import '../../datos/repositorios/ajustes.dart';
import '../../motor/plantillas/plantilla.dart';
import '../../motor/recetas/receta.dart';
import '../presupuesto/logica_formulario.dart'
    show cumpleFiltro, valoresPorDefecto;
import '../presupuesto/proveedores_presupuesto.dart'
    show registroPlantillasProvider;
import 'descripcion_cobro.dart';
import 'proveedores_cobro.dart';

/// Un trabajo con el que se prueba una forma de cobrar.
class MuestraCobro {
  const MuestraCobro({
    required this.id,
    required this.nombre,
    required this.plantilla,
    required this.parametros,
    required this.datosTrabajo,
    this.ajustes = const Ajustes(),
  });

  final String id;
  final String nombre;
  final String plantilla;
  final Map<String, Object?> parametros;
  final Map<String, Object?> datosTrabajo;

  /// Los ajustes de la opción de donde sale la muestra.
  final Ajustes ajustes;
}

/// Contexto de cálculo al día con la base.
final contextoCobroProvider = FutureProvider.autoDispose<ContextoCalculo>((
  ref,
) async {
  ref
    ..watch(tarifasVivasProvider)
    ..watch(camposVivosProvider)
    ..watch(formasVivasProvider);
  return CalculadorOpciones(ref.watch(baseProvider)).contexto();
});

/// Los tipos del registro con sus materiales iniciales y medidas por
/// defecto, y los últimos trabajos guardados.
final muestrasCobroProvider = FutureProvider.autoDispose<List<MuestraCobro>>((
  ref,
) async {
  final contexto = await ref.watch(contextoCobroProvider.future);
  final guardados = await ref
      .watch(ajustesProvider)
      .leer(ClaveAjuste.ultimosMateriales);
  final registro = ref.watch(registroPlantillasProvider);
  final activos = {
    for (final a in await ref.watch(catalogoProvider).listar())
      a.articulo.clave: a.articulo,
  };
  final salida = <MuestraCobro>[];
  for (final p in registro.todas) {
    final valores = valoresPorDefecto(p.esquema);
    // Los últimos materiales usados, si siguen activos y sirven al parámetro.
    final materiales = guardados is Map ? guardados[p.id] : null;
    if (materiales is Map) {
      for (final d in p.esquema) {
        if (d.tipo != TipoParametro.articulo) continue;
        final clave = materiales[d.clave];
        final a = clave is String ? activos[clave] : null;
        if (a != null && cumpleFiltro(d, a)) valores[d.clave] = clave;
      }
    }
    salida.add(
      MuestraCobro(
        id: 'tipo:${p.id}',
        nombre: p.nombre,
        plantilla: p.id,
        parametros: valores,
        datosTrabajo: {...contexto.iniciales},
      ),
    );
  }
  final proyectos = ref.watch(proyectosProvider);
  final lista = await proyectos.observarLista().first;
  for (final r in lista.take(10)) {
    final opciones = await proyectos.opciones(r.proyecto.id);
    if (opciones.isEmpty) continue;
    final d = opciones.first.datos;
    if (!registro.contiene(d.plantilla)) continue;
    salida.add(
      MuestraCobro(
        id: 'proyecto:${r.proyecto.id}',
        nombre: r.proyecto.titulo,
        plantilla: d.plantilla,
        parametros: d.parametros,
        datosTrabajo: d.datosTrabajo,
        ajustes: d.ajustes,
      ),
    );
  }
  return salida;
});

/// Calcula [muestra] con [receta] puesta en lugar de la guardada.
PresupuestoDeOpcion calcularMuestra(
  ContextoCalculo contexto,
  Receta receta,
  MuestraCobro muestra,
) {
  final con = ContextoCalculo(
    catalogo: contexto.catalogo,
    tarifas: contexto.tarifas,
    iniciales: contexto.iniciales,
    recetas: {...contexto.recetas, receta.clave: receta},
  );
  return con.calcular(
    DatosOpcion(
      nombre: muestra.nombre,
      plantilla: muestra.plantilla,
      parametros: muestra.parametros,
      datosTrabajo: muestra.datosTrabajo,
      ajustes: muestra.ajustes,
      recetaClave: receta.clave,
      recetaVersion: receta.version,
    ),
  );
}

/// Tipos de trabajo: id → nombre.
final tiposDeTrabajoProvider = Provider<Map<String, String>>(
  (ref) => {
    for (final p in ref.watch(registroPlantillasProvider).todas) p.id: p.nombre,
  },
);

/// Nombres para describir renglones: tarifas, datos y tipos.
final nombresCobroProvider =
    FutureProvider.autoDispose<
      ({ReferenciasCobro ref, NombresDeCobro nombres})
    >((ref) async {
      final tarifas = await ref.watch(tarifasVivasProvider.future);
      final campos = await ref.watch(camposVivosProvider.future);
      final r = ReferenciasCobro(tarifas: tarifas, campos: campos);
      return (ref: r, nombres: r.nombres(ref.watch(tiposDeTrabajoProvider)));
    });
