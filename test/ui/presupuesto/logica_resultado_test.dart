import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/presupuesto/logica_resultado.dart';

void main() {
  group('unidad de una línea de apoyo', () {
    test('se reconoce por palabras completas', () {
      expect(unidadDeApoyo('Horas estimadas'), 'horas');
      expect(unidadDeApoyo('Una hora de traslado'), 'horas');
      expect(unidadDeApoyo('Minutos de pintura'), 'min');
      expect(unidadDeApoyo('Peso del portón'), 'kg');
      expect(unidadDeApoyo('Kilos de soldadura'), 'kg');
    });

    test('no confunde pesos de dinero ni "ahora" con horas', () {
      expect(unidadDeApoyo('Pesos por metro'), '');
      expect(unidadDeApoyo('Lo de ahora'), '');
      expect(unidadDeApoyo('Personas trabajando'), '');
    });
  });
}
