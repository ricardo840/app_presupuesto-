import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linforge/app/claves.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/motor/plantillas/plantilla.dart';
import 'package:linforge/motor/plantillas/registro.dart';
import 'package:linforge/motor/problema.dart';
import 'package:linforge/ui/estilo.dart';
import 'package:linforge/ui/presupuesto/proveedores_presupuesto.dart';
import 'package:linforge/ui/presupuesto/rutas_presupuesto.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/navegacion/andamio_pestanas.dart';
import 'package:linforge/ui/presupuesto/pantalla_resultado.dart';
import 'package:linforge/ui/presupuesto/pie_total.dart';

import '../soporte_ui.dart';
import 'soporte_presupuesto.dart';

Finder _campo(String etiqueta) => find.descendant(
  of: find
      .ancestor(of: find.text(etiqueta), matching: find.byType(Column))
      .first,
  matching: find.byType(CupertinoTextField),
);

Future<void> _escribir(WidgetTester t, String etiqueta, String texto) async {
  await t.ensureVisible(find.text(etiqueta));
  await t.pump();
  await t.enterText(_campo(etiqueta), texto);
  await t.pump();
}

Future<void> _tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

/// Inicio → Nuevo presupuesto → una tarjeta.
Future<void> abrirNuevo(WidgetTester t, String tarjeta) async {
  await _tocar(t, find.text('Nuevo presupuesto'));
  await esperarHasta(t, find.text(tarjeta));
  await _tocar(t, find.text(tarjeta));
  await esperarHasta(t, find.text('Medidas y materiales'));
}

Future<void> _pasarTiempo(WidgetTester t, [int ms = 600]) async {
  await t.pump(Duration(milliseconds: ms));
  await t.pump(const Duration(milliseconds: 100));
}

DatosOpcion _datosReja() => DatosOpcion(
  nombre: 'Reja',
  plantilla: 'reja_ventana',
  parametros: {
    'ancho': 1200.0,
    'alto': 1000.0,
    'marco': 'angulo-1x1-8',
    'barrote': 'cuadrado-1-2',
    'separacion_max': 120.0,
    'travesanos': 1,
    'travesano': 'solera-1x1-8',
    'anclas': 4,
    'ancla': 'solera-1x1-8',
    'largo_ancla': 100.0,
  },
  datosTrabajo: {'con_instalacion': true, 'distancia_km': 0.0},
  ajustes: const Ajustes(),
  recetaClave: 'despiece',
  recetaVersion: 1,
);

