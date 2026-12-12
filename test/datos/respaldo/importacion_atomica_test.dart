import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/respaldo/servicio_respaldo.dart';

import 'servicio_respaldo_test.dart' hide main;

/// Entorno con la base en un archivo real, para simular que mueren la app.
Entorno entornoEnArchivo(Directory raiz) {
  final datos = Directory('${raiz.path}/datos')..createSync(recursive: true);
  final base = BaseDatos(NativeDatabase(File('${datos.path}/linforge.sqlite')));
  return Entorno(base, raiz);
}

void copiarCarpeta(Directory origen, Directory destino) {
  destino.createSync(recursive: true);
  for (final e in origen.listSync()) {
    final nombre = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
    if (e is Directory) {
      copiarCarpeta(e, Directory('${destino.path}/$nombre'));
    } else if (e is File) {
      e.copySync('${destino.path}/$nombre');
    }
  }
}

/// Estado "antes" distinto del que trae el respaldo; devuelve el zip y las
/// fotografías de ambas épocas.
Future<({File zip, String antes, String despues})> preparar(Entorno e) async {
  await poblar(e.base);
  await poblarFotos(e.fotos);
  final despues = await estado(e);
  final zip = await e.servicio.exportar();
  await sql(e.base, 'DELETE FROM proyectos');
  await sql(e.base, 'DELETE FROM clientes');
  await sql(e.base, 'INSERT INTO clientes (nombre) VALUES (?)', ['Otro']);
  await escribirFoto(e.fotos, 'otra/x.bin', [1, 2, 3]);
  await File('${e.fotos.path}/suelta.bin').delete();
  final externo = await zip.copy('${e.raiz.path}/entrada.zip');
  return (zip: externo, antes: await estado(e), despues: despues);
}

Future<bool> hayMarca(BaseDatos b) async =>
    (await b
            .customSelect(
              "SELECT 1 FROM ajustes_app WHERE clave = 'importacion_en_curso'",
            )
            .get())
        .isNotEmpty;

Future<List<String>> parciales(Entorno e) async => [
  if (e.respaldos.existsSync())
    await for (final x in e.respaldos.list())
      if (x.path.endsWith('.parcial')) x.path,
];

class _Falla implements Exception {}

