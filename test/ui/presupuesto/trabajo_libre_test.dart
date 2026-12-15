import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/ui/presupuesto/formulario_generado.dart';

import '../soporte_ui.dart';
import 'soporte_presupuesto.dart';

Finder _k(String clave) => find.byKey(ValueKey(clave));

Finder _texto(String clave) =>
    find.descendant(of: _k(clave), matching: find.byType(CupertinoTextField));

Future<void> _pasar(WidgetTester t, [int ms = 600]) async {
  await t.pump(Duration(milliseconds: ms));
  await t.pump(const Duration(milliseconds: 100));
}

/// Lleva el widget al tercio de arriba, lejos del pie con el total.
Future<void> _ver(WidgetTester t, Finder f) async {
  unawaited(
    Scrollable.ensureVisible(
      t.element(f.first),
      alignment: 0.25,
      duration: const Duration(milliseconds: 100),
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 200));
}

Future<void> _tocar(WidgetTester t, Finder f) async {
  await _ver(t, f);
  await t.tap(f.first);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _escribir(WidgetTester t, Finder campo, String texto) async {
  await _ver(t, campo);
  await t.enterText(campo, texto);
  await t.pump();
}

Future<void> _elegirMaterial(
  WidgetTester t,
  String clave,
  String nombre,
) async {
  await _tocar(
    t,
    find.descendant(of: _k(clave), matching: find.byType(CampoMaterial)),
  );
  // La lista de la hoja se arma por demanda: se busca por el nombre.
  await t.enterText(find.byType(CupertinoTextField).last, nombre);
  await t.pump();
  await t.tap(find.text(nombre).last);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _abrirLibre(WidgetTester t) async {
  await _tocar(t, find.text('Nuevo presupuesto'));
  await esperarHasta(t, find.text('Reja de ventana'));
  // Con letra grande la tarjeta queda más abajo.
  await t.dragUntilVisible(
    find.text('Trabajo libre'),
    find.byType(ListView).first,
    const Offset(0, -100),
  );
  await _tocar(t, find.text('Trabajo libre'));
  await esperarHasta(t, find.text('Medidas y materiales'));
}

/// La base de los dorados, con la forma de cobrar del dorado asignada al
/// trabajo libre y las medidas en milímetros.
Future<BaseDatos> _base() async {
  final db = await baseConDorados();
  await RepositorioRecetas(db).asignar('libre', 'despiece');
  await RepositorioAjustes(db).guardar(ClaveAjuste.unidades, 'milimetros');
  return db;
}

/// Captura en pantalla el barandal dorado: piezas, uniones y 8 km.
Future<void> _capturarBarandal(WidgetTester t) async {
  await _escribir(t, _textoPorEtiqueta('Ancho'), '7500');
  await _escribir(t, _textoPorEtiqueta('Alto'), '900');
  await _capturarPieza(t, 0, 'PTR 2" x 2" cal. 14', '7500', '2');
  await _capturarPieza(t, 1, 'PTR 2" x 2" cal. 14', '900', '6');
  await _capturarPieza(t, 2, 'Tubular 1" x 1" cal. 18', '798', '40');
  await _subir(t, _enteroPorEtiqueta('Uniones'), 92);
  await _escribir(t, _textoPorEtiqueta('Distancia a la obra (km)'), '8');
  await _pasar(t, 100);
}

Future<void> _capturarPieza(
  WidgetTester t,
  int i,
  String material,
  String largo,
  String cantidad,
) async {
  await _tocar(t, find.text('Agregar pieza'));
  await _elegirMaterial(t, 'piezas[$i].articulo', material);
  await _escribir(t, _texto('piezas[$i].largo'), largo);
  await _subir(t, _k('piezas[$i].cantidad'), int.parse(cantidad) - 1);
}

/// Toca «+» de un campo entero [veces] veces.
Future<void> _subir(WidgetTester t, Finder campo, int veces) async {
  final mas = find
      .descendant(of: campo, matching: find.byIcon(CupertinoIcons.plus_circle))
      .first;
  await _ver(t, mas);
  for (var n = 0; n < veces; n++) {
    await t.tap(mas);
    await t.pump();
  }
}

void main() {
  testWidgets('la tarjeta de Trabajo libre ya no dice «Muy pronto» y abre', (
    t,
  ) async {
    final db = await _base();
    await montarApp(t, base: db);
    await _tocar(t, find.text('Nuevo presupuesto'));
    await esperarHasta(t, find.text('Trabajo libre'));
    expect(find.text('Muy pronto'), findsNothing);
    await _tocar(t, find.text('Trabajo libre'));
    await esperarHasta(t, find.text('Medidas y materiales'));
    expect(find.text('Piezas'), findsOneWidget);
    expect(find.text('Agregar pieza'), findsOneWidget);
    expect(find.text('Agregar panel'), findsOneWidget);
    expect(find.text('Agregar herraje'), findsOneWidget);
    expect(t.takeException(), isNull);
    await _pasar(t);
  });

  testWidgets('capturar el barandal dorado da el total del dorado', (t) async {
    final db = await _base();
    await montarApp(t, base: db);
    await _abrirLibre(t);
    await _capturarBarandal(t);
    expect(find.text(r'$9,750.00'), findsOneWidget);
    await _pasar(t);
    expect(t.takeException(), isNull);
  });

  testWidgets('se agregan, duplican y quitan elementos de las tres listas', (
    t,
  ) async {
    final db = await _base();
    await montarApp(t, base: db);
    await _abrirLibre(t);
    await _tocar(t, find.text('Agregar pieza'));
    await _tocar(t, find.text('Agregar panel'));
    await _tocar(t, find.text('Agregar herraje'));
    expect(find.text('Pieza 1'), findsOneWidget);
    expect(find.text('Panel 1'), findsOneWidget);
    expect(find.text('Herraje 1'), findsOneWidget);
    expect(_k('paneles[0].ancho'), findsOneWidget);
    expect(_k('herrajes[0].articulo'), findsOneWidget);
    // Un renglón sin nada capturado se quita sin preguntar.
    await _tocar(t, find.bySemanticsLabel('Quitar herraje 1'));
    expect(find.text('Herraje 1'), findsNothing);
    expect(find.text('¿Quitar este renglón?'), findsNothing);
    // Duplicar copia lo capturado.
    await _escribir(t, _texto('piezas[0].largo'), '900');
    await _tocar(t, find.bySemanticsLabel('Duplicar pieza 1'));
    expect(find.text('Pieza 2'), findsOneWidget);
    expect(
      find.descendant(of: _k('piezas[1].largo'), matching: find.text('900')),
      findsOneWidget,
    );
    await _pasar(t);
    expect(t.takeException(), isNull);
  });

  testWidgets('quitar un elemento con datos pide confirmar', (t) async {
    final db = await _base();
    await montarApp(t, base: db);
    await _abrirLibre(t);
    await _capturarPieza(t, 0, 'PTR 2" x 2" cal. 14', '900', '2');
    await _tocar(t, find.bySemanticsLabel('Quitar pieza 1'));
    expect(find.text('¿Quitar este renglón?'), findsOneWidget);
    await t.tap(find.widgetWithText(CupertinoDialogAction, 'Cancelar'));
    // El cierre del diálogo necesita varios cuadros.
    for (var n = 0; n < 4; n++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('Pieza 1'), findsOneWidget);
    expect(find.text('¿Quitar este renglón?'), findsNothing);
    await _tocar(t, find.bySemanticsLabel('Quitar pieza 1'));
    expect(find.text('¿Quitar este renglón?'), findsOneWidget);
    await t.tap(find.text('Quitar'));
    await _pasar(t, 300);
    expect(find.text('Pieza 1'), findsNothing);
    expect(find.text('Todavía no hay nada aquí.'), findsWidgets);
    await _pasar(t);
  });

  testWidgets('quitar el primero deja al segundo con sus propios datos', (
    t,
  ) async {
    final db = await _base();
    await montarApp(t, base: db);
    await _abrirLibre(t);
    await _capturarPieza(t, 0, 'PTR 2" x 2" cal. 14', '900', '2');
    await _capturarPieza(t, 1, 'Tubular 1" x 1" cal. 18', '798', '3');
    await _tocar(t, find.bySemanticsLabel('Quitar pieza 1'));
    await t.tap(find.text('Quitar'));
    await _pasar(t, 300);
    expect(find.text('Pieza 2'), findsNothing);
    expect(
      find.descendant(of: _k('piezas[0].largo'), matching: find.text('798')),
      findsOneWidget,
    );
    await _pasar(t);
  });

  testWidgets('un elemento a medias se marca junto a su campo y no hay total', (
    t,
  ) async {
    final db = await _base();
    await montarApp(t, base: db);
    await _abrirLibre(t);
    await _capturarBarandal(t);
    expect(find.text(r'$9,750.00'), findsOneWidget);
    await _tocar(t, find.text('Agregar pieza'));
    expect(find.text(r'$9,750.00'), findsNothing);
    expect(
      find.descendant(
        of: _k('piezas[3].articulo'),
        matching: find.text('Elige artículo'),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: _k('piezas[3].largo'),
        matching: find.text('Falta largo'),
      ),
      findsOneWidget,
    );
    expect(find.text('Faltan datos · 2'), findsOneWidget);
    // Quitar el renglón a medias devuelve el total.
    await _tocar(t, find.bySemanticsLabel('Quitar pieza 4'));
    expect(find.text(r'$9,750.00'), findsOneWidget);
    await _pasar(t);
  });

  testWidgets('el grupo vacío se marca y no se calcula con el defecto', (
    t,
  ) async {
    final db = await _base();
    await montarApp(t, base: db);
    await _abrirLibre(t);
    await _capturarBarandal(t);
    await _escribir(t, _texto('piezas[0].grupo'), '');
    expect(find.text(r'$9,750.00'), findsNothing);
    expect(find.text('Escribe un texto.'), findsWidgets);
    await _pasar(t);
  });

  testWidgets('el borrador con listas sobrevive a cerrar y abrir la app', (
    t,
  ) async {
    final db = await _base();
    await montarApp(t, base: db);
    await _abrirLibre(t);
    await _capturarBarandal(t);
    await _pasar(t);
    await t.pumpWidget(const SizedBox.shrink());
    await _pasar(t, 300);

    await montarApp(t, base: db);
    await esperarHasta(t, find.textContaining('Trabajo libre'));
    await _tocar(t, find.textContaining('Trabajo libre'));
    await esperarHasta(t, find.text('Medidas y materiales'));
    expect(find.text('Pieza 3'), findsOneWidget);
    expect(find.text(r'$9,750.00'), findsWidgets);
    await _pasar(t);
  });

  group('accesibilidad y diseño', () {
    for (final brillo in [Brightness.light, Brightness.dark]) {
      for (final escala in [1.3, 2.0]) {
        testWidgets(
          'el trabajo libre en 360x640, letra al ${(escala * 100).round()} %, '
          '${brillo.name}: sin desbordes, con toques de 48 y contraste',
          (t) async {
            final semantica = t.ensureSemantics();
            final db = await _base();
            await montarApp(t, base: db, escalaLetra: escala, brillo: brillo);
            await _abrirLibre(t);
            await _tocar(t, find.text('Agregar pieza'));
            await _tocar(t, find.text('Agregar panel'));
            await _tocar(t, find.text('Agregar herraje'));
            Future<void> revisar(String donde) async {
              await t.pump(const Duration(milliseconds: 400));
              expect(t.takeException(), isNull, reason: 'desborde en $donde');
              await expectLater(t, meetsGuideline(androidTapTargetGuideline));
              await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
              await expectLater(t, meetsGuideline(textContrastGuideline));
            }

            await revisar('arriba');
            await t.drag(find.byType(ListView).first, const Offset(0, -700));
            await revisar('en medio');
            await t.drag(find.byType(ListView).first, const Offset(0, -3000));
            await revisar('abajo');
            await _pasar(t);
            semantica.dispose();
          },
        );
      }
    }
  });
}

Finder _textoPorEtiqueta(String etiqueta) => find.descendant(
  of: find
      .ancestor(of: find.text(etiqueta).first, matching: find.byType(Column))
      .first,
  matching: find.byType(CupertinoTextField),
);

Finder _enteroPorEtiqueta(String etiqueta) => find
    .ancestor(of: find.text(etiqueta).first, matching: find.byType(Column))
    .first;
