/// Lo que leen las pantallas de cobro, siempre al día con la base. Las
/// pruebas los sustituyen para ver cada estado.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/plantillas/registro_estandar.dart';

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
      final asignadas = await ref.watch(recetasProvider).asignaciones();
      final salida = <String, List<String>>{};
      for (final e in asignadas.entries) {
        if (!plantillasEstandar.contiene(e.key)) continue;
        salida
            .putIfAbsent(e.value, () => [])
            .add(plantillasEstandar.porId(e.key).nombre);
      }
      for (final l in salida.values) {
        l.sort();
      }
      return salida;
    });
