/// Lo que leen las pantallas de cobro, siempre al día con la base. Las
/// pruebas los sustituyen para ver cada estado.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../presupuesto/proveedores_presupuesto.dart'
    show registroPlantillasProvider;
import '../../motor/recetas/receta.dart';

final tarifasVivasProvider = StreamProvider.autoDispose<List<Tarifa>>(
  (ref) => ref.watch(tarifasProvider).observar(),
);

final camposVivosProvider = StreamProvider.autoDispose<List<CampoTrabajo>>(
  (ref) => ref.watch(camposProvider).observar(),
);

/// Solo la versión vigente de cada forma de cobrar no archivada.
final formasVivasProvider = StreamProvider.autoDispose<List<RecetaGuardada>>(
  (ref) => ref.watch(recetasProvider).observar(),
);

/// Clave de forma de cobrar → nombres de los tipos de trabajo donde es la
/// que se usa por defecto.
final tiposPorFormaProvider =
    FutureProvider.autoDispose<Map<String, List<String>>>((ref) async {
      ref.watch(formasVivasProvider);
      final registro = ref.watch(registroPlantillasProvider);
      final asignadas = await ref.watch(recetasProvider).asignaciones();
      final salida = <String, List<String>>{};
      for (final e in asignadas.entries) {
        if (!registro.contiene(e.key)) continue;
        salida.putIfAbsent(e.value, () => []).add(registro.porId(e.key).nombre);
      }
      for (final l in salida.values) {
        l.sort();
      }
      return salida;
    });

/// Formas de cobrar con todas sus versiones vigentes, también las archivadas.
final formasConArchivadasProvider =
    StreamProvider.autoDispose<List<RecetaGuardada>>(
      (ref) => ref.watch(recetasProvider).observar(incluirArchivadas: true),
    );

/// Clave de tipo de trabajo → clave de la forma de cobrar asignada.
final asignacionesProvider = FutureProvider.autoDispose<Map<String, String>>((
  ref,
) {
  ref.watch(formasConArchivadasProvider);
  return ref.watch(recetasProvider).asignaciones();
});

/// Una forma de cobrar (la última versión, archivada o no) y sus versiones.
final formaPorClaveProvider = FutureProvider.autoDispose
    .family<List<RecetaGuardada>, String>((ref, clave) {
      ref.watch(formasConArchivadasProvider);
      return ref.watch(recetasProvider).versiones(clave);
    });

/// Lo que se está editando de cada forma de cobrar, por clave. Las pantallas
/// de la forma y de sus renglones lo comparten.
class BorradoresCobro extends Notifier<Map<String, Receta>> {
  @override
  Map<String, Receta> build() => const {};

  void poner(String clave, Receta r) => state = {...state, clave: r};
}

final borradoresCobroProvider =
    NotifierProvider<BorradoresCobro, Map<String, Receta>>(BorradoresCobro.new);
