/// Rutas de la app: cinco pestañas que conservan su estado y, encima de la
/// barra, lo que ocupa toda la pantalla.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../ui/ajustes/pantalla_ajustes.dart';
import '../ui/catalogo/pantalla_catalogo.dart';
import '../ui/cobro/pantalla_cobro.dart';
import '../ui/componentes/componentes.dart';
import '../ui/estilo.dart';
import '../ui/inicio/pantalla_inicio.dart';
import '../ui/navegacion/andamio_pestanas.dart';
import '../ui/proyectos/pantalla_proyectos.dart';
import '../ui/textos.dart';

abstract final class Rutas {
  static const String inicio = '/inicio';
  static const String proyectos = '/proyectos';
  static const String catalogo = '/catalogo';
  static const String cobro = '/cobro';
  static const String ajustes = '/ajustes';
}

/// Navegador raíz: lo que va por encima de la barra de pestañas.
final GlobalKey<NavigatorState> claveRaiz = GlobalKey<NavigatorState>(
  debugLabel: 'raiz',
);

/// Crea un router nuevo; cada prueba (y cada arranque) tiene el suyo.
GoRouter crearRouter({String ubicacionInicial = Rutas.inicio}) => GoRouter(
  navigatorKey: claveRaiz,
  initialLocation: ubicacionInicial,
  errorBuilder: (context, estado) => const PantallaRutaDesconocida(),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, estado, shell) => AndamioPestanas(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.inicio,
              builder: (_, _) => const PantallaInicio(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.proyectos,
              builder: (_, _) => const PantallaProyectos(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.catalogo,
              builder: (_, _) => const PantallaCatalogo(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.cobro,
              builder: (_, _) => const PantallaCobro(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.ajustes,
              builder: (_, _) => const PantallaAjustes(),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Se muestra cuando la ruta no existe.
class PantallaRutaDesconocida extends StatelessWidget {
  const PantallaRutaDesconocida({super.key});

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    backgroundColor: Paleta.de(context).fondo,
    child: SafeArea(
      child: VistaError(
        mensaje: Textos.rutaDesconocida,
        etiquetaAccion: Textos.irAlInicio,
        alAccion: () => GoRouter.of(context).go(Rutas.inicio),
      ),
    ),
  );
}