void main() {
  group('una falla en cada paso', () {
    for (final paso in PasoImportacion.values) {
      pruebaConEntorno('lanza en $paso', (e) async {
        final p = await preparar(e);
        e.alLlegar = (q) async {
          if (q == paso) throw _Falla();
        };
        await expectLater(e.servicio.importar(p.zip), throwsA(isA<_Falla>()));
        if (paso == PasoImportacion.confirmado) {
          // Ya estaba confirmado: lo importado se queda y recuperar limpia.
          expect(await hayMarca(e.base), isTrue);
          await e.servicio.recuperar();
          expect(await estado(e), p.despues);
        } else {
          expect(await estado(e), p.antes);
        }
        expect(await hermanasDeFotos(e), ['fotos']);
        expect(await hayMarca(e.base), isFalse);
      });
    }

    pruebaConEntorno('si el respaldo automático falla no se toca nada', (
      e,
    ) async {
      final p = await preparar(e);
      // La carpeta de respaldos es un archivo: no se puede escribir ahí.
      if (e.respaldos.existsSync()) e.respaldos.deleteSync(recursive: true);
      File(e.respaldos.path).writeAsStringSync('no soy carpeta');
      await expectLater(e.servicio.importar(p.zip), throwsA(isA<Object>()));
      expect(await estado(e), p.antes);
      expect(await hermanasDeFotos(e), ['fotos']);
    });
  });

  group('muerte del proceso en cada paso', () {
    for (final paso in PasoImportacion.values) {
      test('muere en $paso y recuperar deja una sola época', () async {
        final raiz = await Directory.systemTemp.createTemp('muerte_a_');
        final copia = await Directory.systemTemp.createTemp('muerte_b_');
        final a = entornoEnArchivo(raiz);
        BaseDatos? b;
        try {
          final p = await preparar(a);
          // En el paso elegido se copia el disco tal como está: la
          // transacción abierta no está confirmada y el proceso desaparece.
          a.alLlegar = (q) async {
            if (q == paso) {
              if (copia.existsSync()) copia.deleteSync(recursive: true);
              copiarCarpeta(raiz, copia);
            }
          };
          await a.servicio.importar(p.zip);
          await a.base.close();

          final nuevo = entornoEnArchivo(copia);
          b = nuevo.base;
          final tuvoAlgo = await nuevo.servicio.recuperar();
          final confirmado = paso == PasoImportacion.confirmado;
          final cambiaFotos =
              paso == PasoImportacion.fotosApartadas ||
              paso == PasoImportacion.fotosCambiadas;
          expect(tuvoAlgo, confirmado || cambiaFotos, reason: '$paso');
          final esperado = confirmado ? p.despues : p.antes;
          // La copia tiene otra ruta, pero el estado no depende de ella.
          final tras = await estado(nuevo);
          expect(tras, esperado, reason: '$paso');
          expect(await hermanasDeFotos(nuevo), ['fotos']);
          expect(await hayMarca(nuevo.base), isFalse);
          expect(await parciales(nuevo), isEmpty);

          // Idempotente.
          expect(await nuevo.servicio.recuperar(), isFalse);
          expect(await estado(nuevo), esperado);
        } finally {
          await b?.close();
          try {
            await a.base.close();
          } catch (_) {}
          await raiz.delete(recursive: true);
          await copia.delete(recursive: true);
        }
      });
    }
  });

  group('recuperar', () {
    pruebaConEntorno(
      'sin nada que recuperar devuelve false y quita parciales',
      (e) async {
        await e.respaldos.create(recursive: true);
        File('${e.respaldos.path}/linforge-x.zip.parcial')
            .writeAsBytesSync([1]);
        File('${e.respaldos.path}/linforge-ok.zip').writeAsBytesSync([1]);
        expect(await e.servicio.recuperar(), isFalse);
        expect(await parciales(e), isEmpty);
        expect(
          File('${e.respaldos.path}/linforge-ok.zip').existsSync(),
          isTrue,
        );
      },
    );

    pruebaConEntorno('con .anteriores y sin marca devuelve las fotos viejas', (
      e,
    ) async {
      await escribirFoto(e.fotos, 'nueva.bin', [1]);
      await escribirFoto(Directory('${e.fotos.path}.anteriores'), 'vieja.bin', [
        2,
      ]);
      await escribirFoto(Directory('${e.fotos.path}.nuevas'), 'x.bin', [3]);
      expect(await e.servicio.recuperar(), isTrue);
      expect((await fotosEnDisco(e.fotos)).keys, ['vieja.bin']);
      expect(await hermanasDeFotos(e), ['fotos']);
    });

    pruebaConEntorno('con marca solo limpia', (e) async {
      await sql(
        e.base,
        'INSERT INTO ajustes_app (clave, valor_json) '
        "VALUES ('importacion_en_curso', 'true')",
      );
      await escribirFoto(e.fotos, 'nueva.bin', [1]);
      await escribirFoto(Directory('${e.fotos.path}.anteriores'), 'vieja.bin', [
        2,
      ]);
      expect(await e.servicio.recuperar(), isTrue);
      expect((await fotosEnDisco(e.fotos)).keys, ['nueva.bin']);
      expect(await hermanasDeFotos(e), ['fotos']);
      expect(await hayMarca(e.base), isFalse);
    });

    pruebaConEntorno('con marca, si no se pueden borrar las fotos viejas, la '
        'marca se queda para la próxima vez', (e) async {
      await sql(
        e.base,
        'INSERT INTO ajustes_app (clave, valor_json) '
        "VALUES ('importacion_en_curso', 'true')",
      );
      await escribirFoto(e.fotos, 'nueva.bin', [1]);
      final anteriores = Directory('${e.fotos.path}.anteriores');
      await escribirFoto(anteriores, 'vieja.bin', [2]);
      // En Windows un archivo abierto no se puede borrar; en otros sistemas
      // sí, y entonces la limpieza termina a la primera.
      final abierto = await File('${anteriores.path}/vieja.bin').open();
      try {
        expect(await e.servicio.recuperar(), isTrue);
        expect(await hayMarca(e.base), anteriores.existsSync());
        expect((await fotosEnDisco(e.fotos)).keys, ['nueva.bin']);
      } finally {
        await abierto.close();
      }
      await e.servicio.recuperar();
      expect(await hayMarca(e.base), isFalse);
      expect((await fotosEnDisco(e.fotos)).keys, ['nueva.bin']);
      expect(await hermanasDeFotos(e), ['fotos']);
    });
  });
}
