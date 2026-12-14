/// Editor simple de formas de cobrar (`docs/MOTOR_RECETAS.md` §12): convierte
/// una descripción sencilla en un concepto de receta y reconoce cuándo un
/// concepto existente se puede mostrar así. Lo que no se reconoce se edita en
/// el editor avanzado; nunca se simplifica perdiendo algo.
library;

import 'package:collection/collection.dart';

import '../error_motor.dart';
import 'lexico.dart';
import 'nombres.dart';
import 'receta.dart';
import 'sintaxis.dart';

const ListEquality<Object?> _listas = ListEquality<Object?>();

/// Qué se cobra en un término.
enum BaseSimple {
  fija('fija', Categoria.extra, false),
  area('area', Categoria.global, false),
  largo('largo', Categoria.global, false),
  peso('peso', Categoria.global, false),
  hojas('hojas', Categoria.global, false),
  pintura('pintura', Categoria.material, false),
  uniones('uniones', Categoria.manoObra, false),
  cortes('cortes', Categoria.manoObra, false),
  material('material', Categoria.material, false),
  herrajes('herrajes', Categoria.material, false),
  dato('dato', Categoria.extra, false),
  sobreMaterial('sobre_material', Categoria.manoObra, true),
  sobreCosto('sobre_costo', Categoria.utilidad, true),
  descuento('descuento', Categoria.descuento, true),
  impuesto('impuesto', Categoria.impuesto, true);

  const BaseSimple(this.clave, this.categoriaSugerida, this.esPorcentaje);

  /// Texto estable de la base.
  final String clave;
  final Categoria categoriaSugerida;

  /// Si su valor se lee como porcentaje (`sobre_costo`, `descuento`…).
  final bool esPorcentaje;
}

/// Cantidad del trabajo (o agregado) que multiplica cada base.
const Map<BaseSimple, String> _variableDe = {
  BaseSimple.area: 'area_m2',
  BaseSimple.largo: 'largo_m',
  BaseSimple.peso: 'kg_acero',
  BaseSimple.hojas: 'num_hojas',
  BaseSimple.pintura: 'm2_pintura',
  BaseSimple.uniones: 'uniones',
  BaseSimple.cortes: 'cortes',
  BaseSimple.material: 'costo_material_compra',
  BaseSimple.herrajes: 'costo_herrajes',
  BaseSimple.sobreMaterial: 'total_material',
  BaseSimple.sobreCosto: 'costo_directo',
  BaseSimple.impuesto: 'base_impuesto',
};

final Map<String, BaseSimple> _baseDeVariable = {
  for (final e in _variableDe.entries) e.value: e.key,
};

/// Valor de un término.
sealed class ValorSimple {
  const ValorSimple();
}

/// Un número finito y mayor o igual que cero.
final class NumeroSimple extends ValorSimple {
  const NumeroSimple(this.valor);
  final double valor;

  @override
  bool operator ==(Object other) =>
      other is NumeroSimple && other.valor == valor;

  @override
  int get hashCode => Object.hash('numero', valor);
}

/// `30` se escribe `30%` y vale 0.30.
final class PorcentajeSimple extends ValorSimple {
  const PorcentajeSimple(this.porcentaje);
  final double porcentaje;

  @override
  bool operator ==(Object other) =>
      other is PorcentajeSimple && other.porcentaje == porcentaje;

  @override
  int get hashCode => Object.hash('porcentaje', porcentaje);
}

/// Un parámetro numérico del usuario, por su clave.
final class TarifaSimple extends ValorSimple {
  const TarifaSimple(this.clave);
  final String clave;

  @override
  bool operator ==(Object other) =>
      other is TarifaSimple && other.clave == clave;

  @override
  int get hashCode => Object.hash('tarifa', clave);
}

/// `(1 + extra)`; [extra] es un porcentaje o una tarifa.
final class MasPorcentaje extends ValorSimple {
  const MasPorcentaje(this.extra);
  final ValorSimple extra;

  @override
  bool operator ==(Object other) =>
      other is MasPorcentaje && other.extra == extra;

  @override
  int get hashCode => Object.hash('mas', extra);
}

/// Un valor distinto por tipo de trabajo; [otro] vale para los demás tipos.
final class PorTipo extends ValorSimple {
  PorTipo({required Map<String, ValorSimple> casos, required this.otro})
    : casos = Map.unmodifiable(casos);

  /// Tipo de trabajo → valor, en el orden en que se prueban.
  final Map<String, ValorSimple> casos;
  final ValorSimple otro;

