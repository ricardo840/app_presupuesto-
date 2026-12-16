/// Servidor HTTP local que entrega la página del visor 3D (D-046): el
/// WebView no carga módulos de JavaScript desde `file://`. Solo escucha en
/// 127.0.0.1 y solo atiende GET de lo que está en `assets/visor3d/`.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show AssetBundle;

class ServidorVisor {
  ServidorVisor._(this._servidor);

  final HttpServer _servidor;

  /// Arranca en un puerto libre; sirve `assets/visor3d/` desde [bundle].
  static Future<ServidorVisor> iniciar(AssetBundle bundle) async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final s = ServidorVisor._(http);
    unawaited(http.forEach((peticion) => s._atender(bundle, peticion)));
    return s;
  }

  /// Dirección de la página principal.
  Uri get inicio => Uri(
    scheme: 'http',
    host: _servidor.address.address,
    port: _servidor.port,
    path: '/index.html',
  );

  Future<void> cerrar() => _servidor.close(force: true);

  Future<void> _atender(AssetBundle bundle, HttpRequest peticion) async {
    final r = peticion.response;
    try {
      if (peticion.method != 'GET') {
        r.statusCode = HttpStatus.methodNotAllowed;
        r.headers.set(HttpHeaders.allowHeader, 'GET');
        return;
      }
      final ruta = _rutaSegura(peticion.uri);
      if (ruta == null) {
        r.statusCode = HttpStatus.notFound;
        return;
      }
      final bytes = await bundle.load('assets/visor3d/$ruta');
      r.statusCode = HttpStatus.ok;
      r.headers.contentType = _tipoDe(ruta);
      r.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      r.add(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
    } on Object {
      // Lo que no existe en el paquete de recursos o falla al leerse.
      r.statusCode = HttpStatus.notFound;
    } finally {
      await r.close();
    }
  }

  /// La ruta relativa a `assets/visor3d/`, o null si no es válida.
  static String? _rutaSegura(Uri uri) {
    final segmentos = uri.pathSegments;
    if (segmentos.isEmpty) return 'index.html';
    final limpios = [...segmentos];
    if (limpios.last.isEmpty) limpios.removeLast();
    if (limpios.isEmpty) return 'index.html';
    for (final s in limpios) {
      if (s.isEmpty ||
          s == '.' ||
          s == '..' ||
          s.contains('\\') ||
          s.contains(':') ||
          s.contains('\u0000')) {
        return null;
      }
    }
    return limpios.join('/');
  }

  static ContentType _tipoDe(String ruta) {
    final punto = ruta.lastIndexOf('.');
    final ext = punto < 0 ? '' : ruta.substring(punto + 1).toLowerCase();
    return switch (ext) {
      'html' => ContentType('text', 'html', charset: 'utf-8'),
      'js' || 'mjs' => ContentType('text', 'javascript', charset: 'utf-8'),
      'json' => ContentType('application', 'json', charset: 'utf-8'),
      'png' => ContentType('image', 'png'),
      'txt' => ContentType('text', 'plain', charset: 'utf-8'),
      _ => ContentType('application', 'octet-stream'),
    };
  }
}
