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
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/ui/estilo.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/ui/presupuesto/pantalla_ajustar.dart';
import 'package:linforge/ui/presupuesto/pantalla_resultado.dart';
import 'package:linforge/ui/presupuesto/proveedores_presupuesto.dart';
import 'package:linforge/ui/presupuesto/rutas_presupuesto.dart';

import '../../soporte/fixtures.dart';
import '../soporte_ui.dart';
import 'soporte_presupuesto.dart';

const Map<String, String> _nombres = {
  'tarifa_hora': 'Tarifa por hora',
  'personas': 'Personas trabajando',
  'merma': 'Merma',
  'pct_descuento': 'Descuento',
  'con_iva': 'Agregar IVA',
};

DatosOpcion _datos() {
  final entrada =
      cargarDorado('porton_3000x2200')['entrada']! as Map<String, Object?>;
  return DatosOpcion(
    nombre: 'Portón',
    plantilla: entrada['plantilla']! as String,
    parametros: (entrada['parametros']! as Map).cast<String, Object?>(),
    datosTrabajo: (entrada['datos_trabajo']! as Map).cast<String, Object?>(),
    ajustes: const Ajustes(),
    recetaClave: 'despiece',
    recetaVersion: 1,
  );
}

Map<String, Object?> _caso(String nombre) =>
    (((cargarDorado('porton_3000x2200')['esperado']! as Map)['evaluaciones']!
                as Map)[nombre]!
            as Map)
        .cast<String, Object?>();

int _centavos(Object? pesos) => ((pesos! as num) * 100).round();

typedef _Abierto = ({int proyecto, int opcion});

Future<_Abierto> _crear(
  BaseDatos db, {
  List<EstadoTrabajo> estados = const [],
}) async {
  await RepositorioAjustes(db).guardar(ClaveAjuste.unidades, 'metros');
  final tarifas = RepositorioTarifas(db);
  for (final x in await tarifas.listar()) {
    final nombre = _nombres[x.clave];
    if (nombre != null) await tarifas.editar(x.id, nombre: nombre);
  }
  final repo = RepositorioProyectos(db, ahora: () => ahoraDePrueba);
  final p = await repo.crear(
    titulo: 'Portón',
    tipo: TipoRegistro.trabajo,
    opcion: _datos(),
  );
  for (final e in estados) {
    await repo.cambiarEstado(p.id, e);
  }
  return (proyecto: p.id, opcion: (await repo.opciones(p.id)).first.id);
}

