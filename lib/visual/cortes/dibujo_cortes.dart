/// Dibujo de los cortes (D-047): cada tramo de compra con sus piezas en el
/// orden del plan de cortes, y cada esquina a inglete. Dart puro: da la
/// geometría; los pintores de pantalla y de PDF solo la trazan.
library;

import 'dart:math' as math;

import '../../motor/catalogo/catalogo.dart';
import '../../motor/catalogo/derivados.dart';
import '../../motor/medicion/medir.dart';
import '../../motor/medicion/modelo.dart';
import '../plano/armado.dart';
import '../plano/plano.dart';

const double _tolLargo = 0.05;
const double _tolEje = 0.5;

/// Una pieza colocada en un tramo. Posiciones en mm sobre la orilla larga.
class PiezaColocada {
  const PiezaColocada({
    required this.inicio,
    required this.fin,
    required this.letra,
    required this.largo,
    required this.esInglete,
    required this.esEmpalme,
    this.corteIzquierdo,
    this.corteDerecho,
  });

  final double inicio;
  final double fin;

  /// Letra del armado; `null` en las partes de un empalme.
  final String? letra;
  final double largo;
  final bool esInglete;

  /// Parte de una pieza más larga que el tramo.
  final bool esEmpalme;

  /// Número del corte de cada extremo; `null` si el extremo no necesita corte
  /// propio (punta de fábrica o corte anterior).
  final int? corteIzquierdo;
  final int? corteDerecho;
}

/// Un corte del tramo.
class CorteTramo {
  const CorteTramo({
    required this.numero,
    required this.posicion,
    required this.anguloGrados,
  });

  /// Orden en que se hace, de izquierda a derecha, desde 1.
  final int numero;

  /// Sobre la orilla larga, en mm.
  final double posicion;

  /// 0 recto; +45 en la punta izquierda de una pieza (la barra se achica
  /// hacia la derecha por arriba) y -45 en la derecha.
  final double anguloGrados;

  bool get esInclinado => anguloGrados != 0;
}

/// Una barra comprada con lo que se corta de ella.
class DibujoTramo {
  const DibujoTramo({
    required this.articulo,
    required this.nombre,
    required this.numero,
    required this.largoBarra,
    required this.caraMm,
    required this.piezas,
    required this.cortes,
    required this.sobrante,
  });

  final String articulo;
  final String nombre;

  /// Desde 1, dentro de su perfil.
  final int numero;
  final double largoBarra;

  /// Ancho que se ve de frente del perfil, en mm.
  final double caraMm;
  final List<PiezaColocada> piezas;
  final List<CorteTramo> cortes;
  final double sobrante;

  List<CorteTramo> get cortesInclinados => [
    for (final c in cortes)
      if (c.esInclinado) c,
  ];
}

/// Un par de letras de piezas a inglete que se juntan en una esquina.
class EsquinaInglete {
  const EsquinaInglete({
    required this.letraHorizontal,
    required this.letraVertical,
    required this.articulo,
    required this.material,
    required this.caraMm,
    required this.largoHorizontal,
    required this.largoVertical,
  });

  final String letraHorizontal;
  final String letraVertical;
  final String articulo;
  final String material;
  final double caraMm;
  final double largoHorizontal;
  final double largoVertical;
}

String? _letraDe(List<GrupoArmado> grupos, Pieza p) {
  for (final g in grupos) {
    if (g.articulo == p.articulo &&
        g.corte == p.corte &&
        (g.largo - p.largo).abs() < 0.005) {
      return g.marca;
    }
  }
  return null;
}

double _cara(Catalogo catalogo, String articulo) {
  final d = catalogo.derivados(articulo);
  return d is DerivadosPerfil ? d.caraMm : 0;
}

