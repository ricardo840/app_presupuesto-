/// Léxico del lenguaje de fórmulas (`docs/MOTOR_RECETAS.md` §2.1).
library;

import '../error_motor.dart';

/// Clase de un componente léxico.
enum TipoComponente { numero, cadena, identificador, operador, fin }

/// Pieza del texto de una fórmula, con su posición.
class Componente {
  const Componente(this.tipo, this.texto, this.posicion, [this.numero]);

  final TipoComponente tipo;

  /// Texto tal como está escrito (con comillas, con `%`); vacío en `fin`.
  final String texto;

  /// Índice desde 0, en unidades de `String`.
  final int posicion;

  /// Valor, solo en `numero`; `30%` ya vale 0.30 (adimensional).
  final double? numero;

  @override
  String toString() => 'Componente($tipo, "$texto", $posicion)';
}

const _operadoresDos = {'<=', '>=', '==', '!=', '&&', '||'};
const _operadoresUno = '+-*/(),<>!';

bool _digito(int c) => c >= 0x30 && c <= 0x39;
bool _letra(int c) =>
    (c >= 0x61 && c <= 0x7a) || (c >= 0x41 && c <= 0x5a) || c == 0x5f;

/// Separa la fórmula en componentes; siempre termina con un `fin` en
/// `posicion == formula.length`. Un carácter inválido lanza `sintaxis`.
List<Componente> separarComponentes(String formula) {
  final salida = <Componente>[];
  final n = formula.length;
  var i = 0;
  while (i < n) {
    final c = formula.codeUnitAt(i);
    if (c == 0x20 || c == 0x09 || c == 0x0d || c == 0x0a) {
      i++;
    } else if (_digito(c)) {
      var j = i;
      while (j < n && _digito(formula.codeUnitAt(j))) {
        j++;
      }
      if (j < n && formula[j] == '.') {
        if (j + 1 < n && _digito(formula.codeUnitAt(j + 1))) {
          j++;
          while (j < n && _digito(formula.codeUnitAt(j))) {
            j++;
          }
        } else {
          throw ErrorMotor('sintaxis', detalle: '.', posicion: j);
        }
      }
      var valor = double.parse(formula.substring(i, j));
      if (j < n && formula[j] == '%') {
        valor /= 100;
        j++;
      }
      salida.add(
        Componente(TipoComponente.numero, formula.substring(i, j), i, valor),
      );
      i = j;
    } else if (_letra(c)) {
      var j = i;
      while (j < n &&
          (_letra(formula.codeUnitAt(j)) || _digito(formula.codeUnitAt(j)))) {
        j++;
      }
      salida.add(
        Componente(TipoComponente.identificador, formula.substring(i, j), i),
      );
      i = j;
    } else if (c == 0x22 || c == 0x27) {
      final j = formula.indexOf(formula[i], i + 1);
      if (j < 0) {
        throw ErrorMotor('sintaxis', detalle: formula[i], posicion: i);
      }
      salida.add(
        Componente(TipoComponente.cadena, formula.substring(i, j + 1), i),
      );
      i = j + 1;
    } else if (i + 1 < n &&
        _operadoresDos.contains(formula.substring(i, i + 2))) {
      salida.add(
        Componente(TipoComponente.operador, formula.substring(i, i + 2), i),
      );
      i += 2;
    } else if (_operadoresUno.contains(formula[i])) {
      salida.add(Componente(TipoComponente.operador, formula[i], i));
      i++;
    } else {
      // Carácter inválido; un par sustituto se reporta completo.
      final alto = c >= 0xd800 && c <= 0xdbff;
      final largo = alto && i + 1 < n ? 2 : 1;
      throw ErrorMotor(
        'sintaxis',
        detalle: formula.substring(i, i + largo),
        posicion: i,
      );
    }
  }
  salida.add(Componente(TipoComponente.fin, '', n));
  return salida;
}
