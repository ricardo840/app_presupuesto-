/// Ruta del montaje sobre la foto, en el navegador raíz.
library;

import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import 'pantalla_montaje.dart';

abstract final class RutasMontaje {
  static String montaje(int proyecto, int opcion) =>
      '/montaje/$proyecto/$opcion';
}

final List<RouteBase> rutasMontaje = [
  GoRoute(
    path: '/montaje/:proyecto/:opcion',
    parentNavigatorKey: claveRaiz,
    builder: (_, estado) => PantallaMontaje(
      proyecto: int.tryParse(estado.pathParameters['proyecto'] ?? '') ?? -1,
      opcion: int.tryParse(estado.pathParameters['opcion'] ?? '') ?? -1,
    ),
  ),
];