/// Un [DibujoTramo] por cada barra de cada plan de [medicion], en su orden.
List<DibujoTramo> dibujarTramos(
  ModeloPiezas modelo,
  Medicion medicion,
  Catalogo catalogo,
) {
  final grupos = gruposDeArmado(modelo, catalogo);
  final kerf = catalogo.constantes.kerfMm;
  final res = <DibujoTramo>[];
  for (final e in medicion.cortes.entries) {
    final art = catalogo.articulo(e.key);
    final tramo = art.largoTramoMm ?? 0;
    final cara = _cara(catalogo, e.key);
    final plan = e.value;
    // Las piezas más largas que el tramo salen partidas: no se buscan.
    final candidatas = [
      for (final p in modelo.piezas)
        if (p.articulo == e.key && p.largo <= tramo + _tolLargo) p,
    ];
    final restantes = [for (final p in candidatas) p.cantidad];

    for (var b = 0; b < plan.barras.length; b++) {
      final largos = plan.barras[b];
      final sobrante = plan.sobrantesMm[b];
      final piezas = <PiezaColocada>[];
      final cortes = <CorteTramo>[];
      var x = 0.0;
      var numero = 0;
      bool? anteriorInglete;
      for (var i = 0; i < largos.length; i++) {
        final largo = largos[i];
        int? j;
        for (var k = 0; k < candidatas.length; k++) {
          if (restantes[k] > 0 &&
              (candidatas[k].largo - largo).abs() <= _tolLargo) {
            j = k;
            break;
          }
        }
        if (j != null) restantes[j]--;
        final pieza = j == null ? null : candidatas[j];
        final inglete = pieza?.corte == TipoCorte.inglete;
        final ultima = i == largos.length - 1;

        int? izq;
        if (inglete || anteriorInglete == true) {
          izq = ++numero;
          cortes.add(
            CorteTramo(
              numero: izq,
              posicion: x,
              anguloGrados: inglete ? 45 : 0,
            ),
          );
        }
        int? der;
        // Una pieza recta que llena la barra no necesita corte.
        if (inglete || !(ultima && sobrante.abs() <= _tolLargo)) {
          der = ++numero;
          cortes.add(
            CorteTramo(
              numero: der,
              posicion: x + largo,
              anguloGrados: inglete ? -45 : 0,
            ),
          );
        }
        piezas.add(
          PiezaColocada(
            inicio: x,
            fin: x + largo,
            letra: pieza == null ? null : _letraDe(grupos, pieza),
            largo: largo,
            esInglete: inglete,
            esEmpalme: pieza == null,
            corteIzquierdo: izq,
            corteDerecho: der,
          ),
        );
        anteriorInglete = inglete;
        x += largo + kerf;
      }
      res.add(
        DibujoTramo(
          articulo: e.key,
          nombre: art.nombre,
          numero: b + 1,
          largoBarra: tramo,
          caraMm: cara,
          piezas: piezas,
          cortes: cortes,
          sobrante: sobrante,
        ),
      );
    }
  }
  return res;
}

int _porLetra(String a, String b) =>
    a.length != b.length ? a.length - b.length : a.compareTo(b);

/// Cada par distinto de letras (horizontal, vertical) de piezas a inglete que
/// se tocan en una esquina, en orden de letra.
List<EsquinaInglete> esquinasInglete(ModeloPiezas modelo, Catalogo catalogo) {
  final grupos = gruposDeArmado(modelo, catalogo);
  final horizontales = <Pieza>[];
  final verticales = <Pieza>[];
  for (final p in modelo.piezas) {
    final a = p.p0, b = p.p1;
    if (p.corte != TipoCorte.inglete || a == null || b == null) continue;
    if (_letraDe(grupos, p) == null) continue;
    final dx = (b.x - a.x).abs(), dy = (b.y - a.y).abs();
    if (dy <= _tolEje && dx > _tolEje) horizontales.add(p);
    if (dx <= _tolEje && dy > _tolEje) verticales.add(p);
  }
  final vistos = <String>{};
  final res = <EsquinaInglete>[];
  for (final h in horizontales) {
    for (final v in verticales) {
      final lh = _letraDe(grupos, h)!, lv = _letraDe(grupos, v)!;
      if (vistos.contains('$lh|$lv')) continue;
      final cara = math.max(
        _cara(catalogo, h.articulo),
        _cara(catalogo, v.articulo),
      );
      final hy = h.p0!.y, vx = v.p0!.x;
      final extremoH = [
        h.p0!,
        h.p1!,
      ].any((e) => (e.x - vx).abs() <= cara + _tolEje);
      final extremoV = [
        v.p0!,
        v.p1!,
      ].any((e) => (e.y - hy).abs() <= cara + _tolEje);
      if (!extremoH || !extremoV) continue;
      vistos.add('$lh|$lv');
      res.add(
        EsquinaInglete(
          letraHorizontal: lh,
          letraVertical: lv,
          articulo: h.articulo,
          material: catalogo.articulo(h.articulo).nombre,
          caraMm: cara,
          largoHorizontal: h.largo,
          largoVertical: v.largo,
        ),
      );
    }
  }
  res.sort((a, b) {
    final c = _porLetra(a.letraHorizontal, b.letraHorizontal);
    return c != 0 ? c : _porLetra(a.letraVertical, b.letraVertical);
  });
  return res;
}

// ------------------------------------------------------------ geometría

/// Una pieza ya ubicada en la franja, en unidades de dibujo.
class PiezaDispuesta {
  const PiezaDispuesta({
    required this.puntos,
    required this.centro,
    required this.textos,
  });

  final List<Punto2> puntos;
  final Punto2 centro;

  /// Líneas de texto de la pieza, de arriba abajo (letra y largo); puede
  /// venir vacío si no caben.
  final List<String> textos;
}

