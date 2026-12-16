/// Pintores del dibujo de los cortes (D-047). No calculan: trazan lo que dan
/// `disponerTramo` y `disponerEsquina`.
library;

import 'package:flutter/widgets.dart';

import '../plano/pintor_plano.dart';
import '../plano/plano.dart';
import 'dibujo_cortes.dart';

Offset _o(Punto2 p) => Offset(p.x, p.y);

TextPainter _texto(
  String t,
  EstiloPlano e, {
  Color? color,
  bool negrita = false,
}) => TextPainter(
  text: TextSpan(
    text: t,
    style: TextStyle(
      color: color ?? e.texto,
      fontFamily: e.familiaLetra,
      fontSize: e.tamanoTexto,
      fontWeight: negrita ? FontWeight.bold : FontWeight.normal,
    ),
  ),
  textDirection: TextDirection.ltr,
)..layout();

void _centrado(Canvas c, TextPainter tp, Punto2 centro) {
  tp.paint(c, _o(centro) - Offset(tp.width / 2, tp.height / 2));
  tp.dispose();
}

/// Una barra a escala con sus piezas, cortes numerados y sobrante.
class PintorTramo extends CustomPainter {
  const PintorTramo({
    required this.tramo,
    required this.estilo,
    required this.escribirMedida,
  });

  final DibujoTramo tramo;
  final EstiloPlano estilo;
  final String Function(double mm) escribirMedida;

  @override
  void paint(Canvas canvas, Size size) {
    final d = disponerTramo(tramo, size.width, escribirMedida, (t) {
      final tp = _texto(t, estilo);
      final w = tp.width;
      tp.dispose();
      return w;
    });
    final contorno = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = estilo.contorno;
    final b = d.barra;
    canvas.drawRect(
      Rect.fromLTRB(b.izq, b.arriba, b.der, b.abajo),
      Paint()..color = estilo.fondo,
    );
    final sombra = Paint()..color = estilo.lamina.withValues(alpha: 0.6);
    for (final w in d.desperdicios) {
      canvas.drawPath(
        Path()..addPolygon([for (final p in w) _o(p)], true),
        sombra,
      );
    }
    for (final pz in d.piezas) {
      final ruta = Path()..addPolygon([for (final p in pz.puntos) _o(p)], true);
      canvas.drawPath(
        ruta,
        Paint()..color = estilo.perfil.withValues(alpha: 0.35),
      );
      canvas.drawPath(ruta, contorno);
      if (pz.textos.isNotEmpty) {
        _centrado(canvas, _texto(pz.textos.first, estilo), pz.centro);
      }
    }
    canvas.drawRect(Rect.fromLTRB(b.izq, b.arriba, b.der, b.abajo), contorno);
    if (d.textoSobrante != null && d.centroSobrante != null) {
      _centrado(canvas, _texto(d.textoSobrante!, estilo), d.centroSobrante!);
    }
    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = estilo.cota;
    final relleno = Paint()..color = estilo.fondo;
    for (final c in d.cortes) {
      canvas.drawLine(_o(c.abajo), _o(c.arriba), linea);
      canvas.drawLine(
        _o(c.arriba),
        _o(c.circulo) + Offset(0, d.radioCirculo),
        linea,
      );
      canvas.drawCircle(_o(c.circulo), d.radioCirculo, relleno);
      canvas.drawCircle(_o(c.circulo), d.radioCirculo, linea);
      final tp = _texto('${c.numero}', estilo, color: estilo.cota);
      // El número cabe en el circulito: letra algo menor que la de las cotas.
      canvas.save();
      canvas.translate(c.circulo.x, c.circulo.y);
      canvas.scale(0.7);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(PintorTramo old) =>
      old.tramo != tramo || old.estilo != estilo;
}

/// La esquina a inglete vista de frente.
class PintorEsquina extends CustomPainter {
  const PintorEsquina({
    required this.esquina,
    required this.estilo,
    required this.escribirMedida,
  });

  final EsquinaInglete esquina;
  final EstiloPlano estilo;
  final String Function(double mm) escribirMedida;

  @override
  void paint(Canvas canvas, Size size) {
    final d = disponerEsquina(esquina, size.width, size.height, escribirMedida);
    final contorno = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = estilo.contorno;
    for (final pts in [d.horizontal, d.vertical]) {
      final ruta = Path()..addPolygon([for (final p in pts) _o(p)], true);
      canvas.drawPath(
        ruta,
        Paint()..color = estilo.perfil.withValues(alpha: 0.35),
      );
      canvas.drawPath(ruta, contorno);
    }
    canvas.drawLine(
      _o(d.ingleteA),
      _o(d.ingleteB),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = estilo.cota,
    );
    _centrado(canvas, _texto(d.textoHorizontal, estilo), d.centroHorizontal);
    canvas.save();
    canvas.translate(d.centroVertical.x, d.centroVertical.y);
    canvas.rotate(-1.5707963267948966);
    final tp = _texto(d.textoVertical, estilo);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    tp.dispose();
    canvas.restore();
    _centrado(
      canvas,
      _texto('45°', estilo, color: estilo.cota, negrita: true),
      d.centroAngulo,
    );
  }

  @override
  bool shouldRepaint(PintorEsquina old) =>
      old.esquina != esquina || old.estilo != estilo;
}