  @override
  bool operator ==(Object other) =>
      other is PorTipo &&
      other.otro == otro &&
      _listas.equals(
        other.casos.entries.map((e) => (e.key, e.value)).toList(),
        casos.entries.map((e) => (e.key, e.value)).toList(),
      );

  @override
  int get hashCode => Object.hash(
    'por_tipo',
    otro,
    _listas.hash(casos.entries.map((e) => (e.key, e.value)).toList()),
  );
}

/// Una base por un valor.
class TerminoSimple {
  const TerminoSimple({required this.base, required this.valor, this.dato});

  final BaseSimple base;
  final ValorSimple valor;

  /// Campo numérico del trabajo; solo en la base `dato`.
  final String? dato;

  @override
  bool operator ==(Object other) =>
      other is TerminoSimple &&
      other.base == base &&
      other.valor == valor &&
      other.dato == dato;

  @override
  int get hashCode => Object.hash(base, valor, dato);
}

/// Cuándo aplica la línea.
sealed class CondicionSimple {
  const CondicionSimple();
}

final class Siempre extends CondicionSimple {
  const Siempre();

  @override
  bool operator ==(Object other) => other is Siempre;

  @override
  int get hashCode => 0;
}

/// Un dato o tarifa de sí o no está activo.
final class SiActivo extends CondicionSimple {
  const SiActivo(this.nombre);
  final String nombre;

  @override
  bool operator ==(Object other) => other is SiActivo && other.nombre == nombre;

  @override
  int get hashCode => Object.hash('activo', nombre);
}

/// Una tarifa es mayor que cero.
final class SiMayorQueCero extends CondicionSimple {
  const SiMayorQueCero(this.nombre);
  final String nombre;

  @override
  bool operator ==(Object other) =>
      other is SiMayorQueCero && other.nombre == nombre;

  @override
  int get hashCode => Object.hash('mayor_que_cero', nombre);
}

/// Una línea del presupuesto descrita sin fórmulas.
class LineaSimple {
  LineaSimple({
    required this.nombre,
    required this.categoria,
    required List<TerminoSimple> terminos,
    this.condicion = const Siempre(),
    this.visibleCliente = true,
  }) : terminos = List.unmodifiable(terminos);

  final String nombre;
  final Categoria categoria;

  /// Se suman, en este orden.
  final List<TerminoSimple> terminos;
  final CondicionSimple condicion;
  final bool visibleCliente;

  @override
  bool operator ==(Object other) =>
      other is LineaSimple &&
      other.nombre == nombre &&
      other.categoria == categoria &&
      _listas.equals(other.terminos, terminos) &&
      other.condicion == condicion &&
      other.visibleCliente == visibleCliente;

  @override
  int get hashCode => Object.hash(
    nombre,
    categoria,
    _listas.hash(terminos),
    condicion,
    visibleCliente,
  );
}

/// Qué impide usar una línea. No son `ErrorMotor`: la interfaz los traduce.
enum ProblemaLinea {
  sinNombre,
  sinTerminos,
  valorNegativo,
  valorNoFinito,
  porcentajeFueraDeRango,
  baseNoVaConOtras,
  categoriaNoPermitida,
  faltaDato,
  valorNoPermitido,
}

/// Mayor porcentaje aceptado (10 000 %); el descuento no pasa de 100 %.
const double _porcentajeMaximo = 10000;

// --- escritura --------------------------------------------------------------

