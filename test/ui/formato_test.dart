import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/formato.dart';

/// Espacio que no se parte, como lo escribe `medida` en pulgadas.
const _n = '\u00A0';

void main() {
  group('dinero', () {
    test('agrupa miles y siempre lleva dos decimales', () {
      expect(dinero(1234500), r'$12,345.00');
      expect(dinero(5), r'$0.05');
      expect(dinero(0), r'$0.00');
      expect(dinero(100), r'$1.00');
      expect(dinero(123456789), r'$1,234,567.89');
    });

    test('los negativos llevan el signo antes del peso', () {
      expect(dinero(-121798), r'-$1,217.98');
      expect(dinero(-5), r'-$0.05');
    });

    test('números enormes no se rompen', () {
      expect(dinero(9223372036854775807), r'$92,233,720,368,547,758.07');
      expect(dinero(-9223372036854775808), r'-$92,233,720,368,547,758.08');
    });
  });

  group('leerDinero', () {
    test('acepta las formas que escribe la gente', () {
      expect(leerDinero('12,345.5'), 1234550);
      expect(leerDinero(r'$ 12345'), 1234500);
      expect(leerDinero('  1 250.75 '), 125075);
      expect(leerDinero('0.05'), 5);
      expect(leerDinero('.5'), 50);
      expect(leerDinero('0'), 0);
      expect(leerDinero(r'-$1,217.98'), -121798);
    });

    test('rechaza letras, vacío y más de dos decimales', () {
      expect(leerDinero(''), isNull);
      expect(leerDinero('   '), isNull);
      expect(leerDinero('abc'), isNull);
      expect(leerDinero('12a'), isNull);
      expect(leerDinero('1.234'), isNull);
      expect(leerDinero('1.2.3'), isNull);
      expect(leerDinero('1,2'), isNull);
      expect(leerDinero('.'), isNull);
      expect(leerDinero('12.'), isNull);
    });

    test('un número que no cabe da null', () {
      expect(leerDinero('99999999999999999999999'), isNull);
    });

    test('ida y vuelta', () {
      for (final c in [0, 1, 99, 100, 123456, -121798, 987654321]) {
        expect(leerDinero(dinero(c)), c, reason: '$c');
      }
    });
  });

  group('medida', () {
    test('metros con dos decimales, o tres si los milímetros no caben', () {
      expect(medida(1200), '1.20 m');
      expect(medida(0), '0.00 m');
      expect(medida(1234), '1.234 m');
      expect(medida(1205), '1.205 m');
      expect(medida(2500), '2.50 m');
      expect(medida(-1200), '-1.20 m');
    });

    test('centímetros y milímetros', () {
      expect(medida(1200, unidad: UnidadMedida.centimetros), '120 cm');
      expect(medida(125, unidad: UnidadMedida.centimetros), '12.5 cm');
      expect(medida(1200, unidad: UnidadMedida.milimetros), '1200 mm');
    });

    test('un valor que no es número no se muestra como número', () {
      expect(medida(double.nan), '—');
      expect(medida(double.infinity), '—');
    });
  });

  group('leerMedida', () {
    test('punto decimal en cada unidad', () {
      expect(leerMedida('1.20', UnidadMedida.metros), 1200);
      expect(leerMedida('1.005', UnidadMedida.metros), 1005);
      expect(leerMedida('2', UnidadMedida.metros), 2000);
      expect(leerMedida('120', UnidadMedida.centimetros), 1200);
      expect(leerMedida('12.5', UnidadMedida.centimetros), 125);
      // Las de un trabajo, al milímetro; las de un material, exactas.
      expect(leerMedida('1.2345', UnidadMedida.metros), 1234.5);
      expect(
        leerMedida('1.2345', UnidadMedida.metros, alMilimetro: true),
        1235,
      );
      expect(
        leerMedida('12.55', UnidadMedida.centimetros, alMilimetro: true),
        126,
      );
      expect(leerMedida('1200', UnidadMedida.milimetros), 1200);
      expect(leerMedida('.5', UnidadMedida.metros), 500);
    });

    test('la coma decimal también vale', () {
      expect(leerMedida('1,20', UnidadMedida.metros), 1200);
      expect(leerMedida('1,5', UnidadMedida.metros), 1500);
      expect(leerMedida('0,75', UnidadMedida.metros), 750);
    });

    test('1,200 es ambiguo: null en metros, 1200 en milímetros', () {
      expect(leerMedida('1,200', UnidadMedida.metros), isNull);
      expect(leerMedida('1,200', UnidadMedida.centimetros), isNull);
      expect(leerMedida('1,200', UnidadMedida.milimetros), 1200);
    });

    test('acepta la unidad escrita al final y espacios', () {
      expect(leerMedida(' 1.20 m ', UnidadMedida.metros), 1200);
      expect(leerMedida('120cm', UnidadMedida.centimetros), 1200);
      expect(leerMedida('1200 mm', UnidadMedida.milimetros), 1200);
    });

    test('rechaza letras, vacío, negativos y formas raras', () {
      for (final t in [
        '',
        ' ',
        'abc',
        '1.2.3',
        '-1',
        '1,2,3',
        '1,200.5',
        '.',
      ]) {
        expect(leerMedida(t, UnidadMedida.metros), isNull, reason: "'$t'");
      }
    });

    test('ida y vuelta en cada unidad métrica', () {
      for (final u in UnidadMedida.values.where(
        (u) => u != UnidadMedida.pulgadas,
      )) {
        for (final mm in [0.0, 1.0, 120.0, 1200.0, 1234.0, 2500.0, 987654.0]) {
          final texto = textoMedida(mm, u);
          expect(leerMedida(texto, u), mm, reason: '$mm $u -> $texto');
        }
      }
    });
  });

  group('pulgadas', () {
    const pulg = UnidadMedida.pulgadas;

    test('se ven al dieciseisavo, como en la cinta', () {
      expect(medida(1206.5, unidad: pulg), '47${_n}1/2"');
      expect(medida(19.05, unidad: pulg), '3/4"');
      expect(medida(1219.2, unidad: pulg), '48"');
      expect(medida(2100, unidad: pulg), '82${_n}11/16"');
      expect(medida(1150, unidad: pulg), '45${_n}1/4"');
      expect(medida(0, unidad: pulg), '0"');
      expect(medida(-12.7, unidad: pulg), '-1/2"');
      expect(medida(double.nan, unidad: pulg), '—');
      expect(textoMedida(1e300, pulg), isNotEmpty);
    });

    test('se leen enteras, con fracción, con guion o con decimales', () {
      for (final t in [
        '47 1/2',
        '47-1/2',
        '47.5',
        '47,5',
        ' 47 1/2" ',
        '47${_n}1/2"',
        '47 1/2 pulg',
        '47  1/2',
      ]) {
        expect(leerMedida(t, pulg), 1206.5, reason: "'$t'");
      }
      expect(leerMedida('3/4', pulg), 19.05);
      expect(leerMedida('48', pulg), 1219.2);
      expect(leerMedida('.5', pulg), 12.7);
      expect(leerMedida('0', pulg), 0);
    });

    test('rechaza lo que no es medida', () {
      for (final t in ['', ' ', 'abc', '1 3/2', '-5', '1/0', '1 - 1/2', '"']) {
        expect(leerMedida(t, pulg), isNull, reason: "'$t'");
      }
    });

    test('al milímetro, lo escrito se vuelve a ver igual', () {
      expect(leerMedida('47 1/2', pulg, alMilimetro: true), 1207);
      // Cada dieciseisavo hasta 200": se guarda al mm y se ve como se
      // escribió.
      for (var n = 1; n <= 3200; n++) {
        final escrito = textoMedida(n * 25.4 / 16, pulg);
        final mm = leerMedida(escrito, pulg, alMilimetro: true)!;
        expect(textoMedida(mm, pulg), escrito, reason: escrito);
      }
    });

    test('los nombres no parten una medida en dos renglones', () {
      expect(
        sinPartirMedidas('Portón abatible 118 1/8 × 86 5/8"'),
        'Portón abatible 118${_n}1/8 × 86${_n}5/8"',
      );
      expect(
        sinPartirMedidas('Reja de ventana 1.20 × 1.00 m'),
        'Reja de ventana 1.20 × 1.00${_n}m',
      );
      expect(sinPartirMedidas('Solera de 3 mm'), 'Solera de 3${_n}mm');
      expect(sinPartirMedidas('Reja de 2 hojas'), 'Reja de 2 hojas');
      expect(sinPartirMedidas('Portón de 2 metros'), 'Portón de 2 metros');
    });

    test('ancho por alto lleva la unidad una vez', () {
      expect(
        anchoPorAlto(1200, 1000, unidad: pulg),
        '47${_n}1/4 × 39${_n}3/8"',
      );
      expect(anchoPorAlto(1200, 1000), '1.20 × 1.00 m');
    });

    test('el ajuste ausente o raro es pulgadas', () {
      expect(unidadPorDefecto, pulg);
      expect(unidadMedidaDe(null), pulg);
      expect(unidadMedidaDe('metros'), UnidadMedida.metros);
    });
  });

  group('números y unidades', () {
    test('numero quita los ceros de sobra', () {
      expect(numero(2.5), '2.5');
      expect(numero(3), '3');
      expect(numero(3.456), '3.46');
      expect(numero(-0.001), '0');
      expect(numero(double.nan), '—');
    });

    test('kilos, metros lineales y cuadrados', () {
      expect(kilos(12.5), '12.5 kg');
      expect(metrosLineales(6), '6 m');
      expect(metrosCuadrados(2.456), '2.46 m²');
    });

    test('leerNumero acepta punto o coma decimal', () {
      expect(leerNumero('2.5'), 2.5);
      expect(leerNumero('2,5'), 2.5);
      expect(leerNumero('abc'), isNull);
      expect(leerNumero(''), isNull);
      expect(leerNumero('1,2,3'), isNull);
    });
  });

  group('fechas', () {
    final ahora = DateTime(2026, 12, 14, 15);

    test('haceCuanto', () {
      expect(haceCuanto(DateTime(2026, 12, 14, 8), ahora), 'hoy');
      expect(haceCuanto(DateTime(2026, 12, 13, 23), ahora), 'ayer');
      expect(haceCuanto(DateTime(2026, 12, 9), ahora), 'hace 5 días');
      expect(haceCuanto(DateTime(2026, 9, 10), ahora), 'hace 3 meses');
      expect(haceCuanto(DateTime(2026, 11, 10), ahora), 'hace 1 mes');
      expect(haceCuanto(DateTime(2025, 12, 1), ahora), 'hace 1 año');
      expect(haceCuanto(DateTime(2023, 12, 1), ahora), 'hace 3 años');
      expect(haceCuanto(DateTime(2027, 1, 1), ahora), 'hoy');
    });

    test('fecha en hora local', () {
      expect(fecha(DateTime(2026, 12, 14)), '14 dic 2026');
      expect(fecha(DateTime(2026, 1, 5)), '5 ene 2026');
    });

    test('fechaLarga escribe el mes completo', () {
      expect(fechaLarga(DateTime(2026, 12, 16, 12)), '16 de diciembre de 2026');
      expect(fechaLarga(DateTime(2027, 1, 5, 12)), '5 de enero de 2027');
    });
  });
}
