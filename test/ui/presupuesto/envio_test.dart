import 'dart:io';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linforge/app/capacidades/compartidor.dart';
import 'package:linforge/app/claves.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/ui/estilo.dart';
import 'package:linforge/ui/presupuesto/pantalla_resultado.dart';
import 'package:linforge/ui/presupuesto/proveedores_presupuesto.dart';
import 'package:linforge/ui/presupuesto/proveedores_resultado.dart';
import 'package:linforge/ui/presupuesto/rutas_presupuesto.dart';
import 'package:linforge/visual/pdf/datos_pdf.dart';

import '../../app/capacidades/dobles.dart';
import '../proyectos/ayudas_proyectos.dart';
import '../soporte_ui.dart';
import 'soporte_presupuesto.dart';

ByteData _fuente(String n) =>
    ByteData.sublistView(File('assets/fuentes/$n').readAsBytesSync());

/// Deja correr la entrada y salida real (archivos) y los relojes de la
/// prueba hasta que se cumpla [listo].
Future<void> _esperar(WidgetTester t, bool Function() listo) async {
  for (var i = 0; i < 200; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await t.pump(const Duration(milliseconds: 50));
    if (listo()) return;
  }
  fail('No ocurrió a tiempo');
}

Future<Directory> _abrir(
  WidgetTester t,
  Banco b,
  Proyecto y,
  CompartidorDoble compartidor,
) async {
  final temporal = Directory.systemTemp.createTempSync('linforge_envio_');
  addTearDown(() {
    try {
      temporal.deleteSync(recursive: true);
    } on FileSystemException {
      // Un temporal que no se borra no invalida la prueba.
    }
  });
  final o = (await b.repo.opciones(y.id)).first;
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
        compartidorProvider.overrideWithValue(compartidor),
        carpetaTemporalProvider.overrideWith((ref) async => temporal),
        fuentesPdfProvider.overrideWith(
          (ref) async => FuentesPdf(
            normal: _fuente('Roboto-Regular.ttf'),
            negrita: _fuente('Roboto-Bold.ttf'),
          ),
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
  await esperarHasta(t, find.text('Enviar al cliente'));
  return temporal;
}

void main() {
  late Banco b;

  setUp(() async => b = Banco(await baseConDorados()));
  tearDown(() => b.db.close());

  testWidgets('PDF para el cliente se comparte con el folio en el nombre', (
    t,
  ) async {
    final y = await b.trabajo('Reja');
    final c = CompartidorDoble();
    await _abrir(t, b, y, c);

    await t.tap(find.text('Enviar al cliente'));
    await t.pumpAndSettle();
    expect(find.text('PDF con hoja del taller'), findsOneWidget);
    expect(find.text('Imagen para WhatsApp'), findsOneWidget);
    await t.tap(find.text('PDF para el cliente'));
    await _esperar(t, () => c.compartidos.isNotEmpty);

    final archivo = c.compartidos.single;
    expect(archivo.path.endsWith('Presupuesto ${y.folio}.pdf'), isTrue);
    expect(String.fromCharCodes(archivo.readAsBytesSync().take(4)), '%PDF');
    // Es un borrador: pregunta si se marca como enviado.
    await _esperar(
      t,
      () => find.text('¿Lo marcas como enviado?').evaluate().isNotEmpty,
    );
    await t.tap(find.text('Todavía no'));
    await t.pumpAndSettle();
  });

  testWidgets('marcar como enviado congela el trabajo y deja solo lectura', (
    t,
  ) async {
    final y = await b.trabajo('Reja');
    final c = CompartidorDoble();
    await _abrir(t, b, y, c);

    await t.tap(find.text('Enviar al cliente'));
    await t.pumpAndSettle();
    await t.tap(find.text('PDF para el cliente'));
    await _esperar(
      t,
      () => find.text('Marcar como enviado').evaluate().isNotEmpty,
    );
    expect(
      find.text('El precio ya no cambiará aunque suban los materiales.'),
      findsOneWidget,
    );
    await t.tap(find.text('Marcar como enviado'));
    await _esperar(t, () => find.text('Ver el trabajo').evaluate().isNotEmpty);

    expect((await b.repo.porId(y.id))!.estado, EstadoTrabajo.enviado);
    expect((await b.repo.opciones(y.id)).single.congelada, isTrue);
    expect(find.text('Ajustar'), findsNothing);
    // El formulario de abajo comparte el controlador: tampoco deja editar.
    final resultado = find.byType(PantallaResultado);
    final args = t.widget<PantallaResultado>(resultado).args;
    final contenedor = ProviderScope.containerOf(t.element(resultado));
    expect(
      contenedor.read(controladorEdicionProvider(args)).soloLectura,
      isTrue,
    );
  });

  testWidgets('Todavía no deja el trabajo en borrador', (t) async {
    final y = await b.trabajo('Reja');
    await _abrir(t, b, y, CompartidorDoble());

    await t.tap(find.text('Enviar al cliente'));
    await t.pumpAndSettle();
    await t.tap(find.text('Imagen para WhatsApp'));
    await _esperar(t, () => find.text('Todavía no').evaluate().isNotEmpty);
    await t.tap(find.text('Todavía no'));
    await t.pumpAndSettle();

    expect((await b.repo.porId(y.id))!.estado, EstadoTrabajo.borrador);
    expect((await b.repo.opciones(y.id)).single.congelada, isFalse);
  });

  testWidgets('la imagen se comparte como PNG', (t) async {
    final y = await b.trabajo('Reja');
    final c = CompartidorDoble();
    await _abrir(t, b, y, c);

    await t.tap(find.text('Enviar al cliente'));
    await t.pumpAndSettle();
    await t.tap(find.text('Imagen para WhatsApp'));
    await _esperar(t, () => c.compartidos.isNotEmpty);
    final archivo = c.compartidos.single;
    expect(archivo.path.endsWith('Presupuesto ${y.folio}.png'), isTrue);
    expect(archivo.readAsBytesSync().sublist(1, 4), 'PNG'.codeUnits);
    await _esperar(t, () => find.text('Todavía no').evaluate().isNotEmpty);
    await t.tap(find.text('Todavía no'));
    await t.pumpAndSettle();
  });

  testWidgets('PDF con hoja del taller no pregunta', (t) async {
    final y = await b.trabajo('Reja');
    final c = CompartidorDoble();
    await _abrir(t, b, y, c);

    await t.tap(find.text('Enviar al cliente'));
    await t.pumpAndSettle();
    await t.tap(find.text('PDF con hoja del taller'));
    await _esperar(t, () => c.compartidos.isNotEmpty);
    await t.pump(const Duration(milliseconds: 300));

    expect(find.text('¿Lo marcas como enviado?'), findsNothing);
    expect((await b.repo.porId(y.id))!.estado, EstadoTrabajo.borrador);
  });

  testWidgets('sin hoja de compartir avisa y no abre nada', (t) async {
    final y = await b.trabajo('Reja');
    final c = CompartidorDoble(disponible: false);
    await _abrir(t, b, y, c);

    await t.tap(find.text('Enviar al cliente'));
    await t.pumpAndSettle();
    expect(
      find.text('Este teléfono no puede abrir la hoja de compartir.'),
      findsOneWidget,
    );
    expect(find.text('PDF para el cliente'), findsNothing);
    expect(c.compartidos, isEmpty);
  });

  testWidgets('si compartir falla avisa y no pregunta', (t) async {
    final y = await b.trabajo('Reja');
    final c = CompartidorDoble(falla: true);
    await _abrir(t, b, y, c);

    await t.tap(find.text('Enviar al cliente'));
    await t.pumpAndSettle();
    await t.tap(find.text('PDF para el cliente'));
    await _esperar(
      t,
      () => find
          .textContaining('No se pudo armar o compartir')
          .evaluate()
          .isNotEmpty,
    );
    expect(find.text('¿Lo marcas como enviado?'), findsNothing);
  });
}
