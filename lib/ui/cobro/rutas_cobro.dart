/// Pantallas internas de formas de cobrar, tarifas y datos del trabajo. Las direcciones son relativas a
/// `Rutas.cobro`; con `parentNavigatorKey: claveRaiz` tapan la barra.
library;

import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import 'pantalla_comparar.dart';
import 'pantalla_dato.dart';
import 'pantalla_datos.dart';
import 'pantalla_forma.dart';
import 'pantalla_forma_nueva.dart';
import 'pantalla_renglon.dart';
import 'pantalla_tarifa.dart';
import 'pantalla_tarifas.dart';

/// Tramos de las direcciones de cobro (después de `Rutas.cobro`).
abstract final class RutasCobro {
  static const String tarifas = 'tarifas';
  static const String datos = 'datos';
  static const String nueva = 'nueva';
  static const String formas = 'formas';
  static const String renglon = 'renglon';
  static const String nuevo = 'nuevo';
  static const String comparar = 'comparar';
}

int? _id(GoRouterState estado) => int.tryParse(estado.pathParameters['id']!);

final List<RouteBase> rutasCobro = [
  GoRoute(
    path: '${RutasCobro.formas}/${RutasCobro.nueva}',
    parentNavigatorKey: claveRaiz,
    builder: (_, _) => const PantallaFormaNueva(),
  ),
  GoRoute(
    path: '${RutasCobro.formas}/:clave',
    parentNavigatorKey: claveRaiz,
    builder: (_, estado) =>
        PantallaForma(clave: estado.pathParameters['clave']!),
    routes: [
      GoRoute(
        path: '${RutasCobro.renglon}/:indice',
        parentNavigatorKey: claveRaiz,
        builder: (_, estado) => PantallaRenglon(
          clave: estado.pathParameters['clave']!,
          indice: int.tryParse(estado.pathParameters['indice']!),
        ),
      ),
    ],
  ),
  GoRoute(
    path: RutasCobro.comparar,
    parentNavigatorKey: claveRaiz,
    builder: (_, _) => const PantallaComparar(),
  ),
  GoRoute(
    path: RutasCobro.tarifas,
    parentNavigatorKey: claveRaiz,
    builder: (_, _) => const PantallaTarifas(),
    routes: [
      GoRoute(
        path: RutasCobro.nueva,
        parentNavigatorKey: claveRaiz,
        builder: (_, _) => const PantallaTarifaNueva(),
      ),
      GoRoute(
        path: ':id',
        parentNavigatorKey: claveRaiz,
        builder: (_, estado) => PantallaTarifa(id: _id(estado)),
      ),
    ],
  ),
  GoRoute(
    path: RutasCobro.datos,
    parentNavigatorKey: claveRaiz,
    builder: (_, _) => const PantallaDatos(),
    routes: [
      GoRoute(
        path: RutasCobro.nueva,
        parentNavigatorKey: claveRaiz,
        builder: (_, _) => const PantallaDatoNuevo(),
      ),
      GoRoute(
        path: ':id',
        parentNavigatorKey: claveRaiz,
        builder: (_, estado) => PantallaDato(id: _id(estado)),
      ),
    ],
  ),
];
