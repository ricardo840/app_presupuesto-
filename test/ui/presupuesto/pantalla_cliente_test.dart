import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linforge/app/claves.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/ui/estilo.dart';
import 'package:linforge/ui/montaje/pantalla_montaje.dart';
import 'package:linforge/ui/montaje/rutas_montaje.dart';
import 'package:linforge/ui/presupuesto/pantalla_cliente.dart';
import 'package:linforge/ui/presupuesto/pantalla_resultado.dart';
import 'package:linforge/ui/presupuesto/rutas_presupuesto.dart';
import 'package:linforge/ui/proyectos/pantalla_detalle_proyecto.dart';

import '../../app/capacidades/dobles.dart';
import '../proyectos/ayudas_proyectos.dart';
import '../soporte_ui.dart';
import 'soporte_presupuesto.dart';

/// Llamadas de `SystemChrome.setEnabledSystemUIMode` que recibe el sistema.
final List<String> _modos = [];

Future<GoRouter> _abrir(
  WidgetTester t,
  Banco b,
  int proyecto, {
  int? opcion,
  Carpetas? carpetas,
}) async {
  configurarPantalla(t, tamano: const Size(400, 800));
  _modos.clear();
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemChrome.setEnabledSystemUIMode') {
        _modos.add(call.arguments as String);
      }
      return null;
    },
  );
  addTearDown(
    () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  final router = GoRouter(
    navigatorKey: claveRaiz,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('Base')),
      ...rutasPresupuesto,
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        baseProvider.overrideWithValue(b.db),
        relojProvider.overrideWithValue(() => ahoraDePrueba),
        if (carpetas != null)
          carpetasProvider.overrideWith((ref) async => carpetas),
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
  await t.pump();
  unawaited(
    router.push<void>(RutasPresupuesto.cliente(proyecto, opcion: opcion)),
  );
  await esperarHasta(t, find.byType(PantallaCliente));
  await esperarHasta(t, find.text('Salir'));
  // Que termine de entrar la página antes de tocarla.
  await t.pumpAndSettle();
  return router;
}

