import 'package:linforge/motor/problema.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Problema', () {
    test('toJson omite lo que no tiene', () {
      expect(const Problema('sin_barrotes').toJson(), {
        'codigo': 'sin_barrotes',
        'gravedad': 'error',
      });
      expect(
        const Problema(
          'hoja_ancha',
          gravedad: Gravedad.advertencia,
          parametro: 'ancho',
          detalle: '900',
        ).toJson(),
        {
          'codigo': 'hoja_ancha',
          'gravedad': 'advertencia',
          'parametro': 'ancho',
          'detalle': '900',
        },
      );
    });

    test('igualdad por valor y esError según la gravedad', () {
      expect(
        const Problema('a', parametro: 'x', detalle: '1'),
        const Problema('a', parametro: 'x', detalle: '1'),
      );
      expect(const Problema('a').hashCode, const Problema('a').hashCode);
      expect(const Problema('a') == const Problema('a', parametro: 'x'), false);
      expect(
        const Problema('a') ==
            const Problema('a', gravedad: Gravedad.advertencia),
        false,
      );
      expect(const Problema('a').esError, true);
      expect(
        const Problema('a', gravedad: Gravedad.advertencia).esError,
        false,
      );
    });

    test('lugar, posición y datos entran en toJson solo si traen algo', () {
      expect(
        const Problema(
          'sintaxis',
          lugar: 'conceptos[2].formula',
          posicion: 4,
        ).toJson(),
        {
          'codigo': 'sintaxis',
          'gravedad': 'error',
          'lugar': 'conceptos[2].formula',
          'posicion': 4,
        },
      );
      expect(
        const Problema(
          'pieza_mayor_que_tramo',
          gravedad: Gravedad.advertencia,
          datos: {'articulo': 'ptr'},
        ).toJson()['datos'],
        {'articulo': 'ptr'},
      );
      expect(const Problema('a').toJson().containsKey('datos'), false);
    });

    test('lugar, posición y datos cuentan en igualdad, hash y texto', () {
      const base = Problema('a', lugar: 'l', posicion: 1, datos: {'x': 1});
      expect(
        base,
        const Problema('a', lugar: 'l', posicion: 1, datos: {'x': 1}),
      );
      expect(
        base.hashCode,
        const Problema('a', lugar: 'l', posicion: 1, datos: {'x': 1}).hashCode,
      );
      expect(
        base == const Problema('a', lugar: 'm', posicion: 1, datos: {'x': 1}),
        false,
      );
      expect(
        base == const Problema('a', lugar: 'l', posicion: 2, datos: {'x': 1}),
        false,
      );
      expect(
        base == const Problema('a', lugar: 'l', posicion: 1, datos: {'x': 2}),
        false,
      );
      expect(
        base.toString(),
        allOf(contains('l'), contains('1'), contains('x')),
      );
    });
  });
}
