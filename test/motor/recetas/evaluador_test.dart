import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/recetas/evaluador.dart';
import 'package:linforge/motor/recetas/sintaxis.dart';

import '../../soporte/fixtures.dart';

/// Contexto de prueba armado con mapas, como el del dorado.
class _Contexto implements ContextoFormula {
  _Contexto(this.variables, [this.articulos = const {}]);

  final Map<String, Object> variables;
  final Map<String, Map<String, num>> articulos;

  @override
  Object variable(String nombre) {
    final v = variables[nombre];
    if (v == null) {
      throw ErrorMotor('variable_desconocida', detalle: nombre);
    }
    return v;
  }

  @override
  double articulo(String clave, DatoArticulo dato) {
    final a = articulos[clave];
    if (a == null) throw ErrorMotor('articulo_desconocido', detalle: clave);
    return (a[dato.name] ?? 0).toDouble();
  }
}

Object _ev(String f, [Map<String, Object> variables = const {}]) =>
    evaluarFormula(analizarFormula(f), _Contexto(variables));

ErrorMotor _error(String f, [Map<String, Object> variables = const {}]) {
  try {
    _ev(f, variables);
  } on ErrorMotor catch (e) {
    return e;
  }
  fail('no lanzó para "$f"');
}

ErrorMotor _e(String codigo, {String? detalle, int? posicion}) =>
    ErrorMotor(codigo, detalle: detalle, posicion: posicion);

