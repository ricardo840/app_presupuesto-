import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/ui/cobro/pantalla_cobro.dart';
import 'package:linforge/ui/cobro/pantalla_datos.dart';
import 'package:linforge/ui/cobro/pantalla_tarifas.dart';
import 'package:linforge/ui/cobro/proveedores_cobro.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/ui/estilo.dart';

import '../soporte_ui.dart';

// --- ayudas ------------------------------------------------------------

Future<void> asentar(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Finder _scroll() => find
    .descendant(
      of: find.byWidgetPredicate((w) => w is ListView || w is CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

/// Desplaza la lista hasta que [f] se pueda tocar.
Future<void> hacerVisible(WidgetTester t, Finder f) async {
  for (var i = 0; i < 40 && f.hitTestable().evaluate().isEmpty; i++) {
    await t.drag(_scroll(), const Offset(0, -150));
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tocarFinder(WidgetTester t, Finder f) async {
  await hacerVisible(t, f);
  await t.tap(f.hitTestable().first);
  await asentar(t);
}

/// Un `Text` con ese texto (no el que alguien escribió en un campo).
Finder textoVisible(String texto) =>
    find.byWidgetPredicate((w) => w is Text && w.data == texto);

Future<void> tocarTexto(WidgetTester t, String texto) =>
    tocarFinder(t, textoVisible(texto));

Finder _campoTexto(Key k) => find.descendant(
  of: find.byKey(k),
  matching: find.byType(CupertinoTextField),
);

Future<void> escribir(WidgetTester t, Key k, String texto) async {
  final f = _campoTexto(k);
  await hacerVisible(t, f);
  await t.enterText(f, texto);
  await t.pump(const Duration(milliseconds: 100));
}

Finder _boton(String etiqueta) =>
    find.byWidgetPredicate((w) => w is BotonIcono && w.etiqueta == etiqueta);

Future<void> atras(WidgetTester t) async {
  await t.tap(find.byKey(const Key('atras')));
  await asentar(t);
}

Future<void> buscar(WidgetTester t, String q) async {
  // El buscador queda arriba, pero con letra grande el aviso lo empuja.
  final caja = find.byType(CupertinoTextField);
  for (var i = 0; i < 20 && caja.hitTestable().evaluate().isEmpty; i++) {
    await t.drag(_scroll(), Offset(0, i < 10 ? -150 : 300));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.enterText(caja.hitTestable().first, q);
  await asentar(t);
}

Future<T> enBase<T>(WidgetTester t, Future<T> Function() f) async =>
    (await t.runAsync(f)) as T;

Future<Tarifa> tarifaDe(WidgetTester t, EntornoApp e, String clave) async =>
    (await enBase(
      t,
      () => RepositorioTarifas(e.base).listar(),
    )).firstWhere((x) => x.clave == clave);

Future<int> cuantasTarifas(WidgetTester t, EntornoApp e) async =>
    (await enBase(t, () => RepositorioTarifas(e.base).listar())).length;

Future<List<CampoTrabajo>> camposDe(WidgetTester t, EntornoApp e) =>
    enBase(t, () => RepositorioCampos(e.base).listar());

Future<EntornoApp> abrirCobro(
  WidgetTester t, {
  double escala = 1.0,
  Brightness brillo = Brightness.light,
}) async {
  final e = await montarApp(t, escalaLetra: escala, brillo: brillo);
  await tocarPestana(t, 'Cobro');
  await asentar(t);
  return e;
}

Future<void> abrirTarifas(WidgetTester t) => tocarTexto(t, 'Tarifas');

Future<void> abrirDatos(WidgetTester t) => tocarTexto(t, 'Datos del trabajo');

Future<void> editarTarifa(WidgetTester t, String nombre, String valor) async {
  await buscar(t, nombre);
  await tocarTexto(t, nombre);
  await escribir(t, const Key('campo_valor'), valor);
  await tocarTexto(t, 'Guardar');
}

Future<void> nuevaTarifa(
  WidgetTester t, {
  required String nombre,
  String? tipo,
  String? unidad,
  String? valor,
  String? sino,
}) async {
  await tocarFinder(t, _boton('Agregar tarifa'));
  await escribir(t, const Key('campo_nombre'), nombre);
  if (tipo != null) await tocarTexto(t, tipo);
  if (unidad != null) await escribir(t, const Key('campo_unidad'), unidad);
  if (valor != null) await escribir(t, const Key('campo_valor'), valor);
  if (sino != null) {
    await tocarFinder(
      t,
      find.descendant(
        of: find.byKey(const Key('campo_valor')),
        matching: find.text(sino),
      ),
    );
  }
}

Future<void> nuevoDato(
  WidgetTester t, {
  required String nombre,
  String? tipo,
}) async {
  await tocarFinder(t, _boton('Agregar dato'));
  await escribir(t, const Key('campo_nombre'), nombre);
  if (tipo != null) await tocarTexto(t, tipo);
}

Future<void> agregarOpcion(WidgetTester t) => tocarTexto(t, 'Agregar opción');

Finder _chipInicial(String texto) => find.descendant(
  of: find.byKey(const Key('campo_valor_inicial')),
  matching: find.text(texto),
);

const String _repetido = 'Ya tienes algo con ese nombre. Usa otro.';
const String _reservado = 'Ese nombre ya lo usa la app por dentro. Usa otro.';

// --- pruebas -----------------------------------------------------------

void main() {
  group('pantalla principal de cobro', () {
    testWidgets('lista las formas con su uso y da acceso a tarifas y datos', (
      t,
    ) async {
      await abrirCobro(t);
      expect(find.text('4 formas de cobrar'), findsOneWidget);
      expect(find.text('Despiece detallado'), findsOneWidget);
      expect(
        find.text('Se usa en: Portón abatible, Reja de ventana, Trabajo libre'),
        findsOneWidget,
      );
      expect(
        find.text('Aún no se usa en ningún tipo de trabajo'),
        findsNWidgets(3),
      );
      expect(find.text('EJEMPLO'), findsNWidgets(4));
      await hacerVisible(t, find.text('3 datos'));
      expect(find.text('Tarifas'), findsOneWidget);
      expect(find.text('19 tarifas'), findsOneWidget);
    });
  });

  group('lista de tarifas', () {
    testWidgets('valor con su unidad, EJEMPLO, aviso y buscador', (t) async {
      await abrirCobro(t);
      await abrirTarifas(t);
      expect(find.textContaining('tarifas de ejemplo'), findsOneWidget);
      expect(find.byType(Buscador), findsOneWidget);
      expect(find.text('EJEMPLO'), findsWidgets);

      Future<void> ve(String nombre, String valor) async {
        await buscar(t, nombre);
        expect(find.text(nombre), findsWidgets, reason: nombre);
        expect(find.text(valor), findsWidgets, reason: valor);
      }

      await ve('Tarifa por hora', r'$150.00 por hora');
      await ve('Merma', '5 %');
      await ve('Utilidad', '30 %');
      await ve('Minutos por corte', '4 min');
      await ve('Cobrar IVA', 'No');
      await ve('Instalación base', r'$500.00');
      await ve('Factor sobre material', '2.2 veces');
      await ve('Personas trabajando', '1 persona');
      await ve('Traslado por km', r'$12.00 por km');

      await buscar(t, 'zzzz');
      expect(find.text('Ninguna coincide con tu búsqueda.'), findsOneWidget);
    });
  });

  group('editar una tarifa', () {
    testWidgets('cada tipo de unidad se guarda bien y quita EJEMPLO', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await abrirTarifas(t);
      const casos = [
        ('Tarifa por hora', 'tarifa_hora', '200', 200.0),
        ('Merma', 'merma', '7', 0.07),
        ('Minutos por corte', 'min_corte', '5', 5.0),
        ('Personas trabajando', 'personas', '2', 2.0),
        ('Factor sobre material', 'factor_material', '3', 3.0),
        ('Horas de pintura por m²', 'h_m2_pintura', '0.75', 0.75),
        ('Pintura por m²', 'precio_pintura_m2', '1,100.50', 1100.5),
        ('Instalación base', 'instalacion_base', '600', 600.0),
        ('Traslado por km', 'costo_km', '15', 15.0),
      ];
      for (final c in casos) {
        expect((await tarifaDe(t, e, c.$2)).esEjemplo, isTrue);
        await editarTarifa(t, c.$1, c.$3);
        final despues = await tarifaDe(t, e, c.$2);
        expect(despues.valor, c.$4, reason: c.$1);
        expect(despues.esEjemplo, isFalse, reason: c.$1);
      }
      // Tampoco cambia de unidad.
      expect((await tarifaDe(t, e, 'merma')).unidad, 'fraccion');
      expect((await tarifaDe(t, e, 'tarifa_hora')).unidad, r'$/h');
    });

    testWidgets('una tarifa de sí o no se cambia con sus botones', (t) async {
      final e = await abrirCobro(t);
      await abrirTarifas(t);
      await buscar(t, 'Cobrar IVA');
      await tocarTexto(t, 'Cobrar IVA');
      await tocarFinder(
        t,
        find.descendant(
          of: find.byKey(const Key('campo_valor')),
          matching: find.text('Sí'),
        ),
      );
      await tocarTexto(t, 'Guardar');
      expect((await tarifaDe(t, e, 'con_iva')).valor, true);
    });

    testWidgets('la descripción se guarda y un valor vacío avisa', (t) async {
      final e = await abrirCobro(t);
      await abrirTarifas(t);
      await buscar(t, 'Merma');
      await tocarTexto(t, 'Merma');
      await escribir(t, const Key('campo_descripcion'), 'Lo que se pierde');
      await escribir(t, const Key('campo_valor'), '');
      await tocarTexto(t, 'Guardar');
      expect(find.text('Escribe un valor.'), findsOneWidget);
      await escribir(t, const Key('campo_valor'), '6');
      await tocarTexto(t, 'Guardar');
      final m = await tarifaDe(t, e, 'merma');
      expect(m.descripcion, 'Lo que se pierde');
      expect(m.valor, 0.06);
    });

    testWidgets('si la usa una forma de cobrar, dice cuáles', (t) async {
      final e = await abrirCobro(t);
      await abrirTarifas(t);
      await buscar(t, 'Tarifa por hora');
      await tocarTexto(t, 'Tarifa por hora');
      expect(find.text('Se usa en estas formas de cobrar'), findsOneWidget);
      expect(find.text('Despiece detallado'), findsOneWidget);
      await tocarTexto(t, 'Borrar tarifa');
      expect(find.textContaining('Despiece detallado'), findsWidgets);
      expect(find.textContaining('No se puede borrar'), findsOneWidget);
      // Solo se ofrece entender: no hay botón para borrar.
      expect(find.text('Entendido'), findsOneWidget);
      expect(find.text('Borrar'), findsNothing);
      await tocarTexto(t, 'Entendido');
      expect((await tarifaDe(t, e, 'tarifa_hora')).clave, 'tarifa_hora');
    });

    testWidgets('una tarifa que nadie usa se borra tras confirmar', (t) async {
      final e = await abrirCobro(t);
      await enBase(
        t,
        () => RepositorioTarifas(e.base).crear(
          clave: 'flete',
          nombre: 'Flete',
          tipo: TipoTarifa.numero,
          valor: 10.0,
          unidad: r'$',
        ),
      );
      await asentar(t);
      await abrirTarifas(t);
      await buscar(t, 'Flete');
      await tocarTexto(t, 'Flete');
      expect(
        find.text('Ninguna forma de cobrar la usa todavía.'),
        findsOneWidget,
      );
      await tocarTexto(t, 'Borrar tarifa');
      expect(find.textContaining('Esto no se puede deshacer'), findsOneWidget);
      await tocarTexto(t, 'Borrar');
      expect(await cuantasTarifas(t, e), 19);
      expect(find.byType(PantallaTarifas), findsOneWidget);
    });

    testWidgets('salir con cambios pide confirmar', (t) async {
      final e = await abrirCobro(t);
      await abrirTarifas(t);
      await buscar(t, 'Merma');
      await tocarTexto(t, 'Merma');
      await escribir(t, const Key('campo_valor'), '9');
      await atras(t);
      expect(find.text('Hay cambios sin guardar'), findsOneWidget);
      await tocarTexto(t, 'Cancelar');
      expect(find.text('Guardar'), findsOneWidget);
      await atras(t);
      await tocarTexto(t, 'Salir sin guardar');
      expect(find.text('Guardar'), findsNothing);
      expect(find.byType(PantallaTarifas), findsOneWidget);
      expect((await tarifaDe(t, e, 'merma')).valor, 0.05);
    });

    testWidgets('salir sin cambios no pregunta', (t) async {
      await abrirCobro(t);
      await abrirTarifas(t);
      await buscar(t, 'Merma');
      await tocarTexto(t, 'Merma');
      await atras(t);
      expect(find.text('Hay cambios sin guardar'), findsNothing);
      expect(find.byType(PantallaTarifas), findsOneWidget);
    });
  });

  group('agregar una tarifa', () {
    testWidgets('cada tipo de valor se guarda con su unidad', (t) async {
      final e = await abrirCobro(t);
      await abrirTarifas(t);

      await nuevaTarifa(t, nombre: 'Costo del flete', valor: '1,250.50');
      await tocarTexto(t, 'Guardar');
      var x = await tarifaDe(t, e, 'costo_del_flete');
      expect((x.valor, x.unidad, x.tipo), (1250.5, r'$', TipoTarifa.numero));
      expect(x.esEjemplo, isFalse);

      await nuevaTarifa(t, nombre: 'Comisión', tipo: 'Porcentaje', valor: '12');
      await tocarTexto(t, 'Guardar');
      x = await tarifaDe(t, e, 'comision');
      expect((x.valor, x.unidad), (0.12, 'fraccion'));

      await nuevaTarifa(
        t,
        nombre: 'Piezas por lote',
        tipo: 'Número',
        unidad: 'piezas',
        valor: '8',
      );
      await tocarTexto(t, 'Guardar');
      x = await tarifaDe(t, e, 'piezas_por_lote');
      expect((x.valor, x.unidad), (8.0, 'piezas'));

      await nuevaTarifa(t, nombre: 'Pide factura', tipo: 'Sí o no', sino: 'Sí');
      await tocarTexto(t, 'Guardar');
      x = await tarifaDe(t, e, 'pide_factura');
      expect((x.valor, x.unidad, x.tipo), (true, '', TipoTarifa.booleano));

      // Ya se ven en la lista como las diría el herrero.
      await buscar(t, 'Comisión');
      expect(find.text('12 %'), findsOneWidget);
      await buscar(t, 'Piezas por lote');
      expect(find.text('8 piezas'), findsOneWidget);
    });

    testWidgets('nombre repetido, reservado o vacío avisa junto al campo', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await abrirTarifas(t);
      await tocarFinder(t, _boton('Agregar tarifa'));

      await escribir(t, const Key('campo_nombre'), 'Merma');
      expect(find.text(_repetido), findsOneWidget);
      // Un concepto de una forma de cobrar también cuenta.
      await escribir(t, const Key('campo_nombre'), 'Material');
      expect(find.text(_repetido), findsOneWidget);
      await escribir(t, const Key('campo_nombre'), 'Distancia a la obra');
      expect(find.text(_repetido), findsNothing);
      await escribir(t, const Key('campo_nombre'), 'Total');
      expect(find.text(_reservado), findsOneWidget);
      await escribir(t, const Key('campo_nombre'), '');
      await escribir(t, const Key('campo_valor'), '5');
      await tocarTexto(t, 'Guardar');
      expect(find.text('Escribe un nombre.'), findsOneWidget);

      await escribir(t, const Key('campo_nombre'), 'Total');
      await tocarTexto(t, 'Guardar');
      expect(await cuantasTarifas(t, e), 19);
    });

    testWidgets('sin valor no se guarda', (t) async {
      final e = await abrirCobro(t);
      await abrirTarifas(t);
      await nuevaTarifa(t, nombre: 'Algo nuevo');
      await tocarTexto(t, 'Guardar');
      expect(find.text('Escribe un valor.'), findsOneWidget);
      expect(await cuantasTarifas(t, e), 19);
    });
  });

  group('datos del trabajo', () {
    testWidgets('lista los datos y se reordenan con Subir y Bajar', (t) async {
      final e = await abrirCobro(t);
      await abrirDatos(t);
      expect(find.text('Incluye instalación'), findsOneWidget);
      expect(find.text('Sí o no · empieza en Sí'), findsOneWidget);
      expect(find.text('Número · empieza en 0'), findsOneWidget);
      expect(find.text('Sí o no · empieza en No'), findsOneWidget);

      Future<List<String>> orden() async => [
        for (final c in await camposDe(t, e)) c.clave,
      ];
      expect(await orden(), ['con_instalacion', 'distancia_km', 'lleva_motor']);

      await tocarFinder(t, _boton('Bajar Incluye instalación'));
      expect(await orden(), ['distancia_km', 'con_instalacion', 'lleva_motor']);
      await tocarFinder(t, _boton('Subir Lleva motor'));
      expect(await orden(), ['distancia_km', 'lleva_motor', 'con_instalacion']);
    });

    testWidgets('crear un dato de sí o no con su valor inicial', (t) async {
      final e = await abrirCobro(t);
      await abrirDatos(t);
      await nuevoDato(t, nombre: 'Es urgente', tipo: 'Sí o no');
      await tocarFinder(t, _chipInicial('Sí'));
      await tocarTexto(t, 'Guardar');
      final c = (await camposDe(t, e)).last;
      expect(
        (c.clave, c.tipo, c.defecto, c.orden),
        ('es_urgente', TipoCampo.booleano, true, 3),
      );
    });

    testWidgets('crear un dato numérico con la vista previa', (t) async {
      final e = await abrirCobro(t);
      await abrirDatos(t);
      await nuevoDato(t, nombre: 'Pisos', tipo: 'Número');
      expect(find.text('Así se verá la pregunta'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('vista_previa')),
          matching: find.text('Pisos'),
        ),
        findsOneWidget,
      );
      await escribir(t, const Key('campo_valor_inicial'), '2');
      await tocarTexto(t, 'Guardar');
      final c = (await camposDe(t, e)).last;
      expect((c.clave, c.tipo, c.defecto), ('pisos', TipoCampo.numero, 2.0));
    });

    testWidgets('crear un dato de lista con opciones y valor inicial', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await abrirDatos(t);
      await nuevoDato(t, nombre: 'Tamaño', tipo: 'Elegir de una lista');
      await escribir(t, const ValueKey(0), 'Chica');
      await escribir(t, const ValueKey(1), 'Mediana');
      await agregarOpcion(t);
      await escribir(t, const ValueKey(2), 'Grande');
      await tocarFinder(t, _chipInicial('Grande'));
      await tocarTexto(t, 'Guardar');
      final c = (await camposDe(t, e)).last;
      expect(c.clave, 'tamano');
      expect(c.opciones, ['Chica', 'Mediana', 'Grande']);
      expect(c.defecto, 'Grande');
    });

    testWidgets('opciones repetidas, vacías o ninguna avisan', (t) async {
      final e = await abrirCobro(t);
      await abrirDatos(t);
      await nuevoDato(t, nombre: 'Color', tipo: 'Elegir de una lista');

      await tocarTexto(t, 'Guardar');
      expect(find.text('Escribe cada opción o quítala.'), findsOneWidget);

      await escribir(t, const ValueKey(0), 'Negro');
      await escribir(t, const ValueKey(1), 'negro');
      expect(
        find.text('Hay opciones repetidas. Deja solo una.'),
        findsOneWidget,
      );
      await tocarTexto(t, 'Guardar');
      expect((await camposDe(t, e)).length, 3);

      await tocarFinder(t, _boton('Quitar opción 2'));
      await tocarFinder(t, _boton('Quitar opción 1'));
      await tocarTexto(t, 'Guardar');
      expect(find.text('Agrega al menos una opción.'), findsOneWidget);
      expect((await camposDe(t, e)).length, 3);
    });

    testWidgets('nombre repetido o reservado en un dato nuevo', (t) async {
      await abrirCobro(t);
      await abrirDatos(t);
      await tocarFinder(t, _boton('Agregar dato'));
      await escribir(t, const Key('campo_nombre'), 'Tarifa por hora');
      expect(find.text(_repetido), findsOneWidget);
      await escribir(t, const Key('campo_nombre'), 'Lleva motor');
      expect(find.text(_repetido), findsOneWidget);
      await escribir(t, const Key('campo_nombre'), 'Tipo');
      expect(find.text(_reservado), findsOneWidget);
    });

    testWidgets('editar: nombre, valor inicial y opciones', (t) async {
      final e = await abrirCobro(t);
      await enBase(
        t,
        () => RepositorioCampos(e.base).crear(
          clave: 'talla',
          nombre: 'Talla',
          tipo: TipoCampo.opcion,
          opciones: ['A', 'B', 'C'],
          defecto: 'C',
        ),
      );
      await asentar(t);
      await abrirDatos(t);
      expect(find.text('Lista de 3 opciones · empieza en C'), findsOneWidget);
      await tocarTexto(t, 'Talla');
      expect(find.text('El tipo no se puede cambiar.'), findsOneWidget);
      await escribir(t, const Key('campo_nombre'), 'Talla de reja');
      // Quita la opción que era el valor inicial.
      await tocarFinder(t, _boton('Quitar opción 3'));
      await tocarTexto(t, 'Guardar');
      final c = (await camposDe(t, e)).last;
      expect(c.nombre, 'Talla de reja');
      expect(c.opciones, ['A', 'B']);
      expect(c.defecto, 'A');
      expect(c.clave, 'talla');
    });

    testWidgets('editar un número y un sí o no', (t) async {
      final e = await abrirCobro(t);
      await abrirDatos(t);
      await tocarTexto(t, 'Distancia a la obra (km)');
      await escribir(t, const Key('campo_valor_inicial'), '15.5');
      await tocarTexto(t, 'Guardar');
      await tocarTexto(t, 'Lleva motor');
      await tocarFinder(t, _chipInicial('Sí'));
      await tocarTexto(t, 'Guardar');
      final por = {for (final c in await camposDe(t, e)) c.clave: c};
      expect(por['distancia_km']!.defecto, 15.5);
      expect(por['lleva_motor']!.defecto, true);
    });

    testWidgets('lo que usa una forma de cobrar avisa antes de borrarse', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await abrirDatos(t);
      await tocarTexto(t, 'Incluye instalación');
      expect(find.text('Lo usan estas formas de cobrar'), findsOneWidget);
      await tocarTexto(t, 'Borrar dato');
      expect(find.textContaining('Despiece detallado'), findsWidgets);
      expect(find.text('Borrar'), findsNothing);
      await tocarTexto(t, 'Entendido');
      expect((await camposDe(t, e)).length, 3);
    });

    testWidgets('un dato que nadie usa se borra tras confirmar', (t) async {
      final e = await abrirCobro(t);
      await enBase(
        t,
        () =>
            RepositorioCampos(e.base)
                .crear(clave: 'pisos', nombre: 'Pisos', tipo: TipoCampo.numero),
      );
      await asentar(t);
      await abrirDatos(t);
      await tocarTexto(t, 'Pisos');
      await tocarTexto(t, 'Borrar dato');
      await tocarTexto(t, 'Borrar');
      expect((await camposDe(t, e)).length, 3);
      expect(find.byType(PantallaDatos), findsOneWidget);
    });

    testWidgets('salir con cambios pide confirmar', (t) async {
      await abrirCobro(t);
      await abrirDatos(t);
      await tocarFinder(t, _boton('Agregar dato'));
      await escribir(t, const Key('campo_nombre'), 'Algo');
      await atras(t);
      expect(find.text('Hay cambios sin guardar'), findsOneWidget);
      await tocarTexto(t, 'Salir sin guardar');
      expect(find.byType(PantallaDatos), findsOneWidget);
    });
  });

  group('los cuatro estados', () {
    Future<void> montar(
      WidgetTester t,
      Widget pantalla,
      List<Override> overrides,
    ) async {
      configurarPantalla(t);
      await t.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: overrides,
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
      await t.pump(const Duration(milliseconds: 100));
    }

    final alVacio = <Override>[
      tarifasVivasProvider.overrideWith((ref) => Stream.value(<Tarifa>[])),
      camposVivosProvider.overrideWith((ref) => Stream.value(<CampoTrabajo>[])),
      formasVivasProvider.overrideWith(
        (ref) => Stream.value(<RecetaGuardada>[]),
      ),
      tiposPorFormaProvider.overrideWith((ref) async => {}),
    ];
    final alError = <Override>[
      tarifasVivasProvider.overrideWith(
        (ref) => Stream<List<Tarifa>>.error(const ErrorDatos('fila_invalida')),
      ),
      camposVivosProvider.overrideWith(
        (ref) =>
            Stream<List<CampoTrabajo>>.error(const ErrorDatos('fila_invalida')),
      ),
      formasVivasProvider.overrideWith(
        (ref) => Stream<List<RecetaGuardada>>.error(
          const ErrorDatos('fila_invalida'),
        ),
      ),
      tiposPorFormaProvider.overrideWith((ref) async => {}),
    ];
    final alCargar = <Override>[
      tarifasVivasProvider.overrideWith(
        (ref) => StreamController<List<Tarifa>>().stream,
      ),
      camposVivosProvider.overrideWith(
        (ref) => StreamController<List<CampoTrabajo>>().stream,
      ),
      formasVivasProvider.overrideWith(
        (ref) => StreamController<List<RecetaGuardada>>().stream,
      ),
      tiposPorFormaProvider.overrideWith((ref) async => {}),
    ];

    final pantallas = <(String, Widget)>[
      ('tarifas', const PantallaTarifas()),
      ('datos', const PantallaDatos()),
      ('cobro', const PantallaCobro()),
    ];

    for (final p in pantallas) {
      testWidgets('${p.$1}: vacío con texto para empezar', (t) async {
        await montar(t, p.$2, alVacio);
        expect(find.byType(VistaVacia), findsOneWidget);
        if (p.$1 != 'cobro') {
          expect(
            find.text(p.$1 == 'tarifas' ? 'Agregar tarifa' : 'Agregar dato'),
            findsWidgets,
          );
        }
      });

      testWidgets('${p.$1}: error con su mensaje y reintentar', (t) async {
        await montar(t, p.$2, alError);
        expect(find.byType(VistaError), findsOneWidget);
        expect(find.text('Reintentar'), findsOneWidget);
        expect(find.textContaining('registro dañado'), findsOneWidget);
      });

      testWidgets('${p.$1}: cargando', (t) async {
        await montar(t, p.$2, alCargar);
        expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
      });
    }

    testWidgets('con datos: la lista muestra lo que hay', (t) async {
      await montar(t, const PantallaTarifas(), [
        tarifasVivasProvider.overrideWith(
          (ref) => Stream.value([
            const Tarifa(
              id: 1,
              clave: 'a',
              nombre: 'Una tarifa',
              tipo: TipoTarifa.numero,
              valor: 150.0,
              unidad: r'$/h',
            ),
          ]),
        ),
      ]);
      expect(find.text('Una tarifa'), findsOneWidget);
      expect(find.text(r'$150.00 por hora'), findsOneWidget);
      expect(find.byType(Buscador), findsNothing);
    });
  });

  group('accesibilidad y jerga', () {
    Future<void> revisar(WidgetTester t) async {
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
    }

    for (final brillo in [Brightness.light, Brightness.dark]) {
      for (final escala in [1.3, 2.0]) {
        testWidgets(
          'todas las pantallas en 360x640, letra al ${(escala * 100).round()} '
          '%, ${brillo.name}',
          (t) async {
            final semantica = t.ensureSemantics();
            await abrirCobro(t, escala: escala, brillo: brillo);
            await revisar(t);

            await abrirTarifas(t);
            await revisar(t);
            await buscar(t, 'Tarifa por hora');
            await tocarTexto(t, 'Tarifa por hora');
            await revisar(t);
            await atras(t);
            await tocarFinder(t, _boton('Agregar tarifa'));
            await revisar(t);
            await escribir(t, const Key('campo_nombre'), 'Merma');
            await revisar(t);
            await atras(t);
            await tocarTexto(t, 'Salir sin guardar');
            await atras(t);

            await abrirDatos(t);
            await revisar(t);
            await tocarTexto(t, 'Incluye instalación');
            await revisar(t);
            await atras(t);
            await tocarFinder(t, _boton('Agregar dato'));
            await revisar(t);
            await tocarTexto(t, 'Elegir de una lista');
            await escribir(t, const ValueKey(0), 'Negro');
            await revisar(t);
            semantica.dispose();
          },
        );
      }
    }

    testWidgets('ningún texto visible usa jerga ni claves', (t) async {
      await abrirCobro(t);
      final prohibidas = RegExp(
        r'receta|par[aá]metro|campo|fracci[oó]n|\bnull\b|[a-z]+_[a-z_]+|\$/|h/m2',
        caseSensitive: false,
      );
      void mirar(String donde) {
        final textos = [
          for (final w in t.widgetList<Text>(find.byType(Text)))
            w.data ?? w.textSpan?.toPlainText() ?? '',
        ];
        for (final x in textos) {
          expect(prohibidas.hasMatch(x), isFalse, reason: "'$x' en $donde");
        }
      }

      mirar('cobro');
      await abrirTarifas(t);
      mirar('tarifas');
      await buscar(t, 'Tarifa por hora');
      await tocarTexto(t, 'Tarifa por hora');
      mirar('tarifa');
      await atras(t);
      await tocarFinder(t, _boton('Agregar tarifa'));
      await escribir(t, const Key('campo_nombre'), 'Merma');
      mirar('tarifa nueva');
      await escribir(t, const Key('campo_nombre'), 'Total');
      mirar('tarifa nueva reservada');
      await atras(t);
      await tocarTexto(t, 'Salir sin guardar');
      await atras(t);
      await abrirDatos(t);
      mirar('datos');
      await tocarTexto(t, 'Incluye instalación');
      mirar('dato');
      await atras(t);
      await tocarFinder(t, _boton('Agregar dato'));
      await tocarTexto(t, 'Elegir de una lista');
      mirar('dato nuevo');
    });
  });
}
