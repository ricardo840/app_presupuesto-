import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayudas_catalogo.dart';

const _ptr = 'Redondo macizo 3/8"';

/// Desplaza hasta tener [f] bien arriba, lejos de la barra de pestañas.
Future<void> _hasta(
  WidgetTester tester,
  Finder f, {
  bool alFinal = false,
}) async {
  final desplazable = find.byType(Scrollable).first;
  for (var i = 0; i < 40; i++) {
    if (f.evaluate().isNotEmpty) {
      if (alFinal) {
        await tester.ensureVisible(f);
        await tester.pump(const Duration(milliseconds: 300));
        return;
      }
      if (tester.getCenter(f.first).dy < 420) return;
    }
    await tester.drag(desplazable, const Offset(0, -100));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _revisar(WidgetTester tester, String donde) async {
  await tester.pump(const Duration(milliseconds: 300));
  expect(tester.takeException(), isNull, reason: 'desborde en $donde');
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  for (final brillo in [Brightness.light, Brightness.dark]) {
    for (final escala in [1.3, 2.0]) {
      testWidgets(
        'lista, detalle, formulario y hoja de precio en 360x640, letra al '
        '${(escala * 100).round()} %, ${brillo.name}',
        (tester) async {
          final semantica = tester.ensureSemantics();
          await abrirCatalogo(
            tester,
            tamano: const Size(360, 640),
            escalaLetra: escala,
            brillo: brillo,
          );
          await _revisar(tester, 'lista');

          // Hoja de precio desde la lista.
          await tester.enterText(
            find.byType(CupertinoTextField).first,
            'redondo macizo 3 8',
          );
          await asentar(tester);
          await _revisar(tester, 'lista filtrada');
          await _hasta(tester, find.text(_ptr));
          await tester.tap(botonPrecioDe(_ptr));
          await asentar(tester);
          await _revisar(tester, 'hoja de precio');
          // Con letra muy grande la hoja se desplaza.
          await tester.ensureVisible(find.text('Sigue igual'));
          await tester.pump(const Duration(milliseconds: 300));
          await tester.tap(find.text('Sigue igual'));
          await asentar(tester);
          await tester.pump(const Duration(seconds: 1));

          // Detalle.
          await _hasta(tester, find.text(_ptr));
          await tester.tap(find.text(_ptr).first);
          await asentar(tester);
          await _revisar(tester, 'detalle');

          // Formulario de edición.
          await _hasta(tester, find.text('Editar'), alFinal: true);
          await tester.tap(find.text('Editar'));
          await asentar(tester);
          await _revisar(tester, 'edición');
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -700),
          );
          await tester.pump(const Duration(milliseconds: 300));
          await _revisar(tester, 'edición abajo');
          semantica.dispose();
        },
      );
    }
  }

  testWidgets('alta nueva en 360x640 con letra al 200 %', (tester) async {
    final semantica = tester.ensureSemantics();
    await abrirCatalogo(tester, tamano: const Size(360, 640), escalaLetra: 2.0);
    await tester.tap(find.byIcon(CupertinoIcons.add_circled));
    await asentar(tester);
    await _revisar(tester, 'alta vacía');
    await tocarTexto(tester, 'Herraje');
    await _revisar(tester, 'alta de herraje');
    semantica.dispose();
  });
}
