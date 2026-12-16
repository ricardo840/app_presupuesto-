import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linforge/app/claves.dart';
import 'package:linforge/app/capacidades/selector_de_fotos.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/ui/estilo.dart';
import 'package:linforge/ui/montaje/pantalla_montaje.dart';
import 'package:linforge/ui/montaje/rutas_montaje.dart';
import 'package:linforge/ui/textos.dart';

import '../../app/capacidades/dobles.dart';
import '../../soporte/fixtures.dart';
import '../presupuesto/soporte_presupuesto.dart';
import '../soporte_ui.dart';

Future<Uint8List> _fotoDePrueba() async {
  final g = ui.PictureRecorder();
  ui.Canvas(g).drawRect(
    const ui.Rect.fromLTWH(0, 0, 400, 300),
    ui.Paint()..color = const ui.Color(0xFFCCCCCC),
  );
  final img = await g.endRecording().toImage(400, 300);
  final datos = (await img.toByteData(format: ui.ImageByteFormat.png))!;
  img.dispose();
  return datos.buffer.asUint8List();
}

typedef _Entorno = ({
  BaseDatos db,
  int proyecto,
  int opcion,
  SelectorDeFotosDoble selector,
  Directory fotos,
});

Future<_Entorno> _abrir(
  WidgetTester t, {
  bool selectorDisponible = true,
}) async {
  final db = await baseConDorados();
  final entrada = cargarDorado('reja_1200x1000')['entrada']! as Map;
  final repo = RepositorioProyectos(db, ahora: () => ahoraDePrueba);
  final p = await repo.crear(
    titulo: 'Reja',
    tipo: TipoRegistro.trabajo,
    opcion: DatosOpcion(
      nombre: 'Reja',
      plantilla: entrada['plantilla']! as String,
      parametros: (entrada['parametros']! as Map).cast<String, Object?>(),
      datosTrabajo: (entrada['datos_trabajo']! as Map).cast<String, Object?>(),
      ajustes: const Ajustes(),
      recetaClave: 'despiece',
      recetaVersion: 1,
    ),
  );
  final o = (await repo.opciones(p.id)).first;
  final selector = SelectorDeFotosDoble(
    disponible: selectorDisponible,
    foto: await t.runAsync(_fotoDePrueba),
  );
  final temporal = Directory.systemTemp.createTempSync('linforge_montaje_');
  final carpetas = Carpetas(
    fotos: Directory('${temporal.path}/fotos'),
    respaldos: Directory('${temporal.path}/respaldos'),
  );
  configurarPantalla(t, tamano: const Size(400, 900));
  final router = GoRouter(
    navigatorKey: claveRaiz,
    initialLocation: '/inicio',
    routes: [
      GoRoute(path: '/inicio', builder: (_, _) => const Text('Inicio')),
      ...rutasMontaje,
    ],
  );
  addTearDown(() async {
    await t.pumpWidget(const SizedBox.shrink());
    router.dispose();
    await db.close();
    try {
      temporal.deleteSync(recursive: true);
    } on FileSystemException {
      // Un temporal que no se borra no invalida la prueba.
    }
  });
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        baseProvider.overrideWithValue(db),
        relojProvider.overrideWithValue(() => ahoraDePrueba),
        carpetasProvider.overrideWith((ref) async => carpetas),
        selectorDeFotosProvider.overrideWithValue(selector),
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
  unawaitedPush(router.push<void>(RutasMontaje.montaje(p.id, o.id)));
  await esperarHasta(t, find.byType(PantallaMontaje));
  // Que termine la transición de la página: se mide la posición de los puntos.
  await t.pump(const Duration(seconds: 1));
  return (
    db: db,
    proyecto: p.id,
    opcion: o.id,
    selector: selector,
    fotos: carpetas.fotos,
  );
}

void unawaitedPush(Future<void> f) {}

/// Espera, con tiempo real, a que termine lo que usa decodificación o
/// archivos, y deja que la pantalla se repinte.
Future<void> _esperarReal(WidgetTester t, [int ms = 400]) async {
  await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
  await t.pump(const Duration(milliseconds: 100));
}

Future<void> _elegirGaleria(WidgetTester t) async {
  await esperarHasta(t, find.text('Elegir de la galería'));
  await t.tap(find.text('Elegir de la galería'));
  await _esperarReal(t);
  expect(find.byKey(const Key('punto_0')), findsOneWidget);
}

