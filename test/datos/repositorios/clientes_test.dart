import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/clientes.dart';

import '../soporte_base.dart';

void main() {
  late BaseDatos db;
  late RepositorioClientes repo;
  setUp(() {
    db = abrirEnMemoria();
    repo = RepositorioClientes(db);
  });
  tearDown(() => db.close());

  test('crea, lee y edita un cliente; lo vacío queda en blanco', () async {
    final c = await repo.crear(
      nombre: ' Ana López ',
      telefono: '555 1',
      notas: '  ',
    );
    expect(c.nombre, 'Ana López');
    expect(c.notas, isNull);
    expect(await repo.porId(c.id), c);
    await repo.editar(Cliente(id: c.id, nombre: 'Ana', direccion: 'Calle 1'));
    final e = (await repo.porId(c.id))!;
    expect(e.telefono, isNull);
    expect(e.direccion, 'Calle 1');
    expect(e.copyWith(nombre: 'Z').nombre, 'Z');
  });

  test(
    'nombre vacío es valor_invalido y lo que no existe no_encontrado',
    () async {
      await expectLater(
        repo.crear(nombre: '   '),
        throwsA(const ErrorDatos('valor_invalido', detalle: 'nombre')),
      );
      final c = await repo.crear(nombre: 'A');
      await expectLater(
        repo.editar(c.copyWith(nombre: ' ')),
        throwsA(const ErrorDatos('valor_invalido', detalle: 'nombre')),
      );
      await expectLater(
        repo.editar(const Cliente(id: 99, nombre: 'X')),
        throwsA(
          isA<ErrorDatos>().having((e) => e.codigo, 'c', 'no_encontrado'),
        ),
      );
      await expectLater(
        repo.borrar(99),
        throwsA(
          isA<ErrorDatos>().having((e) => e.codigo, 'c', 'no_encontrado'),
        ),
      );
    },
  );

  test(
    'lista por nombre sin distinguir mayúsculas y emite al cambiar',
    () async {
      await repo.crear(nombre: 'beto');
      await repo.crear(nombre: 'Álvaro');
      await repo.crear(nombre: 'Carlos');
      expect((await repo.listar()).map((c) => c.nombre), [
        'Álvaro',
        'beto',
        'Carlos',
      ]);
      final emisiones = <List<String>>[];
      final sub = repo.observar().listen(
        (l) => emisiones.add([for (final c in l) c.nombre]),
      );
      await pumpEventQueue();
      await repo.crear(nombre: 'Berta');
      await pumpEventQueue();
      await sub.cancel();
      expect(emisiones.last, ['Álvaro', 'Berta', 'beto', 'Carlos']);
    },
  );

  test('busca sin acentos ni mayúsculas, en nombre y teléfono', () async {
    await repo.crear(nombre: 'José Pérez', telefono: '555-123');
    await repo.crear(nombre: 'Luis', telefono: '999');
    expect((await repo.buscar('JOSE')).map((c) => c.nombre), ['José Pérez']);
    expect((await repo.buscar('perez')).length, 1);
    expect((await repo.buscar('999')).map((c) => c.nombre), ['Luis']);
    expect((await repo.buscar('')).length, 2);
    expect(await repo.buscar('zzz'), isEmpty);
  });

  test('borrar un cliente deja el proyecto sin cliente', () async {
    final c = await repo.crear(nombre: 'A');
    final p = await insertarProyecto(db, clienteId: c.id);
    await repo.borrar(c.id);
    final fila = await (db.select(
      db.proyectos,
    )..where((t) => t.id.equals(p))).getSingle();
    expect(fila.clienteId, isNull);
  });
}
