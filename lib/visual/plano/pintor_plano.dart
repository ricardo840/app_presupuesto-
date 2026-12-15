/// Pinta un [Plano] ajustado al espacio disponible (`docs/VISUAL.md` §2).
/// El zoom y el desplazamiento los pone quien lo use (F5-T2).
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import 'disposicion.dart';
import 'plano.dart';

/// Colores y letra del plano. La capa visual no importa `ui`: la interfaz lo
/// arma desde su `Paleta` (perfil: `textoSuave`, lámina: `borde`, cotas:
/// `acento`) y `Estilo.familia`.
class EstiloPlano {
  const EstiloPlano({
    required this.perfil,
    required this.lamina,
    required this.contorno,
    required this.cota,
    required this.texto,
    required this.fondo,
    this.familiaLetra,
    this.tamanoTexto = 14,
  });

  final Color perfil;
  final Color lamina;
  final Color contorno;
  final Color cota;
  final Color texto;

  /// Fondo sobre el que se pinta; va detrás de cada texto de cota.
  final Color fondo;
  final String? familiaLetra;

  /// Tamaño del texto de las cotas, en píxeles lógicos.
  final double tamanoTexto;

  @override
  bool operator ==(Object other) =>
      other is EstiloPlano &&
      perfil == other.perfil &&
      lamina == other.lamina &&
      contorno == other.contorno &&
      cota == other.cota &&
      texto == other.texto &&
      fondo == other.fondo &&
      familiaLetra == other.familiaLetra &&
      tamanoTexto == other.tamanoTexto;

  @override
  int get hashCode => Object.hash(
    perfil,
    lamina,
    contorno,
    cota,
    texto,
    familiaLetra,
    tamanoTexto,
  );
}

/// `CustomPainter` del plano. No calcula nada del trabajo: pinta lo que da
/// `disponerPlano`.
class PintorPlano extends CustomPainter {
  const PintorPlano({required this.plano, required this.estilo});

  final Plano plano;
  final EstiloPlano estilo;

  TextPainter _medidor(String texto) => TextPainter(
    text: TextSpan(
      text: texto,
      style: TextStyle(
        color: estilo.texto,
        fontFamily: estilo.familiaLetra,
        fontSize: estilo.tamanoTexto,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final d = disponerPlano(plano, size, (t) {
      final tp = _medidor(t);
      final s = tp.size;
      tp.dispose();
      return s;
    });

    final contorno = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = estilo.contorno;
    for (final f in d.formas) {
      final ruta = Path()..addPolygon(f.puntos, true);
      final relleno = Paint()
        ..style = PaintingStyle.fill
        ..color = f.forma.tipo == TipoForma.perfil
            ? estilo.perfil
            : estilo.lamina;
      canvas.drawPath(ruta, relleno);
      canvas.drawPath(ruta, contorno);
    }

    final linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = estilo.cota;
    final referencia = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = estilo.cota.withValues(alpha: 0.5);
    final fondo = Paint()..color = estilo.fondo;
    for (final k in d.cotas) {
      for (final r in k.referencias) {
        canvas.drawLine(r.$1, r.$2, referencia);
      }
      canvas.drawLine(k.linea.$1, k.linea.$2, linea);
      for (final m in k.marcas) {
        canvas.drawLine(m.$1, m.$2, linea);
      }
      // El fondo detrás del texto evita que una línea lo cruce.
      canvas.drawRect(k.rectTexto.inflate(1), fondo);
      final tp = _medidor(k.cota.texto);
      canvas.save();
      canvas.translate(k.rectTexto.center.dx, k.rectTexto.center.dy);
      if (k.giro != 0) canvas.rotate(k.giro);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
      tp.dispose();
    }

    // Marcas de armado: guía y punto sobre la pieza, y el círculo con la letra.
    final relleno = Paint()..color = estilo.fondo;
    final borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = estilo.cota;
    final guia = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = estilo.cota;
    for (final m in d.marcas) {
      final a = m.ancla;
      if (a != null) {
        canvas.drawLine(a, m.centro, guia);
        canvas.drawCircle(a, 2.5, Paint()..color = estilo.cota);
      }
    }
    for (final m in d.marcas) {
      canvas.drawCircle(m.centro, m.radio, relleno);
      canvas.drawCircle(m.centro, m.radio, borde);
      final tp = _medidor(m.texto);
      tp.paint(canvas, m.centro - Offset(tp.width / 2, tp.height / 2));
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(PintorPlano old) =>
      old.plano != plano || old.estilo != estilo;
}
