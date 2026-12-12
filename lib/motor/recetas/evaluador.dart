/// Evaluador del lenguaje de fórmulas (`docs/MOTOR_RECETAS.md` §2.3 a §2.5).
library;

import 'dart:math' as math;

import '../error_motor.dart';
import '../numeros.dart';
import 'sintaxis.dart';

/// Dato de un artículo que una fórmula puede consultar.
enum DatoArticulo { kg, metros, tramos, m2, hojas, cantidad, precio }

/// Lo que una fórmula puede consultar. Los valores son `double`, `bool` o
/// `String`.
abstract interface class ContextoFormula {
  /// Lanza `variable_desconocida` si el nombre no existe.
  Object variable(String nombre);

  /// Dato de un artículo (kg, m, m², pesos, según [dato]). Lanza
  /// `articulo_desconocido` si la clave no existe.
  double articulo(String clave, DatoArticulo dato);
}

/// Las 17 funciones de §2.4, en ese orden.
const Set<String> funcionesFormula = {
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
};

/// 2^53: desde aquí un `double` ya es entero.
const double _limiteEntero = 9007199254740992.0;

/// Evalúa [nodo] contra [contexto]; devuelve `double`, `bool` o `String`.
Object evaluarFormula(Nodo nodo, ContextoFormula contexto) =>
    _Evaluador(contexto).evaluar(nodo);

double _techo(double x) => x.abs() >= _limiteEntero ? x : techo(x).toDouble();

double _piso(double x) => x.abs() >= _limiteEntero ? x : piso(x).toDouble();

class _Evaluador {
  _Evaluador(this._contexto);

  final ContextoFormula _contexto;

  Never _fallar(String codigo, int? posicion, [String? detalle]) =>
      throw ErrorMotor(codigo, detalle: detalle, posicion: posicion);

  double _finito(double v, int? posicion, [String? detalle]) =>
      v.isFinite ? v : _fallar('no_finito', posicion, detalle);

  double _num(Object v, int posicion, String detalle) =>
      v is double ? v : _fallar('tipo', posicion, detalle);

  bool _bool(Object v, int posicion, String detalle) =>
      v is bool ? v : _fallar('tipo', posicion, detalle);

  /// Ejecuta una consulta al contexto y le agrega la posición del nodo.
  T _consulta<T>(T Function() f, int posicion) {
    try {
      return f();
    } on ErrorMotor catch (e) {
      if (e.posicion != null) rethrow;
      throw ErrorMotor(e.codigo, detalle: e.detalle, posicion: posicion);
    }
  }

  Object evaluar(Nodo nodo) {
    switch (nodo) {
      case NodoNumero():
        // El literal no trae posición: un literal desbordado va sin ella.
        return _finito(nodo.valor, null);
      case NodoCadena():
        return nodo.valor;
      case NodoBooleano():
        return nodo.valor;
      case NodoVariable():
        final v = _consulta(
          () => _contexto.variable(nodo.nombre),
          nodo.posicion,
        );
        return switch (v) {
          num() => _finito(v.toDouble(), nodo.posicion, nodo.nombre),
          bool() => v,
          String() => v,
          _ => _fallar('tipo', nodo.posicion, nodo.nombre),
        };
      case NodoUnario():
        final v = evaluar(nodo.operando);
        return nodo.operador == '-'
            ? -_num(v, nodo.posicion, '-')
            : !_bool(v, nodo.posicion, '!');
      case NodoBinario():
        return _binario(nodo);
      case NodoFuncion():
        return _funcion(nodo);
    }
  }

  Object _binario(NodoBinario n) {
    final op = n.operador;
    final pos = n.posicion;
    if (op == '&&') {
      return _bool(evaluar(n.izquierdo), pos, op) &&
          _bool(evaluar(n.derecho), pos, op);
    }
    if (op == '||') {
      return _bool(evaluar(n.izquierdo), pos, op) ||
          _bool(evaluar(n.derecho), pos, op);
    }
    final a = evaluar(n.izquierdo);
    final b = evaluar(n.derecho);
    if (op == '==' || op == '!=') {
      final mismo =
          (a is double && b is double) ||
          (a is bool && b is bool) ||
          (a is String && b is String);
      if (!mismo) _fallar('tipo', pos, op);
      return op == '==' ? a == b : a != b;
    }
    final x = _num(a, pos, op);
    final y = _num(b, pos, op);
    switch (op) {
      case '+':
        return _finito(x + y, pos);
      case '-':
        return _finito(x - y, pos);
      case '*':
        return _finito(x * y, pos);
      case '/':
        if (y == 0) _fallar('division_entre_cero', pos);
        return _finito(x / y, pos);
      case '<':
        return x < y;
      case '<=':
        return x <= y;
      case '>':
        return x > y;
      default:
        return x >= y;
    }
  }

  Object _funcion(NodoFuncion n) {
    final nombre = n.nombre;
    final pos = n.posicion;
    final args = n.argumentos;
    if (!funcionesFormula.contains(nombre)) {
      _fallar('funcion_desconocida', pos, nombre);
    }

    void exigir(int minimo, [int? maximo]) {
      if (args.length < minimo || args.length > (maximo ?? minimo)) {
        _fallar('argumentos', pos, nombre);
      }
    }

    double numero(int i) => _num(evaluar(args[i]), pos, nombre);

    switch (nombre) {
      case 'si':
        exigir(3);
        final cond = _bool(evaluar(args[0]), pos, nombre);
        return evaluar(cond ? args[1] : args[2]);
      case 'min':
      case 'max':
        exigir(2, 1 << 30);
        final valores = [for (var i = 0; i < args.length; i++) numero(i)];
        return valores.reduce(nombre == 'min' ? math.min : math.max);
      case 'abs':
        exigir(1);
        return numero(0).abs();
      case 'techo':
        exigir(1);
        return _techo(numero(0));
      case 'piso':
        exigir(1);
        return _piso(numero(0));
      case 'redondear':
        exigir(1, 2);
        final x = numero(0);
        final d = args.length == 2 ? numero(1) : 0.0;
        if (d != d.floorToDouble() || d < 0 || d > 6) {
          _fallar('argumentos', pos, nombre);
        }
        return redondear(x, d.toInt());
      case 'multiplo_arriba':
      case 'multiplo_abajo':
      case 'multiplo_cercano':
        exigir(2);
        final x = numero(0);
        final m = numero(1);
        if (m <= 0) _fallar('argumentos', pos, nombre);
        final r = switch (nombre) {
          'multiplo_arriba' => _techo(_finito(x / m, pos)),
          'multiplo_abajo' => _piso(_finito(x / m, pos)),
          _ => _piso(_finito(_finito(x / m, pos) + 0.5, pos)),
        };
        return _finito(r * m, pos);
      default: // art_*
        exigir(1);
        final clave = evaluar(args[0]);
        if (clave is! String) _fallar('tipo', pos, nombre);
        final dato = DatoArticulo.values.byName(nombre.substring(4));
        return _finito(
          _consulta(() => _contexto.articulo(clave, dato), pos),
          pos,
        );
    }
  }
}
