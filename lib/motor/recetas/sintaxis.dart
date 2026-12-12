/// Sintaxis del lenguaje de fórmulas (`docs/MOTOR_RECETAS.md` §2.2).
library;

import '../error_motor.dart';
import 'lexico.dart';

/// Nodo del árbol de una fórmula.
sealed class Nodo {
  const Nodo();
}

final class NodoNumero extends Nodo {
  const NodoNumero(this.valor);
  final double valor;
}

final class NodoCadena extends Nodo {
  const NodoCadena(this.valor);

  /// Sin comillas.
  final String valor;
}

final class NodoBooleano extends Nodo {
  const NodoBooleano(this.valor);
  final bool valor;
}

final class NodoVariable extends Nodo {
  const NodoVariable(this.nombre, this.posicion);
  final String nombre;
  final int posicion;
}

final class NodoUnario extends Nodo {
  const NodoUnario(this.operador, this.operando, this.posicion);
  final String operador;
  final Nodo operando;

  /// Posición del operador.
  final int posicion;
}

final class NodoBinario extends Nodo {
  const NodoBinario(this.operador, this.izquierdo, this.derecho, this.posicion);
  final String operador;
  final Nodo izquierdo;
  final Nodo derecho;

  /// Posición del operador.
  final int posicion;
}

final class NodoFuncion extends Nodo {
  NodoFuncion(this.nombre, List<Nodo> argumentos, this.posicion)
    : argumentos = List.unmodifiable(argumentos);
  final String nombre;
  final List<Nodo> argumentos;

  /// Posición del nombre.
  final int posicion;
}

/// Convierte la fórmula en un árbol; lanza `ErrorMotor('sintaxis')`.
Nodo analizarFormula(String formula) {
  final analizador = _Analizador(separarComponentes(formula));
  final nodo = analizador.expresion();
  if (analizador.actual.tipo != TipoComponente.fin) analizador.fallar();
  return nodo;
}

class _Analizador {
  _Analizador(this._componentes);

  final List<Componente> _componentes;
  int _i = 0;

  Componente get actual => _componentes[_i];

  bool _es(Set<String> operadores) =>
      actual.tipo == TipoComponente.operador &&
      operadores.contains(actual.texto);

  Never fallar() {
    final c = actual;
    throw ErrorMotor(
      'sintaxis',
      detalle: c.tipo == TipoComponente.fin ? null : c.texto,
      posicion: c.posicion,
    );
  }

  Nodo _binaria(Nodo Function() siguiente, Set<String> operadores) {
    var nodo = siguiente();
    while (_es(operadores)) {
      final op = _componentes[_i++];
      nodo = NodoBinario(op.texto, nodo, siguiente(), op.posicion);
    }
    return nodo;
  }

  Nodo expresion() => _binaria(_y, const {'||'});
  Nodo _y() => _binaria(_igual, const {'&&'});
  Nodo _igual() => _binaria(_comparacion, const {'==', '!='});

  Nodo _comparacion() {
    const ops = {'<', '<=', '>', '>='};
    var nodo = _suma();
    if (_es(ops)) {
      final op = _componentes[_i++];
      nodo = NodoBinario(op.texto, nodo, _suma(), op.posicion);
      if (_es(ops)) fallar();
    }
    return nodo;
  }

  Nodo _suma() => _binaria(_producto, const {'+', '-'});
  Nodo _producto() => _binaria(_unario, const {'*', '/'});

  Nodo _unario() {
    if (_es(const {'-', '!'})) {
      final op = _componentes[_i++];
      return NodoUnario(op.texto, _unario(), op.posicion);
    }
    return _primario();
  }

  Nodo _primario() {
    final c = actual;
    switch (c.tipo) {
      case TipoComponente.numero:
        _i++;
        return NodoNumero(c.numero!);
      case TipoComponente.cadena:
        _i++;
        return NodoCadena(c.texto.substring(1, c.texto.length - 1));
      case TipoComponente.identificador:
        _i++;
        if (c.texto == 'verdadero') return const NodoBooleano(true);
        if (c.texto == 'falso') return const NodoBooleano(false);
        if (_es(const {'('})) {
          _i++;
          final argumentos = <Nodo>[];
          if (!_es(const {')'})) {
            argumentos.add(expresion());
            while (_es(const {','})) {
              _i++;
              argumentos.add(expresion());
            }
          }
          if (!_es(const {')'})) fallar();
          _i++;
          return NodoFuncion(c.texto, argumentos, c.posicion);
        }
        return NodoVariable(c.texto, c.posicion);
      case TipoComponente.operador when c.texto == '(':
        _i++;
        final nodo = expresion();
        if (!_es(const {')'})) fallar();
        _i++;
        return nodo;
      default:
        fallar();
    }
  }
}

/// Nombres que usa una fórmula, cada uno con la posición de su primera
/// aparición, en orden de aparición.
class NombresFormula {
  NombresFormula(Map<String, int> variables, Map<String, int> funciones)
    : variables = Map.unmodifiable(variables),
      funciones = Map.unmodifiable(funciones);

  /// Nombre de variable → posición de su primera aparición.
  final Map<String, int> variables;

  /// Nombre de función → posición de su primera aparición.
  final Map<String, int> funciones;
}

NombresFormula nombresDe(Nodo nodo) {
  final variables = <String, int>{};
  final funciones = <String, int>{};
  void recorrer(Nodo n) {
    switch (n) {
      case NodoVariable():
        variables.putIfAbsent(n.nombre, () => n.posicion);
      case NodoFuncion():
        funciones.putIfAbsent(n.nombre, () => n.posicion);
        n.argumentos.forEach(recorrer);
      case NodoUnario():
        recorrer(n.operando);
      case NodoBinario():
        recorrer(n.izquierdo);
        recorrer(n.derecho);
      case NodoNumero() || NodoCadena() || NodoBooleano():
        break;
    }
  }

  recorrer(nodo);
  return NombresFormula(variables, funciones);
}
