import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/motor/error_motor.dart';

import '../soporte_base.dart';
import 'soporte_configuracion.dart';

Matcher _errorMotor(String codigo, {String? detalle}) => throwsA(
  isA<ErrorMotor>()
      .having((e) => e.codigo, 'codigo', codigo)
      .having((e) => e.detalle, 'detalle', detalle ?? anything),
);

Matcher _errorDatos(String codigo, {String? detalle}) => throwsA(
  isA<ErrorDatos>()
      .having((e) => e.codigo, 'codigo', codigo)
      .having((e) => e.detalle, 'detalle', detalle ?? anything),
);

void main() {
  late BaseDatos db;
  late RelojFijo reloj;
  late RepositorioTarifas tarifas;
  late RepositorioCampos campos;
  late RepositorioRecetas recetas;

  setUp(() {
    db = abrirEnMemoria();
    reloj = RelojFijo();
    tarifas = RepositorioTarifas(db);
    campos = RepositorioCampos(db);
    recetas = RepositorioRecetas(db, ahora: reloj.reloj);
  });
  tearDown(() => db.close());

  Future<int> tarifa(String clave, {Object valor = 150}) => tarifas.crear(
    clave: clave,
    nombre: 'Tarifa $clave',
    tipo: valor is bool ? TipoTarifa.booleano : TipoTarifa.numero,
    valor: valor,
  );

  Future<int> campo(String clave, {TipoCampo tipo = TipoCampo.numero}) =>
      campos.crear(clave: clave, nombre: 'Campo $clave', tipo: tipo);

  group('tarifas', () {
    test('ida y vuelta: número como double y booleano', () async {
      final a = await tarifas.crear(
        clave: 'tarifa_hora',
        nombre: 'Mano de obra',
        tipo: TipoTarifa.numero,
        valor: 150,
        unidad: r'$/h',
        descripcion: 'Por hora',
        esEjemplo: true,
      );
      await tarifa('con_iva', valor: true);
      final lista = await tarifas.listar();
      expect(
        lista.first,
        Tarifa(
          id: a,
          clave: 'tarifa_hora',
          nombre: 'Mano de obra',
          tipo: TipoTarifa.numero,
          valor: 150.0,
          unidad: r'$/h',
          descripcion: 'Por hora',
          esEjemplo: true,
        ),
      );
      expect(lista.first.valor, isA<double>());
      expect(await tarifas.valores(), {'tarifa_hora': 150.0, 'con_iva': true});
    });

    test('el valor debe corresponder a su tipo', () async {
      Future<int> con(TipoTarifa t, Object v) =>
          tarifas.crear(clave: 'k', nombre: 'k', tipo: t, valor: v);
      await expectLater(
        con(TipoTarifa.numero, 'x'),
        _errorDatos('valor_invalido', detalle: 'k'),
      );
      await expectLater(
        con(TipoTarifa.numero, true),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        con(TipoTarifa.numero, double.nan),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        con(TipoTarifa.numero, double.infinity),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        con(TipoTarifa.booleano, 1),
        _errorDatos('valor_invalido'),
      );
      expect(await tarifas.listar(), isEmpty);
      await con(TipoTarifa.numero, -3.5);
      expect((await tarifas.listar()).single.valor, -3.5);
    });

    test('los nombres malos salen como ErrorMotor', () async {
      Future<int> con(String clave) => tarifas.crear(
        clave: clave,
        nombre: 'n',
        tipo: TipoTarifa.numero,
        valor: 1,
      );
      await expectLater(con('Tarifa Hora'), _errorMotor('clave_invalida'));
      await expectLater(con('1abc'), _errorMotor('clave_invalida'));
      await expectLater(
        con('kg_acero'),
        _errorMotor('nombre_reservado', detalle: 'kg_acero'),
      );
      await expectLater(con('total'), _errorMotor('nombre_reservado'));
      await expectLater(con('x_barrotes'), _errorMotor('nombre_reservado'));
      await expectLater(con('min'), _errorMotor('nombre_reservado'));
      expect(await tarifas.listar(), isEmpty);
    });

    test('repetido contra otra tarifa, un campo o un concepto', () async {
      await tarifa('merma');
      await expectLater(tarifa('merma'), _errorMotor('nombre_duplicado'));
      await campo('distancia_km');
      await expectLater(
        tarifa('distancia_km'),
        _errorMotor('nombre_duplicado'),
      );
      await recetas.guardar(
        receta('r', conceptos: [concepto('material', '10')]),
      );
      await expectLater(tarifa('material'), _errorMotor('nombre_duplicado'));
      await tarifa('otra');
    });

    test(
      'un concepto de receta archivada o de versión vieja no choca',
      () async {
        await recetas.guardar(
          receta('r', conceptos: [concepto('viejo', '10')]),
        );
        await recetas.guardar(
          receta('r', conceptos: [concepto('nuevo', '10')]),
        );
        await tarifa('viejo');
        await expectLater(tarifa('nuevo'), _errorMotor('nombre_duplicado'));
        await recetas.archivar('r', archivada: true);
        await tarifa('nuevo');
      },
    );

    test('editar cambia lo pedido, no la clave y quita es_ejemplo', () async {
      final id = await tarifas.crear(
        clave: 'merma',
        nombre: 'Merma',
        tipo: TipoTarifa.numero,
        valor: 0.05,
        esEjemplo: true,
      );
      await tarifas.editar(id, valor: 0.08, unidad: 'fracción');
      final t = (await tarifas.listar()).single;
      expect(t.valor, 0.08);
      expect(t.unidad, 'fracción');
      expect(t.nombre, 'Merma');
      expect(t.clave, 'merma');
      expect(t.esEjemplo, false);
    });

    test('editar con un valor de otro tipo falla y no cambia nada', () async {
      final id = await tarifa('merma', valor: 0.05);
      await expectLater(
        tarifas.editar(id, valor: true),
        _errorDatos('valor_invalido', detalle: 'merma'),
      );
      expect((await tarifas.listar()).single.valor, 0.05);
      await expectLater(
        tarifas.editar(99, nombre: 'x'),
        _errorDatos('no_encontrado'),
      );
    });

    test('una tarifa que usa una receta vigente no se borra', () async {
      final id = await tarifa('merma');
      await recetas.guardar(
        receta('r1', conceptos: [concepto('material', '100 * (1 + merma)')]),
      );
      await recetas.guardar(
        receta('r2', conceptos: [concepto('mat', '1', condicion: 'merma > 0')]),
      );
      await expectLater(
        tarifas.borrar(id),
        _errorDatos('en_uso', detalle: 'r1,r2'),
      );
      expect(await tarifas.listar(), hasLength(1));
    });

    test('se borra si la receta ya no la usa o está archivada', () async {
      final id = await tarifa('merma');
      await recetas.guardar(
        receta('r1', conceptos: [concepto('material', '100 * merma')]),
      );
      await recetas.guardar(
        receta('r1', conceptos: [concepto('material', '100')]),
      );
      await tarifas.borrar(id);
      expect(await tarifas.listar(), isEmpty);

      final id2 = await tarifa('otra');
      await recetas.guardar(
        receta('r3', conceptos: [concepto('material', '100 * otra')]),
      );
      await recetas.archivar('r3', archivada: true);
      await tarifas.borrar(id2);
      expect(await tarifas.listar(), isEmpty);
    });

    test('observar emite al cambiar', () async {
      final eventos = <List<Tarifa>>[];
      final sub = tarifas.observar().listen(eventos.add);
      await pumpEventQueue();
      await tarifa('merma');
      await pumpEventQueue();
      await sub.cancel();
      expect(eventos.map((e) => e.length), [0, 1]);
      expect(eventos.last.single.clave, 'merma');
    });

    test('filas dañadas dan error con código', () async {
      Future<void> insertar(String tipo, Object? valor) => db
          .into(db.parametros)
          .insert(
            ParametrosCompanion.insert(
              clave: 'k',
              nombre: 'n',
              tipo: tipo,
              valorJson: valor,
              unidad: '',
              descripcion: '',
            ),
          );
      await insertar('texto', 1);
      await expectLater(tarifas.listar(), _errorDatos('documento_invalido'));
      await db.delete(db.parametros).go();
      await insertar('numero', 'abc');
      await expectLater(tarifas.valores(), _errorDatos('documento_invalido'));
      await db.delete(db.parametros).go();
      await insertar('booleano', 1);
      await expectLater(tarifas.listar(), _errorDatos('documento_invalido'));
    });
  });

  group('campos del trabajo', () {
    test('ida y vuelta y orden de creación', () async {
      await campos.crear(
        clave: 'con_instalacion',
        nombre: 'Incluye instalación',
        tipo: TipoCampo.booleano,
        defecto: true,
      );
      final id = await campos.crear(
        clave: 'tipo_puerta',
        nombre: 'Tipo',
        tipo: TipoCampo.opcion,
        opciones: ['sencilla', 'doble'],
        defecto: 'doble',
      );
      await campos.crear(
        clave: 'distancia_km',
        nombre: 'Km',
        tipo: TipoCampo.numero,
        defecto: 12,
      );
      final lista = await campos.listar();
      expect(lista.map((c) => c.clave), [
        'con_instalacion',
        'tipo_puerta',
        'distancia_km',
      ]);
      expect(lista.map((c) => c.orden), [0, 1, 2]);
      expect(
        lista[1],
        CampoTrabajo(
          id: id,
          clave: 'tipo_puerta',
          nombre: 'Tipo',
          tipo: TipoCampo.opcion,
          opciones: ['sencilla', 'doble'],
          defecto: 'doble',
          orden: 1,
        ),
      );
      expect(lista[2].defecto, 12.0);
    });

    test('un campo sin defecto vale 0, falso o su primera opción', () async {
      await campo('a_num');
      await campo('b_bool', tipo: TipoCampo.booleano);
      await campos.crear(
        clave: 'c_op',
        nombre: 'c',
        tipo: TipoCampo.opcion,
        opciones: ['uno', 'dos'],
      );
      expect(await campos.valoresIniciales(), {
        'a_num': 0.0,
        'b_bool': false,
        'c_op': 'uno',
      });
      final c = await campos.listar();
      expect(c[0].valorInicial, 0.0);
      expect(c[2].defecto, isNull);
    });

    test('el defecto debe corresponder al tipo y a las opciones', () async {
      Future<int> con(
        TipoCampo t, {
        List<String> op = const [],
        Object? defecto,
      }) => campos.crear(
        clave: 'k',
        nombre: 'k',
        tipo: t,
        opciones: op,
        defecto: defecto,
      );
      await expectLater(
        con(TipoCampo.numero, defecto: 'x'),
        _errorDatos('valor_invalido', detalle: 'k'),
      );
      await expectLater(
        con(TipoCampo.numero, defecto: double.nan),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        con(TipoCampo.booleano, defecto: 0),
        _errorDatos('valor_invalido'),
      );
      await expectLater(con(TipoCampo.opcion), _errorDatos('valor_invalido'));
      await expectLater(
        con(TipoCampo.opcion, op: ['a', 'a']),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        con(TipoCampo.opcion, op: ['a', ' ']),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        con(TipoCampo.opcion, op: ['a', 'b'], defecto: 'c'),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        con(TipoCampo.opcion, op: ['a', 'b'], defecto: 1),
        _errorDatos('valor_invalido'),
      );
      expect(await campos.listar(), isEmpty);
      await con(TipoCampo.opcion, op: ['a', 'b'], defecto: 'b');
      expect((await campos.listar()).single.defecto, 'b');
    });

    test('los nombres siguen las mismas reglas que las tarifas', () async {
      await expectLater(campo('Mala Clave'), _errorMotor('clave_invalida'));
      await expectLater(campo('tipo'), _errorMotor('nombre_reservado'));
      await expectLater(campo('area_m2'), _errorMotor('nombre_reservado'));
      await tarifa('merma');
      await expectLater(campo('merma'), _errorMotor('nombre_duplicado'));
      await campo('km');
      await expectLater(campo('km'), _errorMotor('nombre_duplicado'));
      await recetas.guardar(
        receta('r', conceptos: [concepto('instalar', '5')]),
      );
      await expectLater(campo('instalar'), _errorMotor('nombre_duplicado'));
    });

    test('editar cambia nombre, opciones y defecto', () async {
      final id = await campos.crear(
        clave: 'tipo_puerta',
        nombre: 'Tipo',
        tipo: TipoCampo.opcion,
        opciones: ['a', 'b'],
        defecto: 'a',
      );
      await campos.editar(
        id,
        nombre: 'Tipo de puerta',
        opciones: ['a', 'b', 'c'],
        defecto: 'c',
      );
      var c = (await campos.listar()).single;
      expect(c.nombre, 'Tipo de puerta');
      expect(c.opciones, ['a', 'b', 'c']);
      expect(c.defecto, 'c');
      await campos.editar(id, sinDefecto: true);
      c = (await campos.listar()).single;
      expect(c.defecto, isNull);
      expect(c.valorInicial, 'a');
    });

    test('editar las opciones no puede dejar el defecto fuera', () async {
      final id = await campos.crear(
        clave: 'tipo_puerta',
        nombre: 'Tipo',
        tipo: TipoCampo.opcion,
        opciones: ['a', 'b'],
        defecto: 'a',
      );
      await expectLater(
        campos.editar(id, opciones: ['b', 'c']),
        _errorDatos('valor_invalido', detalle: 'tipo_puerta'),
      );
      expect((await campos.listar()).single.opciones, ['a', 'b']);
      await expectLater(
        campos.editar(99, nombre: 'x'),
        _errorDatos('no_encontrado'),
      );
    });

    test('un campo que usa la receta vigente no se borra', () async {
      final id = await campo('distancia_km');
      await recetas.guardar(
        receta('viaje', conceptos: [concepto('flete', 'distancia_km * 5')]),
      );
      await expectLater(
        campos.borrar(id),
        _errorDatos('en_uso', detalle: 'viaje'),
      );
      await recetas.guardar(
        receta('viaje', conceptos: [concepto('flete', '5')]),
      );
      await campos.borrar(id);
      expect(await campos.listar(), isEmpty);
    });

    test('reordenar y comprobar los ids', () async {
      final a = await campo('a');
      final b = await campo('b');
      final c = await campo('c');
      await campos.reordenar([c, a, b]);
      expect((await campos.listar()).map((x) => x.clave), ['c', 'a', 'b']);
      expect((await campos.valoresIniciales()).keys, ['c', 'a', 'b']);
      await expectLater(
        campos.reordenar([a, b]),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        campos.reordenar([a, a, b]),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        campos.reordenar([a, b, 99]),
        _errorDatos('valor_invalido'),
      );
      expect((await campos.listar()).map((x) => x.clave), ['c', 'a', 'b']);
      final d = await campo('d');
      expect((await campos.listar()).last.id, d);
    });

    test('observar emite al cambiar', () async {
      final eventos = <List<CampoTrabajo>>[];
      final sub = campos.observar().listen(eventos.add);
      await pumpEventQueue();
      await campo('a');
      await pumpEventQueue();
      await sub.cancel();
      expect(eventos.map((e) => e.length), [0, 1]);
    });

    test('filas dañadas dan error con código', () async {
      Future<void> insertar({
        String tipo = 'opcion',
        Object? opciones,
        Object? defecto,
      }) => db
          .into(db.camposTrabajo)
          .insert(
            CamposTrabajoCompanion.insert(
              clave: 'k',
              nombre: 'n',
              tipo: tipo,
              opcionesJson: Value(opciones),
              defectoJson: Value(defecto),
            ),
          );
      Future<void> limpiar() => db.delete(db.camposTrabajo).go();
      await insertar(tipo: 'color');
      await expectLater(campos.listar(), _errorDatos('documento_invalido'));
      await limpiar();
      await insertar(opciones: 5);
      await expectLater(campos.listar(), _errorDatos('documento_invalido'));
      await limpiar();
      await insertar(opciones: ['a', 'b'], defecto: 'z');
      await expectLater(campos.listar(), _errorDatos('documento_invalido'));
      await limpiar();
      await insertar(opciones: []);
      await expectLater(
        campos.valoresIniciales(),
        _errorDatos('documento_invalido'),
      );
      await limpiar();
      await insertar(tipo: 'numero', defecto: 'x');
      await expectLater(campos.listar(), _errorDatos('documento_invalido'));
    });
  });

  group('recetas', () {
    test('guardar crea la versión 1 y editar la siguiente', () async {
      final v1 = await recetas.guardar(receta('r'), esEjemplo: true);
      expect(v1.receta.version, 1);
      expect(v1.esEjemplo, true);
      expect(v1.archivada, false);
      expect(v1.creadaEn, reloj.instante);
      reloj.adelantar();
      final v2 = await recetas.guardar(
        receta('r', conceptos: [concepto('material', '200')]),
      );
      expect(v2.receta.version, 2);
      expect(v2.id, isNot(v1.id));
      expect(v2.esEjemplo, false);
      expect(v2.creadaEn, reloj.instante);
      expect((await recetas.versiones('r')).map((x) => x.receta.version), [
        2,
        1,
      ]);
      expect(await recetas.vigente('r'), v2);
      expect(await recetas.version('r', 1), v1);
      expect(await recetas.version('r', 7), isNull);
      expect(await recetas.vigente('nada'), isNull);
    });

    test('guardar ignora la versión que trae la receta', () async {
      final a = await recetas.guardar(receta('r', version: 9));
      expect(a.receta.version, 1);
      final b = await recetas.guardar(
        receta('r', version: 1, conceptos: [concepto('material', '7')]),
      );
      expect(b.receta.version, 2);
    });

    test('una receta igual a la última no crea otra versión', () async {
      final a = await recetas.guardar(receta('r'));
      final b = await recetas.guardar(receta('r', version: 5));
      expect(b, a);
      expect(await recetas.versiones('r'), hasLength(1));
      final c = await recetas.guardar(receta('r', nombre: 'Otro nombre'));
      expect(c.receta.version, 2);
      final d = await recetas.guardar(
        receta('r', descripcion: 'x', nombre: 'Otro nombre'),
      );
      expect(d.receta.version, 3);
    });

    test('volver a una versión anterior crea una nueva', () async {
      await recetas.guardar(receta('r'));
      await recetas.guardar(
        receta('r', conceptos: [concepto('material', '2')]),
      );
      final c = await recetas.guardar(receta('r'));
      expect(c.receta.version, 3);
    });

    test('el documento de cada versión se conserva', () async {
      await recetas.guardar(receta('r'));
      await recetas.guardar(
        receta('r', conceptos: [concepto('material', '200')]),
      );
      expect(
        (await recetas.version('r', 1))!.receta.conceptos.single.formula,
        '100',
      );
      expect(
        (await recetas.version('r', 2))!.receta.conceptos.single.formula,
        '200',
      );
    });

    test('se valida con las tarifas y campos vigentes', () async {
      await expectLater(
        recetas.guardar(
          receta('r', conceptos: [concepto('material', 'merma * 2')]),
        ),
        _errorMotor('variable_desconocida', detalle: 'merma'),
      );
      await tarifa('merma');
      await recetas.guardar(
        receta('r', conceptos: [concepto('material', 'merma * 2')]),
      );
      await campo('km');
      await recetas.guardar(receta('r2', conceptos: [concepto('flete', 'km')]));
      // Un concepto no puede llamarse como una tarifa ni como un campo.
      await expectLater(
        recetas.guardar(receta('r3', conceptos: [concepto('merma', '1')])),
        _errorMotor('nombre_duplicado'),
      );
      await expectLater(
        recetas.guardar(receta('r3', conceptos: [concepto('km', '1')])),
        _errorMotor('nombre_duplicado'),
      );
      await expectLater(
        recetas.guardar(receta('r3', conceptos: [concepto('kg_acero', '1')])),
        _errorMotor('nombre_reservado'),
      );
      await expectLater(
        recetas.guardar(receta('r3', conceptos: [concepto('Mal Nombre', '1')])),
        _errorMotor('clave_invalida'),
      );
      await expectLater(
        recetas.guardar(receta('r3', conceptos: [concepto('a', '1 +')])),
        _errorMotor('sintaxis'),
      );
      expect(await recetas.vigente('r3'), isNull);
    });

    test('la clave de la receta debe ser válida', () async {
      await expectLater(
        recetas.guardar(receta('Mala Clave')),
        _errorMotor('clave_invalida'),
      );
    });

    test('listar trae la última versión de cada clave, por nombre', () async {
      await recetas.guardar(receta('b', nombre: 'Zeta'));
      await recetas.guardar(receta('a', nombre: 'alfa'));
      await recetas.guardar(receta('a', nombre: 'alfa 2'));
      await recetas.guardar(receta('c', nombre: 'Beta'));
      final lista = await recetas.listar();
      expect(lista.map((r) => r.receta.clave), ['a', 'c', 'b']);
      expect(lista.first.receta.version, 2);
    });

    test('archivar afecta a todas las versiones y se puede deshacer', () async {
      await recetas.guardar(receta('r'));
      await recetas.guardar(
        receta('r', conceptos: [concepto('material', '2')]),
      );
      await recetas.guardar(receta('s'));
      await recetas.archivar('r', archivada: true);
      expect((await recetas.versiones('r')).every((v) => v.archivada), true);
      expect((await recetas.listar()).map((r) => r.receta.clave), ['s']);
      expect(await recetas.listar(incluirArchivadas: true), hasLength(2));
      expect((await recetas.vigente('r'))!.archivada, true);
      await recetas.archivar('r', archivada: false);
      expect(await recetas.listar(), hasLength(2));
      await expectLater(
        recetas.archivar('nada', archivada: true),
        _errorDatos('no_encontrado'),
      );
    });

    test('una versión nueva de una receta archivada sigue archivada', () async {
      await recetas.guardar(receta('r'));
      await recetas.archivar('r', archivada: true);
      final v2 = await recetas.guardar(
        receta('r', conceptos: [concepto('material', '2')]),
      );
      expect(v2.archivada, true);
    });

    test('no se archiva una receta asignada a una plantilla', () async {
      await recetas.guardar(receta('r'));
      await recetas.asignar('reja_ventana', 'r');
      await recetas.asignar('porton_abatible', 'r');
      await expectLater(
        recetas.archivar('r', archivada: true),
        _errorDatos('en_uso', detalle: 'porton_abatible,reja_ventana'),
      );
      expect((await recetas.vigente('r'))!.archivada, false);
      await recetas.guardar(receta('s'));
      await recetas.asignar('reja_ventana', 's');
      await recetas.asignar('porton_abatible', 's');
      await recetas.archivar('r', archivada: true);
      expect((await recetas.vigente('r'))!.archivada, true);
    });

    test('asignar, reasignar y leer la receta de una plantilla', () async {
      await recetas.guardar(receta('r', nombre: 'Uno'));
      await recetas.guardar(receta('s', nombre: 'Dos'));
      expect(await recetas.paraPlantilla('reja_ventana'), isNull);
      await recetas.asignar('reja_ventana', 'r');
      await recetas.asignar('porton_abatible', 's');
      expect(await recetas.asignaciones(), {
        'reja_ventana': 'r',
        'porton_abatible': 's',
      });
      await recetas.asignar('reja_ventana', 's');
      expect((await recetas.paraPlantilla('reja_ventana'))!.receta.clave, 's');
      // Siempre la versión vigente.
      await recetas.guardar(
        receta('s', nombre: 'Dos', conceptos: [concepto('material', '9')]),
      );
      expect((await recetas.paraPlantilla('reja_ventana'))!.receta.version, 2);
    });

    test('asignar una receta inexistente o archivada se rechaza', () async {
      await expectLater(
        recetas.asignar('reja_ventana', 'nada'),
        _errorDatos('no_encontrado'),
      );
      await recetas.guardar(receta('r'));
      await recetas.archivar('r', archivada: true);
      await expectLater(
        recetas.asignar('reja_ventana', 'r'),
        _errorDatos('valor_invalido'),
      );
      expect(await recetas.asignaciones(), isEmpty);
    });

    test('observar emite al cambiar', () async {
      final eventos = <List<RecetaGuardada>>[];
      final sub = recetas.observar().listen(eventos.add);
      await pumpEventQueue();
      await recetas.guardar(receta('r'));
      await pumpEventQueue();
      await recetas.guardar(
        receta('r', conceptos: [concepto('material', '2')]),
      );
      await pumpEventQueue();
      await sub.cancel();
      expect(eventos.map((e) => e.length), [0, 1, 1]);
      expect(eventos.last.single.receta.version, 2);
    });

    test('filas dañadas dan error con código', () async {
      Future<void> insertar(String documento) => db.customStatement(
        'INSERT INTO recetas (clave, version, nombre, documento_json, '
        'es_ejemplo, archivada, creada_en) '
        "VALUES ('mala', 1, 'Mala', ?, 0, 0, '2026-11-13T18:00:00.000Z')",
        [documento],
      );
      await insertar('esto no es json');
      await expectLater(
        recetas.vigente('mala'),
        _errorDatos('documento_invalido'),
      );
      await db.delete(db.recetas).go();
      await insertar('{"version":1,"datos":{"conceptos":5}}');
      await expectLater(recetas.listar(), _errorMotor('receta_invalida'));
      await db.delete(db.recetas).go();
      await insertar('{"version":99,"datos":{}}');
      await expectLater(
        recetas.versiones('mala'),
        _errorDatos('documento_mas_nuevo'),
      );
    });
  });
}
