/// Una fórmula escrita como se lee en voz alta, y la misma con sus valores.
/// Funciones puras: sin Flutter y sin consultar nada.
library;

import '../../motor/error_motor.dart';
import '../../motor/recetas/lexico.dart';

const Map<String, String> _operadores = {
  '*': '×',
  '/': '÷',
  '&&': 'y',
  '||': 'o',
  '==': 'es',
  '!=': 'no es',
  '<=': '≤',
  '>=': '≥',
  '!': 'no',
};

const Map<String, String> _palabras = {'verdadero': 'sí', 'falso': 'no'};

/// La fórmula con cada nombre cambiado por su etiqueta en [nombres] (también
/// el contenido de una cadena, como el tipo de trabajo). Lo que no está en
/// [nombres] se deja tal cual. Si el texto no se puede leer, se devuelve igual.
String formulaLegible(String formula, Map<String, String> nombres) =>
    _reescribir(formula, nombres, const {});

/// Como [formulaLegible], pero cada nombre que tenga valor en [valores] se
/// sustituye por él. Las funciones conservan su etiqueta.
String formulaConValores(
  String formula,
  Map<String, String> valores,
  Map<String, String> nombres,
) => _reescribir(formula, nombres, valores);

String _reescribir(
  String formula,
  Map<String, String> nombres,
  Map<String, String> valores,
) {
  final List<Componente> piezas;
  try {
    piezas = separarComponentes(formula);
  } on ErrorMotor {
    return formula;
  }
  final b = StringBuffer();
  Componente? previo;
  var previoEsLlamada = false;
  var pegarSiguiente = false;
  for (var i = 0; i < piezas.length - 1; i++) {
    final c = piezas[i];
    final esOperador = c.tipo == TipoComponente.operador;
    final esLlamada =
        c.tipo == TipoComponente.identificador && piezas[i + 1].texto == '(';
    final texto = switch (c.tipo) {
      TipoComponente.numero => c.texto,
      TipoComponente.cadena => _cadena(c.texto, nombres),
      TipoComponente.identificador =>
        (esLlamada ? null : valores[c.texto]) ??
            nombres[c.texto] ??
            _palabras[c.texto] ??
            c.texto,
      _ => _operadores[c.texto] ?? c.texto,
    };
    final pegado =
        previo == null ||
        pegarSiguiente ||
        (esOperador && (c.texto == ')' || c.texto == ',')) ||
        (esOperador && c.texto == '(' && previoEsLlamada);
    if (!pegado) b.write(' ');
    b.write(texto);
    // Un signo menos al inicio o tras un operador se pega a lo que sigue.
    final unario =
        esOperador &&
        c.texto == '-' &&
        (previo == null ||
            (previo.tipo == TipoComponente.operador && previo.texto != ')'));
    pegarSiguiente = unario || (esOperador && c.texto == '(');
    previoEsLlamada = esLlamada;
    previo = c;
  }
  return b.toString();
}

String _cadena(String conComillas, Map<String, String> nombres) {
  final nombre = nombres[conComillas.substring(1, conComillas.length - 1)];
  return nombre == null ? conComillas : '“$nombre”';
}
