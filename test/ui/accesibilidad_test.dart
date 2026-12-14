import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'soporte_ui.dart';

const _pestanas = ['Inicio', 'Proyectos', 'Catálogo', 'Cobro', 'Ajustes'];

void main() {
  for (final brillo in [Brightness.light, Brightness.dark]) {
    for (final escala in [1.3, 2.0]) {
      testWidgets(
        'las cinco pestañas en 360x640, letra al ${(escala * 100).round()} %, '
        '${brillo.name}: sin desbordes y con zonas de toque de 48',
        (tester) async {
          final semantica = tester.ensureSemantics();
          await montarApp(tester, escalaLetra: escala, brillo: brillo);

          for (final nombre in _pestanas) {
            await tocarPestana(tester, nombre);
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              tester.takeException(),
              isNull,
              reason: 'desborde en $nombre',
            );
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
          }
          semantica.dispose();
        },
      );
    }
  }

  testWidgets('el contraste del texto en pantalla pasa la guía (claro)', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await montarApp(tester);
    for (final nombre in _pestanas) {
      await tocarPestana(tester, nombre);
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    semantica.dispose();
  });

  testWidgets('el contraste del texto en pantalla pasa la guía (oscuro)', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await montarApp(tester, brillo: Brightness.dark);
    for (final nombre in _pestanas) {
      await tocarPestana(tester, nombre);
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    semantica.dispose();
  });
}
