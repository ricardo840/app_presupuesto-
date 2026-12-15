import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/ajustes/pantalla_ajustes.dart';
import 'package:linforge/ui/componentes/componentes.dart';

import 'soporte_ui.dart';

Finder _titulo(String t) =>
    find.descendant(of: find.byType(Pantalla), matching: find.text(t));

void main() {
  final nRecetas =
      ((jsonDecode(File('assets/semillas/recetas.json').readAsStringSync())
                  as Map)['recetas']
              as List)
          .length;

  testWidgets('recorre las cinco pestañas con sus títulos y conteos', (
    tester,
  ) async {
    await montarApp(tester);

    expect(_titulo('Inicio'), findsOneWidget);
    expect(find.text('Aún no hay cotizaciones'), findsOneWidget);

    await tocarPestana(tester, 'Proyectos');
    expect(_titulo('Proyectos'), findsOneWidget);
    expect(find.text('No tienes trabajos pendientes'), findsOneWidget);

    await tocarPestana(tester, 'Catálogo');
    expect(_titulo('Catálogo'), findsOneWidget);
    expect(find.text('59 materiales'), findsOneWidget);

    await tocarPestana(tester, 'Cobro');
    expect(_titulo('Formas de cobrar'), findsOneWidget);
    expect(find.text('$nRecetas formas de cobrar'), findsOneWidget);

    await tocarPestana(tester, 'Ajustes');
    expect(_titulo('Ajustes'), findsOneWidget);
    expect(find.text('1.0.0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('al volver a una pestaña conserva su estado', (tester) async {
    await montarApp(tester);
    await tocarPestana(tester, 'Ajustes');
    final antes = tester.element(find.byType(PantallaAjustes));

    await tocarPestana(tester, 'Catálogo');
    // La pestaña de Ajustes sigue viva (fuera de pantalla), no se descarta.
    expect(find.byType(PantallaAjustes), findsNothing);
    expect(find.byType(PantallaAjustes, skipOffstage: false), findsOneWidget);

    await tocarPestana(tester, 'Ajustes');
    expect(tester.element(find.byType(PantallaAjustes)), same(antes));
  });

  testWidgets('ningún texto visible usa jerga ni códigos crudos', (
    tester,
  ) async {
    await montarApp(tester);
    final prohibidas = RegExp(
      r'receta|par[aá]metro|\bnull\b|[a-z]+_[a-z_]+',
      caseSensitive: false,
    );
    for (final nombre in [
      'Inicio',
      'Proyectos',
      'Catálogo',
      'Cobro',
      'Ajustes',
    ]) {
      await tocarPestana(tester, nombre);
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final texto = t.data ?? t.textSpan?.toPlainText() ?? '';
        expect(
          prohibidas.hasMatch(texto),
          isFalse,
          reason: "'$texto' en $nombre",
        );
      }
    }
  });
}
