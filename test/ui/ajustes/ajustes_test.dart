import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/modelos/negocio.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/catalogo/calibres.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/app/proveedores.dart';

import '../../app/capacidades/dobles.dart';
import '../soporte_ui.dart';
import 'logica_logo_test.dart' show pngDePrueba;

const _medio = Duration(milliseconds: 600);

Future<void> _avanzar(WidgetTester tester, [Duration d = _medio]) async {
  await tester.pump(d);
  await tester.pump(const Duration(milliseconds: 100));
}

/// Abre una pantalla de Ajustes por el título de su fila.
Future<void> _abrir(WidgetTester tester, String fila) async {
  await _ver(tester, find.text(fila));
  await tester.tap(find.text(fila));
  await _avanzar(tester, const Duration(milliseconds: 400));
  await _avanzar(tester, const Duration(milliseconds: 400));
}

Future<void> _atras(WidgetTester tester) async {
  GoRouter.of(tester.element(find.byType(PantallaInterna))).pop();
  await _avanzar(tester, const Duration(milliseconds: 400));
  await _avanzar(tester, const Duration(milliseconds: 400));
}

/// El campo de texto de la etiqueta dada.
Finder _campo(String etiqueta) {
  final marco = find.ancestor(
    of: find.text(etiqueta),
    matching: find.byWidgetPredicate(
      (w) =>
          w is Column &&
          find
                  .descendant(
                    of: find.byWidget(w),
                    matching: find.byType(CupertinoTextField),
                  )
                  .evaluate()
                  .length ==
              1,
    ),
  );
  return find.descendant(
    of: marco.first,
    matching: find.byType(CupertinoTextField),
  );
}

/// Desplaza la pantalla hasta que [f] exista y se vea.
Future<void> _ver(WidgetTester tester, Finder f) async {
  final desplazable = find
      .descendant(
        of: find.byWidgetPredicate(
          (w) => w is PantallaInterna || w is Pantalla,
        ),
        matching: find.byType(Scrollable),
      )
      .first;
  if (f.evaluate().isEmpty) {
    // Puede estar arriba de lo construido: sube al inicio primero.
    for (var i = 0; i < 30; i++) {
      await tester.drag(desplazable, const Offset(0, 400));
      await tester.pump();
    }
  }
  for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
    await tester.drag(desplazable, const Offset(0, -200));
    await tester.pump();
  }
  await tester.ensureVisible(f);
  await tester.pump();
}

Future<void> _escribir(
  WidgetTester tester,
  String etiqueta,
  String texto, {
  bool esperar = true,
}) async {
  await _ver(tester, find.text(etiqueta));
  await tester.enterText(_campo(etiqueta), texto);
  await tester.pump();
  if (esperar) await _avanzar(tester);
}

Future<String> _textoDe(WidgetTester tester, String etiqueta) async {
  await _ver(tester, find.text(etiqueta));
  return tester.widget<CupertinoTextField>(_campo(etiqueta)).controller!.text;
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await _ver(tester, find.text(texto));
  await tester.tap(find.text(texto));
  await _avanzar(tester, const Duration(milliseconds: 300));
}

/// Cierra la app y la abre otra vez con la misma base.
Future<EntornoApp> _reabrir(WidgetTester tester, BaseDatos base) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  return montarApp(tester, base: base);
}

