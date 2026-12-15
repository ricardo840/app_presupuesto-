import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/visual/plano/pintor_plano.dart';
import 'package:linforge/visual/plano/plano.dart';

import '../soporte_ui.dart';
import 'soporte_presupuesto.dart';

/// El plano que se está pintando, o `null` si no hay ninguno en pantalla.
Plano? _plano() {
  for (final w in find.byType(CustomPaint).evaluate().map((e) => e.widget)) {
    final p = (w as CustomPaint).painter;
    if (p is PintorPlano) return p.plano;
  }
  return null;
}

String _cotaAncho() =>
    _plano()!.cotas.firstWhere((c) => c.tipo == TipoCota.anchoTotal).texto;

Future<void> _pasar(WidgetTester t, [int ms = 600]) async {
  await t.pump(Duration(milliseconds: ms));
  await t.pump(const Duration(milliseconds: 100));
}

Future<void> _tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _escribirAncho(WidgetTester t, String texto) async {
  final campo = find.descendant(
    of: find
        .ancestor(of: find.text('Ancho'), matching: find.byType(Column))
        .first,
    matching: find.byType(CupertinoTextField),
  );
  await t.ensureVisible(find.text('Ancho'));
  await t.pump();
  await t.enterText(campo, texto);
  await t.pump();
}

Future<void> _abrirNuevo(WidgetTester t, String tarjeta) async {
  await _tocar(t, find.text('Nuevo presupuesto'));
  await esperarHasta(t, find.text(tarjeta));
  await _tocar(t, find.text(tarjeta));
  await esperarHasta(t, find.text('Medidas y materiales'));
}

Future<void> _abrirResultado(WidgetTester t) async {
  await _tocar(t, find.text('Ver resultado'));
  await esperarHasta(t, find.text('Desglose'));
}

