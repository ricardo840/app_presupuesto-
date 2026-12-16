import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linforge/app/claves.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/motor/recetas/evaluacion.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/estilo.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/ui/presupuesto/logica_resultado.dart';
import 'package:linforge/ui/presupuesto/pantalla_resultado.dart';
import 'package:linforge/ui/presupuesto/vista_cortes.dart';
import 'package:linforge/visual/cortes/pintor_cortes.dart';
import 'package:linforge/ui/presupuesto/rutas_presupuesto.dart';

import '../../soporte/fixtures.dart';
import '../soporte_ui.dart';
import 'soporte_presupuesto.dart';

/// Tarifas y datos con el nombre que verá el herrero (la base de los dorados
/// los nombra con su clave).
const Map<String, String> _nombresTarifas = {
  'tarifa_hora': 'Tarifa por hora',
  'personas': 'Personas trabajando',
  'merma': 'Merma',
};

DatosOpcion _datosDeDorado(String dorado, {String receta = 'despiece'}) {
  final entrada = cargarDorado(dorado)['entrada']! as Map<String, Object?>;
  return DatosOpcion(
    nombre: 'Trabajo dorado',
    plantilla: entrada['plantilla']! as String,
    parametros: (entrada['parametros']! as Map).cast<String, Object?>(),
    datosTrabajo: (entrada['datos_trabajo']! as Map).cast<String, Object?>(),
    ajustes: const Ajustes(),
    recetaClave: receta,
    recetaVersion: 1,
  );
}

int _centavos(Object? pesos) => ((pesos! as num) * 100).round();

Map<String, Object?> _evaluacionDorada(String dorado, String receta) =>
    (((cargarDorado(dorado)['esperado']! as Map)['evaluaciones']!
                as Map)[receta]!
            as Map)
        .cast<String, Object?>();

typedef _Resultado = ({GoRouter router, int proyecto, int opcion});

