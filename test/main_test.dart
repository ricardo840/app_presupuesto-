import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/main.dart';
import 'package:linforge/ui/componentes/componentes.dart';

import 'ui/soporte_ui.dart';

void main() {
  testWidgets('la app arranca con base y semillas y muestra Inicio', (
    tester,
  ) async {
    // LinForgeApp sale de main.dart: es la que arranca la app real.
    expect(const LinForgeApp(), isA<LinForgeApp>());

    await montarApp(tester);

    expect(
      find.descendant(of: find.byType(Pantalla), matching: find.text('Inicio')),
      findsOneWidget,
    );
  });
}
