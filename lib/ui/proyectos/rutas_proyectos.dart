/// Pantallas internas de los proyectos. Las direcciones son relativas a
/// `Rutas.proyectos`; con `parentNavigatorKey: claveRaiz` tapan la barra.
library;

import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import 'pantalla_detalle_proyecto.dart';

/// Direcciones completas, para quien navega.
abstract final class RutasProyectos {
  static String detalle(int id) => '${Rutas.proyectos}/$id';
}

final List<RouteBase> rutasProyectos = [
  GoRoute(
    path: ':id',
    parentNavigatorKey: claveRaiz,
    builder: (_, estado) => PantallaDetalleProyecto(
      id: int.tryParse(estado.pathParameters['id'] ?? '') ?? -1,
    ),
  ),
];
