/// Sirve el visor 3D en la PC para verlo en un navegador:
/// `dart run tool/visor3d/servir.dart [puerto]` y abre
/// http://localhost:8090/index.html?prueba=reja (o `porton`).
///
/// Lee `assets/visor3d/` del disco y arma las escenas de prueba con
/// `construirEscena`, a partir de los dorados y el catálogo de `test/fixtures`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/visual/escena/acabados.dart';
import 'package:linforge/visual/escena/escena.dart';

const _carpeta = 'assets/visor3d';

Map<String, Object?> _leerJson(String ruta) =>
    (jsonDecode(File(ruta).readAsStringSync()) as Map).cast<String, Object?>();

String _escenaDeDorado(String dorado) {
  final catalogo = Catalogo.fromJson(
    _leerJson('test/fixtures/entradas/catalogo.json'),
  );
  final esperado =
      _leerJson('test/fixtures/dorados/$dorado.json')['esperado']! as Map;
  final modelo = ModeloPiezas.fromJson(
    (esperado['modelo']! as Map).cast<String, Object?>(),
  );
  return jsonEncode(
    construirEscena(modelo, catalogo, acabadoPorDefecto).toJson(),
  );
}

ContentType _tipo(String ruta) {
  final ext = ruta.contains('.') ? ruta.split('.').last.toLowerCase() : '';
  return switch (ext) {
    'html' => ContentType('text', 'html', charset: 'utf-8'),
    'js' || 'mjs' => ContentType('text', 'javascript', charset: 'utf-8'),
    'json' => ContentType('application', 'json', charset: 'utf-8'),
    'png' => ContentType('image', 'png'),
    'txt' => ContentType('text', 'plain', charset: 'utf-8'),
    _ => ContentType('application', 'octet-stream'),
  };
}

Future<void> _atender(HttpRequest peticion) async {
  final r = peticion.response;
  try {
    final segmentos = peticion.uri.pathSegments;
    final ruta = segmentos.isEmpty || segmentos.last.isEmpty
        ? 'index.html'
        : segmentos.join('/');
    if (peticion.method != 'GET' || segmentos.contains('..')) {
      r.statusCode = HttpStatus.methodNotAllowed;
      return;
    }
    r.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
    if (ruta == 'prueba/reja.json' || ruta == 'prueba/porton.json') {
      final dorado = ruta == 'prueba/reja.json'
          ? 'reja_1200x1000'
          : 'porton_3000x2200';
      r.headers.contentType = _tipo(ruta);
      r.write(_escenaDeDorado(dorado));
      return;
    }
    final archivo = File('$_carpeta/$ruta');
    if (!archivo.existsSync()) {
      r.statusCode = HttpStatus.notFound;
      return;
    }
    r.headers.contentType = _tipo(ruta);
    await r.addStream(archivo.openRead());
  } on Object catch (e) {
    r.statusCode = HttpStatus.internalServerError;
    r.write('$e');
  } finally {
    await r.close();
  }
}

Future<void> main(List<String> args) async {
  final puerto = args.isEmpty ? 8090 : int.parse(args.first);
  final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, puerto);
  stdout.writeln('Visor 3D en http://localhost:$puerto/index.html?prueba=reja');
  stdout.writeln('También: ?prueba=porton. Ctrl+C para cerrar.');
  await for (final p in servidor) {
    await _atender(p);
  }
}
