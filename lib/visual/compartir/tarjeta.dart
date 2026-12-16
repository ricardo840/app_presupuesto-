/// Imagen vertical para WhatsApp (`docs/VISUAL.md` §5): 1080 × 1350 con la
/// imagen del trabajo, el título, el total y el nombre del negocio. Se pinta
/// con `dart:ui` y siempre sobre fondo claro, venga el tema que venga.
library;

import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/painting.dart'
    show
        Alignment,
        BoxFit,
        FontWeight,
        TextAlign,
        TextDirection,
        TextPainter,
        TextSpan,
        TextStyle,
        applyBoxFit;

import '../pdf/textos_pdf.dart';
import '../plano/pintor_plano.dart';
import '../plano/plano.dart';

const double anchoTarjeta = 1080;
const double altoTarjeta = 1350;

const Color _fondo = Color(0xFFFFFFFF);
const Color _tinta = Color(0xFF1B2430);
const Color _suave = Color(0xFF667085);
const Color _acento = Color(0xFFB5430A);
const Color _recuadro = Color(0xFFF2F4F7);

/// Lo que lleva la tarjeta, ya escrito. Si hay [montaje] va en lugar del
/// [plano].
class DatosTarjeta {
  const DatosTarjeta({
    required this.negocio,
    required this.titulo,
    required this.total,
    this.plano,
    this.montaje,
    this.ejemplo = false,
  });

  final String negocio;
  final String titulo;

  /// El total ya con formato de dinero.
  final String total;
  final Plano? plano;
  final Uint8List? montaje;
  final bool ejemplo;
}

TextPainter _texto(
  String t,
  double tamano, {
  String? familia,
  Color color = _tinta,
  bool negrita = false,
  double ancho = anchoTarjeta - 120,
  int lineas = 1,
  TextAlign alinear = TextAlign.left,
}) => TextPainter(
  text: TextSpan(
    text: t,
    style: TextStyle(
      color: color,
      fontFamily: familia,
      fontSize: tamano,
      fontWeight: negrita ? FontWeight.bold : FontWeight.normal,
    ),
  ),
  textDirection: TextDirection.ltr,
  textAlign: alinear,
  maxLines: lineas,
  ellipsis: '…',
)..layout(maxWidth: ancho);

/// Pinta la tarjeta y devuelve el PNG. [estilo] es el del plano sobre fondo
/// claro; sus letras se miden en píxeles de la tarjeta.
Future<Uint8List> construirTarjeta(DatosTarjeta d, EstiloPlano estilo) async {
  final grabador = PictureRecorder();
  final lienzo = Canvas(
    grabador,
    const Rect.fromLTWH(0, 0, anchoTarjeta, altoTarjeta),
  );
  lienzo.drawRect(
    const Rect.fromLTWH(0, 0, anchoTarjeta, altoTarjeta),
    Paint()..color = _fondo,
  );

  // Recuadro de la imagen del trabajo.
  const marco = Rect.fromLTWH(60, 60, anchoTarjeta - 120, 700);
  lienzo.drawRRect(
    RRect.fromRectAndRadius(marco, const Radius.circular(24)),
    Paint()..color = _recuadro,
  );
  final montaje = d.montaje;
  if (montaje != null) {
    final codec = await instantiateImageCodec(montaje);
    final imagen = (await codec.getNextFrame()).image;
    final origen = Size(imagen.width.toDouble(), imagen.height.toDouble());
    final interior = marco.deflate(16);
    final destino = applyBoxFit(BoxFit.contain, origen, interior.size);
    final dest = Alignment.center.inscribe(destino.destination, interior);
    lienzo.drawImageRect(
      imagen,
      Offset.zero & origen,
      dest,
      Paint()..filterQuality = FilterQuality.medium,
    );
    imagen.dispose();
    codec.dispose();
  } else if (d.plano != null) {
    lienzo.save();
    lienzo.clipRect(marco);
    lienzo.translate(marco.left + 24, marco.top + 24);
    PintorPlano(
      plano: d.plano!,
      estilo: estilo,
    ).paint(lienzo, Size(marco.width - 48, marco.height - 48));
    lienzo.restore();
  }

  var y = marco.bottom + 20;
  final ilustrativa = _texto(
    leyendaIlustrativa,
    26,
    familia: estilo.familiaLetra,
    color: _suave,
  );
  ilustrativa.paint(lienzo, Offset(marco.left, y));
  y += ilustrativa.height + 36;

  final titulo = _texto(
    d.titulo,
    54,
    familia: estilo.familiaLetra,
    negrita: true,
    lineas: 2,
  );
  titulo.paint(lienzo, Offset(60, y));
  y += titulo.height + 16;

  final total = _texto(
    d.total,
    128,
    familia: estilo.familiaLetra,
    color: _acento,
    negrita: true,
  );
  total.paint(lienzo, Offset(60, y));
  y += total.height + 12;

  final negocio = _texto(
    d.negocio,
    40,
    familia: estilo.familiaLetra,
    color: _suave,
  );
  negocio.paint(lienzo, Offset(60, y));

  if (d.ejemplo) {
    final ejemplo = _texto(
      leyendaEjemplo,
      30,
      familia: estilo.familiaLetra,
      color: _acento,
      negrita: true,
      alinear: TextAlign.right,
    );
    ejemplo.paint(lienzo, Offset(60, altoTarjeta - ejemplo.height - 40));
  }

  final imagen = await grabador.endRecording().toImage(
    anchoTarjeta.toInt(),
    altoTarjeta.toInt(),
  );
  final bytes = await imagen.toByteData(format: ImageByteFormat.png);
  imagen.dispose();
  return bytes!.buffer.asUint8List();
}
