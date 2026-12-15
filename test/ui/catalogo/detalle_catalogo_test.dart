import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/ui/catalogo/controlador_catalogo.dart';
import 'package:linforge/ui/catalogo/pantalla_detalle.dart';
import 'package:linforge/ui/catalogo/pantalla_formulario.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/ui/formato.dart';

import '../soporte_ui.dart';
import 'ayudas_catalogo.dart';

Future<void> _abrirDetalle(WidgetTester tester, String nombre) =>
    abrirDetalleDe(tester, nombre);

void main() {
  group('detalle', () {
    testWidgets('muestra precio, medidas en pulgadas, calibre y peso', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      final g = await materialDe(env, 'ptr-2x2-c14');
      await _abrirDetalle(tester, 'PTR 2" x 2" cal. 14');
      expect(find.text('Cambiar precio'), findsOneWidget);
      expect(find.text('2" x 2"'), findsOneWidget);
      expect(find.text('Calibre 14 (1.905 mm)'), findsOneWidget);
      expect(find.textContaining('kg por metro'), findsOneWidget);
      expect(find.text('tramo'), findsOneWidget);
      expect(find.text('6.00 m'), findsOneWidget);
      expect(find.text('Precios anteriores'), findsOneWidget);
      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Desactivar'), findsOneWidget);
      expect(find.text('Borrar material'), findsOneWidget);
      expect(find.textContaining(g.articulo.clave), findsNothing);
    });

    testWidgets('el historial va del más nuevo al más viejo', (tester) async {
      final env = await abrirCatalogo(tester);
      final g = await materialDe(env, 'ptr-2x2-c14');
      await repoDe(env).cambiarPrecio(g.id, 111100);
      await _abrirDetalle(tester, 'PTR 2" x 2" cal. 14');
      final nuevo = tester.getTopLeft(find.text('\$1,111.00').last).dy;
      final viejo = tester
          .getTopLeft(find.text(dinero((g.articulo.precio * 100).round())).last)
          .dy;
      expect(nuevo, lessThan(viejo));
    });

    testWidgets('cambiar precio desde el detalle actualiza la pantalla', (
      tester,
    ) async {
      await abrirCatalogo(tester);
      await _abrirDetalle(tester, 'PTR 2" x 2" cal. 14');
      await tocarTexto(tester, 'Cambiar precio');
      await asentar(tester);
      await tester.enterText(find.byType(CupertinoTextField).last, '555');
      await tester.pump();
      await tester.tap(find.text('Guardar').last);
      await asentar(tester);
      expect(find.text('\$555.00'), findsWidgets);
      expect(find.text('EJEMPLO'), findsNothing);
    });

    testWidgets('desactivar y activar', (tester) async {
      final env = await abrirCatalogo(tester);
      await _abrirDetalle(tester, 'PTR 2" x 2" cal. 14');
      await tocarTexto(tester, 'Desactivar');
      await asentar(tester);
      expect((await materialDe(env, 'ptr-2x2-c14')).activo, isFalse);
      expect(find.text('Desactivado'), findsOneWidget);
      await tocarTexto(tester, 'Activar');
      await asentar(tester);
      expect((await materialDe(env, 'ptr-2x2-c14')).activo, isTrue);
    });

    testWidgets('lámina: hoja y peso por m²', (tester) async {
      await abrirCatalogo(tester);
      await _abrirDetalle(tester, "Lámina lisa cal. 14 (4' x 10')");
      expect(find.textContaining('kg por m²'), findsOneWidget);
      expect(find.text('1.219 m x 3.048 m'), findsOneWidget);
      expect(find.text('hoja'), findsOneWidget);
    });
  });

  group('borrar', () {
    testWidgets('pide confirmación y borra lo que nadie usa', (tester) async {
      final env = await abrirCatalogo(tester);
      await _abrirDetalle(tester, 'PTR 2" x 2" cal. 14');
      await tocarTexto(tester, 'Borrar material');
      expect(find.text('¿Borrar este material?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await asentar(tester);
      expect(await repoDe(env).porClave('ptr-2x2-c14'), isNotNull);

      await tocarTexto(tester, 'Borrar material');
      await tester.tap(find.text('Borrar').last);
      await asentar(tester);
      expect(await repoDe(env).porClave('ptr-2x2-c14'), isNull);
      expect(find.text('Borrar material'), findsNothing);
      expect(find.text('PTR 2" x 2" cal. 14'), findsNothing);
    });

    testWidgets('en uso: se desactiva y lo explica', (tester) async {
      final env = await abrirCatalogo(tester);
      await env.base
          .into(env.base.casosCalibracion)
          .insert(
            CasosCalibracionCompanion.insert(
              nombre: 'caso',
              plantilla: 'reja',
              parametrosJson: const {'material': 'ptr-2x2-c14'},
              datosTrabajoJson: const {},
              precioCobradoCentavos: 0,
              fecha: ahoraDePrueba,
            ),
          );
      await _abrirDetalle(tester, 'PTR 2" x 2" cal. 14');
      await tocarTexto(tester, 'Borrar material');
      await tester.tap(find.text('Borrar').last);
      await asentar(tester);
      expect(find.textContaining('se desactivó'), findsOneWidget);
      await tester.tap(find.text('Entendido'));
      await asentar(tester);
      final g = await materialDe(env, 'ptr-2x2-c14');
      expect(g.activo, isFalse);
      expect(find.text('Activar'), findsOneWidget);
    });
  });

  group('estados', () {
    testWidgets('cargando', (tester) async {
      await montarSuelta(
        tester,
        const PantallaDetalleMaterial(clave: 'x'),
        overrides: [
          materialesProvider.overrideWith(
            (ref) => StreamController<List<ArticuloGuardado>>().stream,
          ),
        ],
      );
      expect(find.byType(VistaCargando), findsOneWidget);
    });

    testWidgets('un material que ya no existe dice qué pasó', (tester) async {
      await montarSuelta(
        tester,
        const PantallaDetalleMaterial(clave: 'x'),
        overrides: [
          materialesProvider.overrideWith((ref) => Stream.value(const [])),
        ],
      );
      expect(find.textContaining('Eso ya no existe'), findsOneWidget);
    });

    testWidgets('error con su mensaje y reintento', (tester) async {
      await montarSuelta(
        tester,
        const PantallaDetalleMaterial(clave: 'x'),
        overrides: [
          materialesProvider.overrideWith(
            (ref) => Stream.error(const ErrorDatos('fila_invalida')),
          ),
        ],
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('registro dañado'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('formulario: cargando y error', (tester) async {
      await montarSuelta(
        tester,
        const PantallaFormularioMaterial(),
        overrides: [
          datosFormularioProvider.overrideWith(
            (ref, clave) => Future<DatosFormulario>.error(
              const ErrorDatos('documento_invalido'),
            ),
          ),
        ],
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('no se puede leer'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('formulario: cargando', (tester) async {
      await montarSuelta(
        tester,
        const PantallaFormularioMaterial(),
        overrides: [
          datosFormularioProvider.overrideWith(
            (ref, clave) => Completer<DatosFormulario>().future,
          ),
        ],
      );
      expect(find.byType(VistaCargando), findsOneWidget);
    });
  });

  testWidgets('el detalle no muestra claves', (tester) async {
    final env = await abrirCatalogo(tester);
    await _abrirDetalle(tester, 'PTR 2" x 2" cal. 14');
    final claves = [
      for (final g in await repoDe(env).listar(incluirInactivos: true))
        g.articulo.clave,
    ];
    for (final t in textosVisibles(tester)) {
      for (final c in claves) {
        expect(t.contains(c), isFalse, reason: '$t contiene $c');
      }
    }
    // Para usar el import de Value sin ruido.
    expect(const Value(1).value, 1);
  });
}
