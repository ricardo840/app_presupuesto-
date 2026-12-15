import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/ui/cobro/unidades_cobro.dart';

Tarifa _t(Object valor, String unidad, {TipoTarifa? tipo}) => Tarifa(
  id: 1,
  clave: 'x',
  nombre: 'X',
  tipo: tipo ?? (valor is bool ? TipoTarifa.booleano : TipoTarifa.numero),
  valor: valor,
  unidad: unidad,
);

void main() {
  group('unidades guardadas', () {
    test('cada unidad técnica se traduce a su tipo de valor', () {
      const esperado = {
        r'$/h': TipoValor.dinero,
        r'$/m2': TipoValor.dinero,
        r'$/kg': TipoValor.dinero,
        r'$/km': TipoValor.dinero,
        r'$': TipoValor.dinero,
        'fraccion': TipoValor.porcentaje,
        'min': TipoValor.numero,
        'personas': TipoValor.numero,
        'factor': TipoValor.numero,
        'h/m2': TipoValor.numero,
        '': TipoValor.numero,
      };
      for (final e in esperado.entries) {
        expect(
          unidadCobroDe(e.key, tipo: TipoTarifa.numero).tipo,
          e.value,
          reason: e.key,
        );
      }
    });

    test('una tarifa de sí o no siempre es sí o no', () {
      expect(unidadCobroDe('', tipo: TipoTarifa.booleano).tipo, TipoValor.sino);
    });

    test('una unidad desconocida se muestra tal cual con campo de número', () {
      final u = unidadCobroDe('piezas', tipo: TipoTarifa.numero);
      expect(u.tipo, TipoValor.numero);
      expect(u.sufijo, 'piezas');
    });

    test('la unidad que se guarda según el tipo elegido', () {
      expect(unidadGuardadaDe(TipoValor.dinero), r'$');
      expect(unidadGuardadaDe(TipoValor.porcentaje), 'fraccion');
      expect(unidadGuardadaDe(TipoValor.sino), '');
      expect(
        unidadGuardadaDe(TipoValor.numero, unidadLibre: '  piezas '),
        'piezas',
      );
    });
  });

  group('valor escrito como lo diría el herrero', () {
    test('dinero con su unidad', () {
      expect(textoValorTarifa(_t(150, r'$/h')), r'$150.00 por hora');
      expect(textoValorTarifa(_t(90, r'$/m2')), r'$90.00 por m²');
      expect(textoValorTarifa(_t(6, r'$/kg')), r'$6.00 por kg');
      expect(textoValorTarifa(_t(12, r'$/km')), r'$12.00 por km');
      expect(textoValorTarifa(_t(500, r'$')), r'$500.00');
      expect(textoValorTarifa(_t(9500, r'$')), r'$9,500.00');
    });

    test('porcentaje: la fracción se ve como porcentaje', () {
      expect(textoValorTarifa(_t(0.05, 'fraccion')), '5 %');
      expect(textoValorTarifa(_t(0.07, 'fraccion')), '7 %');
      expect(textoValorTarifa(_t(0.16, 'fraccion')), '16 %');
      expect(textoValorTarifa(_t(0.0, 'fraccion')), '0 %');
      expect(textoValorTarifa(_t(0.125, 'fraccion')), '12.5 %');
    });

    test('números con su unidad', () {
      expect(textoValorTarifa(_t(4, 'min')), '4 min');
      expect(textoValorTarifa(_t(0.5, 'h/m2')), '0.5 h por m²');
      expect(textoValorTarifa(_t(2.2, 'factor')), '2.2 veces');
      expect(textoValorTarifa(_t(1, 'personas')), '1 persona');
      expect(textoValorTarifa(_t(2, 'personas')), '2 personas');
      expect(textoValorTarifa(_t(3, '')), '3');
      expect(textoValorTarifa(_t(8, 'piezas')), '8 piezas');
    });

    test('sí o no', () {
      expect(textoValorTarifa(_t(true, '')), 'Sí');
      expect(textoValorTarifa(_t(false, '')), 'No');
    });
  });

  group('conversiones de ida y vuelta', () {
    test('porcentaje y fracción sin errores de redondeo', () {
      expect(porcentajeDeFraccion(0.07), 7.0);
      expect(porcentajeDeFraccion(0.05), 5.0);
      expect(porcentajeDeFraccion(0.29), 29.0);
      expect(fraccionDePorcentaje(7), 0.07);
      expect(fraccionDePorcentaje(5.5), 0.055);
      expect(fraccionDePorcentaje(7.3), 0.073);
      for (var i = 0; i <= 1000; i++) {
        final p = i / 10;
        expect(porcentajeDeFraccion(fraccionDePorcentaje(p)), p, reason: '$p');
      }
    });

    test('pesos y centavos', () {
      expect(centavosDePesos(150), 15000);
      expect(centavosDePesos(0.29), 29);
      expect(centavosDePesos(1.15), 115);
      expect(pesosDeCentavos(15050), 150.5);
      expect(pesosDeCentavos(centavosDePesos(2.2)), 2.2);
    });
  });
}