void main() {
  group('Mi taller', () {
    testWidgets('elegir logo lo muestra y lo guarda; quitar logo lo borra', (
      tester,
    ) async {
      final doble = SelectorDeFotosDoble();
      final e = await montarApp(
        tester,
        overrides: [selectorDeFotosProvider.overrideWithValue(doble)],
      );
      doble.foto = (await tester.runAsync(() => pngDePrueba(80, 40)))!;
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Mi taller');
      await _ver(tester, find.text('Sin logo'));
      expect(find.text('Quitar logo'), findsNothing);

      await _ver(tester, find.text('Elegir logo'));
      await tester.tap(find.text('Elegir logo'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await _avanzar(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await _avanzar(tester);

      expect(find.text('Sin logo'), findsNothing);
      expect(find.byType(Image), findsOneWidget);
      var d = DatosNegocio.fromJson(
        await RepositorioAjustes(e.base).leer(ClaveAjuste.negocio),
      );
      expect(d.logoPng, isNotNull);

      await _tocar(tester, 'Quitar logo');
      await _avanzar(tester);
      expect(find.text('Sin logo'), findsOneWidget);
      d = DatosNegocio.fromJson(
        await RepositorioAjustes(e.base).leer(ClaveAjuste.negocio),
      );
      expect(d.logo, isNull);
    });

    testWidgets('sin galería sale el aviso', (tester) async {
      await montarApp(
        tester,
        overrides: [
          selectorDeFotosProvider.overrideWithValue(
            SelectorDeFotosDoble(disponible: false),
          ),
        ],
      );
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Mi taller');
      await _tocar(tester, 'Elegir logo');
      expect(find.textContaining('no puede abrir la galería'), findsOneWidget);
    });

    testWidgets('una foto ilegible avisa y no guarda nada', (tester) async {
      final e = await montarApp(
        tester,
        overrides: [
          selectorDeFotosProvider.overrideWithValue(
            SelectorDeFotosDoble(foto: Uint8List.fromList([1, 2, 3])),
          ),
        ],
      );
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Mi taller');
      await _ver(tester, find.text('Elegir logo'));
      await tester.tap(find.text('Elegir logo'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await _avanzar(tester);
      expect(find.textContaining('No se pudo leer esa foto'), findsOneWidget);
      final d = DatosNegocio.fromJson(
        await RepositorioAjustes(e.base).leer(ClaveAjuste.negocio),
      );
      expect(d.logo, isNull);
    });
    testWidgets('lo escrito se guarda solo, dice Guardado y sobrevive al '
        'reabrir', (tester) async {
      final e = await montarApp(tester);
      final repo = RepositorioAjustes(e.base);
      await tocarPestana(tester, 'Ajustes');
      expect(find.text('Falta el nombre del taller'), findsOneWidget);
      await _abrir(tester, 'Mi taller');
      expect(
        find.text('Aparecen en el presupuesto que recibe el cliente.'),
        findsOneWidget,
      );

      await _escribir(tester, 'Nombre del taller', 'Herrería Hugo');
      expect(find.text('Guardado'), findsOneWidget);
      await _escribir(tester, 'Responsable', 'Hugo');
      await _escribir(tester, 'Teléfono', '555 123 4567');
      await _escribir(tester, 'Correo', 'hugo@correo.mx');
      await _escribir(tester, 'Dirección', 'Calle 5 #10');

      final guardado = DatosNegocio.fromJson(
        await repo.leer(ClaveAjuste.negocio),
      );
      expect(
        guardado,
        const DatosNegocio(
          nombre: 'Herrería Hugo',
          responsable: 'Hugo',
          telefono: '555 123 4567',
          correo: 'hugo@correo.mx',
          direccion: 'Calle 5 #10',
        ),
      );

      await _atras(tester);
      expect(find.text('Falta el nombre del taller'), findsNothing);
      expect(find.text('Herrería Hugo'), findsOneWidget);

      await _reabrir(tester, e.base);
      await tocarPestana(tester, 'Ajustes');
      expect(find.text('Herrería Hugo'), findsOneWidget);
      await _abrir(tester, 'Mi taller');
      expect(await _textoDe(tester, 'Nombre del taller'), 'Herrería Hugo');
      expect(await _textoDe(tester, 'Teléfono'), '555 123 4567');
      expect(await _textoDe(tester, 'Dirección'), 'Calle 5 #10');
    });

    testWidgets('salir antes de los 500 ms no pierde lo escrito', (
      tester,
    ) async {
      final e = await montarApp(tester);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Mi taller');
      await _escribir(
        tester,
        'Nombre del taller',
        'Taller Rápido',
        esperar: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      await _atras(tester);
      await _avanzar(tester);

      final d = DatosNegocio.fromJson(
        await RepositorioAjustes(e.base).leer(ClaveAjuste.negocio),
      );
      expect(d.nombre, 'Taller Rápido');
    });

    testWidgets('los espacios de las orillas no se guardan', (tester) async {
      final e = await montarApp(tester);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Mi taller');
      await _escribir(tester, 'Nombre del taller', '  Hugo  ');
      final d = DatosNegocio.fromJson(
        await RepositorioAjustes(e.base).leer(ClaveAjuste.negocio),
      );
      expect(d.nombre, 'Hugo');
    });

    testWidgets('un dato guardado dañado se lee como vacío', (tester) async {
      final e = await montarApp(tester);
      await RepositorioAjustes(e.base).guardar(ClaveAjuste.negocio, 'raro');
      await tocarPestana(tester, 'Ajustes');
      await _avanzar(tester);
      expect(find.text('Falta el nombre del taller'), findsOneWidget);
      await _abrir(tester, 'Mi taller');
      expect(await _textoDe(tester, 'Nombre del taller'), '');
    });
  });

  group('Condiciones', () {
    testWidgets('se guardan y sobreviven al reabrir', (tester) async {
      final e = await montarApp(tester);
      final repo = RepositorioAjustes(e.base);
      await tocarPestana(tester, 'Ajustes');
      expect(find.text('Anticipo 50 %, vigencia 15 días'), findsOneWidget);
      await _abrir(tester, 'Condiciones');
      expect(await _textoDe(tester, 'Anticipo'), '50');
      expect(await _textoDe(tester, 'Vigencia del presupuesto'), '15');

      await _escribir(tester, 'Anticipo', '30');
      await _escribir(tester, 'Vigencia del presupuesto', '20');
      await _escribir(tester, 'Tiempo de entrega', '2 semanas');
      await _escribir(tester, 'Garantía', '1 año en soldadura');
      await _escribir(tester, 'Notas para el cliente', 'No incluye pintura');

      const esperado = Condiciones(
        anticipo: 0.3,
        vigenciaDias: 20,
        tiempoEntrega: '2 semanas',
        garantia: '1 año en soldadura',
        notas: 'No incluye pintura',
      );
      expect(
        Condiciones.fromJson(await repo.leer(ClaveAjuste.condiciones)),
        esperado,
      );

      await _reabrir(tester, e.base);
      await tocarPestana(tester, 'Ajustes');
      expect(find.text('Anticipo 30 %, vigencia 20 días'), findsOneWidget);
      await _abrir(tester, 'Condiciones');
      expect(await _textoDe(tester, 'Anticipo'), '30');
      expect(await _textoDe(tester, 'Vigencia del presupuesto'), '20');
      expect(await _textoDe(tester, 'Garantía'), '1 año en soldadura');
    });

    testWidgets('salir antes de los 500 ms no pierde lo escrito', (
      tester,
    ) async {
      final e = await montarApp(tester);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Condiciones');
      await _escribir(tester, 'Garantía', '6 meses', esperar: false);
      await _atras(tester);
      await _avanzar(tester);
      final c = Condiciones.fromJson(
        await RepositorioAjustes(e.base).leer(ClaveAjuste.condiciones),
      );
      expect(c.garantia, '6 meses');
    });

    testWidgets('un valor fuera de rango no se guarda y lo dice', (
      tester,
    ) async {
      final e = await montarApp(tester);
      final repo = RepositorioAjustes(e.base);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Condiciones');

      for (final malo in ['150', '-5', '']) {
        await _escribir(tester, 'Anticipo', malo);
        expect(
          find.text('Escribe un porcentaje de 0 a 100.'),
          findsOneWidget,
          reason: 'anticipo "$malo"',
        );
      }
      for (final malo in ['0', '366', '12.5']) {
        await _escribir(tester, 'Vigencia del presupuesto', malo);
        expect(
          find.text('Escribe un número entero de días, de 1 a 365.'),
          findsOneWidget,
          reason: 'vigencia "$malo"',
        );
      }
      expect(await repo.leer(ClaveAjuste.condiciones), isNull);

      // Corregido, el error se va y ahora sí se guarda.
      await _escribir(tester, 'Anticipo', '0');
      expect(find.text('Escribe un porcentaje de 0 a 100.'), findsNothing);
      expect(
        Condiciones.fromJson(await repo.leer(ClaveAjuste.condiciones)).anticipo,
        0,
      );
    });

    testWidgets('explica el IVA y ofrece ir a Tarifas', (tester) async {
      await montarApp(tester);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Condiciones');
      await _ver(tester, find.text('Ir a Tarifas'));
      expect(find.textContaining('El IVA no se maneja aquí'), findsOneWidget);
      expect(find.text('Ir a Tarifas'), findsOneWidget);
    });
  });

  group('Medidas y cálculo', () {
    testWidgets('la unidad se guarda, se ve en el ejemplo y sobrevive', (
      tester,
    ) async {
      final e = await montarApp(tester);
      final repo = RepositorioAjustes(e.base);
      await tocarPestana(tester, 'Ajustes');
      // Sin ajuste guardado, pulgadas: así mide Hugo.
      expect(find.text('Pulgadas'), findsOneWidget);
      await _abrir(tester, 'Medidas y cálculo');
      expect(
        find.text(
          'Ejemplo: una puerta de 2.10 m de alto se escribe 82\u00A011/16".',
        ),
        findsOneWidget,
      );

      await _tocar(tester, 'Metros');
      expect(
        find.text('Ejemplo: una puerta de 2.10 m de alto se escribe 2.10 m.'),
        findsOneWidget,
      );
      expect(await repo.leer(ClaveAjuste.unidades), 'metros');

      await _tocar(tester, 'Centímetros');
      expect(
        find.text('Ejemplo: una puerta de 2.10 m de alto se escribe 210 cm.'),
        findsOneWidget,
      );
      expect(await repo.leer(ClaveAjuste.unidades), 'centimetros');

      await _tocar(tester, 'Milímetros');
      expect(await repo.leer(ClaveAjuste.unidades), 'milimetros');
      expect(find.textContaining('2100 mm'), findsOneWidget);

      await _reabrir(tester, e.base);
      await tocarPestana(tester, 'Ajustes');
      expect(find.text('Milímetros'), findsOneWidget);
    });

    test('unidadMedidaDe: lo ausente o raro es pulgadas', () {
      expect(unidadMedidaDe(null), UnidadMedida.pulgadas);
      expect(unidadMedidaDe('x'), UnidadMedida.pulgadas);
      expect(unidadMedidaDe(4), UnidadMedida.pulgadas);
      expect(unidadMedidaDe('metros'), UnidadMedida.metros);
      expect(unidadMedidaDe('pulgadas'), UnidadMedida.pulgadas);
      expect(unidadMedidaDe('centimetros'), UnidadMedida.centimetros);
      expect(unidadMedidaDe('milimetros'), UnidadMedida.milimetros);
    });

    testWidgets('cambiar el corte cambia lo que calcula el motor y se guarda', (
      tester,
    ) async {
      final e = await montarApp(tester);
      final repo = RepositorioAjustes(e.base);
      expect((await repo.constantes()).kerfMm, 3);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Medidas y cálculo');
      expect(
        await _textoDe(tester, 'Material que se pierde en cada corte'),
        '3',
      );
      expect(await _textoDe(tester, 'Holgura al comprar lámina'), '10');
      expect(await _textoDe(tester, 'Densidad del acero'), '7850');

      await _escribir(tester, 'Material que se pierde en cada corte', '5');
      await _escribir(tester, 'Holgura al comprar lámina', '20');
      await _escribir(tester, 'Densidad del acero', '7900');
      final c = await repo.constantes();
      expect(c.kerfMm, 5);
      expect(c.desperdicioLamina, 0.2);
      expect(c.densidadKgM3, 7900);

      await _reabrir(tester, e.base);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Medidas y cálculo');
      expect(
        await _textoDe(tester, 'Material que se pierde en cada corte'),
        '5',
      );
      expect(await _textoDe(tester, 'Holgura al comprar lámina'), '20');
    });

    testWidgets('salir antes de los 500 ms no pierde lo escrito', (
      tester,
    ) async {
      final e = await montarApp(tester);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Medidas y cálculo');
      await _escribir(
        tester,
        'Material que se pierde en cada corte',
        '4',
        esperar: false,
      );
      await _atras(tester);
      await _avanzar(tester);
      expect((await RepositorioAjustes(e.base).constantes()).kerfMm, 4);
    });

    testWidgets('fuera de rango no se guarda y lo dice junto al campo', (
      tester,
    ) async {
      final e = await montarApp(tester);
      final repo = RepositorioAjustes(e.base);
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Medidas y cálculo');

      await _escribir(tester, 'Material que se pierde en cada corte', '60');
      expect(find.text('Escribe un número de 0 a 50 mm.'), findsOneWidget);
      await _escribir(tester, 'Holgura al comprar lámina', '101');
      expect(find.text('Escribe un porcentaje de 0 a 100.'), findsOneWidget);
      await _escribir(tester, 'Densidad del acero', '500');
      expect(
        find.text('Escribe un número de 1000 a 25000 kg/m³.'),
        findsOneWidget,
      );
      expect(await repo.constantes(), const Constantes());
      expect((await repo.constantes()).kerfMm, 3);
    });

    testWidgets('Volver a los valores normales pide confirmar y repone', (
      tester,
    ) async {
      final e = await montarApp(tester);
      final repo = RepositorioAjustes(e.base);
      await repo.guardarConstantes(
        const Constantes(kerfMm: 7, desperdicioLamina: 0.3, densidadKgM3: 8000),
      );
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Medidas y cálculo');
      expect(
        await _textoDe(tester, 'Material que se pierde en cada corte'),
        '7',
      );

      await _tocar(tester, 'Volver a los valores normales');
      expect(find.text('¿Volver a los valores normales?'), findsOneWidget);
      await _tocar(tester, 'Cancelar');
      expect((await repo.constantes()).kerfMm, 7);

      await _tocar(tester, 'Volver a los valores normales');
      await _tocar(tester, 'Volver');
      expect(await repo.constantes(), const Constantes());
      expect(
        await _textoDe(tester, 'Material que se pierde en cada corte'),
        '3',
      );
      expect(await _textoDe(tester, 'Holgura al comprar lámina'), '10');
      expect(await _textoDe(tester, 'Densidad del acero'), '7850');
    });

    testWidgets('un documento dañado muestra el error y Reintentar', (
      tester,
    ) async {
      final e = await montarApp(tester);
      await RepositorioAjustes(e.base)
          .guardar(ClaveAjuste.constantes, {'kerf_mm': 999});
      await tocarPestana(tester, 'Ajustes');
      await _abrir(tester, 'Medidas y cálculo');
      expect(find.textContaining('fuera de lo permitido'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);

      await RepositorioAjustes(e.base).quitar(ClaveAjuste.constantes);
      await _tocar(tester, 'Reintentar');
      expect(find.text('Reintentar'), findsNothing);
      await _ver(tester, find.text('Avanzado'));
      expect(find.text('Avanzado'), findsOneWidget);
    });

    group('calibres', () {
      Future<(EntornoApp, RepositorioAjustes)> abrir(
        WidgetTester tester,
      ) async {
        final e = await montarApp(tester);
        await tocarPestana(tester, 'Ajustes');
        await _abrir(tester, 'Medidas y cálculo');
        return (e, RepositorioAjustes(e.base));
      }

      testWidgets('muestra la tabla normal y se puede editar un grosor', (
        tester,
      ) async {
        final (e, repo) = await abrir(tester);
        expect(await _textoDe(tester, 'Calibre 14'), '1.905');
        await _escribir(tester, 'Calibre 14', '2');
        expect((await repo.calibres())[14], 2);
        expect((await repo.calibres())[12], calibresMm[12]);

        await _reabrir(tester, e.base);
        await tocarPestana(tester, 'Ajustes');
        await _abrir(tester, 'Medidas y cálculo');
        expect(await _textoDe(tester, 'Calibre 14'), '2');
      });

      testWidgets('un grosor inválido no se guarda', (tester) async {
        final (_, repo) = await abrir(tester);
        await _escribir(tester, 'Calibre 14', '0');
        expect(find.text('Escribe un grosor de 0.1 a 50 mm.'), findsOneWidget);
        await _escribir(tester, 'Calibre 14', '80');
        expect(find.text('Escribe un grosor de 0.1 a 50 mm.'), findsOneWidget);
        expect(await repo.calibres(), calibresMm);
      });

      testWidgets('agrega un calibre nuevo', (tester) async {
        final (_, repo) = await abrir(tester);
        await _escribir(tester, 'Número de calibre', '15', esperar: false);
        await _escribir(tester, 'Grosor', '1.7', esperar: false);
        await _tocar(tester, 'Agregar');
        expect((await repo.calibres())[15], 1.7);
        expect(find.text('Calibre 15'), findsOneWidget);
        expect(await _textoDe(tester, 'Número de calibre'), '');
      });

      testWidgets('un calibre repetido o vacío no se agrega', (tester) async {
        final (_, repo) = await abrir(tester);
        await _escribir(tester, 'Número de calibre', '14', esperar: false);
        await _escribir(tester, 'Grosor', '2', esperar: false);
        await _tocar(tester, 'Agregar');
        expect(find.text('Ese calibre ya está en la tabla.'), findsOneWidget);
        expect(await repo.calibres(), calibresMm);

        await _escribir(tester, 'Número de calibre', '', esperar: false);
        await _escribir(tester, 'Grosor', '', esperar: false);
        await _tocar(tester, 'Agregar');
        expect(
          find.text('Escribe un número entero de 1 a 99.'),
          findsOneWidget,
        );
        expect(find.text('Escribe un grosor de 0.1 a 50 mm.'), findsOneWidget);
        expect(await repo.calibres(), calibresMm);
      });

      testWidgets('quitar pide confirmar y no deja la tabla vacía', (
        tester,
      ) async {
        final (_, repo) = await abrir(tester);
        final basura = find.byIcon(CupertinoIcons.delete);
        await _ver(tester, find.text('Calibre 24'));
        await tester.tap(basura.last);
        await _avanzar(tester, const Duration(milliseconds: 300));
        expect(find.text('¿Quitar el calibre 24?'), findsOneWidget);
        await _tocar(tester, 'Cancelar');
        expect(find.text('Calibre 24'), findsOneWidget);

        await tester.tap(basura.last);
        await _avanzar(tester, const Duration(milliseconds: 300));
        await _tocar(tester, 'Quitar');
        expect((await repo.calibres()).containsKey(24), isFalse);
        expect(find.text('Calibre 24'), findsNothing);
      });

      testWidgets('el último calibre no se puede quitar', (tester) async {
        final e = await montarApp(tester);
        final repo = RepositorioAjustes(e.base);
        await repo.guardarCalibres({14: 1.9});
        await tocarPestana(tester, 'Ajustes');
        await _abrir(tester, 'Medidas y cálculo');
        await _ver(tester, find.text('Calibre 14'));
        await tester.tap(find.byIcon(CupertinoIcons.delete));
        await _avanzar(tester, const Duration(milliseconds: 300));
        expect(find.text('Debe quedar al menos un calibre.'), findsOneWidget);
        expect(find.text('¿Quitar el calibre 14?'), findsNothing);
        expect(await repo.calibres(), {14: 1.9});
      });

      testWidgets('volver a la tabla normal pide confirmar y repone', (
        tester,
      ) async {
        final e = await montarApp(tester);
        final repo = RepositorioAjustes(e.base);
        await repo.guardarCalibres({14: 1.9, 99: 9});
        await tocarPestana(tester, 'Ajustes');
        await _abrir(tester, 'Medidas y cálculo');
        await _tocar(tester, 'Volver a la tabla normal');
        await _tocar(tester, 'Cancelar');
        expect((await repo.calibres()).length, 2);

        await _tocar(tester, 'Volver a la tabla normal');
        await _tocar(tester, 'Volver');
        expect(await repo.calibres(), calibresMm);
        expect(find.text('Calibre 99'), findsNothing);
        expect(await _textoDe(tester, 'Calibre 14'), '1.905');
      });
    });
  });

  group('Lista principal', () {
    testWidgets('el respaldo abre su pantalla y Acerca de muestra la versión', (
      tester,
    ) async {
      await montarApp(tester);
      await tocarPestana(tester, 'Ajustes');
      await _ver(tester, find.text('Respaldo'));
      expect(find.text('Respaldo'), findsOneWidget);
      expect(find.text('Muy pronto'), findsNothing);

      await _abrir(tester, 'Versión');
      expect(find.text('Acerca de'), findsWidgets);
      expect(find.text('1.0.0'), findsOneWidget);
    });

    testWidgets('el tema sigue eligiéndose aquí mismo', (tester) async {
      final e = await montarApp(tester);
      await tocarPestana(tester, 'Ajustes');
      await _tocar(tester, 'Oscuro');
      expect(await RepositorioAjustes(e.base).leer(ClaveAjuste.tema), 'oscuro');
    });

    testWidgets('un dato dañado en la base muestra el aviso, no se cae', (
      tester,
    ) async {
      final e = await montarApp(tester);
      await RepositorioAjustes(e.base).guardar(ClaveAjuste.condiciones, [1]);
      await tocarPestana(tester, 'Ajustes');
      await _avanzar(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Anticipo 50 %, vigencia 15 días'), findsOneWidget);
    });
  });

  group('Calidad de las pantallas', () {
    const filas = ['Mi taller', 'Condiciones', 'Medidas y cálculo', 'Versión'];
    final jerga = RegExp(
      r'kerf|constante|par[aá]metro|receta|\bnull\b|[a-z]+_[a-z_]+',
      caseSensitive: false,
    );

    void sinJerga(WidgetTester tester, String donde) {
      for (final t in tester.widgetList<Text>(find.byType(Text))) {
        final texto = t.data ?? t.textSpan?.toPlainText() ?? '';
        expect(jerga.hasMatch(texto), isFalse, reason: "'$texto' en $donde");
      }
    }

    testWidgets('ningún texto visible usa jerga ni claves', (tester) async {
      await montarApp(tester);
      await tocarPestana(tester, 'Ajustes');
      sinJerga(tester, 'Ajustes');
      for (final fila in filas) {
        await _abrir(tester, fila);
        if (fila == 'Condiciones') {
          await _escribir(tester, 'Anticipo', '500');
        }
        if (fila == 'Medidas y cálculo') {
          await _escribir(tester, 'Densidad del acero', '1');
          await _escribir(tester, 'Número de calibre', '', esperar: false);
          await _tocar(tester, 'Agregar');
        }
        sinJerga(tester, fila);
        await _atras(tester);
      }
    });

    for (final brillo in [Brightness.light, Brightness.dark]) {
      for (final escala in [1.3, 2.0]) {
        testWidgets(
          'las pantallas en 360x640, letra al ${(escala * 100).round()} %, '
          '${brillo.name}: sin desbordes y accesibles',
          (tester) async {
            final semantica = tester.ensureSemantics();
            await montarApp(tester, escalaLetra: escala, brillo: brillo);
            await tocarPestana(tester, 'Ajustes');
            for (final fila in ['(lista)', ...filas]) {
              if (fila != '(lista)') await _abrir(tester, fila);
              await tester.pump(const Duration(milliseconds: 300));
              expect(tester.takeException(), isNull, reason: 'desborde: $fila');
              await expectLater(
                tester,
                meetsGuideline(androidTapTargetGuideline),
              );
              await expectLater(
                tester,
                meetsGuideline(labeledTapTargetGuideline),
              );
              await expectLater(tester, meetsGuideline(textContrastGuideline));
              if (fila != '(lista)') await _atras(tester);
            }
            semantica.dispose();
          },
        );
      }
    }
  });
}
