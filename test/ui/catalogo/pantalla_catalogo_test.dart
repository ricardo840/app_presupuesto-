import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/ui/catalogo/controlador_catalogo.dart';
import 'package:linforge/ui/catalogo/logica_catalogo.dart';
import 'package:linforge/ui/catalogo/pantalla_catalogo.dart';
import 'package:linforge/ui/catalogo/piezas_catalogo.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/ui/formato.dart';

import '../soporte_ui.dart';
import 'ayudas_catalogo.dart';

const _ptr = 'PTR 2" x 2" cal. 14';

Future<void> _buscar(WidgetTester tester, String texto) async {
  await tester.enterText(find.byType(CupertinoTextField).first, texto);
  await asentar(tester);
}

void main() {
  group('lista', () {
    testWidgets('muestra el aviso de ejemplo, los grupos y cada fila', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      expect(
        find.text('Estos precios son de ejemplo. Cámbialos por los tuyos.'),
        findsOneWidget,
      );
      expect(find.text('59 materiales'), findsOneWidget);
      expect(find.text('Ángulo'), findsOneWidget);
      expect(find.text('Actualizado hoy'), findsWidgets);
      expect(find.byType(EtiquetaEjemplo), findsWidgets);
      final g = await materialDe(env, 'ptr-2x2-c14');
      await _buscar(tester, '2 x 2 cal 14');
      expect(find.text('PTR o tubular'), findsOneWidget);
      expect(
        find.descendant(
          of: filaDe(_ptr),
          matching: find.text(
            '${dinero((g.articulo.precio * 100).round())} por tramo',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('busca sin acentos ni mayúsculas, con todas las palabras', (
      tester,
    ) async {
      await abrirCatalogo(tester);
      await _buscar(tester, '2 14');
      expect(find.text(_ptr), findsOneWidget);
      expect(find.text('Lámina lisa cal. 14 (4\' x 10\')'), findsNothing);
      await _buscar(tester, 'ANGULO');
      expect(find.textContaining('Ángulo'), findsWidgets);
      expect(find.text(_ptr), findsNothing);
    });

    testWidgets('nada coincide es distinto de catálogo vacío', (tester) async {
      await abrirCatalogo(tester);
      await _buscar(tester, 'zzzz');
      expect(find.text('Nada coincide con tu búsqueda'), findsOneWidget);
      expect(find.text('Aún no tienes materiales'), findsNothing);
      await tocarTexto(tester, 'Ver todos los materiales');
      await asentar(tester);
      expect(find.text('59 materiales'), findsOneWidget);
    });

    testWidgets('el filtro por tipo deja solo ese tipo', (tester) async {
      await abrirCatalogo(tester);
      await tocarTexto(tester, 'Láminas');
      await asentar(tester);
      expect(find.text('5 materiales'), findsOneWidget);
      expect(find.text(_ptr), findsNothing);
    });

    testWidgets('un precio de más de 60 días se marca con aviso', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      await (env.base.update(
        env.base.articulos,
      )..where((t) => t.clave.equals('ptr-2x2-c14'))).write(
        ArticulosCompanion(
          precioActualizadoEn: Value(
            ahoraDePrueba.subtract(const Duration(days: 100)),
          ),
        ),
      );
      await _buscar(tester, '2 x 2 cal 14');
      expect(find.text('Actualizado hace 3 meses'), findsOneWidget);
      final marca = tester.widget<TextoAntiguedad>(
        find.descendant(
          of: filaDe(_ptr),
          matching: find.byType(TextoAntiguedad),
        ),
      );
      expect(marca.viejo, isTrue);
    });

    testWidgets('con 1000 materiales solo construye los que se ven', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester, tamano: const Size(360, 640));
      for (var i = 0; i < 941; i++) {
        await env.base
            .into(env.base.articulos)
            .insert(
              ArticulosCompanion.insert(
                clave: 'tornillo-$i',
                nombre: 'Tornillo $i',
                tipo: 'herraje',
                geometriaJson: const {},
                unidadCompra: 'pieza',
                precioCentavos: 100,
                precioActualizadoEn: ahoraDePrueba,
              ),
            );
      }
      await asentar(tester);
      expect(find.text('1000 materiales'), findsOneWidget);
      expect(find.byType(CupertinoTextField), findsWidgets);
      final filas = find.textContaining('Tornillo', skipOffstage: false);
      expect(filas.evaluate().length, lessThan(40));
    });
  });

  group('cambiar precio desde la lista', () {
    testWidgets('un toque al botón, escribir y guardar', (tester) async {
      final env = await abrirCatalogo(tester);
      await (env.base.update(
        env.base.articulos,
      )..where((t) => t.clave.equals('ptr-2x2-c14'))).write(
        ArticulosCompanion(
          precioActualizadoEn: Value(
            ahoraDePrueba.subtract(const Duration(days: 100)),
          ),
        ),
      );
      final antes = await materialDe(env, 'ptr-2x2-c14');
      expect(antes.esEjemplo, isTrue);
      await _buscar(tester, '2 x 2 cal 14');
      await tester.tap(botonPrecioDe(_ptr));
      await asentar(tester);
      expect(
        find.text('Precio actual: ${textoPrecio(antes.articulo)}'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(CupertinoTextField).last, '999.50');
      await tester.pump();
      expect(
        find.text(
          textoDiferencia((antes.articulo.precio * 100).round(), 99950)!,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Guardar').last);
      await asentar(tester);

      final despues = await materialDe(env, 'ptr-2x2-c14');
      expect(despues.articulo.precio, 999.5);
      expect(despues.precioActualizadoEn, ahoraDePrueba);
      expect(despues.esEjemplo, isFalse);
      expect((await repoDe(env).historial(despues.id)).length, 2);
      expect(
        find.descendant(
          of: filaDe(_ptr),
          matching: find.text('\$999.50 por tramo'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: filaDe(_ptr),
          matching: find.text('Actualizado hoy'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: filaDe(_ptr),
          matching: find.byType(EtiquetaEjemplo),
        ),
        findsNothing,
      );
    });

    testWidgets('"Sigue igual" renueva la fecha sin agregar historial', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      await (env.base.update(
        env.base.articulos,
      )..where((t) => t.clave.equals('ptr-2x2-c14'))).write(
        ArticulosCompanion(
          precioActualizadoEn: Value(
            ahoraDePrueba.subtract(const Duration(days: 100)),
          ),
        ),
      );
      await _buscar(tester, '2 x 2 cal 14');
      await tester.tap(botonPrecioDe(_ptr));
      await asentar(tester);
      await tester.tap(find.text('Sigue igual'));
      await asentar(tester);
      final g = await materialDe(env, 'ptr-2x2-c14');
      expect(g.precioActualizadoEn, ahoraDePrueba);
      expect((await repoDe(env).historial(g.id)).length, 1);
    });

    testWidgets('mantener presionada la fila también abre la hoja', (
      tester,
    ) async {
      await abrirCatalogo(tester);
      await _buscar(tester, '2 x 2 cal 14');
      await tester.longPress(find.text(_ptr));
      await asentar(tester);
      expect(find.text('Precio nuevo'), findsNothing); // es el nombre accesible
      expect(find.text('Cambiar precio'), findsOneWidget);
    });

    testWidgets('un precio que no se entiende no guarda', (tester) async {
      final env = await abrirCatalogo(tester);
      await _buscar(tester, '2 x 2 cal 14');
      final antes = await materialDe(env, 'ptr-2x2-c14');
      await tester.tap(botonPrecioDe(_ptr));
      await asentar(tester);
      await tester.enterText(find.byType(CupertinoTextField).last, '12abc');
      await tester.pump();
      expect(find.textContaining('No entiendo esa cantidad'), findsOneWidget);
      await tester.tap(find.text('Guardar').last);
      await asentar(tester);
      expect(find.text('Cambiar precio'), findsOneWidget);
      expect(
        (await materialDe(env, 'ptr-2x2-c14')).articulo.precio,
        antes.articulo.precio,
      );
    });
  });

  group('estados', () {
    testWidgets('cargando', (tester) async {
      await montarSuelta(
        tester,
        const PantallaCatalogo(),
        overrides: [
          materialesProvider.overrideWith(
            (ref) => StreamController<List<ArticuloGuardado>>().stream,
          ),
        ],
      );
      expect(find.byType(VistaCargando), findsOneWidget);
    });

    testWidgets('vacío, con una acción para empezar', (tester) async {
      await montarSuelta(
        tester,
        const PantallaCatalogo(),
        overrides: [
          materialesProvider.overrideWith((ref) => Stream.value(const [])),
        ],
      );
      expect(find.text('Aún no tienes materiales'), findsOneWidget);
      expect(find.text('Agregar mi primer material'), findsOneWidget);
    });

    testWidgets('error con mensaje claro y reintento', (tester) async {
      await montarSuelta(
        tester,
        const PantallaCatalogo(),
        overrides: [
          materialesProvider.overrideWith(
            (ref) => Stream.error(const ErrorDatos('fila_invalida')),
          ),
        ],
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(VistaCargando), findsNothing);
      expect(find.textContaining('registro dañado'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('con datos', (tester) async {
      await abrirCatalogo(tester);
      expect(find.byType(VistaCargando), findsNothing);
      expect(find.text('Agregar material'), findsNothing); // es etiqueta
    });
  });
}
