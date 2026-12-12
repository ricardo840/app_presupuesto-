import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/respaldo/servicio_respaldo.dart';

/// Esquema "futuro" para probar migraciones de respaldo.
class _BaseV3 extends BaseDatos {
  _BaseV3() : super(NativeDatabase.memory());
  @override
  int get schemaVersion => 3;
}

final DateTime _reloj = DateTime.utc(2026, 11, 13, 18, 0, 5);
const int _maxSeguro = 9007199254740991;
const String _secreto = 'sk-SECRETO-9f3a-sembrado-en-ajustes';

class Entorno {
  Entorno(
    this.base,
    this.raiz, {
    Map<int, MigracionRespaldo>? migraciones,
    int? limiteJson,
  }) : fotos = Directory('${raiz.path}/datos/fotos'),
       respaldos = Directory('${raiz.path}/respaldos') {
    servicio = ServicioRespaldo(
      base: base,
      carpetaFotos: fotos,
      carpetaRespaldos: respaldos,
      versionApp: '0.3.0',
      ahora: () => _reloj,
      migraciones: migraciones ?? migracionesRespaldo,
      alLlegar: (paso) async => alLlegar?.call(paso),
      limiteJson: limiteJson ?? 100 * 1024 * 1024,
    );
  }

  /// Gancho que las pruebas fijan después de construir el entorno.
  Future<void> Function(PasoImportacion paso)? alLlegar;

  final BaseDatos base;
  final Directory raiz;
  final Directory fotos;
  final Directory respaldos;
  late final ServicioRespaldo servicio;

  /// Zips ajenos que las pruebas arman a mano.
  Directory get externos => Directory('${raiz.path}/externos');
}

Future<void> sql(BaseDatos db, String s, [List<Object?> args = const []]) =>
    db.customStatement(s, args);

const _t = '2026-11-13T18:00:00.000Z';

