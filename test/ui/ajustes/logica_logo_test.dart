import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/ajustes/logica_logo.dart';

/// Un PNG liso del tamaño pedido.
Future<Uint8List> pngDePrueba(int ancho, int alto) async {
  final grabador = ui.PictureRecorder();
  ui.Canvas(grabador).drawRect(
    ui.Rect.fromLTWH(0, 0, ancho.toDouble(), alto.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF3366CC),
  );
  final imagen = await grabador.endRecording().toImage(ancho, alto);
  final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
  imagen.dispose();
  return datos!.buffer.asUint8List();
}

Future<(int, int)> medidas(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final f = await codec.getNextFrame();
  final r = (f.image.width, f.image.height);
  f.image.dispose();
  codec.dispose();
  return r;
}

void main() {
  testWidgets('una foto grande se reduce a 512 px por el lado largo', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final b64 = await logoDesdeFoto(await pngDePrueba(2000, 1000));
      expect(await medidas(base64Decode(b64)), (512, 256));
    });
  });

  testWidgets('una foto vertical grande se reduce por el alto', (tester) async {
    await tester.runAsync(() async {
      final b64 = await logoDesdeFoto(await pngDePrueba(600, 1200));
      expect(await medidas(base64Decode(b64)), (256, 512));
    });
  });

  testWidgets('una foto chica no se agranda', (tester) async {
    await tester.runAsync(() async {
      final b64 = await logoDesdeFoto(await pngDePrueba(100, 50));
      expect(await medidas(base64Decode(b64)), (100, 50));
    });
  });

  testWidgets('bytes que no son imagen lanzan FormatException', (tester) async {
    await tester.runAsync(() async {
      await expectLater(
        logoDesdeFoto(Uint8List.fromList([1, 2, 3, 4])),
        throwsFormatException,
      );
    });
  });
}
