/// Proveedores propios de la pantalla de resultado.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../datos/modelos/proyecto.dart';
import '../../datos/presupuestos.dart';

/// Tarifas del usuario: dan nombre a lo que usan las fórmulas.
final tarifasDelResultadoProvider = StreamProvider<List<Tarifa>>(
  (ref) => ref.watch(tarifasProvider).observar(),
);

/// El trabajo al que pertenece la opción, para saber si ya está cerrado.
final proyectoDelResultadoProvider = FutureProvider.autoDispose
    .family<Proyecto?, int>(
      (ref, id) => ref.watch(proyectosProvider).porId(id),
    );

/// Las opciones del trabajo con su presupuesto (las enviadas, desde su
/// instantánea) y el título del trabajo, para el modo cliente.
final opcionesParaClienteProvider = FutureProvider.autoDispose
    .family<
      ({
        String titulo,
        List<({Opcion opcion, PresupuestoDeOpcion presupuesto})> opciones,
      }),
      int
    >((ref, id) async {
      final proyecto = await ref.watch(proyectosProvider).porId(id);
      final opciones = await ref.watch(proyectosProvider).opciones(id);
      final servicio = ref.watch(presupuestosProvider);
      return (
        titulo: proyecto?.titulo ?? '',
        opciones: [
          for (final o in opciones)
            (opcion: o, presupuesto: await servicio.deOpcion(o)),
        ],
      );
    });
