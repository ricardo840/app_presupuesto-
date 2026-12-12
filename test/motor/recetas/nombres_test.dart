import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/plantillas/reja_ventana.dart';
import 'package:linforge/motor/plantillas/validacion.dart';
import 'package:linforge/motor/recetas/nombres.dart';

import '../../soporte/fixtures.dart';

ErrorMotor _error(void Function() f) {
  try {
    f();
  } on ErrorMotor catch (e) {
    return e;
  }
  throw StateError('no lanzó ErrorMotor');
}

void main() {
  group('cantidadesEstandar', () {
    final dorado = cargarDorado('reja_1200x1000');
    final cantidades =
        (dorado['esperado']! as Map<String, Object?>)['cantidades']!
            as Map<String, Object?>;
    final sinX = [
      for (final k in cantidades.keys)
        if (!k.startsWith('x_')) k,
    ];

    test('coincide en contenido y orden con un dorado de trabajo', () {
      expect(cantidadesEstandar.length, 26);
      expect(cantidadesEstandar.toList(), sinX);
    });

    test('coincide con las que entrega medir()', () {
      final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
      final entrada = dorado['entrada']! as Map<String, Object?>;
      final r = aplicarPlantilla(
        const PlantillaRejaVentana(),
        entrada['parametros']! as Map<String, Object?>,
        catalogo,
      );
      final medidas = medir(r.modelo!, catalogo).cantidades.keys;
      expect([
        for (final k in medidas)
          if (!k.startsWith('x_')) k,
      ], cantidadesEstandar.toList());
    });
  });

  group('agregados', () {
    test('siete totales y después cuatro compuestos', () {
      expect(agregados.length, 11);
      expect(agregados.take(7).every((a) => a.startsWith('total_')), isTrue);
      expect(agregados.skip(7).toList(), agregadosCompuestos.keys.toList());
    });
    test('los compuestos traen sus partes en orden', () {
      expect(agregadosCompuestos['suma'], ['base_impuesto', 'total_impuesto']);
      expect(agregadosCompuestos['costo_directo'], hasLength(4));
    });
  });

  group('esClaveValida', () {
    test('acepta minúscula inicial y luego minúsculas, dígitos o _', () {
      for (final c in ['a', 'mano_obra', 'x2', 'a_1_b']) {
        expect(esClaveValida(c), isTrue, reason: c);
      }
    });
    test('rechaza vacía, mayúsculas, guion, ñ, acentos y dígito inicial', () {
      for (final c in ['', 'Material', 'mano-obra', 'año', 'ár', '1a', '_a']) {
        expect(esClaveValida(c), isFalse, reason: c);
      }
    });
  });

  group('esNombreReservado', () {
    test('cantidades, agregados, palabras, funciones y x_*', () {
      for (final n in [
        'kg_acero',
        'suma',
        'total_extra',
        'total',
        'ajuste_redondeo',
        'tipo',
        'verdadero',
        'falso',
        'si',
        'multiplo_arriba',
        'x_barrotes',
        'x_',
      ]) {
        expect(esNombreReservado(n), isTrue, reason: n);
      }
    });
    test('un nombre libre no lo es', () {
      expect(esNombreReservado('merma'), isFalse);
      expect(esNombreReservado('xx'), isFalse);
    });
  });

  group('comprobarNombre', () {
    test('un nombre libre pasa y no se agrega a ocupados', () {
      final ocupados = <String>{'a'};
      comprobarNombre('b', ocupados);
      expect(ocupados, {'a'});
    });
    test('clave_invalida, nombre_reservado y nombre_duplicado con detalle', () {
      expect(
        _error(() => comprobarNombre('Mal', {})),
        const ErrorMotor('clave_invalida', detalle: 'Mal'),
      );
      expect(
        _error(() => comprobarNombre('kg_acero', {})),
        const ErrorMotor('nombre_reservado', detalle: 'kg_acero'),
      );
      expect(
        _error(() => comprobarNombre('a', {'a'})),
        const ErrorMotor('nombre_duplicado', detalle: 'a'),
      );
    });
    test('la clave inválida gana a lo reservado y a lo duplicado', () {
      expect(
        _error(() => comprobarNombre('X_a', {'X_a'})).codigo,
        'clave_invalida',
      );
      expect(
        _error(() => comprobarNombre('tipo', {'tipo'})).codigo,
        'nombre_reservado',
      );
    });
  });
}
