import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/presupuesto/formula_legible.dart';

const _n = {
  'horas': 'horas',
  'tarifa_hora': 'tarifa por hora',
  'personas': 'personas trabajando',
  'max': 'máximo',
  'si': 'si',
  'redondear': 'redondear',
  'kg_acero': 'kilos de acero',
  'tipo': 'tipo de trabajo',
  'porton_abatible': 'Portón abatible',
  'art_kg': 'kilos de',
  'ptr-2x2-c14': 'PTR 2" x 2"',
};

void main() {
  group('formulaLegible', () {
    test('cambia nombres y los productos y divisiones', () {
      expect(
        formulaLegible('horas * tarifa_hora * personas', _n),
        'horas × tarifa por hora × personas trabajando',
      );
      expect(formulaLegible('kg_acero / 2', _n), 'kilos de acero ÷ 2');
    });

    test('operadores lógicos y de comparación', () {
      expect(
        formulaLegible('horas > 1 && personas == 2 || horas != 3', _n),
        'horas > 1 y personas trabajando es 2 o horas no es 3',
      );
      expect(formulaLegible('horas <= 1', _n), 'horas ≤ 1');
      expect(formulaLegible('!horas', _n), 'no horas');
    });

    test('funciones, comas y paréntesis', () {
      expect(
        formulaLegible('max(horas, 2) + redondear(kg_acero, 1)', _n),
        'máximo(horas, 2) + redondear(kilos de acero, 1)',
      );
      expect(
        formulaLegible('si(horas > 1, 10, 20)', _n),
        'si(horas > 1, 10, 20)',
      );
      expect(formulaLegible('(horas + 1) * 2', _n), '(horas + 1) × 2');
    });

    test('conserva números, porcentajes y el signo menos', () {
      expect(formulaLegible('kg_acero * 30%', _n), 'kilos de acero × 30%');
      expect(formulaLegible('-horas * 0.5', _n), '-horas × 0.5');
      expect(formulaLegible('horas - 1', _n), 'horas - 1');
      expect(formulaLegible('2 * -horas', _n), '2 × -horas');
    });

    test('la cadena del tipo de trabajo se cambia por su nombre', () {
      expect(
        formulaLegible('tipo == "porton_abatible"', _n),
        'tipo de trabajo es “Portón abatible”',
      );
      expect(
        formulaLegible("art_kg('ptr-2x2-c14')", _n),
        'kilos de(“PTR 2" x 2"”)',
      );
      expect(formulaLegible('tipo == "otro"', _n), 'tipo de trabajo es "otro"');
    });

    test('un nombre desconocido se deja tal cual', () {
      expect(formulaLegible('cosa_rara + horas', _n), 'cosa_rara + horas');
      expect(formulaLegible('verdadero && falso', _n), 'sí y no');
    });

    test('un texto que no se puede leer se devuelve igual', () {
      expect(formulaLegible('horas # 2', _n), 'horas # 2');
    });
  });

  group('formulaConValores', () {
    test('sustituye cada nombre por su valor', () {
      expect(
        formulaConValores('horas * tarifa_hora * personas', {
          'horas': '3.29',
          'tarifa_hora': r'$150.00',
          'personas': '1',
        }, _n),
        r'3.29 × $150.00 × 1',
      );
    });

    test(
      'un nombre sin valor conserva su etiqueta y las funciones también',
      () {
        expect(
          formulaConValores('max(horas, personas)', {'horas': '3'}, _n),
          'máximo(3, personas trabajando)',
        );
      },
    );
  });
}