/// Un corte ya ubicado: la línea y el circulito con su número.
class CorteDispuesto {
  const CorteDispuesto({
    required this.numero,
    required this.abajo,
    required this.arriba,
    required this.circulo,
    required this.esInclinado,
  });

  final int numero;
  final Punto2 abajo;
  final Punto2 arriba;
  final Punto2 circulo;
  final bool esInclinado;
}

/// El tramo listo para trazar.
class TramoDispuesto {
  const TramoDispuesto({
    required this.ancho,
    required this.alto,
    required this.barra,
    required this.radioCirculo,
    required this.piezas,
    required this.cortes,
    required this.desperdicios,
    required this.textoSobrante,
    required this.centroSobrante,
  });

  final double ancho;
  final double alto;

  /// Contorno de la barra entera: izquierda, arriba, derecha, abajo.
  final ({double izq, double arriba, double der, double abajo}) barra;
  final double radioCirculo;
  final List<PiezaDispuesta> piezas;
  final List<CorteDispuesto> cortes;

  /// Triángulos de los ingletes y sobrante, para sombrear.
  final List<List<Punto2>> desperdicios;
  final String? textoSobrante;
  final Punto2? centroSobrante;
}

/// Alto de la franja de la barra, en unidades de dibujo.
const double altoBarraDibujo = 30;

/// Alto total del dibujo de un tramo (circulitos, barra y margen).
const double altoTramoDibujo = 2 * 8 + 6 + altoBarraDibujo + 2;

/// Ubica el tramo en [ancho] unidades. Largo y posiciones a escala; la
/// inclinación de los 45° usa el alto de la franja para que se vea. [anchoTexto]
/// mide un texto con el tamaño de letra del pintor.
TramoDispuesto disponerTramo(
  DibujoTramo t,
  double ancho,
  String Function(double mm) escribirMedida,
  double Function(String) anchoTexto,
) {
  const r = 8.0;
  const margenIzq = 2.0;
  final util = ancho - 2 * margenIzq;
  final escala = t.largoBarra > 0 ? util / t.largoBarra : 0.0;
  final arriba = 2 * r + 6;
  final abajo = arriba + altoBarraDibujo;
  double px(double mm) => margenIzq + mm * escala;
  Punto2 p(double x, double y) => (x: x, y: y);

  // Desvío de los 45°: el alto de la franja, pero una pieza corta nunca
  // pierde más de un cuarto de su ancho en cada punta (si no, sería triángulo).
  var desvio = altoBarraDibujo;
  for (final pz in t.piezas) {
    if (pz.esInglete) {
      desvio = math.min(
        desvio,
        math.max(1.0, (pz.fin - pz.inicio) * escala / 4),
      );
    }
  }

  final piezas = <PiezaDispuesta>[];
  final desperdicios = <List<Punto2>>[];
  PiezaColocada? anterior;
  for (final pz in t.piezas) {
    final a = px(pz.inicio), b = px(pz.fin);
    final puntos = pz.esInglete
        ? [
            p(a + desvio, arriba),
            p(b - desvio, arriba),
            p(b, abajo),
            p(a, abajo),
          ]
        : [p(a, arriba), p(b, arriba), p(b, abajo), p(a, abajo)];
    final textos = <String>[];
    final libre = b - a - (pz.esInglete ? 2 * desvio : 0);
    final largoTexto = escribirMedida(pz.largo);
    final letra = pz.letra;
    final ambas = letra == null ? largoTexto : '$letra  $largoTexto';
    if (anchoTexto(ambas) <= libre) {
      textos.add(ambas);
    } else if (letra != null && anchoTexto(letra) <= libre) {
      textos.add(letra);
    } else if (anchoTexto(largoTexto) <= libre) {
      textos.add(largoTexto);
    }
    piezas.add(
      PiezaDispuesta(
        puntos: puntos,
        centro: p((a + b) / 2, (arriba + abajo) / 2),
        textos: textos,
      ),
    );
    // Hueco entre esta pieza y la anterior.
    if (anterior != null && (anterior.esInglete || pz.esInglete)) {
      final fa = px(anterior.fin), ia = px(pz.inicio);
      desperdicios.add([
        p(anterior.esInglete ? fa - desvio : fa, arriba),
        p(pz.esInglete ? ia + desvio : ia, arriba),
        p(ia, abajo),
        p(fa, abajo),
      ]);
    }
    anterior = pz;
  }
  // Punta de fábrica: triángulo antes de un primer corte a inglete.
  if (t.piezas.isNotEmpty && t.piezas.first.esInglete) {
    final a = px(t.piezas.first.inicio);
    desperdicios.add([p(a, arriba), p(a + desvio, arriba), p(a, abajo)]);
  }
  // Sobrante: del último corte al final de la barra.
  final finBarra = px(t.largoBarra);
  String? textoSobrante;
  Punto2? centroSobrante;
  if (t.piezas.isNotEmpty && t.sobrante > _tolLargo) {
    final u = t.piezas.last;
    final fa = px(u.fin);
    desperdicios.add([
      p(u.esInglete ? fa - desvio : fa, arriba),
      p(finBarra, arriba),
      p(finBarra, abajo),
      p(fa, abajo),
    ]);
    final texto = escribirMedida(t.sobrante);
    if (anchoTexto(texto) <= finBarra - fa) {
      textoSobrante = texto;
      centroSobrante = p((fa + finBarra) / 2, (arriba + abajo) / 2);
    }
  }

  // Los circulitos no se encimen: se reparten a la derecha y, si se acaba
  // la barra, se recorren hacia la izquierda.
  final cimas = <double>[
    for (final c in t.cortes)
      px(c.posicion) +
          (c.anguloGrados > 0
              ? desvio
              : c.anguloGrados < 0
              ? -desvio
              : 0),
  ];
  final centros = [...cimas];
  const sep = 2 * r + 1;
  for (var k = 1; k < centros.length; k++) {
    centros[k] = math.max(centros[k], centros[k - 1] + sep);
  }
  final tope = ancho - r;
  if (centros.isNotEmpty && centros.last > tope) {
    centros[centros.length - 1] = tope;
    for (var k = centros.length - 2; k >= 0; k--) {
      centros[k] = math.min(centros[k], centros[k + 1] - sep);
    }
  }
  final cortes = [
    for (var k = 0; k < t.cortes.length; k++)
      CorteDispuesto(
        numero: t.cortes[k].numero,
        abajo: p(px(t.cortes[k].posicion), abajo),
        arriba: p(cimas[k], arriba),
        circulo: p(centros[k], r + 1),
        esInclinado: t.cortes[k].esInclinado,
      ),
  ];

  return TramoDispuesto(
    ancho: ancho,
    alto: abajo + 2,
    barra: (izq: px(0), arriba: arriba, der: finBarra, abajo: abajo),
    radioCirculo: r,
    piezas: piezas,
    cortes: cortes,
    desperdicios: desperdicios,
    textoSobrante: textoSobrante,
    centroSobrante: centroSobrante,
  );
}

