/// Ayudantes para probar la interfaz: la app completa con base en memoria,
/// reloj fijo y recursos leídos del disco antes de montar, y un montador de
/// componentes sueltos.
library;

import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/app.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/respaldo/servicio_respaldo.dart';
import 'package:linforge/datos/semillas.dart';
import 'package:linforge/ui/estilo.dart';
import 'package:linforge/ui/navegacion/andamio_pestanas.dart';

/// Instante fijo de las pruebas de interfaz.
final DateTime ahoraDePrueba = DateTime.utc(2026, 12, 14, 18);

const List<String> _archivosSemilla = [
  'catalogo',
  'calibres',
  'parametros',
  'recetas',
  'iniciales',
];

/// Los archivos de semillas, leídos de forma síncrona.
Map<String, String> leerSemillasDelDisco() => {
  for (final n in _archivosSemilla)
    'assets/semillas/$n.json': File('assets/semillas/$n.json')
        .readAsStringSync(),
};

/// Lector de recursos con lo que ya está en memoria.
LectorDeRecursos lectorDeMemoria(Map<String, String> recursos) =>
    (ruta) async => recursos[ruta] ?? (throw StateError('falta $ruta'));

/// Base vacía en memoria que cierra sus flujos de inmediato (sin
/// temporizadores pendientes al terminar la prueba).
BaseDatos baseEnMemoria() => BaseDatos(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Lo que `montarApp` armó, para que la prueba lo consulte.
class EntornoApp {
  EntornoApp({
    required this.base,
    required this.respaldo,
    required this.carpetas,
  });

  final BaseDatos base;
  final ServicioRespaldo respaldo;
  final Carpetas carpetas;
}

/// Fija tamaño, letra y brillo del "teléfono" de la prueba y lo restaura.
void configurarPantalla(
  WidgetTester tester, {
  Size tamano = const Size(360, 640),
  double escalaLetra = 1.0,
  Brightness brillo = Brightness.light,
}) {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = escalaLetra;
  tester.platformDispatcher.platformBrightnessTestValue = brillo;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.platformDispatcher.clearPlatformBrightnessTestValue();
  });
}

/// Monta la app completa y espera a que termine el arranque.
///
/// [recursos] sustituye lo leído de `assets/semillas`; [crearRespaldo]
/// permite pasar un servicio propio (por ejemplo, uno que cuenta llamadas).
Future<EntornoApp> montarApp(
  WidgetTester tester, {
  Size tamano = const Size(360, 640),
  double escalaLetra = 1.0,
  Brightness brillo = Brightness.light,
  Map<String, String>? recursos,
  LectorDeRecursos? lector,
  BaseDatos? base,
  ServicioRespaldo Function(BaseDatos base, Carpetas carpetas)? crearRespaldo,
  bool esperarArranque = true,
  List<Override> overrides = const [],
}) async {
  configurarPantalla(
    tester,
    tamano: tamano,
    escalaLetra: escalaLetra,
    brillo: brillo,
  );
  final db = base ?? baseEnMemoria();
  final temporal = Directory.systemTemp.createTempSync('linforge_ui_');
  // Las carpetas no existen: el respaldo solo comprueba, sin hacer E/S real.
  final carpetas = Carpetas(
    fotos: Directory('${temporal.path}/fotos'),
    respaldos: Directory('${temporal.path}/respaldos'),
  );
  final respaldo =
      crearRespaldo?.call(db, carpetas) ??
      ServicioRespaldo(
        base: db,
        carpetaFotos: carpetas.fotos,
        carpetaRespaldos: carpetas.respaldos,
        versionApp: '1.0.0',
        ahora: () => ahoraDePrueba,
      );
  final lectorFinal =
      lector ?? lectorDeMemoria(recursos ?? leerSemillasDelDisco());

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await db.close();
    try {
      temporal.deleteSync(recursive: true);
    } on FileSystemException {
      // Un temporal que no se puede borrar no invalida la prueba.
    }
  });

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        baseProvider.overrideWithValue(db),
        relojProvider.overrideWithValue(() => ahoraDePrueba),
        carpetasProvider.overrideWith((ref) async => carpetas),
        lectorRecursosProvider.overrideWithValue(lectorFinal),
        respaldoProvider.overrideWith((ref) async => respaldo),
        ...overrides,
      ],
      child: const LinForgeApp(),
    ),
  );
  if (esperarArranque) await esperarHasta(tester, find.byType(AndamioPestanas));
  return EntornoApp(base: db, respaldo: respaldo, carpetas: carpetas);
}

/// Avanza el reloj de la prueba hasta que [buscado] aparezca.
Future<void> esperarHasta(WidgetTester tester, Finder buscado) async {
  for (var i = 0; i < 200; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (buscado.evaluate().isNotEmpty) {
      await tester.pump(const Duration(milliseconds: 50));
      return;
    }
  }
  fail('No apareció $buscado a tiempo');
}

/// Toca una pestaña de la barra inferior por su nombre.
Future<void> tocarPestana(WidgetTester tester, String nombre) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CupertinoTabBar),
      matching: find.text(nombre),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

/// Monta un componente suelto con el tema de la app.
Future<void> montarComponente(
  WidgetTester tester,
  Widget hijo, {
  Size tamano = const Size(360, 640),
  double escalaLetra = 1.0,
  Brightness brillo = Brightness.light,
}) async {
  configurarPantalla(
    tester,
    tamano: tamano,
    escalaLetra: escalaLetra,
    brillo: brillo,
  );
  await tester.pumpWidget(
    CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: Estilo.tema(null),
      localizationsDelegates: GlobalCupertinoLocalizations.delegates,
      supportedLocales: const [Locale('es', 'MX')],
      locale: const Locale('es', 'MX'),
      home: Builder(
        builder: (context) => CupertinoPageScaffold(
          backgroundColor: Paleta.de(context).fondo,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: hijo,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