void main() {
  late Banco b;

  setUp(() async => b = Banco(await baseConDorados()));
  tearDown(() => b.db.close());

  testWidgets('muestra total, plano y título, y nada interno', (t) async {
    final y = await b.trabajo('Reja');
    await _abrir(t, b, y.id);

    expect(find.text(totalRejaDorada), findsOneWidget);
    expect(find.byKey(const Key('plano_cliente')), findsOneWidget);
    expect(find.textContaining('Reja de ventana'), findsWidgets);
    expect(find.text('EJEMPLO'), findsOneWidget);
    expect(find.text('Materiales'), findsOneWidget);
    for (final interno in [
      'Utilidad',
      'Costo',
      'Consumibles',
      'Cortes',
      'Armado',
      'Despiece',
      'Lista de compra',
      'Ajustar',
      'Guardar',
    ]) {
      expect(find.textContaining(interno), findsNothing, reason: interno);
    }
    // Entró en pantalla completa.
    expect(_modos, contains('SystemUiMode.immersiveSticky'));
  });

  testWidgets('con una foto de montaje se ve la foto y el selector pasa al '
      'plano', (t) async {
    final y = await b.trabajo('Reja');
    final o = (await b.repo.opciones(y.id)).single;
    final temporal = Directory.systemTemp.createTempSync('linforge_cliente_');
    addTearDown(() {
      try {
        temporal.deleteSync(recursive: true);
      } on FileSystemException {
        // Un temporal que no se borra no invalida la prueba.
      }
    });
    File('${temporal.path}/m1.png').writeAsBytesSync(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
      ),
    );
    await b.repo.agregarFoto(
      y.id,
      tipo: TipoFoto.montaje,
      ruta: 'm1.png',
      opcionId: o.id,
    );
    await _abrir(
      t,
      b,
      y.id,
      carpetas: Carpetas(fotos: temporal, respaldos: temporal),
    );

    expect(find.byKey(const Key('montaje_cliente')), findsOneWidget);
    expect(find.byKey(const Key('plano_cliente')), findsNothing);
    expect(find.text('Foto'), findsOneWidget);

    await t.tap(find.text('Plano'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('montaje_cliente')), findsNothing);
    expect(find.byKey(const Key('plano_cliente')), findsOneWidget);
  });

  testWidgets('sin montaje no hay selector de foto', (t) async {
    final y = await b.trabajo('Reja');
    await _abrir(t, b, y.id);
    expect(find.byKey(const Key('montaje_cliente')), findsNothing);
    expect(find.text('Foto'), findsNothing);
  });

  testWidgets('tocar Salir avisa y no sale; mantener presionado sí', (t) async {
    final y = await b.trabajo('Reja');
    await _abrir(t, b, y.id);

    await t.tap(find.text('Salir'));
    await t.pump();
    expect(find.text('Mantén presionado para salir'), findsOneWidget);
    expect(find.byType(PantallaCliente), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
    expect(find.text('Mantén presionado para salir'), findsNothing);

    await t.longPress(find.text('Salir'));
    await t.pumpAndSettle();
    expect(find.byType(PantallaCliente), findsNothing);
    expect(find.text('Base'), findsOneWidget);
    expect(_modos.last, 'SystemUiMode.edgeToEdge');
  });

  testWidgets('el botón atrás no saca y muestra el aviso', (t) async {
    final y = await b.trabajo('Reja');
    await _abrir(t, b, y.id);

    await t.binding.handlePopRoute();
    await t.pump();
    expect(find.byType(PantallaCliente), findsOneWidget);
    expect(find.text('Mantén presionado para salir'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('con dos opciones se desliza de una a otra', (t) async {
    final y = await b.trabajo('Reja', opciones: ['Sencilla', 'Reforzada']);
    await _abrir(t, b, y.id);

    expect(find.textContaining('Opción 1 de 2'), findsOneWidget);
    await t.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await t.pumpAndSettle();
    expect(find.textContaining('Opción 2 de 2 · Reforzada'), findsOneWidget);
  });

  testWidgets('con ?opcion abre en esa opción', (t) async {
    final y = await b.trabajo('Reja', opciones: ['Sencilla', 'Reforzada']);
    final segunda = (await b.repo.opciones(y.id)).last;
    await _abrir(t, b, y.id, opcion: segunda.id);
    expect(find.textContaining('Opción 2 de 2 · Reforzada'), findsOneWidget);
  });

  testWidgets('el detalle del proyecto ofrece Enseñar al cliente', (t) async {
    final y = await b.trabajo('Reja');
    configurarPantalla(t, tamano: const Size(400, 2400));
    final router = GoRouter(
      navigatorKey: claveRaiz,
      initialLocation: '/detalle',
      routes: [
        GoRoute(
          path: '/detalle',
          builder: (_, _) => PantallaDetalleProyecto(id: y.id),
        ),
        ...rutasPresupuesto,
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          baseProvider.overrideWithValue(b.db),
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
    await esperarHasta(t, find.text('Enseñar al cliente'));
    expect(find.byType(PantallaResultado), findsNothing);
  });

  testWidgets('el resultado ofrece Enseñar al cliente y lo abre', (t) async {
    final y = await b.trabajo('Reja');
    final o = (await b.repo.opciones(y.id)).single;
    configurarPantalla(t, tamano: const Size(400, 3000));
    final router = GoRouter(
      navigatorKey: claveRaiz,
      initialLocation: RutasPresupuesto.resultado(y.id, o.id),
      routes: rutasPresupuesto,
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          baseProvider.overrideWithValue(b.db),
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
    await esperarHasta(t, find.text('Enseñar al cliente'));
    await t.tap(find.text('Enseñar al cliente'));
    await esperarHasta(t, find.byType(PantallaCliente));
    await esperarHasta(t, find.text('Salir'));
    expect(
      find.descendant(
        of: find.byType(PantallaCliente),
        matching: find.text(totalRejaDorada),
      ),
      findsOneWidget,
    );
  });

  testWidgets('el resultado ofrece Montar en la foto y lo abre', (t) async {
    final y = await b.trabajo('Reja');
    final o = (await b.repo.opciones(y.id)).single;
    configurarPantalla(t, tamano: const Size(400, 3000));
    final router = GoRouter(
      navigatorKey: claveRaiz,
      initialLocation: RutasPresupuesto.resultado(y.id, o.id),
      routes: [...rutasPresupuesto, ...rutasMontaje],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          baseProvider.overrideWithValue(b.db),
          relojProvider.overrideWithValue(() => ahoraDePrueba),
          selectorDeFotosProvider.overrideWithValue(SelectorDeFotosDoble()),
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
    await esperarHasta(t, find.text('Montar en la foto'));
    await t.tap(find.text('Montar en la foto'));
    await esperarHasta(t, find.byType(PantallaMontaje));
    expect(find.text('Elegir de la galería'), findsOneWidget);
  });
}
