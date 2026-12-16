/// PDF del presupuesto, tamaño carta (`docs/VISUAL.md` §5): hoja 1 para el
/// cliente y hoja interna opcional para el taller. El plano va en vectores.
library;

import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Color, Matrix4, Offset, Size;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../cortes/dibujo_cortes.dart';
import '../plano/disposicion.dart';
import '../plano/pintor_plano.dart';
import '../plano/plano.dart';
import 'datos_pdf.dart';
import 'textos_pdf.dart';

/// Colores del plano sobre papel blanco (los de la paleta clara de la app).
const EstiloPlano estiloPlanoPdf = EstiloPlano(
  perfil: Color(0xFF475467),
  lamina: Color(0xFFB9C2CF),
  contorno: Color(0xFF1B2430),
  cota: Color(0xFFB5430A),
  texto: Color(0xFF1B2430),
  fondo: Color(0xFFFFFFFF),
  tamanoTexto: 9,
);

const double _margen = 36;
const double _tamanoBase = 10;

PdfColor _color(Color c, [double mezclaConBlanco = 0]) => PdfColor(
  c.r + (1 - c.r) * mezclaConBlanco,
  c.g + (1 - c.g) * mezclaConBlanco,
  c.b + (1 - c.b) * mezclaConBlanco,
);

/// Arma el PDF. [comprimir] se apaga solo en pruebas, para contar las hojas.
Future<Uint8List> construirPdf(
  DatosPdf datos,
  FuentesPdf fuentes, {
  bool comprimir = true,
}) {
  final normal = pw.Font.ttf(fuentes.normal);
  final negrita = pw.Font.ttf(fuentes.negrita);
  final doc = pw.Document(
    compress: comprimir,
    title: datos.titulo,
    author: datos.negocio,
    theme: pw.ThemeData.withFont(base: normal, bold: negrita),
  );
  final trazo = _Trazo(normal, negrita);

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.letter,
      margin: const pw.EdgeInsets.all(_margen),
      build: (ctx) => _hojaCliente(datos, trazo),
    ),
  );
  final interna = datos.interna;
  if (interna != null) {
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(_margen),
        build: (ctx) => _hojaInterna(interna, trazo),
      ),
    );
  }
  return doc.save();
}

pw.TextStyle _estilo(double t, {bool negrita = false, PdfColor? color}) =>
    pw.TextStyle(
      fontSize: t,
      color: color,
      fontWeight: negrita ? pw.FontWeight.bold : pw.FontWeight.normal,
    );

pw.Widget _hojaCliente(DatosPdf d, _Trazo trazo) {
  final h = contenidoHoja(d);
  final gris = _color(estiloPlanoPdf.perfil);

  pw.Widget? logo;
  if (d.logo != null) {
    try {
      logo = pw.Image(
        pw.MemoryImage(d.logo!),
        height: 48,
        fit: pw.BoxFit.contain,
      );
    } catch (_) {
      logo = null; // un logo ilegible no debe tirar el presupuesto
    }
  }

  final imagen = d.montaje != null
      ? pw.Image(pw.MemoryImage(d.montaje!), fit: pw.BoxFit.contain)
      : d.plano != null
      ? trazo.plano(d.plano!)
      : null;

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (logo != null) ...[logo, pw.SizedBox(width: 10)],
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(h.negocio, style: _estilo(16, negrita: true)),
                for (final c in h.contacto)
                  pw.Text(c, style: _estilo(9, color: gris)),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(h.folio, style: _estilo(13, negrita: true)),
              pw.Text(h.fecha, style: _estilo(9, color: gris)),
            ],
          ),
        ],
      ),
      pw.Divider(thickness: 0.8),
      if (h.cliente.isNotEmpty) pw.Text(h.cliente, style: _estilo(_tamanoBase)),
      if (h.lugar.isNotEmpty) pw.Text(h.lugar, style: _estilo(_tamanoBase)),
      pw.SizedBox(height: 6),
      pw.Expanded(child: imagen ?? pw.SizedBox()),
      if (h.leyendas.contains(leyendaIlustrativa))
        pw.Text(
          leyendaIlustrativa,
          style: _estilo(8, color: gris),
          textAlign: pw.TextAlign.center,
        ),
      pw.SizedBox(height: 8),
      pw.Text(h.titulo, style: _estilo(13, negrita: true)),
      pw.SizedBox(height: 3),
      pw.Text(h.descripcion, style: _estilo(_tamanoBase)),
      pw.SizedBox(height: 8),
      for (final r in h.renglones) _fila(r.$1, r.$2, _tamanoBase),
      pw.Divider(thickness: 0.5),
      _fila(h.total.$1, h.total.$2, 13, negrita: true),
      if (h.condiciones.isNotEmpty) ...[
        pw.SizedBox(height: 8),
        pw.Text('Condiciones', style: _estilo(_tamanoBase, negrita: true)),
        for (final c in h.condiciones)
          pw.Text('${c.$1}: ${c.$2}', style: _estilo(9)),
      ],
      if (d.ejemplo) ...[
        pw.SizedBox(height: 6),
        pw.Text(
          leyendaEjemplo,
          style: _estilo(9, negrita: true, color: _color(estiloPlanoPdf.cota)),
        ),
      ],
    ],
  );
}

