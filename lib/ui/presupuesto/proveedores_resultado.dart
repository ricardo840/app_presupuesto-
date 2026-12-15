/// Proveedores propios de la pantalla de resultado.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../datos/modelos/proyecto.dart';

/// Tarifas del usuario: dan nombre a lo que usan las fórmulas.
final tarifasDelResultadoProvider = StreamProvider<List<Tarifa>>(
  (ref) => ref.watch(tarifasProvider).observar(),
);

/// El trabajo al que pertenece la opción, para saber si ya está cerrado.
final proyectoDelResultadoProvider = FutureProvider.autoDispose
    .family<Proyecto?, int>(
      (ref, id) => ref.watch(proyectosProvider).porId(id),
    );
