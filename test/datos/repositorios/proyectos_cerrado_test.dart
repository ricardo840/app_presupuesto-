import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../soporte_base.dart';

Matcher _error(String codigo, {String? detalle}) => throwsA(
  isA<ErrorDatos>()
      .having((e) => e.codigo, 'codigo', codigo)
      .having(
        (e) => e.detalle,
        'detalle',
        detalle == null ? anything : equals(detalle),
      ),
);

DatosOpcion _datos({
  String nombre = 'A',
  Map<String, Object?> parametros = const {'ancho': 3000.0},
}) => DatosOpcion(
  nombre: nombre,
  plantilla: 'porton_abatible',
  parametros: parametros,
  datosTrabajo: const {},
  ajustes: const Ajustes(),
  recetaClave: 'por_kilo',
  recetaVersion: 1,
  totalCentavos: 1000,
);

void main() {
  late BaseDatos db;
  late RepositorioProyectos repo;
  var ahora = DateTime.utc(2026, 11, 13, 18);
  setUp(() {
    db = abrirEnMemoria();
    ahora = DateTime.utc(2026, 11, 13, 18);
    repo = RepositorioProyectos(db, ahora: () => ahora);
  });
  tearDown(() => db.close());

  Future<Proyecto> nuevo() =>
      repo.crear(titulo: 'P', tipo: TipoRegistro.trabajo, opcion: _datos());

  Future<void> ponerEstado(int id, EstadoTrabajo e, {int? elegida}) =>
      (db.update(db.proyectos)..where((t) => t.id.equals(id))).write(
        ProyectosCompanion(
          estado: Value(e.clave),
          opcionElegidaId: Value(elegida),
        ),
      );

  group('trabajo cerrado', () {
    for (final e in [EstadoTrabajo.terminado, EstadoTrabajo.rechazado]) {
      test('${e.clave}: no se editan, borran ni reordenan opciones', () async {
        final p = await nuevo();
        final a = (await repo.opciones(p.id)).single.id;
        final b = await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
        await ponerEstado(p.id, e);
        await expectLater(
          repo.guardarOpcion(a, _datos(nombre: 'X')),
          _error('proyecto_cerrado'),
        );
        await expectLater(repo.borrarOpcion(a), _error('proyecto_cerrado'));
        await expectLater(
          repo.reordenarOpciones(p.id, [b, a]),
          _error('proyecto_cerrado'),
        );
        expect((await repo.opciones(p.id)).map((o) => o.id), [a, b]);
        expect((await repo.opcion(a))!.datos.nombre, 'A');
      });
    }

    test('aprobado y en_proceso: la elegida no se borra, otra sí', () async {
      final p = await nuevo();
      final a = (await repo.opciones(p.id)).single.id;
      final b = await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      final c = await repo.agregarOpcion(p.id, _datos(nombre: 'C'));
      for (final e in [EstadoTrabajo.aprobado, EstadoTrabajo.enProceso]) {
        await ponerEstado(p.id, e, elegida: a);
        await expectLater(repo.borrarOpcion(a), _error('proyecto_cerrado'));
      }
      await repo.borrarOpcion(b);
      expect((await repo.opciones(p.id)).map((o) => o.id), [a, c]);
    });

    test(
      'borrarOpcion: cerrado antes que congelada, congelada antes que última',
      () async {
        final p = await nuevo();
        final a = (await repo.opciones(p.id)).single.id;
        await (db.update(db.opciones)..where((t) => t.id.equals(a))).write(
          const OpcionesCompanion(congelada: Value(true)),
        );
        await expectLater(repo.borrarOpcion(a), _error('opcion_congelada'));
        await ponerEstado(p.id, EstadoTrabajo.terminado);
        await expectLater(repo.borrarOpcion(a), _error('proyecto_cerrado'));
        await expectLater(repo.borrarOpcion(999), _error('no_encontrado'));
      },
    );
  });

  group('inmutabilidad profunda', () {
    test('mutar el original o un anidado no cambia el modelo', () {
      final lista = <Object?>[
        {'largo': 1},
        2,
      ];
      final params = <String, Object?>{
        'piezas': lista,
        'm': {'x': 1},
      };
      final d = _datos(parametros: params);
      params['nuevo'] = 1;
      (params['m']! as Map)['x'] = 99;
      (lista.first! as Map)['largo'] = 99;
      lista.add(3);
      expect(d.parametros.containsKey('nuevo'), isFalse);
      expect(d.parametros['m'], {'x': 1});
      expect(d.parametros['piezas'], [
        {'largo': 1},
        2,
      ]);
    });

    test('desde el modelo no se puede mutar, a ningún nivel', () {
      final d = _datos(
        parametros: {
          'piezas': [
            {'largo': 1},
          ],
        },
      );
      expect(() => d.parametros['k'] = 1, throwsUnsupportedError);
      final piezas = d.parametros['piezas']! as List;
      expect(() => piezas.add(1), throwsUnsupportedError);
      expect(() => (piezas.first as Map)['largo'] = 2, throwsUnsupportedError);
      expect(() => d.datosTrabajo['k'] = 1, throwsUnsupportedError);
    });

    test('instantánea y datos de foto también; igualdad por valor', () async {
      final orig = <String, Object?>{
        'a': [1, 2],
      };
      final o = Opcion(
        id: 1,
        proyectoId: 1,
        orden: 0,
        datos: _datos(),
        congelada: true,
        instantanea: orig,
        actualizadoEn: ahora,
      );
      (orig['a']! as List).add(3);
      expect(o.instantanea!['a'], [1, 2]);
      expect(() => o.instantanea!['z'] = 1, throwsUnsupportedError);
      expect(
        () => (o.instantanea!['a']! as List).add(1),
        throwsUnsupportedError,
      );
      final f1 = Foto(
        id: 1,
        proyectoId: 1,
        tipo: TipoFoto.montaje,
        ruta: 'a',
        creadaEn: ahora,
        datos: {
          'e': [
            [1, 2],
          ],
        },
      );
      final f2 = Foto(
        id: 1,
        proyectoId: 1,
        tipo: TipoFoto.montaje,
        ruta: 'a',
        creadaEn: ahora,
        datos: {
          'e': [
            [1, 2],
          ],
        },
      );
      expect(() => (f1.datos!['e']! as List).add(1), throwsUnsupportedError);
      expect(f1, f2);
      expect(f1.hashCode, f2.hashCode);
      expect(_datos(), _datos());
      expect(_datos().hashCode, _datos().hashCode);
    });

    test('lo leído de la base también es inmodificable', () async {
      final p = await repo.crear(
        titulo: 'P',
        tipo: TipoRegistro.trabajo,
        opcion: _datos(
          parametros: {
            'l': [1],
          },
        ),
      );
      final o = (await repo.opciones(p.id)).single;
      expect(
        () => (o.datos.parametros['l']! as List).add(1),
        throwsUnsupportedError,
      );
    });
  });

  group('un solo instante por operación', () {
    test('opción, foto, hora y proyecto llevan el mismo instante', () async {
      var n = 0;
      final r = RepositorioProyectos(
        db,
        ahora: () => DateTime.utc(2026, 11, 13, 18).add(Duration(seconds: n++)),
      );
      final p = await r.crear(
        titulo: 'P',
        tipo: TipoRegistro.trabajo,
        opcion: _datos(),
      );
      Future<DateTime> act() async => (await r.porId(p.id))!.actualizadoEn;
      final b = await r.agregarOpcion(p.id, _datos(nombre: 'B'));
      expect((await r.opcion(b))!.actualizadoEn, await act());
      await r.guardarOpcion(b, _datos(nombre: 'B2'));
      expect((await r.opcion(b))!.actualizadoEn, await act());
      await r.agregarFoto(p.id, tipo: TipoFoto.lugar, ruta: 'a.jpg');
      expect((await r.fotos(p.id)).single.creadaEn, await act());
      await ponerEstado(p.id, EstadoTrabajo.enProceso);
      await r.registrarHoras(p.id, fecha: ahora, horas: 1);
      expect(await act(), isNot((await r.fotos(p.id)).single.creadaEn));
      // El instante usado por la operación es consecutivo: solo uno gastado.
      final antes = n;
      await r.registrarHoras(p.id, fecha: ahora, horas: 1);
      expect(n, antes + 1);
    });
  });

  group('validaciones de horas y rutas', () {
    test('horas no finitas', () async {
      final p = await nuevo();
      await ponerEstado(p.id, EstadoTrabajo.enProceso);
      for (final h in [double.nan, double.infinity, -1.0, 0.0]) {
        await expectLater(
          repo.registrarHoras(p.id, fecha: ahora, horas: h),
          _error('valor_invalido', detalle: 'horas'),
        );
      }
      expect(await repo.horas(p.id), isEmpty);
    });

    test('rutas inválidas', () async {
      final p = await nuevo();
      for (final r in [
        '',
        '  ',
        '/abs/a.jpg',
        r'C:\a.jpg',
        'C:/a.jpg',
        '../a.jpg',
        'fotos/../a.jpg',
        r'fotos\a.jpg',
      ]) {
        await expectLater(
          repo.agregarFoto(p.id, tipo: TipoFoto.lugar, ruta: r),
          _error('valor_invalido', detalle: 'ruta'),
          reason: r,
        );
      }
      expect(await repo.fotos(p.id), isEmpty);
      await repo.agregarFoto(
        p.id,
        tipo: TipoFoto.lugar,
        ruta: 'fotos/a..b.jpg',
      );
    });
  });

  group('ajustes dañados nunca dan TypeError', () {
    final danos = <String, String>{
      'lista en vez de objeto': '{"version":1,"datos":[]}',
      'texto': '{"version":1,"datos":"hola"}',
      'texto suelto': '"hola"',
      'parametros con null': '{"version":1,"datos":{"parametros":{"a":null}}}',
      'parametros lista': '{"version":1,"datos":{"parametros":[1]}}',
      'lineas_fijas texto': '{"version":1,"datos":{"lineas_fijas":{"a":"x"}}}',
      'lineas_extra número': '{"version":1,"datos":{"lineas_extra":5}}',
      'lineas_extra con número': '{"version":1,"datos":{"lineas_extra":[5]}}',
      'lineas_extra sin campos': '{"version":1,"datos":{"lineas_extra":[{}]}}',
      'no es json': 'xx',
    };
    for (final e in danos.entries) {
      test(e.key, () async {
        final id = await insertarProyecto(db);
        final o = await insertarOpcion(db, id);
        await db.customStatement(
          'UPDATE opciones SET ajustes_json = ? WHERE id = ?',
          [e.value, o],
        );
        for (final f in [() => repo.opcion(o), () => repo.opciones(id)]) {
          await expectLater(
            f(),
            throwsA(
              isA<ErrorDatos>().having(
                (x) => x.codigo,
                'codigo',
                anyOf('fila_invalida', 'documento_invalido'),
              ),
            ),
          );
        }
      });
    }
  });
}
