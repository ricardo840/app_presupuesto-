import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/montaje/logica_montaje.dart';

void main() {
  const foto = Size(4000, 3000);
  const dibujo = Size(1000, 500);

  group('puntos iniciales', () {
    test('quedan dentro de la foto, centrados y en el orden pedido', () {
      final p = puntosIniciales(foto, dibujo);
      expect(p, hasLength(4));
      for (final q in p) {
        expect(q.dx, inInclusiveRange(0, foto.width));
        expect(q.dy, inInclusiveRange(0, foto.height));
      }
      // sup-izq, sup-der, inf-der, inf-izq
      expect(p[0].dx, lessThan(p[1].dx));
      expect(p[0].dy, lessThan(p[3].dy));
      expect(p[0].dx, p[3].dx);
      expect(p[1].dx, p[2].dx);
      expect(p[0].dy, p[1].dy);
      expect(p[2].dy, p[3].dy);
      final centro = (p[0] + p[2]) / 2;
      expect(centro.dx, closeTo(foto.width / 2, 1e-9));
      expect(centro.dy, closeTo(foto.height / 2, 1e-9));
    });

    test('tienen la proporción del dibujo, ancho o alto', () {
      for (final d in const [Size(1000, 500), Size(400, 1000)]) {
        final p = puntosIniciales(foto, d);
        final ancho = p[1].dx - p[0].dx, alto = p[3].dy - p[0].dy;
        expect(ancho / alto, closeTo(d.width / d.height, 1e-9));
      }
    });
  });

  group('conversiones', () {
    const area = Size(360, 500);

    test('la foto se ajusta al espacio sin recortarse y centrada', () {
      final r = rectDeLaFoto(foto, area);
      expect(r.width, closeTo(360, 1e-9));
      expect(r.height, closeTo(270, 1e-9));
      expect(r.center.dx, closeTo(180, 1e-9));
      expect(r.center.dy, closeTo(250, 1e-9));
    });

    test('pantalla, foto y fracciones van y vienen', () {
      final r = rectDeLaFoto(foto, area);
      const original = Offset(1234, 2345);
      final enPantalla = fotoAPantalla(original, r, foto);
      final deVuelta = pantallaAFoto(enPantalla, r, foto);
      expect(deVuelta.dx, closeTo(original.dx, 1e-6));
      expect(deVuelta.dy, closeTo(original.dy, 1e-6));

      final f = aFracciones([original], foto);
      expect(f.single.dx, closeTo(1234 / 4000, 1e-12));
      expect(f.single.dy, closeTo(2345 / 3000, 1e-12));
      final px = dePixeles(f, foto).single;
      expect(px.dx, closeTo(original.dx, 1e-9));
      expect(px.dy, closeTo(original.dy, 1e-9));
    });

    test('un toque fuera de la foto se queda en su borde', () {
      final r = rectDeLaFoto(foto, area);
      final p = pantallaAFoto(const Offset(-50, 900), r, foto);
      expect(p, const Offset(0, 3000));
    });
  });

  test('los datos llevan los puntos en fracciones, opacidad y acabado', () {
    final puntos = puntosIniciales(foto, dibujo);
    final d = datosDelMontaje(
      puntos: puntos,
      foto: foto,
      opacidad: 0.7,
      acabado: Acabado.cafe,
    );
    final p = d['puntos']! as List;
    expect(p, hasLength(4));
    for (var i = 0; i < 4; i++) {
      final par = p[i] as List;
      expect(par[0], closeTo(puntos[i].dx / 4000, 1e-12));
      expect(par[1], closeTo(puntos[i].dy / 3000, 1e-12));
      expect(par[0], inInclusiveRange(0, 1));
    }
    // El orden es sup-izq, sup-der, inf-der, inf-izq.
    expect((p[0] as List)[0], lessThan((p[1] as List)[0] as double));
    expect((p[0] as List)[1], lessThan((p[3] as List)[1] as double));
    expect(d['opacidad'], 0.7);
    expect(d['acabado'], 'cafe');
  });

  test('los cuatro acabados tienen su clave', () {
    expect(
      [for (final a in Acabado.values) a.clave],
      ['negro', 'gris', 'blanco', 'cafe'],
    );
  });
}