/// Arrastra un punto sin perder el desplazamiento que se come el umbral del
/// gesto: primero lo saca de su sitio y luego lo lleva al destino exacto.
Future<void> _llevar(WidgetTester t, int i, Offset destino) async {
  final f = find.byKey(Key('punto_$i'));
  final g = await t.startGesture(t.getCenter(f));
  await g.moveBy(const Offset(0, 45));
  await t.pump();
  await g.moveBy(destino - t.getCenter(f));
  await t.pump();
  await g.up();
  await t.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('elegir de la galería, mover un punto y guardar el montaje', (
    t,
  ) async {
    final e = await _abrir(t);
    // Al abrir pregunta de dónde sale la foto.
    expect(find.text('¿De dónde sale la foto del lugar?'), findsOneWidget);
    expect(find.text('Tomar foto'), findsOneWidget);
    await _elegirGaleria(t);
    expect(e.selector.pedidos, [OrigenFoto.galeria]);
    expect(find.text('Imagen ilustrativa'), findsOneWidget);
    expect(
      t
          .widget<BotonPrincipal>(find.byKey(const Key('montaje_guardar')))
          .alTocar,
      isNotNull,
    );

    final a = t.getCenter(find.byKey(const Key('punto_0')));
    await _llevar(t, 0, a + const Offset(30, 10));
    expect(
      t.getCenter(find.byKey(const Key('punto_0'))).dx,
      closeTo(a.dx + 30, 1),
    );

    await t.tap(find.text('Negro'));
    await t.pump();

    await t.tap(find.byKey(const Key('montaje_guardar')));
    await t.pump();
    final repo = RepositorioProyectos(e.db, ahora: () => ahoraDePrueba);
    var fotos = <Foto>[];
    for (var i = 0; i < 20 && fotos.isEmpty; i++) {
      await _esperarReal(t, 200);
      fotos = (await t.runAsync(() => repo.fotos(e.proyecto)))!;
    }
    expect(fotos, hasLength(1));
    final foto = fotos.single;
    expect(foto.tipo, TipoFoto.montaje);
    expect(foto.opcionId, e.opcion);
    final puntos = foto.datos!['puntos']! as List;
    expect(puntos, hasLength(4));
    for (final q in puntos) {
      expect((q as List).length, 2);
    }
    // El punto de arriba a la izquierda se movió a la derecha del de abajo.
    expect((puntos[0] as List)[0], greaterThan((puntos[3] as List)[0] as num));
    expect(foto.datos!['acabado'], 'negro');
    expect(foto.datos!['opacidad'], isA<num>());
    expect(File('${e.fotos.path}/${foto.ruta}').existsSync(), isTrue);

    // Vuelve atrás y avisa.
    await _esperarReal(t, 200);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Montaje guardado'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(PantallaMontaje), findsNothing);
  });

  testWidgets('con tres puntos en línea no se muestra el dibujo ni se guarda', (
    t,
  ) async {
    final e = await _abrir(t);
    await _elegirGaleria(t);
    // El punto de arriba a la izquierda baja a la línea de abajo.
    final abajo = t.getCenter(find.byKey(const Key('punto_3')));
    await _llevar(t, 0, Offset(abajo.dx - 40, abajo.dy));

    expect(find.text(mensajeDeCodigo('puntos_invalidos')), findsOneWidget);
    expect(
      t
          .widget<BotonPrincipal>(find.byKey(const Key('montaje_guardar')))
          .alTocar,
      isNull,
    );
    await t.tap(find.byKey(const Key('montaje_guardar')), warnIfMissed: false);
    await _esperarReal(t);
    final fotos = await t.runAsync(
      () => RepositorioProyectos(
        e.db,
        ahora: () => ahoraDePrueba,
      ).fotos(e.proyecto),
    );
    expect(fotos, isEmpty);
  });

  testWidgets('sin selector de fotos avisa y no ofrece los botones', (t) async {
    await _abrir(t, selectorDisponible: false);
    await esperarHasta(t, find.textContaining('no se puede tomar ni elegir'));
    expect(find.text('Tomar foto'), findsNothing);
  });

  testWidgets('si la persona cancela, sigue la pregunta', (t) async {
    final e = await _abrir(t);
    e.selector.foto = null;
    await esperarHasta(t, find.text('Elegir de la galería'));
    await t.tap(find.text('Elegir de la galería'));
    await _esperarReal(t);
    expect(find.byKey(const Key('punto_0')), findsNothing);
    expect(find.text('Tomar foto'), findsOneWidget);
  });
}