pw.Widget _fila(String a, String b, double t, {bool negrita = false}) =>
    pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(a, style: _estilo(t, negrita: negrita)),
          pw.Text(b, style: _estilo(t, negrita: negrita)),
        ],
      ),
    );

List<pw.Widget> _hojaInterna(PaginaInternaPdf i, _Trazo trazo) {
  final armado = i.armado;
  return [
    pw.Text(
      avisoTaller,
      style: _estilo(13, negrita: true, color: _color(estiloPlanoPdf.cota)),
    ),
    pw.SizedBox(height: 8),
    if (armado != null) ...[
      pw.SizedBox(
        width: double.infinity,
        height: 250,
        child: trazo.plano(armado),
      ),
      pw.SizedBox(height: 8),
      _tabla(columnasMarcas, [
        for (final m in armado.marcas)
          filaMarca(m.marca, [
            m.nombre,
            m.material,
            '${m.cantidad}',
            m.largo ?? '',
            m.corte ?? '',
          ]),
      ]),
    ],
    for (final t in i.tablas) ...[
      pw.SizedBox(height: 10),
      pw.Text(t.titulo, style: _estilo(_tamanoBase, negrita: true)),
      pw.SizedBox(height: 3),
      _tabla(t.columnas, t.filas),
    ],
    ..._dibujosDeCortes(i, trazo),
  ];
}

const double _altoEsquinaPdf = altoTramoDibujo;
const String textoDibujosCortesPdf = 'Dibujo de los cortes';
const double _anchoDibujoPdf = 170;

/// Esquinas a inglete y tramos con sus cortes, en vectores. Van tres por
/// renglón para que la hoja del taller siga en una sola página.
List<pw.Widget> _dibujosDeCortes(PaginaInternaPdf i, _Trazo trazo) {
  if (i.tramos.isEmpty && i.esquinas.isEmpty) return const [];
  final medida = i.escribirMedida ?? (double mm) => '${mm.round()} mm';
  pw.Widget celda(String titulo, double alto, pw.Widget dibujo) => pw.SizedBox(
    width: _anchoDibujoPdf,
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(titulo, style: _estilo(7, negrita: true), maxLines: 1),
        pw.SizedBox(height: alto, width: _anchoDibujoPdf, child: dibujo),
      ],
    ),
  );
  return [
    pw.SizedBox(height: 8),
    pw.Text(textoDibujosCortesPdf, style: _estilo(_tamanoBase, negrita: true)),
    pw.SizedBox(height: 2),
    pw.Wrap(
      spacing: 12,
      runSpacing: 2,
      children: [
        for (final e in i.esquinas)
          celda(
            '${e.letraHorizontal} con ${e.letraVertical} · ${e.material}',
            _altoEsquinaPdf,
            trazo.esquina(e, medida),
          ),
        for (final t in i.tramos)
          celda(
            '${t.nombre} · tramo ${t.numero}',
            altoTramoDibujo,
            trazo.tramo(t, medida),
          ),
      ],
    ),
  ];
}

pw.Widget _tabla(List<String> columnas, List<List<String>> filas) =>
    pw.TableHelper.fromTextArray(
      headers: columnas,
      data: filas,
      cellStyle: _estilo(8),
      headerStyle: _estilo(8, negrita: true),
      headerDecoration: pw.BoxDecoration(color: PdfColor.fromInt(0xFFE6EAF0)),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      border: pw.TableBorder.all(
        color: PdfColor.fromInt(0xFFB9C2CF),
        width: 0.4,
      ),
      cellAlignment: pw.Alignment.centerLeft,
    );

/// Dibuja el plano con las primitivas de `disponerPlano`, midiendo con la
/// letra del PDF. El eje Y del PDF va hacia arriba.
class _Trazo {
  const _Trazo(this.normal, this.negrita);

  final pw.Font normal;
  final pw.Font negrita;

