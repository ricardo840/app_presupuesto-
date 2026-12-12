import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/recetas/lexico.dart';
import 'package:flutter_test/flutter_test.dart';

String _resumen(String f) =>
    separarComponentes(f)
        .map((c) => '${c.tipo.name}:${c.texto}@${c.posicion}')
        .join(' ');

ErrorMotor _error(String f) {
  try {
    separarComponentes(f);
  } on ErrorMotor catch (e) {
    return e;
  }
  fail('no lanzó');
}

void main() {
  group('léxico', () {
    test('cada operador se separa con su texto y posición', () {
      const ops = [
        '+',
        '-',
        '*',
        '/',
        '(',
        ')',
        ',',
        '<',
        '<=',
        '>',
        '>=',
        '==',
        '!=',
        '&&',
        '||',
        '!',
      ];
      for (final op in ops) {
        final c = separarComponentes('a $op b');
        expect(c[1].tipo, TipoComponente.operador, reason: op);
        expect(c[1].texto, op);
        expect(c[1].posicion, 2);
      }
    });

    test('termina siempre con fin en la longitud', () {
      expect(separarComponentes('').single.tipo, TipoComponente.fin);
      final c = separarComponentes('a  ');
      expect(c.last.tipo, TipoComponente.fin);
      expect(c.last.posicion, 3);
      expect(c.last.texto, '');
    });

    test('espacios, tabuladores y saltos de línea se ignoran', () {
      expect(
        _resumen('1\t+\r\n2'),
        'numero:1@0 operador:+@2 numero:2@5 fin:@6',
      );
    });

    test('números enteros y decimales', () {
      final c = separarComponentes('12 0.5');
      expect(c[0].numero, 12);
      expect(c[1].numero, 0.5);
      expect(c[1].posicion, 3);
    });

    test('30% pegado vale 0.30 y conserva el texto', () {
      final c = separarComponentes('30%');
      expect(c[0].texto, '30%');
      expect(c[0].numero, closeTo(0.30, 1e-12));
    });

    test('5 % separado es error en el %', () {
      final e = _error('5 %');
      expect(e.codigo, 'sintaxis');
      expect(e.detalle, '%');
      expect(e.posicion, 2);
    });

    test('cadenas con comillas simples y dobles anidadas', () {
      final c = separarComponentes('\'a"b\' "c\'d" ""');
      expect(c[0].texto, '\'a"b\'');
      expect(c[1].texto, '"c\'d"');
      expect(c[2].texto, '""');
      expect(c[2].posicion, 12);
      expect(c.take(3).every((x) => x.tipo == TipoComponente.cadena), isTrue);
    });

    test('identificador con guion bajo y dígitos', () {
      final c = separarComponentes('_kg_2x');
      expect(c[0].tipo, TipoComponente.identificador);
      expect(c[0].texto, '_kg_2x');
    });

    test('12abc: número seguido de identificador', () {
      expect(_resumen('12abc'), 'numero:12@0 identificador:abc@2 fin:@5');
    });

    test('errores léxicos con detalle y posición', () {
      expect(
        _error('1. + 2'),
        const ErrorMotor('sintaxis', detalle: '.', posicion: 1),
      );
      expect(
        _error('.5'),
        const ErrorMotor('sintaxis', detalle: '.', posicion: 0),
      );
      expect(
        _error('1 = 1'),
        const ErrorMotor('sintaxis', detalle: '=', posicion: 2),
      );
      expect(
        _error('1 & 1'),
        const ErrorMotor('sintaxis', detalle: '&', posicion: 2),
      );
      expect(
        _error('año'),
        const ErrorMotor('sintaxis', detalle: 'ñ', posicion: 1),
      );
      expect(
        _error('x "abc'),
        const ErrorMotor('sintaxis', detalle: '"', posicion: 2),
      );
      expect(
        _error("'abc"),
        const ErrorMotor('sintaxis', detalle: "'", posicion: 0),
      );
    });

    test('un par sustituto inválido se reporta completo', () {
      final e = _error('1 + \u{1F600}');
      expect(e.detalle, '\u{1F600}');
      expect(e.posicion, 4);
    });
  });
}