void main() {
  testWidgets('el plano de la reja sigue al ancho: cambia su cota', (t) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await _abrirNuevo(t, 'Reja de ventana');
    expect(find.byKey(const Key('plano_compacto')), findsOneWidget);
    expect(_cotaAncho(), '47 1/4"');
    final alto = t.getSize(find.byKey(const Key('plano_compacto'))).height;
    expect(alto, 200);
    await _escribirAncho(t, '59 1/2');
    expect(_cotaAncho(), '59 1/2"');
    await _pasar(t);
  });

  testWidgets('con una medida inválida no hay plano y no se cae', (t) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await _abrirNuevo(t, 'Reja de ventana');
    await _escribirAncho(t, '4');
    expect(_plano(), isNull);
    expect(find.byKey(const Key('plano_compacto')), findsNothing);
    expect(
      find.text('El dibujo aparece cuando las medidas estén completas'),
      findsOneWidget,
    );
    await _escribirAncho(t, 'abc');
    expect(_plano(), isNull);
    await _escribirAncho(t, '47 1/4');
    expect(_plano(), isNotNull);
    expect(t.takeException(), isNull);
    await _pasar(t);
  });

  testWidgets('tocar el plano abre la vista grande con zoom y Cerrar vuelve', (
    t,
  ) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await _abrirNuevo(t, 'Reja de ventana');
    await _tocar(t, find.byKey(const Key('plano_compacto')));
    final visor = find.byKey(const Key('plano_zoom'));
    expect(visor, findsOneWidget);
    expect(find.text('Cerrar'), findsOneWidget);
    expect(t.getSize(find.text('Cerrar')).height, greaterThan(0));
    final boton = find.ancestor(
      of: find.text('Cerrar'),
      matching: find.byType(CupertinoButton),
    );
    expect(t.getSize(boton).height, greaterThanOrEqualTo(48));

    final viewer = t.widget<InteractiveViewer>(visor);
    expect(viewer.maxScale, greaterThan(1));
    // Pellizco: dos dedos que se separan.
    final centro = t.getCenter(visor);
    final a = await t.startGesture(centro - const Offset(20, 0), pointer: 1);
    final b = await t.startGesture(centro + const Offset(20, 0), pointer: 2);
    await t.pump();
    await a.moveBy(const Offset(-60, 0));
    await b.moveBy(const Offset(60, 0));
    await t.pump();
    await a.up();
    await b.up();
    await t.pump();
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1.5),
    );
    // Desplazamiento: ya con zoom, arrastrar mueve el dibujo.
    final antes = viewer.transformationController!.value.getTranslation();
    await t.drag(visor, const Offset(40, 0));
    await t.pump();
    expect(
      viewer.transformationController!.value.getTranslation(),
      isNot(antes),
    );

    await _tocar(t, find.text('Cerrar'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('plano_zoom')), findsNothing);
    expect(find.text('Medidas y materiales'), findsOneWidget);
    await _pasar(t);
  });

  testWidgets('el plano dice su tamaño al lector de pantalla', (t) async {
    final semantica = t.ensureSemantics();
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await _abrirNuevo(t, 'Reja de ventana');
    expect(
      find.bySemanticsLabel('Dibujo del trabajo: 47 1/4" por 39 3/8"'),
      findsOneWidget,
    );
    await _pasar(t);
    semantica.dispose();
  });

  testWidgets('en el resultado la pestaña Plano es la primera', (t) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await _abrirNuevo(t, 'Reja de ventana');
    await _abrirResultado(t);
    final etiquetas = ['Plano', 'Desglose', 'Materiales', 'Cortes'];
    // Si no caben en una línea pasan a la siguiente: se compara en orden de
    // lectura.
    final pos = [for (final e in etiquetas) t.getTopLeft(find.text(e))];
    for (var i = 1; i < pos.length; i++) {
      final despues =
          pos[i].dy > pos[i - 1].dy ||
          (pos[i].dy == pos[i - 1].dy && pos[i].dx > pos[i - 1].dx);
      expect(despues, isTrue, reason: '${etiquetas[i]} va después');
    }
    await _tocar(t, find.text('Plano'));
    expect(find.byKey(const Key('plano_zoom')), findsOneWidget);
    expect(_cotaAncho(), '47 1/4"');
    await _tocar(t, find.text('Cortes'));
    expect(find.byKey(const Key('plano_zoom')), findsNothing);
    await _pasar(t);
  });

  testWidgets('las cotas salen en metros si así está en Ajustes', (t) async {
    final db = await baseConDorados();
    await RepositorioAjustes(db).guardar(ClaveAjuste.unidades, 'metros');
    await montarApp(t, base: db);
    await _abrirNuevo(t, 'Reja de ventana');
    expect(_cotaAncho(), '1.20 m');
    await _pasar(t);
  });

  testWidgets('el trabajo libre no tiene plano ni pestaña Plano', (t) async {
    final db = await baseConDorados();
    await RepositorioRecetas(db).asignar('libre', 'despiece');
    await montarApp(t, base: db);
    await _tocar(t, find.text('Nuevo presupuesto'));
    await esperarHasta(t, find.text('Reja de ventana'));
    await t.dragUntilVisible(
      find.text('Trabajo libre'),
      find.byType(ListView).first,
      const Offset(0, -100),
    );
    await _tocar(t, find.text('Trabajo libre'));
    await esperarHasta(t, find.text('Medidas y materiales'));
    expect(_plano(), isNull);
    expect(find.byKey(const Key('plano_compacto')), findsNothing);
    expect(
      find.text('El dibujo aparece cuando las medidas estén completas'),
      findsNothing,
    );
    await _pasar(t);
  });

  group('accesibilidad y diseño', () {
    for (final brillo in [Brightness.light, Brightness.dark]) {
      for (final escala in [1.3, 2.0]) {
        testWidgets(
          'plano en formulario, vista grande y resultado, 360x640, letra al '
          '${(escala * 100).round()} %, ${brillo.name}',
          (t) async {
            final semantica = t.ensureSemantics();
            final db = await baseConDorados();
            await montarApp(t, base: db, escalaLetra: escala, brillo: brillo);

            Future<void> revisar(String donde) async {
              await t.pump(const Duration(milliseconds: 400));
              expect(t.takeException(), isNull, reason: 'desborde en $donde');
              await expectLater(t, meetsGuideline(androidTapTargetGuideline));
              await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
              await expectLater(t, meetsGuideline(textContrastGuideline));
            }

            await _abrirNuevo(t, 'Reja de ventana');
            expect(find.byKey(const Key('plano_compacto')), findsOneWidget);
            await revisar('formulario con plano');
            await _tocar(t, find.byKey(const Key('plano_compacto')));
            await revisar('vista grande');
            await _tocar(t, find.text('Cerrar'));
            await t.pump(const Duration(milliseconds: 500));
            await _abrirResultado(t);
            await _tocar(t, find.text('Plano'));
            await revisar('resultado, pestaña Plano');
            await _pasar(t);
            semantica.dispose();
          },
        );
      }
    }
  });
}