  pw.Widget plano(Plano plano, {EstiloPlano estiloPlano = estiloPlanoPdf}) =>
      pw.Builder(
        builder: (ctx) {
          final fuente = normal.getFont(ctx);
          return pw.CustomPaint(
            painter: (g, tam) => _pintar(g, tam, plano, estiloPlano, fuente),
          );
        },
      );

  pw.Widget tramo(DibujoTramo t, String Function(double mm) medida) =>
      pw.Builder(
        builder: (ctx) {
          final fuente = normal.getFont(ctx);
          return pw.CustomPaint(
            painter: (g, tam) => _pintarTramo(g, tam, t, medida, fuente),
          );
        },
      );

  pw.Widget esquina(EsquinaInglete e, String Function(double mm) medida) =>
      pw.Builder(
        builder: (ctx) {
          final fuente = normal.getFont(ctx);
          return pw.CustomPaint(
            painter: (g, tam) => _pintarEsquina(g, tam, e, medida, fuente),
          );
        },
      );

  void _poligono(PdfGraphics g, PdfPoint tam, List<Punto2> pts) {
    for (var k = 0; k < pts.length; k++) {
      final y = tam.y - pts[k].y;
      k == 0 ? g.moveTo(pts[k].x, y) : g.lineTo(pts[k].x, y);
    }
    g.closePath();
  }

  void _pintarTramo(
    PdfGraphics g,
    PdfPoint tam,
    DibujoTramo t,
    String Function(double mm) medida,
    PdfFont fuente,
  ) {
    const e = estiloPlanoPdf;
    const tt = 7.0;
    final d = disponerTramo(
      t,
      tam.x,
      medida,
      (s) => fuente.stringMetrics(limpiarEspacios(s)).advanceWidth * tt,
    );
    g.setLineWidth(0.8);
    g.setStrokeColor(_color(e.contorno));
    g.setFillColor(_color(e.lamina, 0.4));
    for (final w in d.desperdicios) {
      _poligono(g, tam, w);
      g.fillPath();
    }
    for (final pz in d.piezas) {
      g.setFillColor(_color(e.perfil, 0.65));
      _poligono(g, tam, pz.puntos);
      g.fillAndStrokePath();
      if (pz.textos.isNotEmpty) {
        g.setFillColor(_color(e.texto));
        _texto(
          g,
          fuente,
          tt,
          pz.textos.first,
          pz.centro.x,
          tam.y - pz.centro.y,
        );
      }
    }
    final b = d.barra;
    g
      ..drawRect(b.izq, tam.y - b.abajo, b.der - b.izq, b.abajo - b.arriba)
      ..strokePath();
    if (d.textoSobrante != null && d.centroSobrante != null) {
      g.setFillColor(_color(e.texto));
      _texto(
        g,
        fuente,
        tt,
        d.textoSobrante!,
        d.centroSobrante!.x,
        tam.y - d.centroSobrante!.y,
      );
    }
    g.setLineWidth(1);
    g.setStrokeColor(_color(e.cota));
    for (final c in d.cortes) {
      g
        ..moveTo(c.abajo.x, tam.y - c.abajo.y)
        ..lineTo(c.arriba.x, tam.y - c.arriba.y)
        ..lineTo(c.circulo.x, tam.y - c.circulo.y - d.radioCirculo)
        ..strokePath();
      g
        ..setFillColor(_color(e.fondo))
        ..drawEllipse(
          c.circulo.x,
          tam.y - c.circulo.y,
          d.radioCirculo,
          d.radioCirculo,
        )
        ..fillAndStrokePath();
      g.setFillColor(_color(e.cota));
      _texto(g, fuente, 6, '${c.numero}', c.circulo.x, tam.y - c.circulo.y);
    }
  }

  void _pintarEsquina(
    PdfGraphics g,
    PdfPoint tam,
    EsquinaInglete esq,
    String Function(double mm) medida,
    PdfFont fuente,
  ) {
    const e = estiloPlanoPdf;
    const tt = 7.0;
    final d = disponerEsquina(esq, tam.x, tam.y, medida);
    g.setLineWidth(0.8);
    g.setStrokeColor(_color(e.contorno));
    for (final pts in [d.horizontal, d.vertical]) {
      g.setFillColor(_color(e.perfil, 0.65));
      _poligono(g, tam, pts);
      g.fillAndStrokePath();
    }
    g
      ..setLineWidth(1.5)
      ..setStrokeColor(_color(e.cota))
      ..moveTo(d.ingleteA.x, tam.y - d.ingleteA.y)
      ..lineTo(d.ingleteB.x, tam.y - d.ingleteB.y)
      ..strokePath();
    g.setFillColor(_color(e.texto));
    _texto(
      g,
      fuente,
      tt,
      d.textoHorizontal,
      d.centroHorizontal.x,
      tam.y - d.centroHorizontal.y,
    );
    g.saveContext();
    g.setTransform(
      Matrix4.identity()
        ..translateByDouble(
          d.centroVertical.x,
          tam.y - d.centroVertical.y,
          0,
          1,
        )
        ..rotateZ(1.5707963267948966),
    );
    _texto(g, fuente, tt, d.textoVertical, 0, 0);
    g.restoreContext();
    g.setFillColor(_color(e.cota));
    _texto(g, fuente, tt, '45°', d.centroAngulo.x, tam.y - d.centroAngulo.y);
  }

