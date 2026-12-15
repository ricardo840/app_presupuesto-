/// Geometría en píxeles de un [Plano] (`docs/VISUAL.md` §2). Función pura: la
/// usan el pintor de pantalla y, en F5-T3, el PDF; solo depende de `Size`,
/// `Offset` y `Rect` de `dart:ui`. El texto se mide con la función que cada
/// salida da (fuente de pantalla o de PDF).
library;

import 'dart:math' as math;
import 'dart:ui';

import 'plano.dart';

/// Un segmento en píxeles.
typedef Segmento = (Offset, Offset);

/// Una forma ya en píxeles.
class FormaDispuesta {
  const FormaDispuesta(this.forma, this.puntos);

  final FormaPlano forma;
  final List<Offset> puntos;
}

/// Una cota ya en píxeles: línea, referencias, marcas y texto.
class CotaDispuesta {
  const CotaDispuesta({
    required this.cota,
    required this.linea,
    required this.referencias,
    required this.marcas,
    required this.rectTexto,
    required this.giro,
  });

  final CotaPlano cota;

  /// Línea de cota, de un extremo al otro.
  final Segmento linea;

  /// Líneas de referencia: del punto medido a la línea de cota, una por extremo.
  final List<Segmento> referencias;

  /// Marcas oblicuas de los dos extremos.
  final List<Segmento> marcas;

  /// Rectángulo que ocupa el texto, ya girado (alineado a los ejes).
  final Rect rectTexto;

  /// Giro del texto en radianes: 0, o -π/2 en las cotas verticales.
  final double giro;
}

/// La marca de una forma del plano de armado: un círculo con su letra.
class MarcaDispuesta {
  const MarcaDispuesta({
    required this.forma,
    required this.texto,
    required this.centro,
    required this.radio,
    this.ancla,
  });

  /// La pieza representativa de la letra.
  final FormaPlano forma;
  final String texto;
  final Offset centro;
  final double radio;

  /// Punto sobre la pieza donde termina la línea guía; `null` si la marca va
  /// dentro de la pieza y no lleva guía.
  final Offset? ancla;
}

/// El plano resuelto para un espacio.
class Disposicion {
  const Disposicion({
    required this.escala,
    required this.cajaPx,
    required this.disponible,
    required this.formas,
    required this.cotas,
    this.marcas = const [],
  });

  /// Píxeles por mm, igual en X y en Y.
  final double escala;

  /// Dónde cae `plano.caja`.
  final Rect cajaPx;

  /// Espacio que queda para el dibujo después de reservar el de las cotas.
  final Rect disponible;
  final List<FormaDispuesta> formas;
  final List<CotaDispuesta> cotas;

  /// Marcas del plano de armado, ya colocadas; vacía en el plano común.
  final List<MarcaDispuesta> marcas;
}

