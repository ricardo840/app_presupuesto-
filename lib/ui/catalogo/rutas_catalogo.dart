/// Pantallas internas del catálogo. Las direcciones son relativas a
/// `Rutas.catalogo`; con `parentNavigatorKey: claveRaiz` tapan la barra.
library;

import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import 'pantalla_detalle.dart';
import 'pantalla_formulario.dart';

/// Direcciones completas, para quien navega.
abstract final class RutasCatalogo {
  static const String nuevo = '${Rutas.catalogo}/nuevo';

  static String detalle(String clave) =>
      '${Rutas.catalogo}/articulo/${Uri.encodeComponent(clave)}';

  static String editar(String clave) => '${detalle(clave)}/editar';
}

final List<RouteBase> rutasCatalogo = [
  GoRoute(
    path: 'nuevo',
    parentNavigatorKey: claveRaiz,
    builder: (_, _) => const PantallaFormularioMaterial(),
  ),
  GoRoute(
    path: 'articulo/:clave',
    parentNavigatorKey: claveRaiz,
    builder: (_, estado) =>
        PantallaDetalleMaterial(clave: estado.pathParameters['clave']!),
    routes: [
      GoRoute(
        path: 'editar',
        parentNavigatorKey: claveRaiz,
        builder: (_, estado) =>
            PantallaFormularioMaterial(clave: estado.pathParameters['clave']!),
      ),
    ],
  ),
];
