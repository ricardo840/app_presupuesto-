/// Ayudas de las pruebas del catálogo.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/ui/estilo.dart';

import '../soporte_ui.dart';

/// Teléfono alto: los formularios largos no dejan campos sin construir.
const Size telefonoAlto = Size(400, 2400);

Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Monta la app y abre la pestaña Catálogo.
Future<EntornoApp> abrirCatalogo(
  WidgetTester tester, {
  Size tamano = telefonoAlto,
  double escalaLetra = 1.0,
  Brightness brillo = Brightness.light,
}) async {
  final env = await montarApp(
    tester,
    tamano: tamano,
    escalaLetra: escalaLetra,
    brillo: brillo,
  );
  await tocarPestana(tester, 'Catálogo');
  await asentar(tester);
  return env;
}

RepositorioCatalogo repoDe(EntornoApp env) =>
    RepositorioCatalogo(env.base, ahora: () => ahoraDePrueba);

Future<ArticuloGuardado> materialDe(EntornoApp env, String clave) async =>
    (await repoDe(env).porClave(clave))!;

/// Campo de texto que lleva la [etiqueta] encima.
Finder campoDe(String etiqueta) => find.descendant(
  of: find
      .ancestor(of: find.text(etiqueta), matching: find.byType(Column))
      .first,
  matching: find.byType(CupertinoTextField),
);

Future<void> escribirEn(
  WidgetTester tester,
  String etiqueta,
  String texto,
) async {
  await tester.ensureVisible(campoDe(etiqueta));
  await tester.enterText(campoDe(etiqueta), texto);
  await tester.pump();
}

Future<void> tocarTexto(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto).first);
  await tester.tap(find.text(texto).first);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 300));
}

/// Abre el selector de calibres y elige uno.
Future<void> elegirCalibre(WidgetTester tester, int calibre) async {
  await tocarTexto(tester, 'Sin elegir');
  await tester.tap(find.textContaining('Calibre $calibre (').last);
  await asentar(tester);
}

/// Todos los textos visibles de la pantalla.
List<String> textosVisibles(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(find.byType(Text)))
    t.data ?? t.textSpan?.toPlainText() ?? '',
];

/// Monta una pantalla suelta (sin router) con los proveedores cambiados.
Future<void> montarSuelta(
  WidgetTester tester,
  Widget pantalla, {
  List<Override> overrides = const [],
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
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        relojProvider.overrideWithValue(() => ahoraDePrueba),
        ...overrides,
      ],
      child: CupertinoApp(
        debugShowCheckedModeBanner: false,
        theme: Estilo.tema(null),
        localizationsDelegates: GlobalCupertinoLocalizations.delegates,
        supportedLocales: const [Locale('es', 'MX')],
        locale: const Locale('es', 'MX'),
        home: pantalla,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

BaseDatos baseDe(EntornoApp env) => env.base;

/// La fila de la lista que lleva [nombre].
Finder filaDe(String nombre) =>
    find.ancestor(of: find.text(nombre), matching: find.byType(Row)).first;

/// El botón de cambiar precio de la fila de [nombre].
Finder botonPrecioDe(String nombre) => find.descendant(
  of: filaDe(nombre),
  matching: find.byIcon(CupertinoIcons.money_dollar_circle),
);

/// Busca el material por su nombre (la lista es perezosa) y abre su detalle.
Future<void> abrirDetalleDe(WidgetTester tester, String nombre) async {
  await tester.enterText(
    find.byType(CupertinoTextField).first,
    nombre.toLowerCase(),
  );
  await asentar(tester);
  await tester.tap(find.text(nombre));
  await asentar(tester);
}