void main() {
  group('casos dorados de fórmulas', () {
    final dorado = cargarDorado('casos_formulas');
    final tolerancia = comoDouble(dorado['tolerancia_abs']);
    final variables = (dorado['variables']! as Map).cast<String, Object>();
    final articulos = {
      for (final e in (dorado['articulos']! as Map).entries)
        e.key as String: (e.value as Map).cast<String, num>(),
    };
    final casos = (dorado['casos']! as List).cast<Map<String, Object?>>();

    test('se recorren todos los casos y coinciden', () {
      var recorridos = 0;
      for (final c in casos) {
        final formula = c['formula']! as String;
        final contexto = _Contexto(variables, articulos);
        if (c.containsKey('error')) {
          try {
            evaluarFormula(analizarFormula(formula), contexto);
            fail('"$formula" debía dar ${c['error']}');
          } on ErrorMotor catch (e) {
            expect(e.codigo, c['error'], reason: formula);
            if (c['error'] == 'sintaxis') {
              expect(e.posicion, c['posicion'], reason: formula);
            }
          }
        } else {
          final r = evaluarFormula(analizarFormula(formula), contexto);
          final esperado = c['esperado'];
          if (esperado is num) {
            expect(r, isA<double>(), reason: formula);
            expect(
              r as double,
              closeTo(esperado.toDouble(), tolerancia),
              reason: formula,
            );
          } else {
            expect(r, esperado, reason: formula);
          }
        }
        recorridos++;
      }
      expect(recorridos, 99);
      expect(casos.length, 99);
    });
  });

  group('errores con posición y detalle', () {
    test('variable desconocida', () {
      expect(
        _error('1 + x'),
        _e('variable_desconocida', detalle: 'x', posicion: 4),
      );
    });
    test('función desconocida y argumentos', () {
      expect(
        _error('foo(1)'),
        _e('funcion_desconocida', detalle: 'foo', posicion: 0),
      );
      expect(
        _error('1 + abs()'),
        _e('argumentos', detalle: 'abs', posicion: 4),
      );
      expect(_error('min(1)'), _e('argumentos', detalle: 'min', posicion: 0));
      expect(_error('si(1, 2)'), _e('argumentos', detalle: 'si', posicion: 0));
    });
    test('división entre cero', () {
      expect(_error('1 / 0'), _e('division_entre_cero', posicion: 2));
    });
    test('tipo en operadores y funciones', () {
      expect(_error('1 + "a"'), _e('tipo', detalle: '+', posicion: 2));
      expect(_error('verdadero < 1'), _e('tipo', detalle: '<', posicion: 10));
      expect(_error('1 == "a"'), _e('tipo', detalle: '==', posicion: 2));
      expect(_error('!1'), _e('tipo', detalle: '!', posicion: 0));
      expect(_error('2 * -"a"'), _e('tipo', detalle: '-', posicion: 4));
      expect(_error('si(1, 2, 3)'), _e('tipo', detalle: 'si', posicion: 0));
      expect(_error('abs("a")'), _e('tipo', detalle: 'abs', posicion: 0));
      expect(_error('art_kg(1)'), _e('tipo', detalle: 'art_kg', posicion: 0));
      expect(_error('verdadero && 5'), _e('tipo', detalle: '&&', posicion: 10));
      expect(_error('5 || verdadero'), _e('tipo', detalle: '||', posicion: 2));
    });
    test('dominio de argumentos', () {
      expect(
        _error('redondear(1, 7)'),
        _e('argumentos', detalle: 'redondear', posicion: 0),
      );
      expect(
        _error('redondear(1, -1)'),
        _e('argumentos', detalle: 'redondear', posicion: 0),
      );
      expect(
        _error('redondear(1, 1.5)'),
        _e('argumentos', detalle: 'redondear', posicion: 0),
      );
      expect(
        _error('multiplo_arriba(5, 0)'),
        _e('argumentos', detalle: 'multiplo_arriba', posicion: 0),
      );
      expect(
        _error('multiplo_cercano(5, -2)'),
        _e('argumentos', detalle: 'multiplo_cercano', posicion: 0),
      );
    });
    test('los errores del contexto salen con la posición del nodo', () {
      final ctx = _Contexto({}, {});
      expect(
        () => evaluarFormula(analizarFormula('1 + art_kg("zz")'), ctx),
        throwsA(_e('articulo_desconocido', detalle: 'zz', posicion: 4)),
      );
    });
    test('valor de variable de tipo no admitido', () {
      expect(
        _error('x', {'x': <int>[]}),
        _e('tipo', detalle: 'x', posicion: 0),
      );
    });
  });

  group('orden de evaluación', () {
    test('en un binario se evalúan los dos lados antes de revisar tipos', () {
      expect(_error('"a" + 1 / 0').codigo, 'division_entre_cero');
    });
    test('min revisa tipos al evaluar cada argumento, en orden', () {
      expect(_error('min(1, verdadero, 1/0)').codigo, 'tipo');
    });
    test('si solo evalúa la rama elegida', () {
      expect(_ev('si(verdadero, 1, "x")'), 1.0);
      expect(_ev('si(falso, "x", 2)'), 2.0);
      expect(_ev('si(verdadero, 1, 1 / 0)'), 1.0);
    });
    test(
      '&& y || con corto circuito; el otro lado también debe ser booleano',
      () {
        expect(_ev('falso && 5'), false);
        expect(_ev('verdadero || 5'), true);
        expect(_error('verdadero && 5').codigo, 'tipo');
        expect(_error('falso || 5').codigo, 'tipo');
      },
    );
    test('la función se revisa antes que sus argumentos', () {
      expect(_error('foo(1/0)').codigo, 'funcion_desconocida');
      expect(_error('abs()').codigo, 'argumentos');
      expect(_error('abs(1/0, 1)').codigo, 'argumentos');
    });
    test('min y max sin máximo de argumentos', () {
      expect(_ev('min(5, 3, 9, 1, 7)'), 1.0);
      expect(_ev('max(5, 3, 9, 1, 7)'), 9.0);
    });
  });

  group('no finitos y números enormes', () {
    final enorme = '1${'0' * 300}';
    test('literal de 400 dígitos', () {
      expect(_error('1${'0' * 399}').codigo, 'no_finito');
    });
    test('variable infinita o NaN', () {
      expect(
        _error('x', {'x': double.infinity}),
        _e('no_finito', detalle: 'x', posicion: 0),
      );
      expect(_error('x + 1', {'x': double.nan}).codigo, 'no_finito');
    });
    test('desbordamiento de * y de /', () {
      expect(_error('$enorme * $enorme'), _e('no_finito', posicion: 302));
      expect(_error('x / y', {'x': 1e300, 'y': 1e-300}).codigo, 'no_finito');
    });
    test('x/m que desborda dentro de los múltiplos', () {
      for (final f in [
        'multiplo_arriba',
        'multiplo_abajo',
        'multiplo_cercano',
      ]) {
        expect(
          _error('$f(x, m)', {'x': 1e300, 'm': 1e-300}).codigo,
          'no_finito',
          reason: f,
        );
      }
    });
    test('techo, piso y múltiplos con 1e300 devuelven el mismo valor', () {
      const v = {'x': 1e300};
      expect(_ev('techo(x)', v), 1e300);
      expect(_ev('piso(x)', v), 1e300);
      expect(_ev('redondear(x, 2)', v), 1e300);
      expect(_ev('multiplo_arriba(x, 1)', v), 1e300);
      expect(_ev('multiplo_abajo(x, 1)', v), 1e300);
      expect(_ev('multiplo_cercano(x, 1)', v), 1e300);
    });
    test('con 2^53 + 2 ya es entero', () {
      const v = {'x': 9007199254740994.0};
      expect(_ev('techo(x)', v), 9007199254740994.0);
      expect(_ev('piso(x)', v), 9007199254740994.0);
      expect(_ev('redondear(x)', v), 9007199254740994.0);
      expect(_ev('multiplo_arriba(x, 2)', v), 9007199254740994.0);
      expect(_ev('multiplo_abajo(x, 2)', v), 9007199254740994.0);
      expect(_ev('multiplo_cercano(x, 1)', v), 9007199254740994.0);
    });
    test('redondear con 1e19', () {
      expect(_ev('redondear(x)', {'x': 1e19}), 1e19);
      expect(_ev('redondear(x, 3)', {'x': -1e19}), -1e19);
    });
  });

  group('variables enteras', () {
    test('un int se comporta como double', () {
      expect(_ev('x == 5.0', {'x': 5}), true);
      expect(_ev('x', {'x': 5}), isA<double>());
      final r = _ev('x / 2', {'x': 5});
      expect(r, isA<double>());
      expect(r, 2.5);
    });
    test('booleanos y cadenas pasan tal cual', () {
      expect(_ev('b', {'b': true}), true);
      expect(_ev('s == "a"', {'s': 'a'}), true);
    });
  });

  test('funcionesFormula trae las 17 funciones de §2.4 en orden', () {
    expect(funcionesFormula.toList(), [
      'si',
      'min',
      'max',
      'abs',
      'redondear',
      'techo',
      'piso',
      'multiplo_arriba',
      'multiplo_abajo',
      'multiplo_cercano',
      'art_kg',
      'art_metros',
      'art_tramos',
      'art_m2',
      'art_hojas',
      'art_cantidad',
      'art_precio',
    ]);
  });
}