/// Número sin `.0` de sobra, sin notación científica y sin perder precisión.
String _numero(double v) {
  if (v == 0) return '0';
  var s = v.toString();
  if (!s.contains('e')) {
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
  final signo = s.startsWith('-') ? '-' : '';
  if (signo.isNotEmpty) s = s.substring(1);
  final partes = s.split('e');
  final exponente = int.parse(partes[1]);
  final mantisa = partes[0];
  final punto = mantisa.indexOf('.');
  final digitos = mantisa.replaceAll('.', '');
  final posicion = (punto < 0 ? mantisa.length : punto) + exponente;
  String texto;
  if (posicion <= 0) {
    texto = '0.${'0' * -posicion}$digitos';
  } else if (posicion >= digitos.length) {
    texto = digitos + '0' * (posicion - digitos.length);
  } else {
    texto = '${digitos.substring(0, posicion)}.${digitos.substring(posicion)}';
  }
  return '$signo$texto';
}

String _cadena(String s) => s.contains('"') ? "'$s'" : '"$s"';

String _valor(ValorSimple v) => switch (v) {
  NumeroSimple() => _numero(v.valor),
  PorcentajeSimple() => '${_numero(v.porcentaje)}%',
  TarifaSimple() => v.clave,
  MasPorcentaje() => '(1 + ${_valor(v.extra)})',
  PorTipo() => _porTipo(v.casos.entries.toList(), v.otro),
};

String _porTipo(List<MapEntry<String, ValorSimple>> casos, ValorSimple otro) {
  if (casos.isEmpty) return _valor(otro);
  final c = casos.first;
  final resto = _porTipo(casos.sublist(1), otro);
  return 'si(tipo == ${_cadena(c.key)}, ${_valor(c.value)}, $resto)';
}

String _termino(TerminoSimple t) {
  final v = _valor(t.valor);
  switch (t.base) {
    case BaseSimple.fija:
      return v;
    case BaseSimple.descuento:
      return '-subtotal * $v';
    case BaseSimple.material || BaseSimple.herrajes
        when t.valor == const NumeroSimple(1):
      return _variableDe[t.base]!;
    case BaseSimple.dato:
      return '${t.dato ?? ''} * $v';
    default:
      return '${_variableDe[t.base]} * $v';
  }
}

/// Fórmula de la línea: sus términos sumados, en orden.
String formulaDeLinea(LineaSimple l) => l.terminos.map(_termino).join(' + ');

/// Condición en texto; `null` si la línea siempre aplica.
String? condicionDeLinea(LineaSimple l) => switch (l.condicion) {
  Siempre() => null,
  SiActivo(:final nombre) => nombre,
  SiMayorQueCero(:final nombre) => '$nombre > 0',
};

/// Concepto de receta de [l] con la [clave] dada.
Concepto conceptoDeLinea(LineaSimple l, {required String clave}) => Concepto(
  clave: clave,
  nombre: l.nombre,
  categoria: l.categoria.clave,
  formula: formulaDeLinea(l),
  condicion: condicionDeLinea(l),
  visibleCliente: l.visibleCliente,
);

// --- revisión ---------------------------------------------------------------

bool _nombreUsable(String? n) =>
    n != null && esClaveValida(n) && !esNombreReservado(n);

bool _categoriaPermitida(BaseSimple b, Categoria c) => switch (b) {
  BaseSimple.descuento => c == Categoria.descuento,
  BaseSimple.impuesto => c == Categoria.impuesto,
  BaseSimple.sobreCosto => c == Categoria.utilidad,
  // `total_material` dentro de una línea de material sería un ciclo.
  BaseSimple.sobreMaterial => c != Categoria.material,
  _ => true,
};

/// Qué impide usar [l]; vacía si está bien. Cada problema sale una vez.
List<ProblemaLinea> revisarLinea(LineaSimple l) {
  final p = <ProblemaLinea>{};
  if (l.nombre.trim().isEmpty) p.add(ProblemaLinea.sinNombre);
  if (l.terminos.isEmpty) p.add(ProblemaLinea.sinTerminos);

  void numero(double v, {double? maximo}) {
    if (!v.isFinite) {
      p.add(ProblemaLinea.valorNoFinito);
    } else if (v < 0) {
      p.add(ProblemaLinea.valorNegativo);
    } else if (maximo != null && v > maximo) {
      p.add(ProblemaLinea.porcentajeFueraDeRango);
    }
  }

  void simple(ValorSimple v, BaseSimple base, {required bool enMas}) {
    switch (v) {
      case NumeroSimple():
        if (enMas) {
          p.add(ProblemaLinea.valorNoPermitido);
        } else {
          numero(v.valor);
        }
      case PorcentajeSimple():
        numero(
          v.porcentaje,
          maximo: base == BaseSimple.descuento ? 100 : _porcentajeMaximo,
        );
      case TarifaSimple():
        if (!_nombreUsable(v.clave)) p.add(ProblemaLinea.valorNoPermitido);
      case MasPorcentaje():
        if (enMas || base == BaseSimple.fija) {
          p.add(ProblemaLinea.valorNoPermitido);
        } else {
          simple(v.extra, base, enMas: true);
        }
      case PorTipo():
        p.add(ProblemaLinea.valorNoPermitido);
    }
  }

  for (final t in l.terminos) {
    final v = t.valor;
    if (v is PorTipo) {
      final malo =
          v.casos.isEmpty ||
          v.casos.keys.any((k) => k.contains('"') && k.contains("'"));
      if (malo) p.add(ProblemaLinea.valorNoPermitido);
      for (final c in [...v.casos.values, v.otro]) {
        if (c is PorTipo) {
          p.add(ProblemaLinea.valorNoPermitido);
        } else {
          simple(c, t.base, enMas: false);
        }
      }
    } else {
      simple(v, t.base, enMas: false);
    }
    if (t.base == BaseSimple.dato && !_nombreUsable(t.dato)) {
      p.add(ProblemaLinea.faltaDato);
    }
  }

  final solas = l.terminos.any(
    (t) => t.base == BaseSimple.descuento || t.base == BaseSimple.impuesto,
  );
  if (solas && l.terminos.length > 1) p.add(ProblemaLinea.baseNoVaConOtras);
  if (l.terminos.any((t) => !_categoriaPermitida(t.base, l.categoria))) {
    p.add(ProblemaLinea.categoriaNoPermitida);
  }
  final condicion = l.condicion;
  final nombreCondicion = switch (condicion) {
    Siempre() => null,
    SiActivo(:final nombre) => nombre,
    SiMayorQueCero(:final nombre) => nombre,
  };
  if (condicion is! Siempre && !_nombreUsable(nombreCondicion)) {
    p.add(ProblemaLinea.valorNoPermitido);
  }
  return [
    for (final x in ProblemaLinea.values)
      if (p.contains(x)) x,
  ];
}

// --- lectura ----------------------------------------------------------------

/// Número del texto: si llevaba `%` y el valor crudo (30 en `30%`).
typedef _InfoNumero = ({bool porcentaje, double crudo});

class _Lector {
  _Lector(this.datos, this.siNo, this.tarifas);

  final Set<String> datos;
  final Set<String> siNo;
  final Set<String> tarifas;
  final Map<Nodo, _InfoNumero> _numeros = Map.identity();

  /// Asocia cada número del árbol con su componente. El árbol conserva el
  /// orden del texto, así que el recorrido coincide con los componentes.
  bool preparar(Nodo arbol, String texto) {
    final comps = [
      for (final c in separarComponentes(texto))
        if (c.tipo == TipoComponente.numero) c,
    ];
    var i = 0;
    var bien = true;
    void recorrer(Nodo n) {
      switch (n) {
        case NodoNumero():
          if (i >= comps.length) {
            bien = false;
            return;
          }
          final t = comps[i++].texto;
          final pct = t.endsWith('%');
          _numeros[n] = (
            porcentaje: pct,
            crudo: double.parse(pct ? t.substring(0, t.length - 1) : t),
          );
        case NodoUnario():
          recorrer(n.operando);
        case NodoBinario():
          recorrer(n.izquierdo);
          recorrer(n.derecho);
        case NodoFuncion():
          n.argumentos.forEach(recorrer);
        case NodoCadena() || NodoBooleano() || NodoVariable():
          break;
      }
    }

    recorrer(arbol);
    return bien && i == comps.length;
  }

  ValorSimple? valor(Nodo n, {bool mas = true, bool tipo = true}) {
    switch (n) {
      case NodoNumero():
        final info = _numeros[n]!;
        if (!n.valor.isFinite) return null;
        return info.porcentaje
            ? PorcentajeSimple(info.crudo)
            : NumeroSimple(n.valor);
      case NodoVariable():
        return tarifas.contains(n.nombre) ? TarifaSimple(n.nombre) : null;
      case NodoBinario() when mas && n.operador == '+':
        final uno = n.izquierdo;
        if (uno is! NodoNumero || _numeros[uno]!.porcentaje || uno.valor != 1) {
          return null;
        }
        final extra = valor(n.derecho, mas: false, tipo: false);
        return extra is PorcentajeSimple || extra is TarifaSimple
            ? MasPorcentaje(extra!)
            : null;
      case NodoFuncion() when tipo && n.nombre == 'si':
        return _porTipo(n);
      default:
        return null;
    }
  }

  ValorSimple? _porTipo(NodoFuncion inicio) {
    final casos = <String, ValorSimple>{};
    Nodo actual = inicio;
    while (true) {
      if (actual is! NodoFuncion ||
          actual.nombre != 'si' ||
          actual.argumentos.length != 3) {
        return null;
      }
      final c = actual.argumentos[0];
      if (c is! NodoBinario ||
          c.operador != '==' ||
          c.izquierdo is! NodoVariable ||
          (c.izquierdo as NodoVariable).nombre != 'tipo' ||
          c.derecho is! NodoCadena) {
        return null;
      }
      final clave = (c.derecho as NodoCadena).valor;
      final v = valor(actual.argumentos[1], tipo: false);
      if (v == null || casos.containsKey(clave)) return null;
      casos[clave] = v;
      final siguiente = actual.argumentos[2];
      if (siguiente is NodoFuncion && siguiente.nombre == 'si') {
        actual = siguiente;
        continue;
      }
      final otro = valor(siguiente, tipo: false);
      return otro == null ? null : PorTipo(casos: casos, otro: otro);
    }
  }

  TerminoSimple? termino(Nodo n) {
    if (n is NodoVariable) {
      if (n.nombre == 'costo_material_compra') {
        return const TerminoSimple(
          base: BaseSimple.material,
          valor: NumeroSimple(1),
        );
      }
      if (n.nombre == 'costo_herrajes') {
        return const TerminoSimple(
          base: BaseSimple.herrajes,
          valor: NumeroSimple(1),
        );
      }
    }
    if (n is NodoBinario && n.operador == '*') {
      final izq = n.izquierdo;
      if (izq is! NodoVariable) return null;
      var base = _baseDeVariable[izq.nombre];
      String? dato;
      if (base == null && datos.contains(izq.nombre)) {
        base = BaseSimple.dato;
        dato = izq.nombre;
      }
      if (base == null) return null;
      final v = valor(n.derecho);
      return v == null ? null : TerminoSimple(base: base, valor: v, dato: dato);
    }
    final v = valor(n, mas: false);
    return v == null ? null : TerminoSimple(base: BaseSimple.fija, valor: v);
  }

  List<TerminoSimple>? terminos(Nodo arbol) {
    // `-subtotal * V` es el descuento: un solo término.
    if (arbol is NodoBinario && arbol.operador == '*') {
      final izq = arbol.izquierdo;
      if (izq is NodoUnario &&
          izq.operador == '-' &&
          izq.operando is NodoVariable &&
          (izq.operando as NodoVariable).nombre == 'subtotal') {
        final v = valor(arbol.derecho);
        return v == null
            ? null
            : [TerminoSimple(base: BaseSimple.descuento, valor: v)];
      }
    }
    final nodos = <Nodo>[];
    var actual = arbol;
    while (actual is NodoBinario && actual.operador == '+') {
      nodos.add(actual.derecho);
      actual = actual.izquierdo;
    }
    nodos.add(actual);
    final salida = <TerminoSimple>[];
    for (final n in nodos.reversed) {
      final t = termino(n);
      if (t == null) return null;
      salida.add(t);
    }
    return salida;
  }

  CondicionSimple? condicion(String? texto) {
    if (texto == null || texto.trim().isEmpty) return const Siempre();
    final Nodo arbol;
    try {
      arbol = analizarFormula(texto);
      if (!preparar(arbol, texto)) return null;
    } on ErrorMotor {
      return null;
    }
    if (arbol is NodoVariable && siNo.contains(arbol.nombre)) {
      return SiActivo(arbol.nombre);
    }
    if (arbol is NodoBinario &&
        arbol.operador == '>' &&
        arbol.izquierdo is NodoVariable &&
        tarifas.contains((arbol.izquierdo as NodoVariable).nombre)) {
      final cero = arbol.derecho;
      if (cero is NodoNumero &&
          cero.valor == 0 &&
          !_numeros[cero]!.porcentaje) {
        return SiMayorQueCero((arbol.izquierdo as NodoVariable).nombre);
      }
    }
    return null;
  }
}

/// La línea simple equivalente a [c], o `null` si no tiene forma simple.
/// [datosNumericos]: campos del trabajo de tipo número; [nombresSiNo]: campos
/// y tarifas booleanos; [tarifas]: tarifas numéricas.
LineaSimple? lineaSimpleDe(
  Concepto c, {
  required Set<String> datosNumericos,
  required Set<String> nombresSiNo,
  required Set<String> tarifas,
}) {
  final categoria = Categoria.porClave(c.categoria);
  if (categoria == null) return null;
  final lector = _Lector(datosNumericos, nombresSiNo, tarifas);
  final List<TerminoSimple>? terminos;
  try {
    final arbol = analizarFormula(c.formula);
    if (!lector.preparar(arbol, c.formula)) return null;
    terminos = lector.terminos(arbol);
  } on ErrorMotor {
    return null;
  }
  if (terminos == null) return null;
  final condicion = lector.condicion(c.condicion);
  if (condicion == null) return null;
  final linea = LineaSimple(
    nombre: c.nombre,
    categoria: categoria,
    terminos: terminos,
    condicion: condicion,
    visibleCliente: c.visibleCliente,
  );
  // El nombre vacío no impide mostrarla: el usuario lo completa.
  final problemas = revisarLinea(linea)
      .where((p) => p != ProblemaLinea.sinNombre);
  return problemas.isEmpty ? linea : null;
}