/// Guarda el trabajo y abre su resultado sobre su formulario (como se llega
/// desde "Ver resultado").
Future<_Resultado> _abrir(
  WidgetTester t,
  BaseDatos db,
  DatosOpcion datos, {
  Size tamano = const Size(360, 3000),
  double escala = 1.0,
  Brightness brillo = Brightness.light,
  UnidadMedida? unidad = UnidadMedida.metros,
  List<EstadoTrabajo> estados = const [],
}) async {
  if (unidad != null) {
    await RepositorioAjustes(db).guardar(ClaveAjuste.unidades, unidad.name);
  }
  final tarifas = RepositorioTarifas(db);
  for (final x in await tarifas.listar()) {
    final nombre = _nombresTarifas[x.clave];
    if (nombre != null) await tarifas.editar(x.id, nombre: nombre);
  }
  final repo = RepositorioProyectos(db, ahora: () => ahoraDePrueba);
  final p = await repo.crear(
    titulo: 'Trabajo dorado',
    tipo: TipoRegistro.trabajo,
    opcion: datos,
  );
  for (final e in estados) {
    await repo.cambiarEstado(p.id, e);
  }
  final o = (await repo.opciones(p.id)).first;
  configurarPantalla(t, tamano: tamano, escalaLetra: escala, brillo: brillo);
  final router = GoRouter(
    navigatorKey: claveRaiz,
    initialLocation: RutasPresupuesto.opcion(p.id, o.id),
    routes: [
      ...rutasPresupuesto,
      // El detalle del trabajo es de otra sección: aquí basta con saber que
      // se llegó.
      GoRoute(
        path: '${Rutas.proyectos}/:id',
        parentNavigatorKey: claveRaiz,
        builder: (_, estado) => Text('Detalle ${estado.pathParameters['id']}'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        baseProvider.overrideWithValue(db),
        relojProvider.overrideWithValue(() => ahoraDePrueba),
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
  await esperarHasta(t, find.text('Medidas y materiales'));
  unawaited_(router.push<void>(RutasPresupuesto.resultado(p.id, o.id)));
  await esperarHasta(t, find.byType(PantallaResultado));
  await t.pump(const Duration(milliseconds: 400));
  return (router: router, proyecto: p.id, opcion: o.id);
}

final Finder _lista = find
    .descendant(
      of: find.byType(PantallaResultado),
      matching: find.byType(ListView),
    )
    .first;

/// Lleva la lista al final o al principio sin pasar por el rebote.
Future<void> _irA(WidgetTester t, {required bool abajo}) async {
  final estado = t.state<ScrollableState>(
    find.descendant(of: _lista, matching: find.byType(Scrollable)).first,
  );
  estado.position.jumpTo(abajo ? estado.position.maxScrollExtent : 0);
  await t.pump(const Duration(milliseconds: 100));
}

/// Una forma de cobrar distinta de la que trae el trabajo.
final Finder _otraForma = find.descendant(
  of: find.byType(CupertinoActionSheet),
  matching: find.textContaining('Por metro cuadrado'),
);

void unawaited_(Future<void> f) {}

Future<void> _tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _cerrar(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 800));
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets(
    'la mano de obra de la reja dorada muestra su fórmula con valores',
    (t) async {
      final db = await baseConDorados();
      await _abrir(t, db, _datosDeDorado('reja_1200x1000'));
      expect(find.text(totalRejaDorada), findsWidgets);
      expect(find.text('Desglose'), findsOneWidget);
      expect(find.text('Costo directo'), findsOneWidget);
      expect(find.text('Subtotal'), findsOneWidget);
      // Lo que el cliente no ve va marcado, y lo que no aplica, al final.
      expect(find.text('Solo tú lo ves'), findsWidgets);
      expect(find.text('No aplica'), findsWidgets);

      await _tocar(t, find.text('Mano de obra').first);
      expect(
        find.text('horas estimadas × tarifa por hora × personas trabajando'),
        findsOneWidget,
      );
      expect(find.text(r'3.294 × $150.00 × 1 = $494.10'), findsOneWidget);
      expect(find.text('horas estimadas: 3.294'), findsOneWidget);
      expect(find.text(r'tarifa por hora: $150.00'), findsOneWidget);
      expect(find.text('personas trabajando: 1'), findsOneWidget);
      // El dorado dice lo mismo.
      final linea =
          ((_evaluacionDorada('reja_1200x1000', 'despiece')['lineas']! as List)
              .cast<Map<String, Object?>>()
              .firstWhere((l) => l['clave'] == 'mano_obra'));
      expect(dinero(_centavos(linea['valor'])), r'$494.10');
      expect(t.takeException(), isNull);
      await _tocar(t, find.text('Cerrar'));
      await _cerrar(t);
    },
  );

  testWidgets('una línea que no aplica explica por qué no se cobra', (t) async {
    final db = await baseConDorados();
    await _abrir(t, db, _datosDeDorado('reja_1200x1000'));
    await _tocar(t, find.text('Motor'));
    expect(find.text('lleva motor'), findsWidgets);
    expect(find.text('Se cobra solo si'), findsOneWidget);
    await _tocar(t, find.text('Cerrar'));
    await _cerrar(t);
  });

  testWidgets('Materiales y Cortes del portón coinciden con el dorado', (
    t,
  ) async {
    final db = await baseConDorados();
    await _abrir(
      t,
      db,
      _datosDeDorado('porton_3000x2200'),
      unidad: UnidadMedida.pulgadas,
    );
    final esperado = (cargarDorado('porton_3000x2200')['esperado']! as Map)
        .cast<String, Object?>();
    final totalDorado = _centavos(
      _evaluacionDorada('porton_3000x2200', 'despiece')['total'],
    );
    expect(find.text(dinero(totalDorado)), findsWidgets);

    final catalogo = {
      for (final a
          in (cargarEntrada('catalogo')['articulos']! as List)
              .cast<Map<String, Object?>>())
        a['clave']! as String: a,
    };

    await _tocar(t, find.text('Materiales'));
    final porArticulo = (esperado['por_articulo']! as Map)
        .cast<String, Map<String, Object?>>();
    expect(porArticulo, isNotEmpty);
    for (final e in porArticulo.entries) {
      final a = catalogo[e.key]!;
      final m = e.value;
      expect(find.text(a['nombre']! as String), findsOneWidget, reason: e.key);
      final String comprar;
      switch (m['tipo']) {
        case 'perfil':
          final tramos = m['tramos']! as int;
          final largo = (a['largo_tramo_mm']! as num).toDouble();
          comprar =
              '$tramos ${tramos == 1 ? 'tramo' : 'tramos'} de ${medida(largo)}';
        case 'lamina':
          final hojas = m['hojas']! as int;
          comprar = '$hojas ${hojas == 1 ? 'hoja' : 'hojas'}';
        default:
          final n = m['cantidad']! as int;
          comprar = '$n ${n == 1 ? 'pieza' : 'piezas'}';
      }
      expect(find.text(comprar), findsWidgets, reason: '${e.key}: $comprar');
      expect(
        find.text(dinero(_centavos(m['costo_compra']))),
        findsWidgets,
        reason: '${e.key}: costo',
      );
      if ((m['kg']! as num) > 0) {
        expect(
          find.text(kilos((m['kg']! as num).toDouble())),
          findsWidgets,
          reason: '${e.key}: kilos',
        );
      }
      if (m['tipo'] == 'perfil') {
        expect(
          find.text('${medida((m['metros']! as num) * 1000)} usados'),
          findsWidgets,
        );
      }
      if (m['tipo'] == 'lamina') {
        expect(
          find.text('${metrosCuadrados((m['m2']! as num).toDouble())} usados'),
          findsWidgets,
        );
      }
    }
    final cantidades = (esperado['cantidades']! as Map).cast<String, Object?>();
    expect(
      find.text(dinero(_centavos(cantidades['costo_material_compra']))),
      findsWidgets,
    );
    expect(
      find.text(kilos((cantidades['kg_acero']! as num).toDouble())),
      findsWidgets,
    );

    await _tocar(t, find.text('Cortes'));
    final cortes = (esperado['cortes']! as Map)
        .cast<String, Map<String, Object?>>();
    expect(cortes, isNotEmpty);
    for (final e in cortes.entries) {
      final nombre = catalogo[e.key]!['nombre']! as String;
      final barras = (e.value['barras']! as List).cast<List<Object?>>();
      final sobrantes = (e.value['sobrantes_mm']! as List).cast<num>();
      final tramos = e.value['tramos']! as int;
      expect(
        find.text('$nombre · $tramos ${tramos == 1 ? 'tramo' : 'tramos'}'),
        findsOneWidget,
      );
      expect(barras, hasLength(tramos));
      for (var i = 0; i < barras.length; i++) {
        final piezas = [
          for (final l in barras[i])
            medida((l! as num).toDouble(), unidad: UnidadMedida.pulgadas),
        ].join(', ');
        expect(find.text(piezas), findsWidgets, reason: '${e.key} tramo $i');
        expect(
          find.text(
            'Sobra ${medida(sobrantes[i].toDouble(), unidad: UnidadMedida.pulgadas)}',
          ),
          findsWidgets,
        );
      }
      expect(e.value['empalmes'], 0);
    }
    expect(find.textContaining('empalme'), findsNothing);
    expect(t.takeException(), isNull);
    await _cerrar(t);
  });

  testWidgets('Armado: existe en la reja, con la lista en pulgadas', (t) async {
    final db = await baseConDorados();
    await _abrir(
      t,
      db,
      _datosDeDorado('reja_1200x1000'),
      unidad: UnidadMedida.pulgadas,
    );
    expect(find.text('Armado'), findsOneWidget);
    await _tocar(t, find.text('Armado'));
    expect(find.byKey(const Key('plano_zoom')), findsOneWidget);
    final despiece =
        ((cargarDorado('reja_1200x1000')['esperado']! as Map)['despiece']!
                as List)
            .cast<Map<String, Object?>>();
    final barrotes = despiece.firstWhere((x) => x['grupo'] == 'barrotes');
    final largo = medida(
      (barrotes['largo']! as num).toDouble(),
      unidad: UnidadMedida.pulgadas,
    );
    expect(find.text('C · Barrote'), findsOneWidget);
    expect(find.text('Cuadrado macizo 1/2"'), findsOneWidget);
    expect(find.text('8 piezas · $largo · recto'), findsOneWidget);
    expect(find.text('Ancla'), findsOneWidget);
    expect(
      find.text(
        '4 piezas · ${medida(100, unidad: UnidadMedida.pulgadas)} · recto',
      ),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
    await _cerrar(t);
  });

  testWidgets('Armado: no aparece en el trabajo libre', (t) async {
    final db = await baseConDorados();
    await _abrir(t, db, _datosDeDorado('libre_barandal_7500'));
    expect(find.text('Desglose'), findsWidgets);
    expect(find.text('Armado'), findsNothing);
    expect(find.text('Plano'), findsNothing);
    expect(find.text('3D'), findsNothing);
    await _cerrar(t);
  });

  testWidgets('3D: la reja tiene la pestaña justo después de Plano', (t) async {
    final db = await baseConDorados();
    await _abrir(t, db, _datosDeDorado('reja_1200x1000'));
    final plano = t.getTopLeft(find.text('Plano'));
    final tres = t.getTopLeft(find.text('3D'));
    final armado = t.getTopLeft(find.text('Armado'));
    bool despues(Offset a, Offset b) =>
        b.dy > a.dy || (b.dy == a.dy && b.dx > a.dx);
    expect(despues(plano, tres), isTrue);
    expect(despues(tres, armado), isTrue);
    // Fuera del teléfono no hay WebView: la pestaña lo avisa.
    await _tocar(t, find.text('3D'));
    expect(find.text('El 3D se ve en el teléfono'), findsOneWidget);
    await _cerrar(t);
  });

  testWidgets('Cortes usa la unidad de medida de Ajustes', (t) async {
    final db = await baseConDorados();
    await _abrir(
      t,
      db,
      _datosDeDorado('porton_3000x2200'),
      unidad: UnidadMedida.centimetros,
    );
    await _tocar(t, find.text('Cortes'));
    expect(find.textContaining('215 cm, 215 cm, 148.5 cm'), findsWidgets);
    expect(find.textContaining(' mm'), findsNothing);
    await _cerrar(t);
  });

  testWidgets('Cortes del portón dibuja la esquina y los tramos (D-047)', (
    t,
  ) async {
    final db = await baseConDorados();
    await _abrir(t, db, _datosDeDorado('porton_3000x2200'));
    await _tocar(t, find.text('Cortes'));
    expect(find.text('Esquinas'), findsOneWidget);
    expect(find.textContaining('por la orilla larga'), findsWidgets);
    expect(find.byType(VistaCortes), findsOneWidget);
    // Un dibujo por tramo: 3 de PTR y 4 de tubular, más la esquina.
    expect(
      find.descendant(
        of: find.byType(VistaCortes),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is PintorTramo,
        ),
      ),
      findsNWidgets(7),
    );
    await _cerrar(t);
  });

  testWidgets('cambiar la forma de cobrar cambia el total y se guarda', (
    t,
  ) async {
    final db = await baseConDorados();
    final r = await _abrir(t, db, _datosDeDorado('reja_1200x1000'));
    final recetas = (cargarEntrada('recetas')['recetas']! as List)
        .cast<Map<String, Object?>>();
    final porM2 = recetas.firstWhere((x) => x['clave'] == 'por_m2');
    final totalM2 = dinero(
      _centavos(_evaluacionDorada('reja_1200x1000', 'por_m2')['total']),
    );
    expect(totalM2, isNot(totalRejaDorada));
    expect(find.text('Forma de cobrar: Despiece detallado'), findsOneWidget);

    await _tocar(t, find.text('Cambiar'));
    final hoja = find.byType(CupertinoActionSheet);
    expect(hoja, findsOneWidget);
    expect(
      find.descendant(
        of: hoja,
        matching: find.text('Despiece detallado · $totalRejaDorada'),
      ),
      findsOneWidget,
    );
    await _tocar(
      t,
      find.descendant(
        of: hoja,
        matching: find.text('${porM2['nombre']} · $totalM2'),
      ),
    );
    expect(find.text(totalM2), findsWidgets);
    expect(find.text(totalRejaDorada), findsNothing);
    expect(find.text('Forma de cobrar: ${porM2['nombre']}'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    final guardada = await RepositorioProyectos(db).opcion(r.opcion);
    expect(guardada!.datos.recetaClave, 'por_m2');
    expect(
      guardada.datos.totalCentavos,
      _centavos(_evaluacionDorada('reja_1200x1000', 'por_m2')['total']),
    );
    await _cerrar(t);
  });

  testWidgets(
    'con errores no hay total: dice qué falta y vuelve a las medidas',
    (t) async {
      final db = await baseConDorados();
      final datos = _datosDeDorado('reja_1200x1000');
      final r = await _abrir(
        t,
        db,
        datos.copyWith(parametros: {...datos.parametros, 'ancho': 100.0}),
      );
      expect(find.text(totalRejaDorada), findsNothing);
      expect(find.text('Falta esto para calcular el total:'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(PantallaResultado),
          matching: find.text('Debe medir entre 0.20 y 6.00 m'),
        ),
        findsOneWidget,
      );
      expect(find.text('Desglose'), findsNothing);
      await _tocar(t, find.text('Volver a las medidas'));
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(PantallaResultado), findsNothing);
      expect(find.text('Medidas y materiales'), findsOneWidget);
      expect(r.router.state.uri.path, endsWith('/${r.opcion}'));
      await _cerrar(t);
    },
  );

  group('accesibilidad y diseño', () {
    for (final brillo in [Brightness.light, Brightness.dark]) {
      for (final escala in [1.3, 2.0]) {
        testWidgets(
          'las pestañas en 360x640, letra al ${(escala * 100).round()} %, '
          '${brillo.name}: sin desbordes y con las guías',
          (t) async {
            final semantica = t.ensureSemantics();
            final db = await baseConDorados();
            await _abrir(
              t,
              db,
              _datosDeDorado('porton_3000x2200'),
              tamano: const Size(360, 640),
              escala: escala,
              brillo: brillo,
            );

            Future<void> revisar(String donde) async {
              await t.pump(const Duration(milliseconds: 400));
              expect(t.takeException(), isNull, reason: 'desborde en $donde');
              await expectLater(t, meetsGuideline(androidTapTargetGuideline));
              await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
              await expectLater(t, meetsGuideline(textContrastGuideline));
            }

            await revisar('desglose');
            await _irA(t, abajo: true);
            await revisar('desglose, abajo');
            await _irA(t, abajo: false);
            await _tocar(t, find.text('Mano de obra'));
            await revisar('origen');
            await _tocar(t, find.text('Cerrar'));
            await _tocar(t, find.text('Armado'));
            await revisar('armado');
            await _irA(t, abajo: true);
            await revisar('armado, abajo');
            await _irA(t, abajo: false);
            await _tocar(t, find.text('Materiales'));
            await revisar('materiales');
            await _irA(t, abajo: true);
            await revisar('materiales, abajo');
            await _irA(t, abajo: false);
            await _tocar(t, find.text('Cortes'));
            await revisar('cortes');
            await _irA(t, abajo: true);
            await revisar('cortes, abajo');
            semantica.dispose();
            await _cerrar(t);
          },
        );
      }
    }

    testWidgets('ningún texto usa jerga ni claves', (t) async {
      final db = await baseConDorados();
      await _abrir(t, db, _datosDeDorado('porton_3000x2200'));
      final prohibidas = RegExp(
        r'receta|concepto|auxiliar|par[aá]metro|\bnull\b|[a-z]+_[a-z_]+|kg_acero',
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

      revisar('desglose');
      await _tocar(t, find.text('Mano de obra'));
      revisar('origen');
      await _tocar(t, find.text('Cerrar'));
      await _tocar(t, find.text('Armado'));
      revisar('armado');
      await _tocar(t, find.text('Materiales'));
      revisar('materiales');
      await _tocar(t, find.text('Cortes'));
      revisar('cortes');
      await _cerrar(t);
    });
  });

  testWidgets(
    'la frase del trabajo usa la unidad de Ajustes y, sin ella, pulgadas',
    (t) async {
      final db = await baseConDorados();
      await _abrir(t, db, _datosDeDorado('reja_1200x1000'), unidad: null);
      final pulgadas = anchoPorAlto(1200, 1000, unidad: UnidadMedida.pulgadas);
      expect(pulgadas, contains('"'));
      expect(
        find.textContaining('Reja de ventana de $pulgadas'),
        findsOneWidget,
      );
      await _cerrar(t);
    },
  );

  testWidgets('la frase del trabajo sigue la unidad elegida', (t) async {
    final db = await baseConDorados();
    await _abrir(t, db, _datosDeDorado('reja_1200x1000'));
    final metros = anchoPorAlto(1200, 1000, unidad: UnidadMedida.metros);
    expect(find.textContaining('Reja de ventana de $metros'), findsOneWidget);
    await _cerrar(t);
  });

  group('acciones del resultado', () {
    String ruta(_Resultado r) => r.router.state.uri.path;

    testWidgets('Guardar cotización guarda lo último y lleva al detalle', (
      t,
    ) async {
      final db = await baseConDorados();
      final r = await _abrir(t, db, _datosDeDorado('reja_1200x1000'));
      // Un cambio y, enseguida, Guardar: no debe perderse.
      await _tocar(t, find.text('Cambiar'));
      await _tocar(t, _otraForma);
      await _tocar(t, find.text('Guardar cotización'));
      await t.pump(const Duration(seconds: 1));
      expect(ruta(r), '/proyectos/${r.proyecto}');
      expect(find.text('Detalle ${r.proyecto}'), findsOneWidget);
      final guardada = await RepositorioProyectos(db).opcion(r.opcion);
      expect(guardada!.datos.recetaClave, isNot('despiece'));
      expect(guardada.datos.totalCentavos, isNotNull);
      await _cerrar(t);
    });

    testWidgets('si no se pudo guardar avisa y se queda', (t) async {
      final db = await baseConDorados();
      final r = await _abrir(t, db, _datosDeDorado('reja_1200x1000'));
      // El trabajo desaparece: el guardado ya no puede completarse.
      await db.delete(db.opciones).go();
      await _tocar(t, find.text('Cambiar'));
      await _tocar(t, _otraForma);
      await _tocar(t, find.text('Guardar cotización'));
      await t.pump(const Duration(seconds: 1));
      expect(find.textContaining('No se pudo guardar'), findsOneWidget);
      expect(ruta(r), isNot('/proyectos/${r.proyecto}'));
      expect(find.byType(PantallaResultado), findsOneWidget);
      await _tocar(t, find.text('Entendido'));
      await _cerrar(t);
    });

    testWidgets('Agregar otra opción deja dos opciones y abre la nueva', (
      t,
    ) async {
      final db = await baseConDorados();
      final r = await _abrir(t, db, _datosDeDorado('reja_1200x1000'));
      await _tocar(t, find.text('Agregar otra opción'));
      await t.pump(const Duration(seconds: 1));
      final opciones = await RepositorioProyectos(db).opciones(r.proyecto);
      expect(opciones, hasLength(2));
      final nueva = opciones.firstWhere((o) => o.id != r.opcion);
      expect(ruta(r), '/presupuesto/${r.proyecto}/opcion/${nueva.id}');
      expect(find.byType(PantallaResultado), findsNothing);
      expect(find.text('Medidas y materiales'), findsOneWidget);
      await _cerrar(t);
    });

    testWidgets('en solo lectura dice «Ver el trabajo» y solo navega', (
      t,
    ) async {
      final db = await baseConDorados();
      final r = await _abrir(
        t,
        db,
        _datosDeDorado('reja_1200x1000'),
        estados: [EstadoTrabajo.enviado],
      );
      expect(find.text('Guardar cotización'), findsNothing);
      expect(find.text('Cambiar'), findsNothing);
      await _tocar(t, find.text('Ver el trabajo'));
      await t.pump(const Duration(seconds: 1));
      expect(ruta(r), '/proyectos/${r.proyecto}');
      await _cerrar(t);
    });

    testWidgets('en un trabajo cerrado no se puede agregar otra opción', (
      t,
    ) async {
      final db = await baseConDorados();
      await _abrir(
        t,
        db,
        _datosDeDorado('reja_1200x1000'),
        estados: [EstadoTrabajo.enviado, EstadoTrabajo.rechazado],
      );
      expect(find.text('Ver el trabajo'), findsOneWidget);
      expect(find.text('Agregar otra opción'), findsNothing);
      await _cerrar(t);
    });
  });

  group('origen de una línea fija o agregada', () {
    LineaEvaluada linea(OrigenLinea origen) => LineaEvaluada(
      clave: 'x',
      nombre: 'Flete',
      categoria: Categoria.extra,
      centavos: 12000,
      aplica: true,
      origen: origen,
      visibleCliente: true,
    );

    test('dice que se fijó o se agregó a mano', () {
      final n = NombresDeCalculo();
      expect(
        origenDeLinea(linea(OrigenLinea.fijo), n).explicacion,
        'Fijado a mano',
      );
      expect(
        origenDeLinea(linea(OrigenLinea.extra), n).explicacion,
        'Agregado a mano',
      );
      expect(origenDeLinea(linea(OrigenLinea.fijo), n).resultado, r'$120.00');
    });
  });
}
