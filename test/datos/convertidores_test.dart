import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/convertidores.dart';
import 'package:linforge/datos/error_datos.dart';

Matcher _errorDatos(String codigo) =>
    throwsA(isA<ErrorDatos>().having((e) => e.codigo, 'codigo', codigo));

void main() {
  group('DocumentoJson', () {
    const c = DocumentoJson();

    test('escribe el sobre con version 1', () {
      expect(c.toSql({'a': 1}), '{"version":1,"datos":{"a":1}}');
    });

    test('ida y vuelta de mapas anidados, acentos, null y listas', () {
      final doc = <String, Object?>{
        'nombre': 'Portón ñandú áéíóú',
        'nulo': null,
        'lista': <Object?>[1, 2.5, 'tres', null, true],
        'anidado': <String, Object?>{
          'x': <String, Object?>{
            'y': <Object?>[
              <String, Object?>{'z': 1},
            ],
          },
        },
        'vacio': <String, Object?>{},
      };
      expect(c.fromSql(c.toSql(doc)), doc);
    });

    test('devuelve solo los datos, sin el sobre', () {
      expect(c.fromSql('{"version":1,"datos":{"a":1}}'), {'a': 1});
    });

    test('la version propia de una receta no choca con la del sobre', () {
      final receta = <String, Object?>{'version': 7, 'conceptos': <Object?>[]};
      expect(c.fromSql(c.toSql(receta)), receta);
    });

    test('lo que no es JSON da documento_invalido', () {
      expect(
        () => c.fromSql('esto no es json'),
        _errorDatos('documento_invalido'),
      );
      expect(() => c.fromSql(''), _errorDatos('documento_invalido'));
    });

    test('lo que no es un objeto da documento_invalido', () {
      expect(() => c.fromSql('[1,2]'), _errorDatos('documento_invalido'));
      expect(() => c.fromSql('3'), _errorDatos('documento_invalido'));
      expect(() => c.fromSql('null'), _errorDatos('documento_invalido'));
    });

    test(
      'sin datos, o con datos que no son un objeto, da documento_invalido',
      () {
        expect(
          () => c.fromSql('{"version":1}'),
          _errorDatos('documento_invalido'),
        );
        expect(
          () => c.fromSql('{"version":1,"datos":[1]}'),
          _errorDatos('documento_invalido'),
        );
        expect(
          () => c.fromSql('{"version":1,"datos":null}'),
          _errorDatos('documento_invalido'),
        );
      },
    );

    test('una version mayor que 1 da documento_mas_nuevo', () {
      expect(
        () => c.fromSql('{"version":2,"datos":{}}'),
        _errorDatos('documento_mas_nuevo'),
      );
    });

    test('un sobre sin version se lee como version 1', () {
      expect(c.fromSql('{"datos":{"a":1}}'), {'a': 1});
    });
  });

  group('ValorJson', () {
    const c = ValorJson();

    test('ida y vuelta de cualquier valor JSON suelto', () {
      final valores = <Object?>[
        0,
        -3,
        2.5,
        true,
        false,
        'texto con ñ y á',
        '',
        null,
        <Object?>[1, 'a', null, <Object?>[]],
        <String, Object?>{
          'a': <Object?>[1, 2],
          'b': null,
        },
      ];
      for (final v in valores) {
        expect(c.fromSql(c.toSql(v)), v, reason: '$v');
      }
    });

    test('guarda el valor sin sobre', () {
      expect(c.toSql(5), '5');
      expect(c.toSql('a'), '"a"');
      expect(c.toSql(null), 'null');
    });

    test('texto que no es JSON da documento_invalido', () {
      expect(() => c.fromSql('{roto'), _errorDatos('documento_invalido'));
    });
  });

  group('InstantaneaJson', () {
    const c = InstantaneaJson();

    test('guarda el mapa completo tal cual, sin sobre', () {
      final m = <String, Object?>{
        'version': 1,
        'congelada_en': '2026-11-13T18:00:00Z',
        'entrada': <String, Object?>{'plantilla': 'x'},
      };
      expect(
        c.toSql(m),
        '{"version":1,"congelada_en":"2026-11-13T18:00:00Z",'
        '"entrada":{"plantilla":"x"}}',
      );
      expect(c.fromSql(c.toSql(m)), m);
    });

    test('lo que no es un objeto da documento_invalido', () {
      expect(() => c.fromSql('[1]'), _errorDatos('documento_invalido'));
      expect(() => c.fromSql('no'), _errorDatos('documento_invalido'));
    });
  });

  group('FechaUtc', () {
    const c = FechaUtc();

    test('escribe UTC con tres decimales y Z', () {
      expect(
        c.toSql(DateTime.utc(2026, 11, 13, 18)),
        '2026-11-13T18:00:00.000Z',
      );
      expect(
        c.toSql(DateTime.utc(2026, 11, 13, 18, 0, 0, 7)),
        '2026-11-13T18:00:00.007Z',
      );
    });

    test('lee en UTC', () {
      final d = c.fromSql('2026-11-13T18:00:00.123Z');
      expect(d.isUtc, isTrue);
      expect(d, DateTime.utc(2026, 11, 13, 18, 0, 0, 123));
    });

    test('un texto que no es fecha da documento_invalido', () {
      expect(() => c.fromSql('ayer'), _errorDatos('documento_invalido'));
      expect(() => c.fromSql(''), _errorDatos('documento_invalido'));
    });
  });

  group('ErrorDatos', () {
    test('compara por código y detalle', () {
      expect(
        const ErrorDatos('documento_invalido', detalle: 'x'),
        const ErrorDatos('documento_invalido', detalle: 'x'),
      );
      expect(
        const ErrorDatos('documento_invalido', detalle: 'x').hashCode,
        const ErrorDatos('documento_invalido', detalle: 'x').hashCode,
      );
      expect(const ErrorDatos('a') == const ErrorDatos('b'), isFalse);
      expect(
        const ErrorDatos('a', detalle: 'd').toString(),
        'ErrorDatos(a, detalle: d)',
      );
      expect(const ErrorDatos('a').toString(), 'ErrorDatos(a)');
    });
  });
}
