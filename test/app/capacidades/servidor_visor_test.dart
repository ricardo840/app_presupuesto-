import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/capacidades/servidor_visor.dart';

/// Recursos en memoria con la misma forma que `assets/visor3d/`.
class _BundleDePrueba extends AssetBundle {
  _BundleDePrueba(this.recursos);

  final Map<String, String> recursos;

  @override
  Future<ByteData> load(String key) async {
    final texto = recursos[key];
    if (texto == null) throw StateError('no existe $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(texto)));
  }

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) async => parser(utf8.decode((await load(key)).buffer.asUint8List()));
}

void main() {
  late ServidorVisor servidor;
  late HttpClient cliente;

  setUp(() async {
    servidor = await ServidorVisor.iniciar(
      _BundleDePrueba({
        'assets/visor3d/index.html': '<html></html>',
        'assets/visor3d/visor.js': 'console.log(1)',
        'assets/visor3d/prueba/reja.json': '{"a":1}',
        'assets/visor3d/vendor/three/three.module.js': 'export {}',
      }),
    );
    cliente = HttpClient();
  });

  tearDown(() async {
    cliente.close(force: true);
    await servidor.cerrar();
  });

  Future<HttpClientResponse> pedir(String metodo, String ruta) async {
    final u = servidor.inicio.replace(path: ruta);
    final p = await cliente.openUrl(metodo, u);
    return p.close();
  }

  Future<String> cuerpo(HttpClientResponse r) => utf8.decoder.bind(r).join();

  /// Manda la línea de petición tal cual, sin que el cliente normalice la ruta.
  Future<String> pedirCrudo(String ruta) async {
    final s = await Socket.connect(servidor.inicio.host, servidor.inicio.port);
    s.write('GET $ruta HTTP/1.1\r\nHost: x\r\nConnection: close\r\n\r\n');
    await s.flush();
    final texto = await utf8.decoder.bind(s).join();
    s.destroy();
    return texto.split('\r\n').first;
  }

  group('servidor del visor', () {
    test('index.html sale con text/html y su contenido', () async {
      final r = await pedir('GET', '/index.html');
      expect(r.statusCode, 200);
      expect(r.headers.contentType?.mimeType, 'text/html');
      expect(await cuerpo(r), '<html></html>');
    });

    test('la raíz entrega la página principal', () async {
      final r = await pedir('GET', '/');
      expect(r.statusCode, 200);
      expect(r.headers.contentType?.mimeType, 'text/html');
    });

    test('un .js sale con text/javascript, también en subcarpetas', () async {
      final a = await pedir('GET', '/visor.js');
      expect(a.headers.contentType?.mimeType, 'text/javascript');
      await cuerpo(a);
      final b = await pedir('GET', '/vendor/three/three.module.js');
      expect(b.statusCode, 200);
      expect(b.headers.contentType?.mimeType, 'text/javascript');
      await cuerpo(b);
    });

    test('un .json sale con application/json', () async {
      final r = await pedir('GET', '/prueba/reja.json');
      expect(r.headers.contentType?.mimeType, 'application/json');
      expect(await cuerpo(r), '{"a":1}');
    });

    test('lo que no existe da 404', () async {
      final r = await pedir('GET', '/no_existe.js');
      expect(r.statusCode, 404);
      await cuerpo(r);
    });

    test('subir con .. da 404, escrito directo o codificado', () async {
      // El servidor de Dart ya resuelve los '..' escritos tal cual: nunca
      // salen de la raíz, y lo de fuera simplemente no existe.
      expect(await pedirCrudo('/../pubspec.yaml'), contains('404'));
      expect(await pedirCrudo('/vendor/../../pubspec.yaml'), contains('404'));
      expect(await pedirCrudo('/%2e%2e/pubspec.yaml'), contains('404'));
      expect(await pedirCrudo('/vendor%5C..%5Cx'), contains('404'));
    });

    test('un POST da 405', () async {
      final r = await pedir('POST', '/index.html');
      expect(r.statusCode, 405);
      await cuerpo(r);
    });

    test('solo escucha en 127.0.0.1', () async {
      expect(servidor.inicio.host, '127.0.0.1');
      final externas = [
        for (final i in await NetworkInterface.list(
          type: InternetAddressType.IPv4,
        ))
          for (final a in i.addresses)
            if (!a.isLoopback) a,
      ];
      for (final a in externas) {
        await expectLater(
          Socket.connect(
            a,
            servidor.inicio.port,
            timeout: const Duration(seconds: 2),
          ),
          throwsA(isA<SocketException>()),
        );
      }
    });
  });
}
