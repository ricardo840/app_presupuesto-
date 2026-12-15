import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter/widgets.dart' show Matrix4;

import '../error_visual.dart';

/// Seno mínimo del ángulo entre dos lados para que tres puntos no cuenten
/// como "en línea". Es relativo (no depende de cuántos píxeles mida la foto):
/// 1e-3 equivale a unos 0.06 grados, que ya es imposible de acomodar a mano
/// y además deja el sistema tan mal condicionado que la imagen se desbarata.
const double _senoMinimo = 1e-3;

/// Matriz para `Canvas.transform` que lleva el rectángulo `(0,0)-(W,H)` de
/// [origen] (unidades del dibujo) al cuadrilátero [destino] (píxeles de la
/// foto), en el orden sup-izq, sup-der, inf-der, inf-izq. Ver `docs/VISUAL.md`
/// §4. Lanza `ErrorVisual('puntos_invalidos')` si los puntos se repiten, hay
/// tres en línea, el cuadrilátero no es convexo o el sistema no tiene solución.
Matrix4 calcularHomografia(Size origen, List<Offset> destino) {
  _validar(origen, destino);
  final w = origen.width, h = origen.height;
  final fuente = [const Offset(0, 0), Offset(w, 0), Offset(w, h), Offset(0, h)];
  // Incógnitas: h11 h12 h13 h21 h22 h23 h31 h32 (h33 = 1).
  final a = <List<double>>[];
  for (var i = 0; i < 4; i++) {
    final x = fuente[i].dx, y = fuente[i].dy;
    final u = destino[i].dx, v = destino[i].dy;
    a.add([x, y, 1, 0, 0, 0, -u * x, -u * y, u]);
    a.add([0, 0, 0, x, y, 1, -v * x, -v * y, v]);
  }
  final s = _resolver(a);
  // Matrix4.fromList es por columnas; las filas son las de §4.
  return Matrix4.fromList([
    s[0], s[3], 0, s[6], //
    s[1], s[4], 0, s[7],
    0, 0, 1, 0,
    s[2], s[5], 0, 1,
  ]);
}

Never _invalido(String detalle) =>
    throw ErrorVisual('puntos_invalidos', detalle: detalle);

void _validar(Size origen, List<Offset> destino) {
  if (destino.length != 4) _invalido('se piden 4 puntos');
  if (!(origen.width > 0 && origen.height > 0) ||
      !origen.width.isFinite ||
      !origen.height.isFinite) {
    _invalido('origen sin tamaño');
  }
  for (final p in destino) {
    if (!p.dx.isFinite || !p.dy.isFinite) _invalido('punto no finito');
  }
  for (var i = 0; i < 4; i++) {
    for (var j = i + 1; j < 4; j++) {
      for (var k = j + 1; k < 4; k++) {
        final p = destino[i], q = destino[j], r = destino[k];
        final ux = q.dx - p.dx, uy = q.dy - p.dy;
        final vx = r.dx - p.dx, vy = r.dy - p.dy;
        final lu = math.sqrt(ux * ux + uy * uy);
        final lv = math.sqrt(vx * vx + vy * vy);
        // Un lado de largo cero es un punto repetido.
        if (lu == 0 || lv == 0) _invalido('puntos repetidos');
        final seno = (ux * vy - uy * vx).abs() / (lu * lv);
        if (seno < _senoMinimo) _invalido('tres puntos en línea');
      }
    }
  }
  // Convexo: los giros de los cuatro vértices consecutivos van todos hacia el
  // mismo lado. Un moño (cruzado) o un cóncavo mezclan signos.
  var positivos = 0, negativos = 0;
  for (var i = 0; i < 4; i++) {
    final a = destino[i], b = destino[(i + 1) % 4], c = destino[(i + 2) % 4];
    final cruz = (b.dx - a.dx) * (c.dy - b.dy) - (b.dy - a.dy) * (c.dx - b.dx);
    if (cruz > 0) positivos++;
    if (cruz < 0) negativos++;
  }
  if (positivos != 4 && negativos != 4) _invalido('cuadrilátero no convexo');
}

/// Resuelve la matriz aumentada de 8 × 9 por eliminación gaussiana con
/// pivoteo parcial.
List<double> _resolver(List<List<double>> a) {
  const n = 8;
  for (var c = 0; c < n; c++) {
    var mejor = c;
    for (var f = c + 1; f < n; f++) {
      if (a[f][c].abs() > a[mejor][c].abs()) mejor = f;
    }
    if (a[mejor][c].abs() < 1e-12) _invalido('sistema singular');
    final t = a[c];
    a[c] = a[mejor];
    a[mejor] = t;
    for (var f = c + 1; f < n; f++) {
      final k = a[f][c] / a[c][c];
      if (k == 0) continue;
      for (var j = c; j <= n; j++) {
        a[f][j] -= k * a[c][j];
      }
    }
  }
  final x = List<double>.filled(n, 0);
  for (var f = n - 1; f >= 0; f--) {
    var suma = a[f][n];
    for (var j = f + 1; j < n; j++) {
      suma -= a[f][j] * x[j];
    }
    x[f] = suma / a[f][f];
    if (!x[f].isFinite) _invalido('sistema singular');
  }
  return x;
}
