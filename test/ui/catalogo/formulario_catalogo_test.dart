import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/ui/catalogo/pantalla_formulario.dart';

import '../soporte_ui.dart';
import 'ayudas_catalogo.dart';

Future<void> _nuevo(WidgetTester tester) async {
  await tester.tap(find.byIcon(CupertinoIcons.add_circled));
  await asentar(tester);
}

Future<void> _guardar(WidgetTester tester) async {
  await tocarTexto(tester, 'Guardar');
  await asentar(tester);
}

Future<Articulo> _creado(
  WidgetTester tester,
  EntornoApp env,
  String nombre,
) async {
  final todos = await repoDe(env).listar(incluirInactivos: true);
  return todos.firstWhere((g) => g.articulo.nombre == nombre).articulo;
}

void main() {
  group('alta', () {
    testWidgets('un PTR de 2 x 2 calibre 14 se guarda en mm con su precio', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'PTR o tubular');
      await escribirEn(tester, 'Ancho', '2');
      await escribirEn(tester, 'Alto', '2');
      expect(find.text('Son 50.8 mm'), findsNWidgets(2));
      await elegirCalibre(tester, 14);
      // El nombre se propone solo; ya existe uno igual, así que se numera.
      expect(find.text('PTR 2" x 2" cal. 14 (2)'), findsOneWidget);
      expect(find.textContaining('kg por metro'), findsOneWidget);
      await escribirEn(tester, 'Precio', '740');
      await escribirEn(tester, 'Proveedor (opcional)', 'Aceros del Norte');
      await _guardar(tester);

      // Regresó a la lista.
      expect(find.byType(PantallaFormularioMaterial), findsNothing);
      final g = await materialDe(env, 'ptr-2x2-c14-2');
      final a = g.articulo;
      expect(a.geometria['a'], closeTo(50.8, 1e-9));
      expect(a.geometria['b'], closeTo(50.8, 1e-9));
      expect(a.geometria['e'], closeTo(1.905, 1e-9));
      expect(a.precio, 740);
      expect(a.familia, Familia.tubular);
      expect(a.tipo, TipoArticulo.perfil);
      expect(a.largoTramoMm, 6000);
      expect(g.proveedor, 'Aceros del Norte');
      expect(g.esEjemplo, isFalse);
      expect((await repoDe(env).historial(g.id)).single.precioCentavos, 74000);
    });

    testWidgets('el nombre propuesto se puede cambiar y volver a proponer', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'Solera');
      await escribirEn(tester, 'Ancho', '2');
      await escribirEn(tester, 'Espesor', '1/4');
      expect(campoDe('Nombre'), findsOneWidget);
      await escribirEn(tester, 'Nombre', 'Solera de la reja');
      await tocarTexto(tester, 'Usar el nombre sugerido');
      expect(find.text('Solera 2" x 1/4" (2)'), findsOneWidget);
      await escribirEn(tester, 'Nombre', 'Solera de la reja');
      await escribirEn(tester, 'Precio', '300');
      await _guardar(tester);
      final a = await _creado(tester, env, 'Solera de la reja');
      // La clave sigue las medidas, no el nombre escrito.
      expect(a.clave, 'solera-2x1-4-2');
    });

    for (final caso
        in <(String, Map<String, String>, int?, String, Map<String, double>)>[
          (
            'Ángulo',
            {'Lado': '1', 'Espesor': '3/16'},
            null,
            'Ángulo 1" x 3/16"',
            {'a': 25.4, 'e': 4.7625},
          ),
          (
            'Solera',
            {'Ancho': '1', 'Espesor': '3/16'},
            null,
            'Solera 1" x 3/16"',
            {'a': 25.4, 'e': 4.7625},
          ),
          (
            'Cuadrado macizo',
            {'Lado': '3/4'},
            null,
            'Cuadrado macizo 3/4"',
            {'a': 19.05},
          ),
          (
            'Redondo macizo',
            {'Diámetro': '3/4'},
            null,
            'Redondo macizo 3/4"',
            {'d': 19.05},
          ),
          (
            'Tubo redondo',
            {'Diámetro': '1 1/4'},
            16,
            'Tubo redondo 1 1/4" cal. 16',
            {'d': 31.75, 'e': 1.524},
          ),
          (
            'Otro',
            {
              'Cara (lo que se ve de frente)': '1.5',
              'Fondo': '3/4',
              'Peso por metro de tu proveedor': '1.2',
            },
            null,
            'Perfil 1 1/2" x 3/4"',
            {'cara': 38.1, 'fondo': 19.05},
          ),
        ]) {
      testWidgets('alta de perfil: ${caso.$1}', (tester) async {
        final env = await abrirCatalogo(tester);
        await _nuevo(tester);
        await tocarTexto(tester, caso.$1);
        for (final e in caso.$2.entries) {
          await escribirEn(tester, e.key, e.value);
        }
        if (caso.$3 != null) await elegirCalibre(tester, caso.$3!);
        await escribirEn(tester, 'Precio', '123.45');
        await _guardar(tester);
        final a = await _creado(tester, env, caso.$4);
        expect(a.tipo, TipoArticulo.perfil);
        for (final e in caso.$5.entries) {
          expect(a.geometria[e.key], closeTo(e.value, 1e-9), reason: e.key);
        }
        expect(a.precio, 123.45);
        expect(a.unidadCompra, UnidadCompra.tramo);
      });
    }

    testWidgets('alta de lámina por calibre, con su hoja', (tester) async {
      final env = await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'Lámina');
      await elegirCalibre(tester, 16);
      await escribirEn(tester, 'Precio', '900');
      expect(find.textContaining('kg por m²'), findsOneWidget);
      await _guardar(tester);
      final a = await _creado(
        tester,
        env,
        "Lámina lisa cal. 16 (4' x 10') (2)",
      );
      expect(a.tipo, TipoArticulo.lamina);
      expect(a.familia, Familia.lamina);
      expect(a.geometria['e'], closeTo(1.524, 1e-9));
      expect(a.hojaMm, (ancho: 1219.0, largo: 3048.0));
      expect(a.unidadCompra, UnidadCompra.hoja);
    });

    testWidgets('alta de herraje: el nombre se escribe y la unidad es pieza', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'Herraje');
      expect(find.text('Pieza'), findsOneWidget);
      expect(find.text('Tramo'), findsNothing);
      await escribirEn(tester, 'Nombre', 'Cerrojo de 4 pulgadas');
      await escribirEn(tester, 'Precio', '85');
      await _guardar(tester);
      final a = await _creado(tester, env, 'Cerrojo de 4 pulgadas');
      expect(a.clave, 'cerrojo-de-4-pulgadas');
      expect(a.tipo, TipoArticulo.herraje);
      expect(a.familia, isNull);
      expect(a.geometria, isEmpty);
    });

    testWidgets('alta de consumible: ofrece pieza, kilo y litro', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'Consumible');
      expect(find.text('Litro'), findsOneWidget);
      expect(find.text('Kilo'), findsOneWidget);
      await tocarTexto(tester, 'Litro');
      await escribirEn(tester, 'Nombre', 'Pintura roja');
      await escribirEn(tester, 'Precio', '210');
      await _guardar(tester);
      final a = await _creado(tester, env, 'Pintura roja');
      expect(a.unidadCompra, UnidadCompra.litro);
      expect(a.tipo, TipoArticulo.consumible);
    });
  });

  group('errores', () {
    testWidgets('una medida que no se entiende se avisa junto al campo', (
      tester,
    ) async {
      await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'PTR o tubular');
      await escribirEn(tester, 'Ancho', 'abc');
      expect(
        find.text(
          'No entiendo esa medida. Escríbela como 2, 1 1/2, 3/16 o 1.5.',
        ),
        findsOneWidget,
      );
      await escribirEn(tester, 'Ancho', '1 3/2');
      expect(find.textContaining('No entiendo esa medida'), findsOneWidget);
      await escribirEn(tester, 'Ancho', '0');
      expect(find.textContaining('No entiendo esa medida'), findsOneWidget);
      await escribirEn(tester, 'Ancho', '1 1/2');
      expect(find.textContaining('No entiendo esa medida'), findsNothing);
    });

    testWidgets('en milímetros también valida', (tester) async {
      await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'Cuadrado macizo');
      await tocarTexto(tester, 'Milímetros');
      await escribirEn(tester, 'Lado', '12,7x');
      expect(find.textContaining('en milímetros'), findsOneWidget);
    });

    testWidgets('guardar con todo vacío dice qué falta y no guarda', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      final antes = (await repoDe(env).listar(incluirInactivos: true)).length;
      await _nuevo(tester);
      await tocarTexto(tester, 'PTR o tubular');
      await _guardar(tester);
      expect(find.text('Falta esta medida.'), findsNWidgets(2));
      expect(
        find.text('Elige el calibre o escribe el espesor.'),
        findsOneWidget,
      );
      expect(find.text('Escribe el precio.'), findsOneWidget);
      expect(find.text('Escribe el nombre del material.'), findsOneWidget);
      expect(find.byType(PantallaFormularioMaterial), findsOneWidget);
      expect((await repoDe(env).listar(incluirInactivos: true)).length, antes);
    });

    testWidgets('sin elegir la clase de perfil lo pide', (tester) async {
      await abrirCatalogo(tester);
      await _nuevo(tester);
      expect(
        find.text('Elige la clase de perfil para seguir.'),
        findsOneWidget,
      );
      await _guardar(tester);
      expect(find.text('Elige la clase de perfil.'), findsOneWidget);
    });

    testWidgets('un espesor demasiado grueso se rechaza', (tester) async {
      await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'PTR o tubular');
      await escribirEn(tester, 'Ancho', '1');
      await escribirEn(tester, 'Alto', '1');
      await tester.tap(find.text('Pulgadas').last); // espesor en pulgadas
      await tester.pump(const Duration(milliseconds: 300));
      await escribirEn(tester, 'Espesor', '1');
      await escribirEn(tester, 'Precio', '10');
      await _guardar(tester);
      expect(find.textContaining('demasiado grueso'), findsOneWidget);
    });

    testWidgets('el precio en cero no pasa', (tester) async {
      await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'Herraje');
      await escribirEn(tester, 'Nombre', 'Algo');
      await escribirEn(tester, 'Precio', '0');
      await _guardar(tester);
      expect(find.text('Escribe un precio mayor que cero.'), findsOneWidget);
    });
  });

  group('editar', () {
    testWidgets('conserva la clave, quita EJEMPLO y no cambia el nombre', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      await abrirDetalleDe(tester, 'PTR 2" x 2" cal. 14');
      await tocarTexto(tester, 'Editar');
      await asentar(tester);
      expect(find.text('Editar material'), findsOneWidget);
      expect(find.text('Son 50.8 mm'), findsNWidgets(2));
      await escribirEn(tester, 'Precio', '812.50');
      await escribirEn(tester, 'Ancho', '3');
      await _guardar(tester);

      final g = await materialDe(env, 'ptr-2x2-c14');
      expect(g.articulo.clave, 'ptr-2x2-c14');
      expect(g.articulo.precio, 812.5);
      expect(g.articulo.geometria['a'], closeTo(76.2, 1e-9));
      // El nombre seguía al propuesto, así que ahora sigue a las medidas.
      expect(g.articulo.nombre, 'PTR 3" x 2" cal. 14 (2)');
      expect(g.esEjemplo, isFalse);
      expect(await repoDe(env).porClave('ptr-3x2-c14-2'), isNull);
    });

    testWidgets('un nombre propio se conserva al cambiar medidas', (
      tester,
    ) async {
      final env = await abrirCatalogo(tester);
      final g0 = await materialDe(env, 'ptr-2x2-c14');
      await repoDe(env).editar(
        g0.id,
        Articulo(
          clave: g0.articulo.clave,
          nombre: 'Mi PTR',
          tipo: g0.articulo.tipo,
          unidadCompra: g0.articulo.unidadCompra,
          precio: g0.articulo.precio,
          familia: g0.articulo.familia,
          geometria: g0.articulo.geometria,
          largoTramoMm: g0.articulo.largoTramoMm,
        ),
      );
      await asentar(tester);
      await abrirDetalleDe(tester, 'Mi PTR');
      await tocarTexto(tester, 'Editar');
      await asentar(tester);
      await escribirEn(tester, 'Ancho', '3');
      await _guardar(tester);
      expect((await materialDe(env, 'ptr-2x2-c14')).articulo.nombre, 'Mi PTR');
    });
  });

  group('salir con cambios', () {
    testWidgets('sin cambios sale directo', (tester) async {
      await abrirCatalogo(tester);
      await _nuevo(tester);
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await asentar(tester);
      expect(find.byType(PantallaFormularioMaterial), findsNothing);
    });

    testWidgets('con cambios pide confirmar; seguir editando se queda', (
      tester,
    ) async {
      await abrirCatalogo(tester);
      await _nuevo(tester);
      await tocarTexto(tester, 'Herraje');
      await escribirEn(tester, 'Nombre', 'Algo a medias');
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await asentar(tester);
      expect(find.text('¿Salir sin guardar?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await asentar(tester);
      expect(find.byType(PantallaFormularioMaterial), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await asentar(tester);
      await tester.tap(find.text('Salir'));
      await asentar(tester);
      expect(find.byType(PantallaFormularioMaterial), findsNothing);
      expect(find.text('Algo a medias'), findsNothing);
    });
  });

  testWidgets('el formulario no muestra claves ni jerga', (tester) async {
    await abrirCatalogo(tester);
    await _nuevo(tester);
    await tocarTexto(tester, 'PTR o tubular');
    await escribirEn(tester, 'Ancho', '2');
    await escribirEn(tester, 'Alto', '2');
    await elegirCalibre(tester, 14);
    for (final t in textosVisibles(tester)) {
      expect(RegExp(r'[a-z]+-\d|[a-z]+_[a-z]').hasMatch(t), isFalse, reason: t);
    }
    // Para que el import de servicios quede usado en pruebas de teclado.
    expect(SystemChannels.textInput, isNotNull);
  });
}