/// Llena las 13 tablas con casos difíciles.
Future<void> poblar(BaseDatos db) async {
  await sql(
    db,
    'INSERT INTO articulos (clave, nombre, tipo, familia, geometria_json, '
    'unidad_compra, largo_tramo_mm, precio_centavos, precio_actualizado_en, '
    'proveedor, notas, es_ejemplo) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)',
    [
      'ptr-2x2',
      'PTR 2x2 ñandú 😀',
      'perfil',
      null,
      '{"a":50.8}',
      'tramo',
      6100.5,
      _maxSeguro,
      _t,
      null,
      'Acentos: áéíóú',
      1,
    ],
  );
  await sql(
    db,
    'INSERT INTO articulos (clave, nombre, tipo, geometria_json, '
    'unidad_compra, precio_centavos, precio_actualizado_en) '
    'VALUES (?,?,?,?,?,?,?)',
    ['lamina-c18', 'Lámina', 'lamina', '{}', 'hoja', 0, _t],
  );
  await sql(
    db,
    'INSERT INTO historial_precios (articulo_id, precio_centavos, fecha) '
    'VALUES (1, 100, ?), (1, ?, ?)',
    [_t, _maxSeguro, _t],
  );
  await sql(
    db,
    'INSERT INTO parametros (clave, nombre, tipo, valor_json, unidad, '
    'descripcion, es_ejemplo) VALUES (?,?,?,?,?,?,1)',
    ['merma', 'Merma', 'porcentaje', '0.05', '%', 'Desperdicio 🔥'],
  );
  await sql(
    db,
    'INSERT INTO campos_trabajo (clave, nombre, tipo, opciones_json, '
    'defecto_json, orden) VALUES (?,?,?,?,?,?)',
    ['altura', 'Altura', 'numero', null, '2100', 3],
  );
  await sql(
    db,
    'INSERT INTO recetas (clave, version, nombre, documento_json, es_ejemplo, '
    'creada_en) VALUES (?,?,?,?,?,?)',
    [
      'por_kilo',
      1,
      'Por kilo',
      '{"version":1,"datos":{"a":{"b":[1,2,{"c":null}]}}}',
      1,
      _t,
    ],
  );
  await sql(
    db,
    'INSERT INTO receta_por_plantilla (plantilla, receta_clave) VALUES (?,?)',
    ['porton_abatible', 'por_kilo'],
  );
  await sql(
    db,
    'INSERT INTO casos_calibracion (nombre, plantilla, parametros_json, '
    'datos_trabajo_json, precio_cobrado_centavos, fecha, notas) '
    'VALUES (?,?,?,?,?,?,?)',
    [
      'Caso',
      'porton_abatible',
      '{"version":1,"datos":{}}',
      '{"version":1,"datos":{}}',
      123456,
      _t,
      null,
    ],
  );
  await sql(db, 'INSERT INTO clientes (nombre, telefono) VALUES (?,?)', [
    'María Núñez',
    '555',
  ]);
  await sql(db, 'INSERT INTO clientes (nombre) VALUES (?)', ['Efímero']);
  await sql(db, 'DELETE FROM clientes WHERE nombre = ?', ['Efímero']);
  await sql(
    db,
    'INSERT INTO proyectos (folio, titulo, tipo_registro, cliente_id, estado, '
    'creado_en, actualizado_en, enviado_en) VALUES (?,?,?,?,?,?,?,?)',
    ['2026-0001', 'Portón 🚪', 'trabajo', 1, 'enviado', _t, _t, _t],
  );
  await sql(
    db,
    'INSERT INTO proyectos (folio, titulo, tipo_registro, creado_en, '
    'actualizado_en) VALUES (?,?,?,?,?)',
    ['M-0001', 'Modelo', 'modelo', _t, _t],
  );
  await sql(
    db,
    'INSERT INTO opciones (proyecto_id, nombre, plantilla, parametros_json, '
    'datos_trabajo_json, ajustes_json, receta_clave, receta_version, '
    'congelada, instantanea_json, total_centavos, actualizado_en) '
    'VALUES (1,?,?,?,?,?,?,?,1,?,?,?)',
    [
      'Económica',
      'porton_abatible',
      '{"version":1,"datos":{"ancho":3000.5}}',
      '{"version":1,"datos":{}}',
      '{"version":1,"datos":{}}',
      'por_kilo',
      1,
      '{"version":1,"precios":{"x":$_maxSeguro},"nota":"ñ😀"}',
      _maxSeguro,
      _t,
    ],
  );
  await sql(db, 'UPDATE proyectos SET opcion_elegida_id = 1 WHERE id = 1');
  await sql(
    db,
    'INSERT INTO fotos (proyecto_id, opcion_id, tipo, ruta, datos_json, '
    'creada_en) VALUES (1,1,?,?,?,?), (1,NULL,?,?,NULL,?)',
    [
      'obra',
      'p1/a.jpg',
      '{"version":1,"datos":{"k":"v"}}',
      _t,
      'obra',
      'p1/sub/ñandú 2.png',
      _t,
    ],
  );
  await sql(
    db,
    'INSERT INTO registros_horas (proyecto_id, fecha, horas, personas, nota) '
    'VALUES (1,?,?,?,?)',
    [_t, 7.25, 2, null],
  );
  await sql(db, 'INSERT INTO ajustes_app (clave, valor_json) VALUES (?,?)', [
    'negocio',
    '{"nombre":"Herrería Hugo"}',
  ]);
}

Future<void> escribirFoto(Directory fotos, String rel, List<int> bytes) async {
  final f = File('${fotos.path}/$rel');
  await f.parent.create(recursive: true);
  await f.writeAsBytes(bytes);
}

Future<void> poblarFotos(Directory fotos) async {
  await escribirFoto(fotos, 'p1/a.jpg', List.generate(5000, (i) => i % 256));
  await escribirFoto(fotos, 'p1/sub/ñandú 2.png', [0, 255, 1, 254, 0]);
  await escribirFoto(fotos, 'suelta.bin', [9, 9, 9]);
}

/// Contenido de todas las tablas, para comparar.
Future<String> volcar(BaseDatos db) async {
  final res = <String, Object?>{};
  for (final t in db.allTables) {
    final filas = await db
        .customSelect('SELECT * FROM "${t.actualTableName}" ORDER BY 1')
        .get();
    res[t.actualTableName] = [for (final f in filas) f.data];
  }
  final seq = await db
      .customSelect('SELECT name, seq FROM sqlite_sequence ORDER BY name')
      .get();
  res['_seq'] = [for (final s in seq) s.data];
  return jsonEncode(res);
}

