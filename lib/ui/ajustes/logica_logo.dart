/// Prepara la foto elegida como logo del taller.
library;

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Lado más largo del logo guardado: basta para el encabezado del PDF y
/// mantiene chico el documento `negocio` (D-045).
const int ladoMaximoLogo = 512;

/// Reduce la foto a [ladoMaximoLogo] px por el lado más largo (sin agrandarla),
/// la vuelve PNG y la devuelve en base64. Lanza [FormatException] si los bytes
/// no son una imagen.
Future<String> logoDesdeFoto(Uint8List foto) async {
  try {
    final original = await _decodificar(foto);
    final ancho = original.width;
    final alto = original.height;
    var imagen = original;
    if (ancho > ladoMaximoLogo || alto > ladoMaximoLogo) {
      original.dispose();
      imagen = await _decodificar(
        foto,
        ancho: ancho >= alto ? ladoMaximoLogo : null,
        alto: ancho >= alto ? null : ladoMaximoLogo,
      );
    }
    final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
    imagen.dispose();
    if (datos == null) throw const FormatException('No se pudo crear el PNG');
    return base64Encode(
      datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes),
    );
  } on FormatException {
    rethrow;
  } catch (e) {
    throw FormatException('La foto no es una imagen legible: $e');
  }
}

Future<ui.Image> _decodificar(Uint8List bytes, {int? ancho, int? alto}) async {
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: ancho,
    targetHeight: alto,
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}