/// Coloca el plano en [espacio]: reserva en cada lado el margen que piden sus
/// niveles de cota (nivel × (alto del texto + [separacion])), ajusta el dibujo
/// a lo que queda con la misma escala en X y Y, centrado, y pone cada texto
/// del lado de afuera de su línea.
Disposicion disponerPlano(
  Plano plano,
  Size espacio,
  Size Function(String texto) medirTexto, {
  double separacion = 6,
}) {
  const vacia = Disposicion(
    escala: 0,
    cajaPx: Rect.zero,
    disponible: Rect.zero,
    formas: [],
    cotas: [],
  );
  final caja = plano.caja;
  if (espacio.isEmpty || !(caja.ancho > 0) || !(caja.alto > 0)) return vacia;

  final tamanos = [for (final c in plano.cotas) medirTexto(c.texto)];
  final altoTexto = tamanos.fold<double>(0, (m, t) => math.max(m, t.height));
  final paso = altoTexto + separacion;
  final hueco = separacion / 2; // entre la línea y su texto

  // Margen de cada lado: hasta la línea del último nivel y el texto de afuera.
  final niveles = <LadoCota, int>{};
  for (final c in plano.cotas) {
    niveles[c.lado] = math.max(niveles[c.lado] ?? -1, c.nivel);
  }
  double margen(LadoCota l) {
    final n = niveles[l];
    return n == null ? 0 : (n + 1) * paso + hueco + altoTexto;
  }

  // Franja de arriba para las marcas del plano de armado.
  final letras = {
    for (final f in plano.formas)
      if (f.marca != null) f.marca!,
  };
  var radioMarca = 0.0;
  for (final l in letras) {
    final t = medirTexto(l);
    radioMarca = math.max(radioMarca, math.max(t.width, t.height) / 2 + 3);
  }
  final franja = letras.isEmpty ? 0.0 : 2 * radioMarca + separacion;

  final disponible = Rect.fromLTRB(
    margen(LadoCota.izquierda),
    margen(LadoCota.arriba) + franja,
    espacio.width - margen(LadoCota.derecha),
    espacio.height - margen(LadoCota.abajo),
  );
  if (disponible.width <= 0 || disponible.height <= 0) return vacia;

  final escala = math.min(
    disponible.width / caja.ancho,
    disponible.height / caja.alto,
  );
  final tam = Size(caja.ancho * escala, caja.alto * escala);
  final cajaPx = Rect.fromCenter(
    center: disponible.center,
    width: tam.width,
    height: tam.height,
  );
  // Y del modelo crece hacia arriba; la pantalla, hacia abajo.
  Offset px(Punto2 p) => Offset(
    cajaPx.left + (p.x - caja.x) * escala,
    cajaPx.bottom - (p.y - caja.y) * escala,
  );

  final limite = Offset.zero & espacio;
  final cotas = <CotaDispuesta>[];
  for (var i = 0; i < plano.cotas.length; i++) {
    final c = plano.cotas[i];
    final t = tamanos[i];
    final a = px(c.p0), b = px(c.p1);
    final d = (c.nivel + 1) * paso;
    final horizontal = c.lado == LadoCota.abajo || c.lado == LadoCota.arriba;

    // Extremos de la línea y rectángulo del texto, del lado de afuera.
    late final Offset l0, l1;
    late Rect texto;
    switch (c.lado) {
      case LadoCota.abajo:
        final y = cajaPx.bottom + d;
        l0 = Offset(a.dx, y);
        l1 = Offset(b.dx, y);
        texto = Rect.fromLTWH(
          (l0.dx + l1.dx - t.width) / 2,
          y + hueco,
          t.width,
          t.height,
        );
      case LadoCota.arriba:
        final y = cajaPx.top - d;
        l0 = Offset(a.dx, y);
        l1 = Offset(b.dx, y);
        texto = Rect.fromLTWH(
          (l0.dx + l1.dx - t.width) / 2,
          y - hueco - t.height,
          t.width,
          t.height,
        );
      case LadoCota.izquierda:
        final x = cajaPx.left - d;
        l0 = Offset(x, a.dy);
        l1 = Offset(x, b.dy);
        texto = Rect.fromLTWH(
          x - hueco - t.height,
          (l0.dy + l1.dy - t.width) / 2,
          t.height,
          t.width,
        );
      case LadoCota.derecha:
        final x = cajaPx.right + d;
        l0 = Offset(x, a.dy);
        l1 = Offset(x, b.dy);
        texto = Rect.fromLTWH(
          x + hueco,
          (l0.dy + l1.dy - t.width) / 2,
          t.height,
          t.width,
        );
    }
    // Un texto más largo que su cota no se sale del espacio.
    texto = texto.shift(
      Offset(
        math.max(0, limite.left - texto.left) +
            math.min(0, limite.right - texto.right),
        math.max(0, limite.top - texto.top) +
            math.min(0, limite.bottom - texto.bottom),
      ),
    );

    // Las referencias pasan un poco de la línea de cota.
    Segmento referencia(Offset desde, Offset hasta) {
      final dir = hasta - desde;
      final largo = dir.distance;
      if (largo == 0) return (desde, hasta);
      return (desde, hasta + dir / largo * 3);
    }

    // Marca oblicua de 45° sobre cada extremo de la línea.
    Segmento marca(Offset en) {
      final u = horizontal ? const Offset(1, 0) : const Offset(0, 1);
      final n = Offset(-u.dy, u.dx);
      final v = (u + n) * 3;
      return (en - v, en + v);
    }

    cotas.add(
      CotaDispuesta(
        cota: c,
        linea: (l0, l1),
        referencias: [referencia(a, l0), referencia(b, l1)],
        marcas: [marca(l0), marca(l1)],
        rectTexto: texto,
        giro: horizontal ? 0 : -math.pi / 2,
      ),
    );
  }

  final formas = [
    for (final f in plano.formas)
      FormaDispuesta(f, [for (final p in f.puntos) px(p)]),
  ];
  return Disposicion(
    escala: escala,
    cajaPx: cajaPx,
    disponible: disponible,
    formas: formas,
    cotas: cotas,
    marcas: _colocarMarcas(formas, limite, radioMarca, franja / 2, medirTexto),
  );
}