  void _pintar(
    PdfGraphics g,
    PdfPoint tam,
    Plano plano,
    EstiloPlano e,
    PdfFont fuente,
  ) {
    final t = e.tamanoTexto;
    Size medir(String s) => Size(
      fuente.stringMetrics(limpiarEspacios(s)).advanceWidth * t,
      t * 1.2,
    );
    final d = disponerPlano(plano, Size(tam.x, tam.y), medir);
    PdfPoint p(Offset o) => PdfPoint(o.dx, tam.y - o.dy);
    void linea(Offset a, Offset b) {
      final pa = p(a), pb = p(b);
      g
        ..moveTo(pa.x, pa.y)
        ..lineTo(pb.x, pb.y)
        ..strokePath();
    }

    g.setLineWidth(1);
    g.setStrokeColor(_color(e.contorno));
    for (final f in d.formas) {
      final lamina = f.forma.tipo == TipoForma.lamina;
      g.setFillColor(_color(lamina ? e.lamina : e.perfil));
      for (var i = 0; i < f.puntos.length; i++) {
        final q = p(f.puntos[i]);
        i == 0 ? g.moveTo(q.x, q.y) : g.lineTo(q.x, q.y);
      }
      g.closePath();
      g.fillAndStrokePath();
    }

    final cota = _color(e.cota);
    for (final k in d.cotas) {
      g.setStrokeColor(_color(e.cota, 0.5));
      for (final r in k.referencias) {
        linea(r.$1, r.$2);
      }
      g.setStrokeColor(cota);
      linea(k.linea.$1, k.linea.$2);
      for (final m in k.marcas) {
        linea(m.$1, m.$2);
      }
      final c = p(k.rectTexto.center);
      g.setFillColor(_color(e.fondo));
      final r = k.rectTexto.inflate(1);
      final rp = p(r.bottomLeft);
      g
        ..drawRect(rp.x, rp.y, r.width, r.height)
        ..fillPath();
      g.saveContext();
      g.setTransform(
        Matrix4.identity()
          ..translateByDouble(c.x, c.y, 0, 1)
          ..rotateZ(-k.giro),
      );
      g.setFillColor(_color(e.texto));
      _texto(g, fuente, t, k.cota.texto, 0, 0);
      g.restoreContext();
    }

    g.setLineWidth(1.5);
    for (final m in d.marcas) {
      final a = m.ancla;
      if (a != null) {
        g.setLineWidth(1);
        g.setStrokeColor(cota);
        linea(a, m.centro);
        final pa = p(a);
        g
          ..setFillColor(cota)
          ..drawEllipse(pa.x, pa.y, 2.5, 2.5)
          ..fillPath();
      }
    }
    for (final m in d.marcas) {
      final c = p(m.centro);
      g
        ..setLineWidth(1.5)
        ..setStrokeColor(cota)
        ..setFillColor(_color(e.fondo))
        ..drawEllipse(c.x, c.y, m.radio, m.radio)
        ..fillAndStrokePath();
      g.setFillColor(_color(e.texto));
      _texto(g, fuente, t, m.texto, c.x, c.y);
    }
  }

  /// Texto centrado en (x, y).
  void _texto(
    PdfGraphics g,
    PdfFont f,
    double t,
    String s,
    double x,
    double y,
  ) {
    s = limpiarEspacios(s);
    final m = f.stringMetrics(s);
    // Centrado vertical con la altura de las mayúsculas (aprox. 0.7 em).
    g.drawString(f, t, s, x - m.advanceWidth * t / 2, y - 0.35 * t);
  }
}

/// Cambia el espacio que no se parte (U+00A0) por uno normal: `drawString` no
/// lo dibuja como espacio y la cota saldría `86-5/8"`.
String limpiarEspacios(String s) => s.replaceAll('\u00A0', ' ');
