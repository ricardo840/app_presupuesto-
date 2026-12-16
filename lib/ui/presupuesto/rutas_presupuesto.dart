/// Pantallas para cotizar, en el navegador raíz y con direcciones que empiezan
/// en `Rutas.presupuesto`.
library;

import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import 'estado_edicion.dart';
import 'pantalla_cliente.dart';
import 'pantalla_elegir_tipo.dart';
import 'pantalla_formulario.dart';
import 'pantalla_resultado.dart';

/// Direcciones de esta sección.
abstract final class RutasPresupuesto {
  static const String nuevo = '${Rutas.presupuesto}/nuevo';

  static String formularioNuevo(String plantilla) => '$nuevo/$plantilla';

  static String opcion(int proyecto, int opcion) =>
      '${Rutas.presupuesto}/$proyecto/opcion/$opcion';

  static String resultado(int proyecto, int opcion) =>
      '${Rutas.presupuesto}/$proyecto/opcion/$opcion/resultado';

  /// Modo cliente del trabajo; con [opcion] abre en esa opción.
  static String cliente(int proyecto, {int? opcion}) =>
      '${Rutas.presupuesto}/$proyecto/cliente'
      '${opcion == null ? '' : '?opcion=$opcion'}';
}

int _entero(String? t) => int.tryParse(t ?? '') ?? -1;

final List<RouteBase> rutasPresupuesto = [
  GoRoute(
    path: RutasPresupuesto.nuevo,
    parentNavigatorKey: claveRaiz,
    builder: (_, _) => const PantallaElegirTipo(),
  ),
  GoRoute(
    path: '${RutasPresupuesto.nuevo}/:plantilla',
    parentNavigatorKey: claveRaiz,
    builder: (_, estado) => PantallaFormulario(
      args: (
        plantilla: estado.pathParameters['plantilla'],
        proyecto: null,
        opcion: null,
      ),
    ),
  ),
  GoRoute(
    path: '${Rutas.presupuesto}/:proyecto/cliente',
    parentNavigatorKey: claveRaiz,
    builder: (_, estado) => PantallaCliente(
      proyecto: _entero(estado.pathParameters['proyecto']),
      opcionInicial: int.tryParse(estado.uri.queryParameters['opcion'] ?? ''),
    ),
  ),
  GoRoute(
    path: '${Rutas.presupuesto}/:proyecto/opcion/:opcion',
    parentNavigatorKey: claveRaiz,
    builder: (_, estado) => PantallaFormulario(args: _argsDe(estado)),
    routes: [
      GoRoute(
        path: 'resultado',
        parentNavigatorKey: claveRaiz,
        builder: (_, estado) => PantallaResultado(args: _argsDe(estado)),
      ),
    ],
  ),
];

ArgsEdicion _argsDe(GoRouterState estado) => (
  plantilla: null,
  proyecto: _entero(estado.pathParameters['proyecto']),
  opcion: _entero(estado.pathParameters['opcion']),
);
