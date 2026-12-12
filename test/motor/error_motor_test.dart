import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/error_motor.dart';

void main() {
  group('ErrorMotor', () {
    test('dos errores con los mismos datos son iguales', () {
      const a = ErrorMotor('sintaxis', detalle: 'x', posicion: 3);
      const b = ErrorMotor('sintaxis', detalle: 'x', posicion: 3);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
    test('difieren si cambia código, detalle o posición', () {
      const base = ErrorMotor('sintaxis', detalle: 'x', posicion: 3);
      expect(base, isNot(const ErrorMotor('ciclo', detalle: 'x', posicion: 3)));
      expect(
        base,
        isNot(const ErrorMotor('sintaxis', detalle: 'y', posicion: 3)),
      );
      expect(
        base,
        isNot(const ErrorMotor('sintaxis', detalle: 'x', posicion: 4)),
      );
    });
    test('detalle y posición son opcionales', () {
      const e = ErrorMotor('ciclo');
      expect(e.detalle, isNull);
      expect(e.posicion, isNull);
    });
    test('toString incluye el código', () {
      expect(
        const ErrorMotor('ciclo', detalle: 'a').toString(),
        contains('ciclo'),
      );
    });
    test('el lugar entra en igualdad, hashCode y toString', () {
      const a = ErrorMotor('ciclo', lugar: 'conceptos[0]');
      const b = ErrorMotor('ciclo', lugar: 'conceptos[0]');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const ErrorMotor('ciclo', lugar: 'conceptos[1]')));
      expect(a, isNot(const ErrorMotor('ciclo')));
      expect(a.toString(), contains('conceptos[0]'));
      expect(const ErrorMotor('ciclo').lugar, isNull);
    });
    test('en() copia con el lugar y conserva la posición propia', () {
      const e = ErrorMotor('sintaxis', detalle: 'x', posicion: 3);
      expect(
        e.en('conceptos[1].formula'),
        const ErrorMotor(
          'sintaxis',
          detalle: 'x',
          posicion: 3,
          lugar: 'conceptos[1].formula',
        ),
      );
      expect(e.en('a', posicion: 9).posicion, 3);
      expect(const ErrorMotor('ciclo').en('a', posicion: 9).posicion, 9);
      expect(const ErrorMotor('ciclo').en('a').posicion, isNull);
    });
  });
}
