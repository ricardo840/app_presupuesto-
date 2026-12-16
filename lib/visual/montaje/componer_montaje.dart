/// Montaje sobre la foto (`docs/VISUAL.md` §4): el dibujo del trabajo
/// deformado en perspectiva sobre la foto del lugar, en una sola imagen.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;
import 'package:flutter/widgets.dart' show Matrix4, TextDirection;

import '../error_visual.dart';
import '../plano/pintor_plano.dart';
import '../plano/plano.dart';
import 'homografia.dart';

/// Lado más largo, en píxeles, de la imagen compuesta.
const double ladoMaximoMontaje = 1600;

/// Lado más largo del dibujo antes de deformarlo: da una escala fija a las
/// líneas del contorno, venga el plano del tamaño que venga.
const double _ladoDelDibujo = 1000;

/// El plano tal como se deforma: relleno, sin cotas ni marcas.
Plano planoParaMontaje(Plano p) =>
    Plano(caja: p.caja, formas: p.formas, cotas: const []);

/// Tamaño del rectángulo del dibujo (origen de la homografía), con la
/// proporción de la caja del plano.
Size tamanoDelDibujo(Plano plano) {
  final c = plano.caja;
  if (!(c.ancho > 0) || !(c.alto > 0)) return Size.zero;
  final k = _ladoDelDibujo / math.max(c.ancho, c.alto);
  return Size(c.ancho * k, c.alto * k);
}

/// Pinta el dibujo deformado con [homografia] (del rectángulo del dibujo a
/// los puntos), con la [opacidad] dada. El lienzo ya debe estar en las
/// coordenadas de los puntos.
void pintarDibujoDeformado(
  Canvas canvas, {
  required Plano plano,
  required EstiloPlano estilo,
  required Matrix4 homografia,
  required double opacidad,
  required Rect limite,
}) {
  final tam = tamanoDelDibujo(plano);
  canvas.saveLayer(
    limite,
    Paint()..color = Color.fromRGBO(255, 255, 255, opacidad.clamp(0.0, 1.0)),
  );
  canvas.transform(homografia.storage);
  PintorPlano(
    plano: planoParaMontaje(plano),
    estilo: estilo,
  ).paint(canvas, tam);
  canvas.restore();
}

/// Compone el montaje y devuelve un PNG. [puntos] están en píxeles de la
/// foto original, en el orden sup-izq, sup-der, inf-der, inf-izq. Lanza
/// `ErrorVisual('puntos_invalidos')` si no forman un cuadrilátero válido y
/// `FormatException` si la foto no se puede leer (la interfaz lo traduce).
Future<Uint8List> componerMontaje({
  required Uint8List foto,
  required Plano plano,
  required List<Offset> puntos,
  required double opacidad,
  required EstiloPlano estilo,
  required String leyenda,
}) async {
  final tam = tamanoDelDibujo(plano);
  if (tam.isEmpty) {
    throw const ErrorVisual('puntos_invalidos', detalle: 'plano');
  }
  final Codec codec;
  try {
    codec = await instantiateImageCodec(foto);
  } on Exception {
    throw const FormatException('foto ilegible');
  }
  final marco = await codec.getNextFrame();
  codec.dispose();
  final imagen = marco.image;
  final ancho = imagen.width.toDouble(), alto = imagen.height.toDouble();
  final k = math.min(1.0, ladoMaximoMontaje / math.max(ancho, alto));
  final salida = Size((ancho * k).roundToDouble(), (alto * k).roundToDouble());
  final escalados = [for (final p in puntos) p * k];
  final h = calcularHomografia(tam, escalados);

  final grabador = PictureRecorder();
  final canvas = Canvas(grabador, Offset.zero & salida);
  canvas.drawImageRect(
    imagen,
    Rect.fromLTWH(0, 0, ancho, alto),
    Offset.zero & salida,
    Paint()..filterQuality = FilterQuality.medium,
  );
  imagen.dispose();
  pintarDibujoDeformado(
    canvas,
    plano: plano,
    estilo: estilo,
    homografia: h,
    opacidad: opacidad,
    limite: Offset.zero & salida,
  );
  _pintarLeyenda(canvas, salida, leyenda, estilo);
  final imagenFinal = await grabador.endRecording().toImage(
    salida.width.round(),
    salida.height.round(),
  );
  final datos = await imagenFinal.toByteData(format: ImageByteFormat.png);
  imagenFinal.dispose();
  if (datos == null) throw const FormatException('foto ilegible');
  return datos.buffer.asUint8List();
}

/// Leyenda en la esquina inferior derecha, sobre una franja para que se lea
/// en cualquier foto.
void _pintarLeyenda(Canvas canvas, Size lienzo, String texto, EstiloPlano e) {
  final tamano = math.max(12.0, lienzo.width * 0.022);
  final tp = TextPainter(
    text: TextSpan(
      text: texto,
      style: TextStyle(
        color: const Color(0xFFFFFFFF),
        fontFamily: e.familiaLetra,
        fontSize: tamano,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final margen = tamano * 0.5;
  final caja = Rect.fromLTWH(
    lienzo.width - tp.width - 2 * margen,
    lienzo.height - tp.height - 2 * margen,
    tp.width + 2 * margen,
    tp.height + 2 * margen,
  );
  canvas.drawRect(caja, Paint()..color = const Color(0x99000000));
  tp.paint(canvas, caja.topLeft + Offset(margen, margen));
  tp.dispose();
}