/// Abre el resultado de una opción que ya existe.
Future<void> _montar(
  WidgetTester t,
  BaseDatos db,
  _Abierto a, {
  Size tamano = const Size(360, 3000),
  double escala = 1.0,
  Brightness brillo = Brightness.light,
}) async {
  configurarPantalla(t, tamano: tamano, escalaLetra: escala, brillo: brillo);
  final router = GoRouter(
    navigatorKey: claveRaiz,
    initialLocation: RutasPresupuesto.resultado(a.proyecto, a.opcion),
    routes: rutasPresupuesto,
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
  await esperarHasta(t, find.byType(PantallaResultado));
  await esperarHasta(t, find.byType(BotonPrincipal));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _escribir(WidgetTester t, Finder campo, String texto) async {
  await t.ensureVisible(campo);
  await t.enterText(campo, texto);
  await t.pump(const Duration(milliseconds: 100));
}

Finder _entrada(Type campo, {int cual = 0}) => find
    .descendant(
      of: find.byType(campo),
      matching: find.byType(CupertinoTextField),
    )
    .at(cual);

String _totalAjustar(WidgetTester t) =>
    t.widget<Text>(find.byKey(const Key('total_ajustes'))).data!;

ControladorContenedor _contenedor(WidgetTester t, _Abierto a) =>
    (ProviderScope.containerOf(t.element(find.byType(PantallaAjustar))), a);

typedef ControladorContenedor = (ProviderContainer, _Abierto);

Ajustes _ajustesDe(ControladorContenedor c) => c.$1
    .read(
      controladorEdicionProvider((
        plantilla: null,
        proyecto: c.$2.proyecto,
        opcion: c.$2.opcion,
      )),
    )
    .ajustes;

Future<void> _abrirAjustar(WidgetTester t) async {
  await _tocar(t, find.text('Ajustar'));
  await esperarHasta(t, find.byType(PantallaAjustar));
}

/// Cada línea del dorado que se cobra está en el desglose con su monto.
void _verLineasDelDorado(Map<String, Object?> caso) {
  for (final l in (caso['lineas']! as List).cast<Map<String, Object?>>()) {
    if (l['categoria'] == 'auxiliar' || l['aplica'] != true) continue;
    final nombre = l['nombre']! as String;
    expect(find.text(nombre), findsWidgets, reason: nombre);
    expect(
      find.text(dinero(_centavos(l['valor']))),
      findsWidgets,
      reason: '$nombre ${l['valor']}',
    );
  }
}

Future<void> _elegirOpcion(WidgetTester t, Finder campo, String texto) async {
  await _tocar(t, campo);
  await t.tap(find.text(texto).last);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _cerrar(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 800));
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('descuento e IVA reproducen el caso dorado del portón', (
    t,
  ) async {
    final db = await baseConDorados();
    final a = await _crear(db);
    await _montar(t, db, a);
    final caso = _caso('despiece_iva_descuento');
    final antes = find.text(dinero(_centavos(caso['total']))).evaluate();
    expect(antes, isEmpty);

    await _abrirAjustar(t);
    await _escribir(t, _entrada(CampoNumero), '5');
    await _tocar(t, find.text('Agregar IVA'));
    expect(_totalAjustar(t), dinero(_centavos(caso['total'])));
    expect(
      _ajustesDe(_contenedor(t, a)),
      Ajustes.fromJson((caso['ajustes']! as Map).cast<String, Object?>()),
    );

    await _tocar(t, find.text('Listo'));
    await t.pump(const Duration(milliseconds: 800));
    expect(find.byType(PantallaAjustar), findsNothing);
    expect(find.text(dinero(_centavos(caso['total']))), findsWidgets);
    _verLineasDelDorado(caso);
    expect(t.takeException(), isNull);
    await _cerrar(t);
  });

  testWidgets('fijar la mano de obra y agregar un extra da el caso dorado', (
    t,
  ) async {
    final db = await baseConDorados();
    final a = await _crear(db);
    await _montar(t, db, a);
    final caso = _caso('despiece_ajustes_manuales');

    await _abrirAjustar(t);
    await _elegirOpcion(t, find.text('Sin elegir').last, 'Mano de obra');
    await _escribir(t, _entrada(CampoDinero), '3000');
    await _escribir(t, _entrada(CampoTexto), 'Retiro del porton viejo');
    await _escribir(t, _entrada(CampoDinero, cual: 1), '400');
    await _tocar(t, find.text('Agregar renglón'));

    expect(_totalAjustar(t), dinero(_centavos(caso['total'])));
    final ajustes = _ajustesDe(_contenedor(t, a));
    expect(ajustes.lineasFijas, {'mano_obra': 3000.0});
    expect(ajustes.lineasExtra, hasLength(1));
    expect(ajustes.lineasExtra.first.nombre, 'Retiro del porton viejo');
    expect(ajustes.lineasExtra.first.categoria, 'extra');
    expect(ajustes.lineasExtra.first.valor, 400.0);

    await _tocar(t, find.text('Listo'));
    await t.pump(const Duration(milliseconds: 800));
    expect(find.text(dinero(_centavos(caso['total']))), findsWidgets);
    _verLineasDelDorado(caso);
    // El desglose marca lo fijado y lo agregado.
    await _tocar(t, find.text('Mano de obra').first);
    expect(find.text('Fijado a mano'), findsWidgets);
    await _tocar(t, find.text('Cerrar'));
    await _tocar(t, find.text('Retiro del porton viejo').first);
    expect(find.text('Agregado a mano'), findsWidgets);
    await _tocar(t, find.text('Cerrar'));
    await _cerrar(t);
  });

  testWidgets('volver al valor normal y quitar renglones restaura el total', (
    t,
  ) async {
    final db = await baseConDorados();
    final a = await _crear(db);
    await _montar(t, db, a);
    await _abrirAjustar(t);
    final original = _totalAjustar(t);

    // Una tarifa solo aquí.
    await _elegirOpcion(t, find.text('Sin elegir').first, 'Tarifa por hora');
    expect(find.textContaining('Valor normal: 150'), findsOneWidget);
    await _escribir(t, _entrada(CampoNumero, cual: 1), '300');
    final conTarifa = _totalAjustar(t);
    expect(conTarifa, isNot(original));
    expect(find.text('Cambiadas en este trabajo'), findsOneWidget);
    await _tocar(t, find.text('Volver al valor normal'));
    expect(_totalAjustar(t), original);
    expect(_ajustesDe(_contenedor(t, a)).estaVacio, isTrue);

    // Un renglón fijo.
    await _elegirOpcion(t, find.text('Sin elegir').last, 'Mano de obra');
    await _escribir(t, _entrada(CampoDinero), '3000');
    expect(_totalAjustar(t), isNot(original));
    await _tocar(t, find.text('Quitar'));
    expect(_totalAjustar(t), original);

    // Un extra.
    await _escribir(t, _entrada(CampoTexto), 'Flete');
    await _escribir(t, _entrada(CampoDinero, cual: 1), '250');
    await _tocar(t, find.text('Agregar renglón'));
    expect(_totalAjustar(t), isNot(original));
    await _tocar(t, find.text('Quitar'));
    expect(_totalAjustar(t), original);
    expect(_ajustesDe(_contenedor(t, a)).estaVacio, isTrue);
    await _cerrar(t);
  });

  testWidgets('un monto mal escrito no se aplica y se avisa en el campo', (
    t,
  ) async {
    final db = await baseConDorados();
    final a = await _crear(db);
    await _montar(t, db, a);
    await _abrirAjustar(t);
    final original = _totalAjustar(t);

    await _elegirOpcion(t, find.text('Sin elegir').last, 'Mano de obra');
    await _escribir(t, _entrada(CampoDinero), 'abc');
    expect(find.textContaining('No entiendo esa cantidad'), findsOneWidget);
    expect(_totalAjustar(t), original);
    expect(_ajustesDe(_contenedor(t, a)).estaVacio, isTrue);

    // Un descuento fuera de rango tampoco.
    await _escribir(t, _entrada(CampoNumero), '150');
    expect(find.text('El descuento va de 0 a 100 %.'), findsOneWidget);
    expect(_totalAjustar(t), original);
    expect(_ajustesDe(_contenedor(t, a)).estaVacio, isTrue);

    // Un renglón extra sin monto avisa.
    await _escribir(t, _entrada(CampoTexto), 'Flete');
    await _tocar(t, find.text('Agregar renglón'));
    expect(find.text('Escribe un nombre y un monto.'), findsOneWidget);
    expect(_ajustesDe(_contenedor(t, a)).estaVacio, isTrue);
    await _cerrar(t);
  });

  testWidgets('los ajustes se guardan y siguen al cerrar y abrir', (t) async {
    final db = await baseConDorados();
    final a = await _crear(db);
    await _montar(t, db, a);
    final caso = _caso('despiece_iva_descuento');
    await _abrirAjustar(t);
    await _escribir(t, _entrada(CampoNumero), '5');
    await _tocar(t, find.text('Agregar IVA'));
    await t.pump(const Duration(seconds: 2));

    final guardada = (await RepositorioProyectos(db).opcion(a.opcion))!;
    expect(
      guardada.datos.ajustes,
      Ajustes.fromJson((caso['ajustes']! as Map).cast<String, Object?>()),
    );
    expect(guardada.datos.totalCentavos, _centavos(caso['total']));
    await _cerrar(t);

    await _montar(t, db, a);
    expect(find.text(dinero(_centavos(caso['total']))), findsWidgets);
    await _abrirAjustar(t);
    expect(_totalAjustar(t), dinero(_centavos(caso['total'])));
    expect(find.text('5'), findsOneWidget);
    await _cerrar(t);
  });

  testWidgets('en un trabajo cerrado no hay Ajustar', (t) async {
    final db = await baseConDorados();
    final a = await _crear(db, estados: [EstadoTrabajo.enviado]);
    await _montar(t, db, a);
    expect(find.text('Ver el trabajo'), findsOneWidget);
    expect(find.text('Ajustar'), findsNothing);
    await _cerrar(t);
  });

  group('accesibilidad y diseño', () {
    for (final brillo in [Brightness.light, Brightness.dark]) {
      for (final escala in [1.3, 2.0]) {
        testWidgets(
          '360x640, letra al ${(escala * 100).round()} %, ${brillo.name}: '
          'sin desbordes, sin jerga y con las guías',
          (t) async {
            final semantica = t.ensureSemantics();
            final db = await baseConDorados();
            final a = await _crear(db);
            await _montar(
              t,
              db,
              a,
              tamano: const Size(360, 640),
              escala: escala,
              brillo: brillo,
            );
            await _abrirAjustar(t);

            Future<void> revisar(String donde) async {
              await t.pump(const Duration(milliseconds: 400));
              expect(t.takeException(), isNull, reason: 'desborde en $donde');
              await expectLater(t, meetsGuideline(androidTapTargetGuideline));
              await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
              await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
              await expectLater(t, meetsGuideline(textContrastGuideline));
              for (final jerga in [
                'pct_descuento',
                'con_iva',
                'receta',
                'parámetro',
                'parametro',
              ]) {
                expect(find.textContaining(jerga), findsNothing, reason: jerga);
              }
            }

            await revisar('arriba');
            final lista = find.descendant(
              of: find.byType(PantallaAjustar),
              matching: find.byType(Scrollable),
            );
            final estado = t.state<ScrollableState>(lista.first);
            for (var i = 0; i < 6; i++) {
              estado.position.jumpTo(
                (estado.position.pixels + 400).clamp(
                  0,
                  estado.position.maxScrollExtent,
                ),
              );
              await t.pump(const Duration(milliseconds: 100));
              await revisar('desplazado $i');
            }
            semantica.dispose();
            await _cerrar(t);
          },
        );
      }
    }
  });
}
