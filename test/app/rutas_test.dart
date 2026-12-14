import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linforge/app/rutas.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/ui/navegacion/andamio_pestanas.dart';

import '../ui/soporte_ui.dart';

void main() {
  test('las rutas de las pestañas son constantes', () {
    expect(Rutas.inicio, '/inicio');
    expect(Rutas.proyectos, '/proyectos');
    expect(Rutas.catalogo, '/catalogo');
    expect(Rutas.cobro, '/cobro');
    expect(Rutas.ajustes, '/ajustes');
  });

  testWidgets('una ruta desconocida ofrece volver al inicio', (tester) async {
    await montarApp(tester);
    GoRouter.of(tester.element(find.byType(Pantalla))).go('/nada');
    await tester.pumpAndSettle();

    expect(find.text('Esa pantalla no existe.'), findsOneWidget);
    expect(find.byType(AndamioPestanas), findsNothing);

    await tester.tap(find.text('Ir al inicio'));
    await tester.pumpAndSettle();
    expect(find.byType(AndamioPestanas), findsOneWidget);
    expect(find.text('Esa pantalla no existe.'), findsNothing);
  });
}
