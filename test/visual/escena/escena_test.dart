import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/visual/error_visual.dart';
import 'package:linforge/visual/escena/acabados.dart';
import 'package:linforge/visual/escena/escena.dart';
import 'package:linforge/visual/plano/plano.dart';

import '../../soporte/fixtures.dart';

void main() {
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));

  ModeloPiezas dorado(String n) => ModeloPiezas.fromJson(
    (cargarDorado(n)['esperado']! as Map<String, Object?>)['modelo']!
        as Map<String, Object?>,
  );

  Escena escena(ModeloPiezas m) =>
      construirEscena(m, catalogo, acabadoPorDefecto);

  double r(double v) => (v * 10).roundToDouble() / 10;

  group('reja dorada', () {
    final m = dorado('reja_1200x1000');
    final e = escena(m);
    final barras = e.elementos.whereType<BarraEscena>().toList();

    test('13 barras, sin paneles ni hojas', () {
      expect(barras, hasLength(13));
      expect(e.elementos.whereType<PanelEscena>(), isEmpty);
      expect(e.hojas, isEmpty);
    });

    test('tiene tantos elementos como formas el plano', () {
      final p = construirPlano(m, OpcionesPlano(catalogo: catalogo));
      expect(e.elementos.length, p.formas.length);
      expect(
        {for (final x in e.elementos) x.id},
        {for (final f in p.formas) f.id},
      );
    });

    test('cada barra conserva los extremos del modelo', () {
      for (final b in barras) {
        final p = m.piezas.firstWhere((x) => x.id == b.id);
        expect(b.p0, [r(p.p0!.x), r(p.p0!.y), r(p.p0!.z)]);
        expect(b.p1, [r(p.p1!.x), r(p.p1!.y), r(p.p1!.z)]);
      }
    });

    test('caja del modelo y fondo del mayor perfil', () {
      expect(e.ancho, 1200);
      expect(e.alto, 1000);
      expect(e.fondo, greaterThan(0));
    });
  });

  group('portón dorado', () {
    final m = dorado('porton_3000x2200');
    final e = escena(m);

    test('30 barras y 2 paneles', () {
      expect(e.elementos.whereType<BarraEscena>(), hasLength(30));
      expect(e.elementos.whereType<PanelEscena>(), hasLength(2));
    });

    test('hojas con bisagra a la izquierda y a la derecha', () {
      expect(e.hojas, hasLength(2));
      expect(e.hojas[0].giro, 'izquierda');
      expect(e.hojas[1].giro, 'derecha');
      expect(e.hojas.every((h) => h.abreHacia == 'adentro'), isTrue);
      expect(e.hojas[0].bisagraX, lessThan(e.hojas[1].bisagraX));
      expect(e.hojas[0].bisagraX, lessThan(100));
      expect(e.hojas[1].bisagraX, greaterThan(2900));
    });

    test('la sección sigue la familia del artículo', () {
      for (final b in e.elementos.whereType<BarraEscena>()) {
        final art = catalogo.articulo(
          m.piezas.firstWhere((p) => p.id == b.id).articulo,
        );
        final redonda =
            art.familia?.name == 'redondo' || art.familia?.name == 'tubo';
        expect(b.seccion, redonda ? 'redonda' : 'rectangular');
      }
    });

    test('el panel lleva el espesor del calibre', () {
      for (final p in e.elementos.whereType<PanelEscena>()) {
        expect(p.espesor, greaterThan(0));
        expect(p.espesor, lessThan(5));
      }
    });
  });

  test('redondo y tubo dan sección redonda; el cuadrado, rectangular', () {
    Pieza pieza(String art) => Pieza(
      id: art,
      grupo: 'g',
      articulo: art,
      largo: 500,
      cantidad: 1,
      corte: TipoCorte.recto,
      p0: (x: 0, y: 0, z: 0),
      p1: (x: 500, y: 0, z: 0),
    );
    final e = escena(
      ModeloPiezas(
        plantilla: 'libre',
        caja: (ancho: 500, alto: 500),
        numHojas: 1,
        piezas: [pieza('redondo-1-2'), pieza('tubo-1-1-2-c16')],
      ),
    );
    expect(e.elementos.whereType<BarraEscena>().map((b) => b.seccion), [
      'redonda',
      'redonda',
    ]);
  });

  test('un portón de 1 hoja lleva una hoja que gira a la izquierda', () {
    final e = escena(dorado('porton_1hoja_barrotes_1000x2100'));
    expect(e.hojas, hasLength(1));
    expect(e.hojas.single.giro, 'izquierda');
  });

  group('JSON', () {
    test('ida y vuelta da lo mismo', () {
      for (final n in ['reja_1200x1000', 'porton_3000x2200']) {
        final e = escena(dorado(n));
        final t = jsonEncode(e.toJson());
        final v = Escena.fromJson(
          (jsonDecode(t) as Map).cast<String, Object?>(),
        );
        expect(jsonEncode(v.toJson()), t);
      }
    });

    test('misma entrada da el mismo JSON', () {
      final m = dorado('porton_3000x2200');
      expect(jsonEncode(escena(m).toJson()), jsonEncode(escena(m).toJson()));
    });

    test('tiene la forma del contrato', () {
      final j = escena(dorado('porton_3000x2200')).toJson();
      expect(j['version'], 1);
      expect(j['unidades'], 'mm');
      expect((j['caja']! as Map).keys, ['ancho', 'alto', 'fondo']);
      expect(j.keys, [
        'version',
        'unidades',
        'caja',
        'acabado',
        'elementos',
        'hojas',
      ]);
    });
  });

  group('acabados', () {
    test('son 8, con ids únicos y colores válidos', () {
      expect(acabados, hasLength(8));
      expect({for (final a in acabados) a.id}, hasLength(8));
      for (final a in acabados) {
        expect(a.color, matches(RegExp(r'^#[0-9a-f]{6}$')));
        expect(a.rugosidad, inInclusiveRange(0, 1));
        expect(a.metalico, inInclusiveRange(0, 1));
      }
    });

    test('por defecto y por id', () {
      expect(acabadoPorDefecto.id, 'negro_mate');
      expect(acabadoPorId('cafe_oxido')?.nombre, 'Café óxido');
      expect(acabadoPorId('no_existe'), isNull);
    });
  });

  test('un artículo desconocido da error', () {
    final m = ModeloPiezas(
      plantilla: 'libre',
      caja: (ancho: 1000, alto: 1000),
      numHojas: 1,
      piezas: [
        Pieza(
          id: 'a',
          grupo: 'g',
          articulo: 'fantasma',
          largo: 500,
          cantidad: 1,
          corte: TipoCorte.recto,
          p0: (x: 0, y: 0, z: 0),
          p1: (x: 500, y: 0, z: 0),
        ),
      ],
    );
    expect(
      () => escena(m),
      throwsA(const ErrorVisual('articulo_desconocido', detalle: 'fantasma')),
    );
  });
}
