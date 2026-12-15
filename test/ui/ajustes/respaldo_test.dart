import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/capacidades/compartidor.dart';
import 'package:linforge/app/capacidades/selector_de_archivos.dart';
import 'package:linforge/datos/modelos/negocio.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/respaldo/servicio_respaldo.dart';
import 'package:linforge/ui/componentes/componentes.dart';

import '../../app/capacidades/dobles.dart';
import '../soporte_ui.dart';

/// Espera con reloj real (los archivos usan entrada y salida de verdad).
Future<void> _esperar(WidgetTester tester, bool Function() listo) async {
  for (var i = 0; i < 300; i++) {
    if (listo()) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  fail('No ocurrió a tiempo');
}

Future<void> _tocarBoton(WidgetTester tester, String texto) async {
  await tester.scrollUntilVisible(
    find.text(texto),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
  await tester.tap(find.text(texto));
}

Future<void> _irARespaldo(WidgetTester tester) async {
  await tocarPestana(tester, 'Ajustes');
  await tester.ensureVisible(find.text('Respaldo'));
  await tester.pump();
  await tester.tap(find.text('Respaldo'));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.textContaining('Un respaldo es una copia'), findsOneWidget);
}

/// Un respaldo real de otra base, con otro nombre de taller.
Future<File> _zipConTaller(WidgetTester tester, String nombre) async {
  final temporal = Directory.systemTemp.createTempSync('linforge_resp_');
  addTearDown(() {
    try {
      temporal.deleteSync(recursive: true);
    } on FileSystemException {
      // No invalida la prueba.
    }
  });
  final otra = baseEnMemoria();
  addTearDown(otra.close);
  final zip = await tester.runAsync(() async {
    await RepositorioAjustes(otra)
        .guardar(ClaveAjuste.negocio, DatosNegocio(nombre: nombre).toJson());
    return ServicioRespaldo(
      base: otra,
      carpetaFotos: Directory('${temporal.path}/fotos'),
      carpetaRespaldos: Directory('${temporal.path}/respaldos'),
      versionApp: '1.0.0',
      ahora: () => ahoraDePrueba,
    ).exportar();
  });
  return zip!;
}

Future<String> _taller(WidgetTester tester, EntornoApp e) async {
  final v = await tester.runAsync(
    () => RepositorioAjustes(e.base).leer(ClaveAjuste.negocio),
  );
  return DatosNegocio.fromJson(v).nombre;
}

void main() {
  group('Guardar un respaldo', () {
    testWidgets('crea el respaldo, lo entrega al compartidor y anota la '
        'fecha', (tester) async {
      final compartidor = CompartidorDoble();
      final e = await montarApp(
        tester,
        overrides: [compartidorProvider.overrideWithValue(compartidor)],
      );
      await _irARespaldo(tester);
      expect(find.text('Aún no has guardado ningún respaldo.'), findsOneWidget);

      await _tocarBoton(tester, 'Guardar un respaldo');
      await _esperar(tester, () => compartidor.compartidos.isNotEmpty);
      await _esperar(
        tester,
        () => find.textContaining('Último respaldo:').evaluate().isNotEmpty,
      );

      final archivo = compartidor.compartidos.single;
      expect(archivo.path, endsWith('.zip'));
      expect(archivo.existsSync(), isTrue);
      expect(archivo.path, startsWith(e.carpetas.respaldos.path));
      expect(find.text('Aún no has guardado ningún respaldo.'), findsNothing);
    });

    testWidgets('si la hoja de compartir falla, lo dice y no se cae', (
      tester,
    ) async {
      await montarApp(
        tester,
        overrides: [
          compartidorProvider.overrideWithValue(CompartidorDoble(falla: true)),
        ],
      );
      await _irARespaldo(tester);
      await _tocarBoton(tester, 'Guardar un respaldo');
      await _esperar(
        tester,
        () => find.textContaining('se creó').evaluate().isNotEmpty,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Recuperar un respaldo', () {
    testWidgets('cancelar no toca nada; confirmar reemplaza los datos y la '
        'app ya los muestra', (tester) async {
      final zip = await _zipConTaller(tester, 'Herrería Hugo');
      final selector = SelectorDoble(archivo: zip);
      final e = await montarApp(
        tester,
        overrides: [selectorDeArchivosProvider.overrideWithValue(selector)],
      );
      await tester.runAsync(
        () => RepositorioAjustes(e.base).guardar(
          ClaveAjuste.negocio,
          const DatosNegocio(nombre: 'Taller de antes').toJson(),
        ),
      );
      await _irARespaldo(tester);

      // Cancelar en la pregunta.
      await _tocarBoton(tester, 'Recuperar un respaldo');
      await _esperar(
        tester,
        () => find.text('¿Recuperar este respaldo?').evaluate().isNotEmpty,
      );
      expect(find.textContaining('reemplazar TODO'), findsOneWidget);
      expect(find.textContaining('guarda sola un respaldo'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(await _taller(tester, e), 'Taller de antes');
      expect(find.textContaining('quedó recuperado'), findsNothing);

      // Elegir y no escoger nada tampoco cambia nada.
      selector.archivo = null;
      await _tocarBoton(tester, 'Recuperar un respaldo');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('¿Recuperar este respaldo?'), findsNothing);
      expect(await _taller(tester, e), 'Taller de antes');

      // Confirmar.
      selector.archivo = zip;
      await _tocarBoton(tester, 'Recuperar un respaldo');
      await _esperar(
        tester,
        () => find.text('¿Recuperar este respaldo?').evaluate().isNotEmpty,
      );
      await tester.tap(find.text('Recuperar'));
      await _esperar(
        tester,
        () => find.textContaining('quedó recuperado').evaluate().isNotEmpty,
      );
      expect(await _taller(tester, e), 'Herrería Hugo');
      // Se guardó solo un respaldo de lo de antes.
      final automaticos = e.carpetas.respaldos.listSync().where(
        (f) => f.path.contains('antes-de-importar'),
      );
      expect(automaticos, hasLength(1));

      // La lista de Ajustes ya muestra el taller recuperado.
      await tester.tap(find.text('Entendido'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const Key('atras')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Herrería Hugo'), findsOneWidget);
      expect(find.text('Taller de antes'), findsNothing);
    });

    testWidgets('un archivo que no es respaldo muestra su mensaje y no toca '
        'nada', (tester) async {
      final malo = File('${Directory.systemTemp.path}/linforge_no_es.zip')
        ..writeAsBytesSync([1, 2, 3, 4]);
      addTearDown(() {
        if (malo.existsSync()) malo.deleteSync();
      });
      final e = await montarApp(
        tester,
        overrides: [
          selectorDeArchivosProvider.overrideWithValue(
            SelectorDoble(archivo: malo),
          ),
        ],
      );
      await tester.runAsync(
        () => RepositorioAjustes(e.base).guardar(
          ClaveAjuste.negocio,
          const DatosNegocio(nombre: 'Taller de antes').toJson(),
        ),
      );
      await _irARespaldo(tester);
      await _tocarBoton(tester, 'Recuperar un respaldo');
      await _esperar(
        tester,
        () => find
            .textContaining('no es un respaldo válido')
            .evaluate()
            .isNotEmpty,
      );
      expect(find.text('¿Recuperar este respaldo?'), findsNothing);
      expect(await _taller(tester, e), 'Taller de antes');
    });
  });

  group('Sin la capacidad', () {
    testWidgets('los botones se desactivan con aviso y no se cae', (
      tester,
    ) async {
      await montarApp(
        tester,
        overrides: [
          compartidorProvider.overrideWithValue(
            CompartidorDoble(disponible: false),
          ),
          selectorDeArchivosProvider.overrideWithValue(
            SelectorDoble(disponible: false),
          ),
        ],
      );
      await _irARespaldo(tester);
      await tester.scrollUntilVisible(
        find.text('Recuperar un respaldo'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.widget<BotonPrincipal>(find.byType(BotonPrincipal)).alTocar,
        isNull,
      );
      expect(
        tester.widget<BotonSecundario>(find.byType(BotonSecundario)).alTocar,
        isNull,
      );
      expect(find.textContaining('no puede abrir la hoja'), findsOneWidget);
      expect(find.textContaining('no puede abrir el selector'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Calidad de la pantalla', () {
    final jerga = RegExp(
      r'kerf|constante|par[aá]metro|receta|\bnull\b|[a-z]+_[a-z_]+',
      caseSensitive: false,
    );

    testWidgets('ningún texto visible usa jerga ni claves', (tester) async {
      await montarApp(tester);
      await _irARespaldo(tester);
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final texto = t.data ?? t.textSpan?.toPlainText() ?? '';
        expect(jerga.hasMatch(texto), isFalse, reason: texto);
      }
    });

    for (final brillo in [Brightness.light, Brightness.dark]) {
      for (final escala in [1.3, 2.0]) {
        testWidgets(
          '360x640, letra al ${(escala * 100).round()} %, ${brillo.name}: '
          'sin desbordes y accesible',
          (tester) async {
            final semantica = tester.ensureSemantics();
            await montarApp(tester, escalaLetra: escala, brillo: brillo);
            await _irARespaldo(tester);
            // Arriba y abajo de la pantalla: con letra grande no cabe junta.
            for (final abajo in [false, true]) {
              if (abajo) {
                await tester.scrollUntilVisible(
                  find.textContaining('Elige un archivo de respaldo'),
                  200,
                  scrollable: find.byType(Scrollable).first,
                );
              }
              await tester.pump(const Duration(milliseconds: 300));
              expect(tester.takeException(), isNull);
              await expectLater(
                tester,
                meetsGuideline(androidTapTargetGuideline),
              );
              await expectLater(
                tester,
                meetsGuideline(labeledTapTargetGuideline),
              );
              await expectLater(tester, meetsGuideline(textContrastGuideline));
            }
            semantica.dispose();
          },
        );
      }
    }
  });
}