/// Coloca una marca por letra, al estilo de un plano de taller: afuera del
/// dibujo, en la franja de arriba, con una línea guía vertical hasta un punto
/// de una pieza de esa letra. Las anclas se eligen con al menos un círculo de
/// separación en X, así que las guías son paralelas y no se cruzan. Una lámina
/// donde cabe holgada lleva su marca dentro y sin guía.
List<MarcaDispuesta> _colocarMarcas(
  List<FormaDispuesta> formas,
  Rect limite,
  double radio,
  double cy,
  Size Function(String texto) medirTexto,
) {
  final letras = <String>[];
  final porLetra = <String, List<FormaDispuesta>>{};
  for (final f in formas) {
    final m = f.forma.marca;
    if (m == null) continue;
    if (!porLetra.containsKey(m)) letras.add(m);
    porLetra.putIfAbsent(m, () => []).add(f);
  }

  Rect caja(FormaDispuesta f) {
    var r = Rect.fromPoints(f.puntos.first, f.puntos.first);
    for (final p in f.puntos) {
      r = r.expandToInclude(Rect.fromPoints(p, p));
    }
    return r;
  }

  final separacionMin = 2 * radio + 3;
  final xs = <double>[];
  bool libre(double x) =>
      x >= limite.left + radio &&
      x <= limite.right - radio &&
      xs.every((u) => (u - x).abs() >= separacionMin);

  const fracciones = [0.5, 0.25, 0.75, 0.1, 0.9];
  final resultado = <MarcaDispuesta>[];
  for (final letra in letras) {
    final fs = porLetra[letra]!;

    FormaDispuesta? dentro;
    for (final f in fs) {
      final b = caja(f);
      if (f.forma.tipo == TipoForma.lamina &&
          b.width >= 2 * radio + 8 &&
          b.height >= 2 * radio + 8) {
        dentro = f;
        break;
      }
    }
    if (dentro != null) {
      resultado.add(
        MarcaDispuesta(
          forma: dentro.forma,
          texto: letra,
          centro: caja(dentro).center,
          radio: radio,
        ),
      );
      continue;
    }

    // Puntos sobre las piezas: arriba de una barra vertical, o a lo largo de
    // una horizontal. El de la línea más corta (el más alto) va primero.
    final candidatos = <(FormaDispuesta, Offset)>[];
    for (final f in fs) {
      final b = caja(f);
      if (b.height > b.width) {
        candidatos.add((
          f,
          Offset(b.center.dx, b.top + math.min(b.height / 2, 4)),
        ));
      } else {
        for (final fr in fracciones) {
          candidatos.add((f, Offset(b.left + b.width * fr, b.center.dy)));
        }
      }
    }
    final orden = List<int>.generate(candidatos.length, (i) => i)
      ..sort((a, b) {
        final c = candidatos[a].$2.dy.compareTo(candidatos[b].$2.dy);
        return c != 0 ? c : a.compareTo(b);
      });
    final elegido = orden.firstWhere(
      (i) => libre(candidatos[i].$2.dx),
      orElse: () => orden.first,
    );
    final (f, ancla) = candidatos[elegido];
    // Sin sitio libre, la guía se inclina y la marca queda dentro del espacio.
    final x = ancla.dx.clamp(limite.left + radio, limite.right - radio);
    xs.add(x);
    resultado.add(
      MarcaDispuesta(
        forma: f.forma,
        texto: letra,
        centro: Offset(x, cy),
        radio: radio,
        ancla: ancla,
      ),
    );
  }
  return resultado;
}
