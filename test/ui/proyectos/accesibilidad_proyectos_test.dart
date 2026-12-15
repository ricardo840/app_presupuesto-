import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/estados.dart';

import 'ayudas_proyectos.dart';

Future<void> _revisar(WidgetTester tester, String donde) async {
  await tester.pump(const Duration(milliseconds: 300));
  expect(tester.takeException(), isNull, reason: 'desborde en $donde');
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// Textos que no deben verse nunca: claves internas y jerga.
void _sinJerga(WidgetTester tester) {
  final jerga = RegExp(
    r'en_proceso|borrador_|\bnull\b|Exception|opcion_|proyecto_|\bid\b|'
    r'receta|parámetro',
    caseSensitive: false,
  );
  for (final t in tester.widgetList<Text>(find.byType(Text))) {
    final texto = t.data ?? t.textSpan?.toPlainText() ?? '';
    expect(jerga.hasMatch(texto), isFalse, reason: 'jerga: "$texto"');
  }
}

void main() {
  for (final brillo in [Brightness.light, Brightness.dark]) {
    for (final escala in [1.3, 2.0]) {
      testWidgets(
        'lista y detalle en 360x640, letra al ${(escala * 100).round()} %, '
        '${brillo.name}',
        (tester) async {
          final semantica = tester.ensureSemantics();
          await abrirProyectos(
            tester,
            escalaLetra: escala,
            brillo: brillo,
            preparar: (b) async {
              final c = await b.clientes.crear(
                nombre: 'José Pérez Hernández',
                telefono: '5551234567',
              );
              await b.trabajo(
                'Portón de la casa de los abuelos',
                opciones: ['Con lámina', 'Con barrotes'],
                estado: EstadoTrabajo.enviado,
                clienteId: c.id,
              );
            },
          );
          await _revisar(tester, 'lista');
          _sinJerga(tester);
          await tocarTexto(tester, 'Anteriores');
          await _revisar(tester, 'anteriores vacía');
          await tocarTexto(tester, 'Opciones');
          await _revisar(tester, 'opciones');

          await abrirDetalle(tester, 'Portón de la casa de los abuelos');
          await _revisar(tester, 'detalle');
          _sinJerga(tester);
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -900),
          );
          await tester.pump(const Duration(milliseconds: 300));
          await _revisar(tester, 'detalle abajo');
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -1500),
          );
          await tester.pump(const Duration(milliseconds: 300));
          await _revisar(tester, 'detalle al final');
          semantica.dispose();
        },
      );
    }
  }

  testWidgets('la hoja de cliente en 360x640 con letra al 200 %', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await abrirProyectos(
      tester,
      escalaLetra: 2.0,
      preparar: (b) async {
        await b.clientes.crear(nombre: 'Lucía Gómez', telefono: '5550000');
        await b.trabajo('Reja suelta');
      },
    );
    await abrirDetalle(tester, 'Reja suelta');
    await tocarTexto(tester, 'Elegir cliente');
    await _revisar(tester, 'hoja de clientes');
    await tocarTexto(tester, 'Cliente nuevo');
    await _revisar(tester, 'hoja de cliente nuevo');
    semantica.dispose();
  });
}
