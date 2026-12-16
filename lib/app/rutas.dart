/// Rutas de la app: cinco pestañas que conservan su estado y, encima de la
/// barra, lo que ocupa toda la pantalla.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../ui/ajustes/pantalla_ajustes.dart';
import '../ui/ajustes/rutas_ajustes.dart';
import '../ui/catalogo/pantalla_catalogo.dart';
import '../ui/catalogo/rutas_catalogo.dart';
import '../ui/cobro/pantalla_cobro.dart';
import '../ui/cobro/rutas_cobro.dart';
import '../ui/componentes/componentes.dart';
import '../ui/estilo.dart';
import '../ui/inicio/pantalla_inicio.dart';
import '../ui/montaje/rutas_montaje.dart';
import '../ui/navegacion/andamio_pestanas.dart';
import '../ui/presupuesto/rutas_presupuesto.dart';
import '../ui/proyectos/pantalla_proyectos.dart';
import '../ui/proyectos/rutas_proyectos.dart';
import '../ui/textos.dart';
import 'claves.dart';

export 'claves.dart';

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
              routes: rutasProyectos,
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.catalogo,
              builder: (_, _) => const PantallaCatalogo(),
              routes: rutasCatalogo,
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.cobro,
              builder: (_, _) => const PantallaCobro(),
              routes: rutasCobro,
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Rutas.ajustes,
              builder: (_, _) => const PantallaAjustes(),
              routes: rutasAjustes,
            ),
          ],
        ),
      ],
    ),
    ...rutasPresupuesto,
    ...rutasMontaje,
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