void main() {
  testWidgets('con la reja dorada el total en pantalla es el del dorado', (
    t,
  ) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    expect(find.text(totalRejaDorada), findsOneWidget);
    expect(find.text('Ver resultado'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('cambiar una medida recalcula el total al momento', (t) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    // Sin unidad elegida se escribe en pulgadas; 47 1/4" quedan en 1200 mm.
    await _escribir(t, 'Ancho', '59');
    expect(find.text(totalRejaDorada), findsNothing);
    expect(find.textContaining(r'$'), findsWidgets);
    await _escribir(t, 'Ancho', '47 1/4');
    expect(find.text(totalRejaDorada), findsOneWidget);
    await _pasarTiempo(t);
  });

  testWidgets('un valor fuera de rango muestra su mensaje con el rango', (
    t,
  ) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    await _escribir(t, 'Ancho', '4');
    expect(
      find.text('Debe medir entre 7\u00A07/8" y 236\u00A03/16"'),
      findsWidgets,
    );
    expect(find.text('Revisa las medidas · 1'), findsOneWidget);
    expect(find.text(totalRejaDorada), findsNothing);
    // En pulgadas la separación también va en pulgadas.
    await _escribir(t, 'Ancho', '47 1/4');
    await _tocar(t, find.text('Separación máxima'));
    await _escribir(t, 'Separación máxima', '1/2');
    expect(
      find.text('Debe medir entre 1\u00A03/16" y 11\u00A03/4"'),
      findsWidgets,
    );
    await _pasarTiempo(t);
  });

  testWidgets('un texto que no se entiende deja la pantalla sin total', (
    t,
  ) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    await _escribir(t, 'Ancho', 'abc');
    expect(find.text(totalRejaDorada), findsNothing);
    expect(find.text('Faltan datos · 1'), findsOneWidget);
    expect(
      find.text('Escribe una medida válida, por ejemplo 47 1/2.'),
      findsWidgets,
    );
    await _pasarTiempo(t);
  });

  testWidgets('el borrador sobrevive: se desmonta la app y se vuelve a abrir', (
    t,
  ) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    await _escribir(t, 'Ancho', '59 1/2');
    await _pasarTiempo(t);
    await t.pumpWidget(const SizedBox.shrink());
    await _pasarTiempo(t, 300);

    await montarApp(t, base: db);
    // En la lista, la medida no se parte de renglón (espacio sin corte).
    const titulo = 'Reja de ventana 59\u00A01/2 × 39\u00A03/8"';
    await esperarHasta(t, find.text(titulo));
    await _tocar(t, find.text(titulo));
    await esperarHasta(t, find.text('Medidas y materiales'));
    expect(find.widgetWithText(CupertinoTextField, '59 1/2'), findsOneWidget);
    final filas = await db.select(db.proyectos).get();
    expect(filas, hasLength(1));
  });

  testWidgets('entrar y salir sin tocar nada no deja un borrador', (t) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    await _pasarTiempo(t);
    await t.tap(find.byKey(const Key('atras')));
    await _pasarTiempo(t);
    expect(await db.select(db.proyectos).get(), isEmpty);
  });

  testWidgets('sin materiales faltan datos y el pie lleva al primero', (
    t,
  ) async {
    final db = await baseConDorados(materiales: null);
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    // Marco, barrotes, travesaño y ancla (esta última, bajo «Más opciones»).
    expect(find.text('Faltan datos · 4'), findsOneWidget);
    expect(find.text('Perfil del ancla'), findsOneWidget);
    expect(find.text(totalRejaDorada), findsNothing);
    await t.tap(find.text('Faltan datos · 4'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Elige perfil del marco'), findsWidgets);
    await _pasarTiempo(t);
  });

  testWidgets('Ver resultado guarda el trabajo y muestra el total', (t) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    await _tocar(t, find.text('Ver resultado'));
    await esperarHasta(t, find.byType(PantallaResultado));
    expect(find.text(totalRejaDorada), findsWidgets);
    final filas = await db.select(db.proyectos).get();
    expect(filas, hasLength(1));
    expect(filas.single.titulo, 'Reja de ventana 47 1/4 × 39 3/8"');
  });

  testWidgets(
    'una opción enviada se abre en solo lectura y se puede duplicar',
    (t) async {
      final db = await baseConDorados();
      final repo = RepositorioProyectos(db, ahora: () => ahoraDePrueba);
      final p = await repo.crear(
        titulo: 'Reja enviada',
        tipo: TipoRegistro.trabajo,
        opcion: _datosReja(),
      );
      await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
      await montarApp(t, base: db);
      await esperarHasta(t, find.text('Reja enviada'));
      await _tocar(t, find.text('Reja enviada'));
      await esperarHasta(t, find.text('Duplicar para modificar'));
      expect(
        find.text('Este presupuesto ya se envió y no se puede cambiar.'),
        findsOneWidget,
      );
      expect(find.text(totalRejaDorada), findsWidgets);
      await _tocar(t, find.text('Duplicar para modificar'));
      await _pasarTiempo(t);
      expect(find.text('Duplicar para modificar'), findsNothing);
      expect(await repo.opciones(p.id), hasLength(2));
      await _escribir(t, 'Ancho', '51');
      await _pasarTiempo(t);
      final o = await repo.opciones(p.id);
      // 51" son 1295.4 mm: se guarda al milímetro.
      expect(o.last.datos.parametros['ancho'], 1295);
      expect(o.first.datos.parametros['ancho'], 1200);
    },
  );

  testWidgets('la elección del tipo: Trabajo libre abre su formulario', (
    t,
  ) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await _tocar(t, find.text('Nuevo presupuesto'));
    await esperarHasta(t, find.text('Trabajo libre'));
    expect(find.text('Reja de ventana'), findsOneWidget);
    expect(find.text('Portón abatible'), findsOneWidget);
    expect(find.text('Muy pronto'), findsNothing);
    await _tocar(t, find.text('Trabajo libre'));
    await esperarHasta(t, find.text('Medidas y materiales'));
    expect(find.text('Agregar pieza'), findsOneWidget);
    await _pasarTiempo(t);
  });

  testWidgets(
    'el portón dorado y su cambio de relleno muestran u ocultan campos',
    (t) async {
      final db = await baseConDorados();
      await montarApp(t, base: db);
      await abrirNuevo(t, 'Portón abatible');
      expect(find.text('Lámina'), findsOneWidget);
      expect(find.text('Alto del zoclo'), findsOneWidget);
      await _tocar(t, find.text('Todo de barrotes'));
      expect(find.text('Lámina'), findsNothing);
      expect(find.text('Alto del zoclo'), findsNothing);
      await _tocar(t, find.text('Lámina abajo y barrotes arriba'));
      expect(find.text('Lámina'), findsOneWidget);
      await _pasarTiempo(t);
    },
  );

  testWidgets('un título propio se conserva y se guarda', (t) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await abrirNuevo(t, 'Reja de ventana');
    await _escribir(t, 'Título del trabajo', 'Reja de doña Rosa');
    await _escribir(t, 'Ancho', '1.40');
    await _pasarTiempo(t);
    final p = (await db.select(db.proyectos).get()).single;
    expect(p.titulo, 'Reja de doña Rosa');
  });

  testWidgets(
    'un tipo nuevo sin dibujo propio se ve con uno genérico y abre su formulario',
    (t) async {
      configurarPantalla(t);
      final db = await baseConDorados();
      addTearDown(db.close);
      final router = GoRouter(
        navigatorKey: claveRaiz,
        initialLocation: RutasPresupuesto.nuevo,
        routes: rutasPresupuesto,
      );
      addTearDown(router.dispose);
      await t.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            baseProvider.overrideWithValue(db),
            relojProvider.overrideWithValue(() => ahoraDePrueba),
            registroPlantillasProvider.overrideWithValue(
              RegistroPlantillas(const [_TipoNuevo()]),
            ),
          ],
          child: CupertinoApp.router(
            routerConfig: router,
            theme: Estilo.tema(null),
            localizationsDelegates: GlobalCupertinoLocalizations.delegates,
            supportedLocales: const [Locale('es', 'MX')],
            locale: const Locale('es', 'MX'),
          ),
        ),
      );
      await esperarHasta(t, find.text('Mesa de herrería'));
      expect(find.text('Muy pronto'), findsNothing);
      expect(find.byType(CustomPaint), findsWidgets);
      await _tocar(t, find.text('Mesa de herrería'));
      await esperarHasta(t, find.text('Medidas y materiales'));
      expect(find.text('Largo de la mesa'), findsOneWidget);
      expect(t.takeException(), isNull);
      await _pasarTiempo(t);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  group('accesibilidad y diseño', () {
    for (final brillo in [Brightness.light, Brightness.dark]) {
      for (final escala in [1.3, 2.0]) {
        testWidgets(
          'las pantallas de cotizar en 360x640, letra al ${(escala * 100).round()} %, '
          '${brillo.name}: sin desbordes, con toques de 48 y contraste',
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

            await revisar('inicio');
            await _tocar(t, find.text('Nuevo presupuesto'));
            await esperarHasta(t, find.text('Reja de ventana'));
            await revisar('elegir tipo');
            await _tocar(t, find.text('Reja de ventana'));
            await esperarHasta(t, find.text('Medidas y materiales'));
            await revisar('formulario');
            await t.drag(find.byType(ListView).first, const Offset(0, -2000));
            await revisar('formulario, abajo');
            await _escribir(t, 'Título del trabajo', 'Mi reja');
            await _pasarTiempo(t);
            semantica.dispose();
          },
        );
      }
    }

    testWidgets('con el teclado abierto no tapa el campo ni el total', (
      t,
    ) async {
      final db = await baseConDorados();
      await montarApp(t, base: db, escalaLetra: 1.3);
      await abrirNuevo(t, 'Reja de ventana');
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(t.view.resetViewInsets);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.ensureVisible(_campo('Ancho'));
      await t.pump();
      await t.tap(_campo('Ancho'));
      await t.pump(const Duration(milliseconds: 400));
      final campo = t.getRect(_campo('Ancho'));
      final pie = t.getRect(find.byType(PieTotal));
      const ventana = 640.0 - 300.0;
      expect(campo.bottom, lessThanOrEqualTo(pie.top));
      expect(campo.top, greaterThanOrEqualTo(44));
      expect(pie.bottom, lessThanOrEqualTo(ventana));
      expect(find.text(totalRejaDorada), findsOneWidget);
      expect(t.takeException(), isNull);
      await _pasarTiempo(t);
    });

    testWidgets(
      'con el teclado abierto y letra al 200 % el total sigue a la vista',
      (t) async {
        final db = await baseConDorados();
        await montarApp(t, base: db, escalaLetra: 2.0);
        await abrirNuevo(t, 'Reja de ventana');
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        addTearDown(t.view.resetViewInsets);
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        await t.ensureVisible(_campo('Ancho'));
        await t.pump();
        await t.tap(_campo('Ancho'));
        await t.pump(const Duration(milliseconds: 400));
        final campo = t.getRect(_campo('Ancho'));
        final pie = t.getRect(find.byType(PieTotal));
        expect(find.text(totalRejaDorada), findsOneWidget);
        expect(campo.top, greaterThanOrEqualTo(44));
        expect(campo.bottom, lessThanOrEqualTo(pie.top));
        expect(pie.bottom, lessThanOrEqualTo(340));
        expect(t.takeException(), isNull);
        await _pasarTiempo(t);
      },
    );

    testWidgets('ningún texto visible usa jerga, claves ni milímetros', (
      t,
    ) async {
      final db = await baseConDorados();
      await montarApp(t, base: db);
      final prohibidas = RegExp(
        r'receta|par[aá]metro|\bnull\b|\bmm\b|[a-z]+_[a-z_]+',
        caseSensitive: false,
      );
      void revisar(String donde) {
        for (final x in t.widgetList<Text>(find.byType(Text))) {
          final texto = x.data ?? x.textSpan?.toPlainText() ?? '';
          expect(
            prohibidas.hasMatch(texto),
            isFalse,
            reason: "'$texto' en $donde",
          );
        }
      }

      revisar('inicio');
      await _tocar(t, find.text('Nuevo presupuesto'));
      await esperarHasta(t, find.text('Portón abatible'));
      revisar('elegir tipo');
      await _tocar(t, find.text('Portón abatible'));
      await esperarHasta(t, find.text('Medidas y materiales'));
      revisar('portón');
      await _escribir(t, 'Ancho del vano', '0.1');
      revisar('portón con error');
      await _pasarTiempo(t);
    });
  });

  testWidgets('la app arranca con las semillas y el formulario funciona', (
    t,
  ) async {
    await montarApp(t);
    await abrirNuevo(t, 'Reja de ventana');
    expect(find.text('Faltan datos · 0'), findsNothing);
    expect(t.takeException(), isNull);
    expect(find.byType(AndamioPestanas), findsNothing);
  });
}

/// Un tipo de trabajo que la app no conoce: sin dibujo ni nada propio.
class _TipoNuevo implements Plantilla {
  const _TipoNuevo();

  @override
  String get id => 'mesa';

  @override
  String get nombre => 'Mesa de herrería';

  @override
  List<ParametroDef> get esquema => const [
    ParametroDef(
      clave: 'largo',
      etiqueta: 'Largo de la mesa',
      tipo: TipoParametro.longitud,
      defecto: 1500,
      min: 500,
      max: 3000,
    ),
  ];

  @override
  List<Problema> validarReglas(Map<String, Object?> p, Catalogo c) => const [];

  @override
  ModeloPiezas generar(Map<String, Object?> p, Catalogo c) =>
      throw UnimplementedError();
}
