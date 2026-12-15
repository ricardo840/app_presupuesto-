/// Pantallas internas de formas de cobrar, tarifas y datos del trabajo. Las direcciones son relativas a
/// `Rutas.cobro`; con `parentNavigatorKey: claveRaiz` tapan la barra.
library;

import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import 'pantalla_dato.dart';
import 'pantalla_datos.dart';
import 'pantalla_tarifa.dart';
import 'pantalla_tarifas.dart';

/// Tramos de las direcciones de cobro (después de `Rutas.cobro`).
abstract final class RutasCobro {
  static const String tarifas = 'tarifas';
  static const String datos = 'datos';
  static const String nueva = 'nueva';
}

int? _id(GoRouterState estado) => int.tryParse(estado.pathParameters['id']!);

final List<RouteBase> rutasCobro = [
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
