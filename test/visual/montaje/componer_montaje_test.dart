import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/visual/error_visual.dart';
import 'package:linforge/visual/montaje/componer_montaje.dart';
import 'package:linforge/visual/plano/pintor_plano.dart';
import 'package:linforge/visual/plano/plano.dart';

const _estilo = EstiloPlano(
  perfil: Color(0xFFFF0000),
  lamina: Color(0xFFFF0000),
  contorno: Color(0xFFFF0000),
  cota: Color(0xFF0000FF),
  texto: Color(0xFF0000FF),
  fondo: Color(0x00000000),
);

/// Una lámina que llena la caja: el dibujo es un rectángulo rojo.
final _plano = Plano(
  caja: (x: 0, y: 0, ancho: 2000, alto: 1000),
  formas: const [
    FormaPlano(
      id: 'l',
      grupo: 'lamina',
      tipo: TipoForma.lamina,
      capa: 0,
      z: 0,
      puntos: [
        (x: 0, y: 0),
        (x: 2000, y: 0),
        (x: 2000, y: 1000),
        (x: 0, y: 1000),
      ],
    ),
  ],
  // Las cotas no deben salir en el montaje.
  cotas: const [
    CotaPlano(
      tipo: TipoCota.anchoTotal,
      p0: (x: 0, y: 0),
      p1: (x: 2000, y: 0),
      lado: LadoCota.abajo,
      nivel: 0,
      texto: '2.00 m',
    ),
  ],
);

Future<Uint8List> _foto(int ancho, int alto, Color color) async {
  final g = PictureRecorder();
  Canvas(g).drawRect(
    Rect.fromLTWH(0, 0, ancho.toDouble(), alto.toDouble()),
    Paint()..color = color,
  );
  final img = await g.endRecording().toImage(ancho, alto);
  final bytes = (await img.toByteData(format: ImageByteFormat.png))!;
  img.dispose();
  return bytes.buffer.asUint8List();
}

Future<({int ancho, int alto, ByteData rgba})> _leer(Uint8List png) async {
  final c = await instantiateImageCodec(png);
  final f = await c.getNextFrame();
  final rgba = (await f.image.toByteData())!;
  final r = (ancho: f.image.width, alto: f.image.height, rgba: rgba);
  f.image.dispose();
  c.dispose();
  return r;
}

Color _pixel(({int ancho, int alto, ByteData rgba}) i, int x, int y) {
  final o = (y * i.ancho + x) * 4;
  return Color.fromARGB(
    i.rgba.getUint8(o + 3),
    i.rgba.getUint8(o),
    i.rgba.getUint8(o + 1),
    i.rgba.getUint8(o + 2),
  );
}

void main() {
  const blanco = Color(0xFFFFFFFF);

  testWidgets('el dibujo cae dentro del cuadrilátero y fuera no cambia nada', (
    t,
  ) async {
    await t.runAsync(() async {
      final foto = await _foto(200, 100, blanco);
      final png = await componerMontaje(
        foto: foto,
        plano: _plano,
        puntos: const [
          Offset(40, 20),
          Offset(160, 30),
          Offset(150, 70),
          Offset(50, 60),
        ],
        opacidad: 1,
        estilo: _estilo,
        leyenda: 'Imagen ilustrativa',
      );
      final img = await _leer(png);
      expect((img.ancho, img.alto), (200, 100));
      // Dentro del cuadrilátero: rojo.
      final dentro = _pixel(img, 100, 45);
      expect(dentro.r, greaterThan(0.9));
      expect(dentro.g, lessThan(0.1));
      // Fuera: sigue blanco.
      expect(_pixel(img, 5, 50), blanco);
      expect(_pixel(img, 195, 5), blanco);
      expect(_pixel(img, 100, 5), blanco);
    });
  });

  testWidgets('la opacidad deja ver la foto debajo', (t) async {
    await t.runAsync(() async {
      final foto = await _foto(200, 100, blanco);
      final png = await componerMontaje(
        foto: foto,
        plano: _plano,
        puntos: const [
          Offset(40, 20),
          Offset(160, 20),
          Offset(160, 70),
          Offset(40, 70),
        ],
        opacidad: 0.5,
        estilo: _estilo,
        leyenda: 'Imagen ilustrativa',
      );
      final p = _pixel(await _leer(png), 100, 45);
      expect(p.r, greaterThan(0.9));
      expect(p.g, closeTo(0.5, 0.1));
    });
  });

  testWidgets('el lado más largo se limita a 1600 y los puntos se escalan', (
    t,
  ) async {
    await t.runAsync(() async {
      final foto = await _foto(3200, 1600, blanco);
      final png = await componerMontaje(
        foto: foto,
        plano: _plano,
        // En píxeles de la foto original: la mitad central.
        puntos: const [
          Offset(800, 400),
          Offset(2400, 400),
          Offset(2400, 1200),
          Offset(800, 1200),
        ],
        opacidad: 1,
        estilo: _estilo,
        leyenda: 'Imagen ilustrativa',
      );
      final img = await _leer(png);
      expect((img.ancho, img.alto), (1600, 800));
      expect(_pixel(img, 800, 400).g, lessThan(0.1));
      expect(_pixel(img, 100, 400), blanco);
    });
  });

  testWidgets('la leyenda se pinta en la esquina inferior derecha', (t) async {
    await t.runAsync(() async {
      final foto = await _foto(800, 600, blanco);
      final png = await componerMontaje(
        foto: foto,
        plano: _plano,
        puntos: const [
          Offset(100, 100),
          Offset(300, 100),
          Offset(300, 200),
          Offset(100, 200),
        ],
        opacidad: 1,
        estilo: _estilo,
        leyenda: 'Imagen ilustrativa',
      );
      final img = await _leer(png);
      expect(_pixel(img, 795, 595), isNot(blanco));
      expect(_pixel(img, 5, 595), blanco);
    });
  });

  testWidgets('tres puntos en línea dan puntos_invalidos', (t) async {
    await t.runAsync(() async {
      final foto = await _foto(200, 100, blanco);
      await expectLater(
        componerMontaje(
          foto: foto,
          plano: _plano,
          puntos: const [
            Offset(10, 10),
            Offset(50, 10),
            Offset(90, 10),
            Offset(10, 60),
          ],
          opacidad: 1,
          estilo: _estilo,
          leyenda: 'x',
        ),
        throwsA(
          isA<ErrorVisual>().having(
            (e) => e.codigo,
            'codigo',
            'puntos_invalidos',
          ),
        ),
      );
    });
  });

  testWidgets('una foto que no se puede leer da FormatException', (t) async {
    await t.runAsync(() async {
      await expectLater(
        componerMontaje(
          foto: Uint8List.fromList([1, 2, 3]),
          plano: _plano,
          puntos: const [
            Offset(10, 10),
            Offset(90, 10),
            Offset(90, 60),
            Offset(10, 60),
          ],
          opacidad: 1,
          estilo: _estilo,
          leyenda: 'x',
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