Future<Map<String, List<int>>> fotosEnDisco(Directory d) async {
  final res = <String, List<int>>{};
  if (!d.existsSync()) return res;
  final raiz = d.absolute.path.replaceAll(r'\', '/');
  await for (final e in d.list(recursive: true)) {
    if (e is File) {
      final r = e.absolute.path
          .replaceAll(r'\', '/')
          .substring(raiz.length + 1);
      res[r] = await e.readAsBytes();
    }
  }
  return res;
}

Future<String> estado(Entorno e) async {
  final fotos = await fotosEnDisco(e.fotos);
  final claves = fotos.keys.toList()..sort();
  return '${await volcar(e.base)}|'
      '${[for (final k in claves) '$k=${base64Encode(fotos[k]!)}']}';
}

/// Carpetas junto a las fotos: no debe quedar nada temporal.
Future<List<String>> hermanasDeFotos(Entorno e) async => [
  await for (final x in e.fotos.parent.list())
    if (!x.uri.pathSegments
        .where((s) => s.isNotEmpty)
        .last
        .startsWith('linforge.sqlite'))
      x.uri.pathSegments.where((s) => s.isNotEmpty).last,
]..sort();

/// Lee un zip y lo vuelve a escribir con cambios.
Future<File> mutar(
  Entorno e,
  File origen,
  String nombre, {
  void Function(Map<String, Object?> json)? json,
  List<String> quitar = const [],
  Map<String, List<int>> agregar = const {},
  bool sinJson = false,
}) async {
  final zip = ZipDecoder().decodeBytes(await origen.readAsBytes());
  final salida = Archive();
  for (final f in zip.files) {
    if (quitar.contains(f.name)) continue;
    if (f.name == 'respaldo.json') {
      if (sinJson) continue;
      final m = jsonDecode(utf8.decode(f.readBytes()!)) as Map<String, Object?>;
      json?.call(m);
      salida.add(ArchiveFile.string('respaldo.json', jsonEncode(m)));
    } else {
      salida.add(ArchiveFile.bytes(f.name, f.readBytes() ?? Uint8List(0)));
    }
  }
  for (final a in agregar.entries) {
    salida.add(ArchiveFile.bytes(a.key, a.value));
  }
  await e.externos.create(recursive: true);
  final destino = File('${e.externos.path}/$nombre');
  await destino.writeAsBytes(ZipEncoder().encodeBytes(salida));
  return destino;
}

Future<Map<String, Object?>> leerJson(File zip) async {
  final a = ZipDecoder().decodeBytes(await zip.readAsBytes());
  final f = a.files.firstWhere((x) => x.name == 'respaldo.json');
  return jsonDecode(utf8.decode(f.readBytes()!)) as Map<String, Object?>;
}

void pruebaConEntorno(
  String nombre,
  Future<void> Function(Entorno e) cuerpo, {
  bool v3 = false,
  Map<int, MigracionRespaldo>? migraciones,
  int? limiteJson,
}) {
  test(nombre, () async {
    final base = v3 ? _BaseV3() : BaseDatos(NativeDatabase.memory());
    final raiz = await Directory.systemTemp.createTemp('respaldo_test_');
    try {
      await cuerpo(
        Entorno(base, raiz, migraciones: migraciones, limiteJson: limiteJson),
      );
    } finally {
      await base.close();
      await raiz.delete(recursive: true);
    }
  });
}

Matcher _error(String codigo) =>
    isA<ErrorDatos>().having((x) => x.codigo, 'codigo', codigo);

void main() {
  group('ida y vuelta', () {
    pruebaConEntorno(
      'exportar, vaciar todo e importar deja cada tabla y cada foto idénticas',
      (e) async {
        await poblar(e.base);
        await poblarFotos(e.fotos);
        final antes = await estado(e);

        final zip = await e.servicio.exportar();
        expect(zip.existsSync(), isTrue);
        expect(
          zip.uri.pathSegments.last,
          matches(RegExp(r'^linforge-\d{4}-\d{2}-\d{2}-\d{6}\.zip$')),
        );

        // Vaciar base y fotos.
        for (final t in e.base.allTables.toList().reversed) {
          await sql(e.base, 'DELETE FROM "${t.actualTableName}"');
        }
        await sql(e.base, 'DELETE FROM sqlite_sequence');
        await e.fotos.delete(recursive: true);
        expect(await estado(e), isNot(antes));

        final auto = await e.servicio.importar(zip);
        expect(await estado(e), antes);
        expect(auto.existsSync(), isTrue);
        expect(await hermanasDeFotos(e), ['fotos']);

        // El id borrado no se reutiliza distinto que antes.
        await sql(e.base, 'INSERT INTO clientes (nombre) VALUES (?)', [
          'Nuevo',
        ]);
        final r = await e.base
            .customSelect("SELECT id FROM clientes WHERE nombre = 'Nuevo'")
            .getSingle();
        expect(r.read<int>('id'), 3);
      },
    );

    pruebaConEntorno('el nombre usa la hora local del reloj', (e) async {
      final l = _reloj.toLocal();
      String d(int n) => n.toString().padLeft(2, '0');
      final esperado =
          'linforge-${l.year}-${d(l.month)}-${d(l.day)}-'
          '${d(l.hour)}${d(l.minute)}${d(l.second)}.zip';
      final zip = await e.servicio.exportar();
      expect(zip.uri.pathSegments.last, esperado);
    });

    pruebaConEntorno('el zip usa solo / y revisar informa lo que trae', (
      e,
    ) async {
      await poblar(e.base);
      await poblarFotos(e.fotos);
      final zip = await e.servicio.exportar();
      final a = ZipDecoder().decodeBytes(await zip.readAsBytes());
      final nombres = a.files.map((f) => f.name).toList();
      expect(nombres, contains('respaldo.json'));
      expect(nombres, contains('fotos/p1/sub/ñandú 2.png'));
      expect(nombres.any((n) => n.contains(r'\')), isFalse);

      final info = await e.servicio.revisar(zip);
      expect(info.version, 1);
      expect(info.versionApp, '0.3.0');
      expect(info.creadoEn, _reloj);
      expect(info.trabajos, 1);
      expect(info.articulos, 2);
      expect(info.fotos, 2);
    });

    pruebaConEntorno('no deja un zip a medias con nombre bueno', (e) async {
      await poblar(e.base);
      await poblarFotos(e.fotos);
      await e.servicio.exportar();
      final nombres = [
        await for (final x in e.respaldos.list()) x.uri.pathSegments.last,
      ];
      expect(nombres.where((n) => n.endsWith('.parcial')), isEmpty);
      expect(nombres, hasLength(1));
    });
  });

  group('importar sobre otros datos', () {
    pruebaConEntorno(
      'reemplaza todo y el respaldo automático conserva lo que había',
      (e) async {
        await poblar(e.base);
        await poblarFotos(e.fotos);
        final zip = await e.servicio.exportar();

        // Otros datos distintos en la misma base.
        await sql(e.base, 'DELETE FROM proyectos');
        await sql(e.base, 'DELETE FROM clientes');
        await sql(e.base, 'INSERT INTO clientes (nombre) VALUES (?)', ['Otro']);
        await escribirFoto(e.fotos, 'otra/x.bin', [1, 2, 3]);
        await File('${e.fotos.path}/suelta.bin').delete();
        final habia = await estado(e);

        final auto = await e.servicio.importar(zip);
        expect(
          auto.uri.pathSegments.last,
          startsWith('linforge-antes-de-importar-'),
        );
        expect((await fotosEnDisco(e.fotos)).keys, contains('suelta.bin'));
        expect(
          (await fotosEnDisco(e.fotos)).keys,
          isNot(contains('otra/x.bin')),
        );

        // Importar el automático devuelve lo que había.
        await e.servicio.importar(auto);
        expect(await estado(e), habia);
      },
    );
  });

  group('respaldos inválidos', () {
    pruebaConEntorno('cada causa se rechaza sin cambiar nada', (e) async {
      await poblar(e.base);
      await poblarFotos(e.fotos);
      final bueno = await e.servicio.exportar();
      final antes = await estado(e);

      Future<File> m(
        String n, {
        void Function(Map<String, Object?>)? json,
        List<String> quitar = const [],
        Map<String, List<int>> agregar = const {},
        bool sinJson = false,
      }) => mutar(
        e,
        bueno,
        '$n.zip',
        json: json,
        quitar: quitar,
        agregar: agregar,
        sinJson: sinJson,
      );
      Map<String, Object?> tablas(Map<String, Object?> j) =>
          j['tablas']! as Map<String, Object?>;
      List<dynamic> filas(Map<String, Object?> j, String t) =>
          tablas(j)[t]! as List<dynamic>;

      await e.externos.create(recursive: true);
      final noZip = File('${e.externos.path}/texto.zip')
        ..writeAsStringSync('hola, no soy un zip');

      final casos = <String, (File, String)>{
        'no es zip': (noZip, 'respaldo_invalido'),
        'sin respaldo.json': (await m('a', sinJson: true), 'respaldo_invalido'),
        'json sin forma': (
          await m('b', json: (j) => j['tablas'] = [1]),
          'respaldo_invalido',
        ),
        'sin version': (
          await m('b2', json: (j) => j.remove('version')),
          'respaldo_invalido',
        ),
        'falta tabla': (
          await m('c', json: (j) => tablas(j).remove('clientes')),
          'respaldo_invalido',
        ),
        'falta columna obligatoria': (
          await m(
            'd',
            json: (j) => (filas(j, 'articulos').first as Map).remove('clave'),
          ),
          'respaldo_invalido',
        ),
        'tabla desconocida': (
          await m('e', json: (j) => tablas(j)['intrusa'] = []),
          'respaldo_invalido',
        ),
        'foto de la tabla ausente': (
          await m('f', quitar: ['fotos/p1/a.jpg']),
          'respaldo_invalido',
        ),
        'entrada absoluta': (
          await m(
            'g',
            agregar: {
              '/etc/pasa': [1],
            },
          ),
          'respaldo_invalido',
        ),
        'entrada con ..': (
          await m(
            'h',
            agregar: {
              'fotos/../../fuera': [1],
            },
          ),
          'respaldo_invalido',
        ),
        'entrada con unidad': (
          await m(
            'i',
            agregar: {
              'C:/fuera': [1],
            },
          ),
          'respaldo_invalido',
        ),
        'ruta de tabla con ..': (
          await m(
            'k',
            json: (j) => (filas(j, 'fotos').first as Map)['ruta'] = '../x.jpg',
          ),
          'respaldo_invalido',
        ),
        'ruta de tabla absoluta': (
          await m(
            'l',
            json: (j) => (filas(j, 'fotos').first as Map)['ruta'] = '/x.jpg',
          ),
          'respaldo_invalido',
        ),
        'ruta de tabla con barra invertida': (
          await m(
            'n',
            json: (j) => (filas(j, 'fotos').first as Map)['ruta'] = r'p1\a.jpg',
          ),
          'respaldo_invalido',
        ),
        'más nuevo': (
          await m('o', json: (j) => j['version'] = 99),
          'respaldo_mas_nuevo',
        ),
      };

      for (final c in casos.entries) {
        await expectLater(
          e.servicio.revisar(c.value.$1),
          throwsA(_error(c.value.$2)),
          reason: 'revisar: ${c.key}',
        );
        await expectLater(
          e.servicio.importar(c.value.$1),
          throwsA(_error(c.value.$2)),
          reason: 'importar: ${c.key}',
        );
        expect(await estado(e), antes, reason: c.key);
      }
      expect(await hermanasDeFotos(e), ['fotos']);
      // Ni siquiera hubo respaldo automático: se revisa antes de tocar nada.
      expect(await e.respaldos.list().length, 1);
    });

    pruebaConEntorno('un archivo que no existe es respaldo_invalido', (
      e,
    ) async {
      await expectLater(
        e.servicio.revisar(File('${e.raiz.path}/no_existe.zip')),
        throwsA(_error('respaldo_invalido')),
      );
    });
  });

  group('fallas a la mitad', () {
    pruebaConEntorno('relaciones rotas: nada cambia y no quedan temporales', (
      e,
    ) async {
      await poblar(e.base);
      await poblarFotos(e.fotos);
      final bueno = await e.servicio.exportar();
      final roto = await mutar(
        e,
        bueno,
        'roto.zip',
        json: (j) {
          final p =
              ((j['tablas']! as Map)['proyectos']! as List).first
                  as Map<String, Object?>;
          p['cliente_id'] = 999;
        },
      );
      // Cambia lo que hay para notar si algo se pisa.
      await sql(e.base, 'INSERT INTO clientes (nombre) VALUES (?)', ['Extra']);
      await escribirFoto(e.fotos, 'extra.bin', [7]);
      final antes = await estado(e);

      await expectLater(
        e.servicio.importar(roto),
        throwsA(_error('respaldo_invalido')),
      );
      expect(await estado(e), antes);
      expect(await hermanasDeFotos(e), ['fotos']);
    });

    pruebaConEntorno('una foto que no se puede escribir deshace todo', (
      e,
    ) async {
      await poblar(e.base);
      await poblarFotos(e.fotos);
      final bueno = await e.servicio.exportar();
      // `a` es archivo y `a/b` necesita que `a` sea carpeta.
      final malo = await mutar(
        e,
        bueno,
        'malo.zip',
        agregar: {
          'fotos/a': [1],
          'fotos/a/b': [2],
        },
      );
      await sql(e.base, 'INSERT INTO clientes (nombre) VALUES (?)', ['Extra']);
      final antes = await estado(e);

      await expectLater(e.servicio.importar(malo), throwsA(isA<Object>()));
      expect(await estado(e), antes);
      expect(await hermanasDeFotos(e), ['fotos']);
    });

    pruebaConEntorno('un error dentro de la transacción deshace todo', (
      e,
    ) async {
      await poblar(e.base);
      await poblarFotos(e.fotos);
      final bueno = await e.servicio.exportar();
      await sql(e.base, 'DELETE FROM registros_horas');
      await escribirFoto(e.fotos, 'extra.bin', [7]);
      // Falla al insertar un cliente, a media transacción.
      await sql(
        e.base,
        'CREATE TRIGGER falla BEFORE INSERT ON clientes '
        "BEGIN SELECT RAISE(ABORT, 'boom'); END",
      );
      final antes = await estado(e);

      await expectLater(e.servicio.importar(bueno), throwsA(isA<Object>()));
      expect(await estado(e), antes);
      expect(await hermanasDeFotos(e), ['fotos']);
    });
  });

  group('versiones', () {
    pruebaConEntorno(
      'un respaldo de la versión actual no pasa por migraciones',
      (e) async {
        await poblar(e.base);
        final zip = await e.servicio.exportar();
        expect((await e.servicio.revisar(zip)).version, 3);
        await e.servicio.importar(zip);
      },
      v3: true,
      migraciones: {
        1: (j) => throw StateError('no debe llamarse con respaldo v3'),
      },
    );

    pruebaConEntorno(
      'migra de v1 a v3 llamando 1 y luego 2',
      (e) async {
        await poblar(e.base);
        final zip = await e.servicio.exportar();
        final viejo = await mutar(
          e,
          zip,
          'viejo.zip',
          json: (j) {
            j['version'] = 1;
            final c =
                ((j['tablas']! as Map)['clientes']! as List).first
                    as Map<String, Object?>;
            c['nombre'] = 'orig';
          },
        );
        await e.servicio.importar(viejo);
        final r = await e.base
            .customSelect('SELECT nombre FROM clientes')
            .getSingle();
        expect(r.read<String>('nombre'), 'orig+m1+m2');
        expect((await e.servicio.revisar(viejo)).version, 1);
      },
      v3: true,
      migraciones: _migracionesPrueba(),
    );

    pruebaConEntorno(
      'falta una migración intermedia',
      (e) async {
        await poblar(e.base);
        final zip = await e.servicio.exportar();
        final viejo = await mutar(
          e,
          zip,
          'viejo.zip',
          json: (j) => j['version'] = 1,
        );
        final antes = await estado(e);
        await expectLater(
          e.servicio.importar(viejo),
          throwsA(_error('respaldo_invalido')),
        );
        expect(await estado(e), antes);
      },
      v3: true,
      migraciones: {2: (j) => j},
    );
  });

  group('contenido del archivo', () {
    pruebaConEntorno('solo trae las tablas de la base y sus llaves', (e) async {
      await poblar(e.base);
      await poblarFotos(e.fotos);
      final zip = await e.servicio.exportar();
      final j = await leerJson(zip);
      expect(j.keys.toSet(), {
        'version',
        'creado_en',
        'version_app',
        'tablas',
        'secuencias',
        'fotos_faltantes',
      });
      expect(
        (j['tablas']! as Map).keys.toSet(),
        e.base.allTables.map((t) => t.actualTableName).toSet(),
      );
      expect((j['tablas']! as Map).keys, hasLength(13));
    });
  });

  group('secretos', () {
    pruebaConEntorno('las filas con pinta de secreto no se exportan', (
      e,
    ) async {
      await poblar(e.base);
      for (final c in [
        'api_key_claude',
        'Token_Drive',
        'mi_SECRETO',
        'openai_apikey',
        'importacion_en_curso',
      ]) {
        await sql(
          e.base,
          'INSERT INTO ajustes_app (clave, valor_json) VALUES (?,?)',
          [c, '"$_secreto"'],
        );
      }
      final zip = await e.servicio.exportar();
      final a = ZipDecoder().decodeBytes(await zip.readAsBytes());
      final buscado = utf8.encode(_secreto);
      for (final f in a.files) {
        expect(
          _contiene(f.readBytes() ?? Uint8List(0), buscado),
          isFalse,
          reason: f.name,
        );
      }
      final ajustes =
          ((await leerJson(zip))['tablas']! as Map)['ajustes_app']! as List;
      expect([for (final f in ajustes) (f as Map)['clave']], ['negocio']);
    });

    pruebaConEntorno('un respaldo que trae importacion_en_curso es inválido', (
      e,
    ) async {
      await poblar(e.base);
      final bueno = await e.servicio.exportar();
      final malo = await mutar(
        e,
        bueno,
        'marca.zip',
        json: (j) => (((j['tablas']! as Map)['ajustes_app']! as List)).add({
          'clave': 'importacion_en_curso',
          'valor_json': 'true',
        }),
      );
      await expectLater(
        e.servicio.revisar(malo),
        throwsA(_error('respaldo_invalido')),
      );
    });
  });

  group('validaciones nuevas', () {
    pruebaConEntorno(
      'entradas repetidas, también por mayúsculas, se rechazan',
      (e) async {
        await poblar(e.base);
        final bueno = await e.servicio.exportar();
        final base = ZipDecoder().decodeBytes(await bueno.readAsBytes());

        File armar(String nombre, List<String> nombres) {
          final a = Archive();
          for (final f in base.files) {
            a.add(ArchiveFile.bytes(f.name, f.readBytes()!));
          }
          for (final n in nombres) {
            a.add(ArchiveFile.bytes(n, [1]));
          }
          return File('${e.raiz.path}/$nombre')
            ..writeAsBytesSync(ZipEncoder().encodeBytes(a));
        }

        // Archive colapsa nombres iguales al agregar: se fuerza la repetición.
        final igual = Archive()
          ..add(ArchiveFile.bytes('fotos/x.jpg', [1]))
          ..add(ArchiveFile.bytes('fotos/y.jpg', [2]));
        igual.modifyAtIndex(1, ArchiveFile.bytes('fotos/x.jpg', [2]));
        final dup = File('${e.raiz.path}/dup.zip')
          ..writeAsBytesSync(ZipEncoder().encodeBytes(igual));
        final may = armar('may.zip', ['fotos/Q.jpg', 'fotos/q.jpg']);
        for (final f in [dup, may]) {
          await expectLater(
            e.servicio.revisar(f),
            throwsA(_error('respaldo_invalido')),
            reason: f.path,
          );
        }
      },
    );

    pruebaConEntorno('el tipo del valor debe coincidir con la columna', (
      e,
    ) async {
      await poblar(e.base);
      final bueno = await e.servicio.exportar();
      Map<String, Object?> firstArt(Map<String, Object?> j) =>
          ((j['tablas']! as Map)['articulos']! as List).first
              as Map<String, Object?>;
      final malos = {
        'entero con texto': (Map<String, Object?> j) =>
            firstArt(j)['precio_centavos'] = 'x',
        'entero con decimal': (Map<String, Object?> j) =>
            firstArt(j)['precio_centavos'] = 1.5,
        'texto con numero': (Map<String, Object?> j) =>
            firstArt(j)['nombre'] = 5,
        'real con texto': (Map<String, Object?> j) =>
            firstArt(j)['largo_tramo_mm'] = 'x',
        'booleano con 2': (Map<String, Object?> j) =>
            firstArt(j)['es_ejemplo'] = 2,
      };
      for (final c in malos.entries) {
        final f = await mutar(e, bueno, '${c.key}.zip', json: c.value);
        await expectLater(
          e.servicio.revisar(f),
          throwsA(_error('respaldo_invalido')),
          reason: c.key,
        );
      }
      // Un real acepta entero.
      final ok = await mutar(
        e,
        bueno,
        'real.zip',
        json: (j) => firstArt(j)['largo_tramo_mm'] = 6100,
      );
      await e.servicio.revisar(ok);
    });
  });

  group('límite de tamaño', () {
    pruebaConEntorno('un respaldo.json demasiado grande se rechaza', (e) async {
      await poblar(e.base);
      final zip = await e.servicio.exportar();
      await expectLater(
        e.servicio.revisar(zip),
        throwsA(_error('respaldo_invalido')),
      );
    }, limiteJson: 200);
  });

  group('otros', () {
    pruebaConEntorno('una foto que falta en disco no impide el respaldo', (
      e,
    ) async {
      await poblar(e.base);
      await escribirFoto(e.fotos, 'p1/a.jpg', [1, 2, 3]);
      // p1/sub/ñandú 2.png no está en disco.
      final zip = await e.servicio.exportar();
      expect((await leerJson(zip))['fotos_faltantes'], ['p1/sub/ñandú 2.png']);
      await sql(e.base, 'DELETE FROM clientes');
      await e.servicio.importar(zip);
      expect((await fotosEnDisco(e.fotos)).keys, ['p1/a.jpg']);
    });

    pruebaConEntorno('dos exportaciones en el mismo segundo no se pisan', (
      e,
    ) async {
      final a = await e.servicio.exportar();
      final b = await e.servicio.exportar();
      expect(b.path, isNot(a.path));
      expect(a.existsSync(), isTrue);
      expect(b.existsSync(), isTrue);
    });

    pruebaConEntorno(
      'depurar borra los automáticos viejos y no los del usuario',
      (e) async {
        await e.respaldos.create(recursive: true);
        final autos = [
          for (var i = 1; i <= 7; i++)
            'linforge-antes-de-importar-2026-11-0$i-120000.zip',
        ];
        final usuario = [
          'linforge-2026-01-01-000000.zip',
          'linforge-2026-02-02-000000.zip',
        ];
        for (final n in [...autos, ...usuario]) {
          await File('${e.respaldos.path}/$n').writeAsBytes([0]);
        }
        expect(await e.servicio.depurarAutomaticos(conservar: 3), 4);
        final quedan = [
          await for (final x in e.respaldos.list()) x.uri.pathSegments.last,
        ]..sort();
        expect(quedan, [...usuario, ...autos.skip(4)]..sort());
        expect(await e.servicio.depurarAutomaticos(conservar: 3), 0);
      },
    );

    pruebaConEntorno('un flujo de Drift se entera de la importación', (
      e,
    ) async {
      await poblar(e.base);
      final zip = await e.servicio.exportar();
      await sql(e.base, 'DELETE FROM proyectos');
      await sql(e.base, 'DELETE FROM clientes');
      final espera = e.base
          .select(e.base.clientes)
          .watch()
          .firstWhere((l) => l.length == 1)
          .timeout(const Duration(seconds: 5));
      await e.servicio.importar(zip);
      final lista = await espera;
      expect(lista.single.nombre, 'María Núñez');
    });
  });
}

Map<int, MigracionRespaldo> _migracionesPrueba() {
  Map<String, Object?> marca(Map<String, Object?> j, String sufijo) {
    final c =
        ((j['tablas']! as Map)['clientes']! as List).first
            as Map<String, Object?>;
    c['nombre'] = '${c['nombre']}$sufijo';
    return j;
  }

  return {1: (j) => marca(j, '+m1'), 2: (j) => marca(j, '+m2')};
}

bool _contiene(Uint8List datos, List<int> aguja) {
  for (var i = 0; i + aguja.length <= datos.length; i++) {
    var ok = true;
    for (var k = 0; k < aguja.length; k++) {
      if (datos[i + k] != aguja[k]) {
        ok = false;
        break;
      }
    }
    if (ok) return true;
  }
  return false;
}
