/// Proveedores propios de la pantalla de resultado.
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../datos/modelos/proyecto.dart';
import '../../datos/presupuestos.dart';
import '../../visual/pdf/datos_pdf.dart';
import '../../visual/pdf/fuentes_pdf.dart';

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
        List<Foto> fotos,
      }),
      int
    >((ref, id) async {
      final proyecto = await ref.watch(proyectosProvider).porId(id);
      final opciones = await ref.watch(proyectosProvider).opciones(id);
      final servicio = ref.watch(presupuestosProvider);
      return (
        fotos: await ref.watch(proyectosProvider).fotos(id),
        titulo: proyecto?.titulo ?? '',
        opciones: [
          for (final o in opciones)
            (opcion: o, presupuesto: await servicio.deOpcion(o)),
        ],
      );
    });

/// Carpeta temporal donde se escribe el archivo que se comparte. Las pruebas
/// la sustituyen.
final carpetaTemporalProvider = FutureProvider<Directory>(
  (ref) => getTemporaryDirectory(),
);

/// Roboto para el PDF.
final fuentesPdfProvider = FutureProvider<FuentesPdf>(
  (ref) => cargarFuentesPdf(),
);
