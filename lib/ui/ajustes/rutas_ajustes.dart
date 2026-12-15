/// Pantallas internas de los ajustes. Las direcciones son relativas a
/// `Rutas.ajustes`; con `parentNavigatorKey: claveRaiz` tapan la barra.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show Widget;
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import 'pantalla_acerca_de.dart';
import 'pantalla_condiciones.dart';
import 'pantalla_medidas.dart';
import 'pantalla_respaldo.dart';
import 'pantalla_taller.dart';

/// Direcciones completas de las pantallas internas.
abstract final class RutasAjustes {
  static const String taller = '${Rutas.ajustes}/taller';
  static const String condiciones = '${Rutas.ajustes}/condiciones';
  static const String medidas = '${Rutas.ajustes}/medidas';
  static const String respaldo = '${Rutas.ajustes}/respaldo';
  static const String acercaDe = '${Rutas.ajustes}/acerca-de';
}

GoRoute _ruta(String ruta, Widget Function() pantalla) => GoRoute(
  path: ruta.substring(Rutas.ajustes.length + 1),
  parentNavigatorKey: claveRaiz,
  builder: (_, _) => pantalla(),
);

final List<RouteBase> rutasAjustes = [
  _ruta(RutasAjustes.taller, () => const PantallaTaller()),
  _ruta(RutasAjustes.condiciones, () => const PantallaCondiciones()),
  _ruta(RutasAjustes.medidas, () => const PantallaMedidas()),
  _ruta(RutasAjustes.respaldo, () => const PantallaRespaldo()),
  _ruta(RutasAjustes.acercaDe, () => const PantallaAcercaDe()),
];