/// La esquina vista de frente, lista para trazar.
class EsquinaDispuesta {
  const EsquinaDispuesta({
    required this.ancho,
    required this.alto,
    required this.horizontal,
    required this.vertical,
    required this.ingleteA,
    required this.ingleteB,
    required this.centroHorizontal,
    required this.centroVertical,
    required this.textoHorizontal,
    required this.textoVertical,
    required this.centroAngulo,
  });

  final double ancho;
  final double alto;
  final List<Punto2> horizontal;
  final List<Punto2> vertical;

  /// La línea de 45° donde se juntan.
  final Punto2 ingleteA;
  final Punto2 ingleteB;
  final Punto2 centroHorizontal;
  final Punto2 centroVertical;
  final String textoHorizontal;
  final String textoVertical;
  final Punto2 centroAngulo;
}

/// Ubica la esquina: horizontal hacia la derecha, vertical hacia abajo, la
/// esquina exterior arriba a la izquierda.
EsquinaDispuesta disponerEsquina(
  EsquinaInglete e,
  double ancho,
  double alto,
  String Function(double mm) escribirMedida,
) {
  Punto2 p(double x, double y) => (x: x, y: y);
  const margen = 4.0;
  final grosor = math.min(30.0, math.min(ancho, alto) / 4);
  final x0 = margen + 14, y0 = margen + 14;
  final x1 = ancho - margen, y1 = alto - margen;
  return EsquinaDispuesta(
    ancho: ancho,
    alto: alto,
    horizontal: [
      p(x0, y0),
      p(x1, y0),
      p(x1, y0 + grosor),
      p(x0 + grosor, y0 + grosor),
    ],
    vertical: [
      p(x0, y0),
      p(x0 + grosor, y0 + grosor),
      p(x0 + grosor, y1),
      p(x0, y1),
    ],
    ingleteA: p(x0, y0),
    ingleteB: p(x0 + grosor, y0 + grosor),
    centroHorizontal: p((x0 + grosor + x1) / 2, y0 + grosor / 2),
    centroVertical: p(x0 + grosor / 2, (y0 + grosor + y1) / 2),
    textoHorizontal:
        '${e.letraHorizontal}  ${escribirMedida(e.largoHorizontal)}',
    textoVertical: '${e.letraVertical}  ${escribirMedida(e.largoVertical)}',
    centroAngulo: p(x0 + grosor * 1.9, y0 + grosor * 2.1),
  );
}
