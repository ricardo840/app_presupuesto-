import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/recetas/sintaxis.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/fixtures.dart';

/// Forma del árbol en notación prefija, para comparar sin igualdad de nodos.
String _f(Nodo n) => switch (n) {
  NodoNumero() => '${n.valor}',
  NodoCadena() => '"${n.valor}"',
  NodoBooleano() => '${n.valor}',
  NodoVariable() => n.nombre,
  NodoUnario() => '(${n.operador} ${_f(n.operando)})',
  NodoBinario() => '(${n.operador} ${_f(n.izquierdo)} ${_f(n.derecho)})',
  NodoFuncion() => '${n.nombre}[${n.argumentos.map(_f).join(' ')}]',
};

String _arbol(String formula) => _f(analizarFormula(formula));

ErrorMotor _error(String f) {
  try {
    analizarFormula(f);
  } on ErrorMotor catch (e) {
    return e;
  }
  fail('no lanzó para "$f"');
}

void main() {
  group('casos dorados de fórmulas', () {
    final casos = (cargarDorado('casos_formulas')['casos']! as List)
        .cast<Map<String, Object?>>();

    test('hay casos de sintaxis y de otros tipos', () {
      expect(casos.length, greaterThan(0));
      expect(casos.any((c) => c['error'] == 'sintaxis'), isTrue);
      expect(casos.any((c) => c['error'] != 'sintaxis'), isTrue);
    });

    test('los de sintaxis dan código y posición; el resto se analiza', () {
      for (final c in casos) {
        final formula = c['formula']! as String;
        if (c['error'] == 'sintaxis') {
          final e = _error(formula);
          expect(e.codigo, 'sintaxis', reason: formula);
          expect(e.posicion, c['posicion'], reason: formula);
        } else {
          expect(
            () => analizarFormula(formula),
            returnsNormally,
            reason: formula,
          );
        }
      }
    });
  });

  group('forma del árbol', () {
    test('precedencia de menor a mayor', () {
      expect(_arbol('a || b && c'), '(|| a (&& b c))');
      expect(_arbol('a && b == c'), '(&& a (== b c))');
      expect(_arbol('a == b < c'), '(== a (< b c))');
      expect(_arbol('a < b + c'), '(< a (+ b c))');
      expect(_arbol('a + b * c'), '(+ a (* b c))');
      expect(_arbol('a * -b'), '(* a (- b))');
      expect(_arbol('-a * b'), '(* (- a) b)');
    });

    test('asociación izquierda', () {
      expect(_arbol('10 - 4 - 3'), '(- (- 10.0 4.0) 3.0)');
      expect(_arbol('100 / 10 / 5'), '(/ (/ 100.0 10.0) 5.0)');
      expect(_arbol('a == b != c'), '(!= (== a b) c)');
      expect(_arbol('a || b || c'), '(|| (|| a b) c)');
    });

    test('unarios anidados', () {
      expect(_arbol('--4'), '(- (- 4.0))');
      expect(_arbol('!!x'), '(! (! x))');
    });

    test('paréntesis cambian la precedencia', () {
      expect(_arbol('(a + b) * c'), '(* (+ a b) c)');
      expect(_arbol('((a))'), 'a');
    });

    test('funciones: sin argumentos, anidadas y con expresiones', () {
      expect(_arbol('foo()'), 'foo[]');
      expect(_arbol('max(a, min(b, 2))'), 'max[a min[b 2.0]]');
      expect(_arbol('si(a > 1, b + 1, -c)'), 'si[(> a 1.0) (+ b 1.0) (- c)]');
    });

    test('literales', () {
      expect(_arbol('30%'), '0.3');
      expect(_arbol('"x y"'), '"x y"');
      expect(_arbol("'a\"b'"), '"a"b"');
      expect(_arbol('verdadero && falso'), '(&& true false)');
    });

    test('existencia y aridad de funciones no se revisan aquí', () {
      expect(_arbol('foo(1)'), 'foo[1.0]');
      expect(_arbol('min(1)'), 'min[1.0]');
    });

    test('posiciones de operadores, funciones y variables', () {
      final b = analizarFormula('ab + f(x)') as NodoBinario;
      expect(b.posicion, 3);
      expect((b.izquierdo as NodoVariable).posicion, 0);
      final f = b.derecho as NodoFuncion;
      expect(f.posicion, 5);
      expect((f.argumentos.single as NodoVariable).posicion, 7);
      expect((analizarFormula('  -x') as NodoUnario).posicion, 2);
    });

    test('la lista de argumentos es inmodificable', () {
      final f = analizarFormula('f(1)') as NodoFuncion;
      expect(
        () => f.argumentos.add(const NodoNumero(1)),
        throwsUnsupportedError,
      );
    });
  });

  group('errores de sintaxis', () {
    test('detalle y posición', () {
      expect(
        _error('1,5 + 2'),
        const ErrorMotor('sintaxis', detalle: ',', posicion: 1),
      );
      expect(
        _error('2 * 3)'),
        const ErrorMotor('sintaxis', detalle: ')', posicion: 5),
      );
      expect(
        _error('1. + 2'),
        const ErrorMotor('sintaxis', detalle: '.', posicion: 1),
      );
      expect(
        _error('12abc'),
        const ErrorMotor('sintaxis', detalle: 'abc', posicion: 2),
      );
      expect(
        _error('3 < 4 < 5'),
        const ErrorMotor('sintaxis', detalle: '<', posicion: 6),
      );
      expect(
        _error('"sin cerrar'),
        const ErrorMotor('sintaxis', detalle: '"', posicion: 0),
      );
    });

    test('texto agotado: detalle nulo y posición en la longitud', () {
      expect(_error('1 +'), const ErrorMotor('sintaxis', posicion: 3));
      expect(_error('2 * (3 + 4'), const ErrorMotor('sintaxis', posicion: 10));
      expect(_error(''), const ErrorMotor('sintaxis', posicion: 0));
      expect(_error('f(1,'), const ErrorMotor('sintaxis', posicion: 4));
    });

    test('coma final en argumentos', () {
      expect(
        _error('min(1, 2,)'),
        const ErrorMotor('sintaxis', detalle: ')', posicion: 9),
      );
    });

    test('el carácter inválido gana sobre un error de sintaxis anterior', () {
      expect(
        _error('1 + + \$'),
        const ErrorMotor('sintaxis', detalle: '\$', posicion: 6),
      );
    });

    test('un par sustituto inválido se reporta completo', () {
      expect(
        _error('\u{1F600}'),
        const ErrorMotor('sintaxis', detalle: '\u{1F600}', posicion: 0),
      );
    });
  });

  group('nombresDe', () {
    test('variables y funciones sin repetir y en orden de aparición', () {
      final n = nombresDe(
        analizarFormula('max(b, a) + -c * f(b, g(d)) + !e + a + max(1, 2)'),
      );
      expect(n.variables.keys.toList(), ['b', 'a', 'c', 'd', 'e']);
      expect(n.funciones.keys.toList(), ['max', 'f', 'g']);
    });

    test('cada nombre trae la posición de su primera aparición', () {
      final n = nombresDe(
        analizarFormula('max(b, a) + -c * f(b, g(d)) + !e + a + max(1, 2)'),
      );
      expect(n.variables, {'b': 4, 'a': 7, 'c': 13, 'd': 24, 'e': 31});
      expect(n.funciones, {'max': 0, 'f': 17, 'g': 22});
    });

    test('verdadero y falso no son variables; literales no aportan', () {
      final n = nombresDe(analizarFormula('verdadero && "x" && 3'));
      expect(n.variables, isEmpty);
      expect(n.funciones, isEmpty);
    });

    test('los mapas son inmodificables', () {
      final n = nombresDe(analizarFormula('a + f(1)'));
      expect(() => n.variables['z'] = 0, throwsUnsupportedError);
      expect(() => n.funciones['z'] = 0, throwsUnsupportedError);
    });
  });
}
