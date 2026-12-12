/// Resultado de evaluar una receta y su JSON (`docs/MOTOR_RECETAS.md` §5).
/// El dinero va en centavos enteros; el valor de una línea `auxiliar` y los
/// del rastro son decimales.
library;

import 'package:collection/collection.dart';

import '../error_motor.dart';
import 'nombres.dart';
import 'receta.dart';

const DeepCollectionEquality _igualdad = DeepCollectionEquality();

/// De dónde salió el valor de una línea.
enum OrigenLinea { formula, fijo, extra }

Never _invalida(String ruta) =>
    throw ErrorMotor('evaluacion_invalida', detalle: ruta);

String _ruta(String base, String campo) =>
    base.isEmpty ? campo : '$base.$campo';

T _campo<T extends Object>(Map<String, Object?> json, String k, String base) {
  final v = json[k];
  if (v is! T) _invalida(_ruta(base, k));
  return v;
}

Map<String, Object?> _mapa(Object? v, String ruta) {
  if (v is! Map) _invalida(ruta);
  final salida = <String, Object?>{};
  for (final e in v.entries) {
    final k = e.key;
    if (k is! String) _invalida(ruta);
    salida[k] = e.value;
  }
  return salida;
}

/// Lo que se consultó al calcular una línea. Los valores son `double`,
/// `bool` o `String`; el dinero va en pesos.
class Rastro {
  Rastro({
    required this.formula,
    this.condicion,
    required Map<String, Object> valores,
  }) : valores = Map.unmodifiable(valores);

  factory Rastro.fromJson(Map<String, Object?> json, String base) {
    final crudos = _mapa(json['valores'], _ruta(base, 'valores'));
    final valores = <String, Object>{};
    for (final e in crudos.entries) {
      final v = e.value;
      if (v is num) {
        valores[e.key] = v.toDouble();
      } else if (v is bool || v is String) {
        valores[e.key] = v!;
      } else {
        _invalida(_ruta(base, 'valores.${e.key}'));
      }
    }
    return Rastro(
      formula: _campo<String>(json, 'formula', base),
      condicion: json['condicion'] == null
          ? null
          : _campo<String>(json, 'condicion', base),
      valores: valores,
    );
  }

  /// Texto de la fórmula.
  final String formula;

  /// Texto de la condición, si la hay.
  final String? condicion;

  /// Nombre consultado → valor, en orden de consulta y sin repetir.
  final Map<String, Object> valores;

  Map<String, Object?> toJson() => {
    'formula': formula,
    'condicion': condicion,
    'valores': valores,
  };

  @override
  bool operator ==(Object other) =>
      other is Rastro &&
      other.formula == formula &&
      other.condicion == condicion &&
      _igualdad.equals(other.valores, valores);

  @override
  int get hashCode => Object.hash(formula, condicion, _igualdad.hash(valores));
}

/// Una línea del presupuesto ya calculada. Trae [centavos] (dinero) o
/// [valorAuxiliar] (categoría `auxiliar`), exactamente uno.
class LineaEvaluada {
  LineaEvaluada({
    required this.clave,
    required this.nombre,
    required this.categoria,
    this.centavos,
    this.valorAuxiliar,
    required this.aplica,
    required this.origen,
    required this.visibleCliente,
    this.rastro,
  }) {
    if ((centavos == null) == (valorAuxiliar == null)) {
      throw ArgumentError('Una línea trae centavos o valor auxiliar, uno solo');
    }
  }

  factory LineaEvaluada.fromJson(Map<String, Object?> json, String base) {
    final nombreCat = _campo<String>(json, 'categoria', base);
    final categoria = Categoria.porClave(nombreCat);
    if (categoria == null) _invalida(_ruta(base, 'categoria'));
    final nombreOrigen = _campo<String>(json, 'origen', base);
    final origen = OrigenLinea.values.where((o) => o.name == nombreOrigen);
    if (origen.isEmpty) _invalida(_ruta(base, 'origen'));
    int? centavos;
    double? auxiliar;
    if (categoria == Categoria.auxiliar) {
      auxiliar = _campo<num>(json, 'valor', base).toDouble();
    } else {
      centavos = _campo<int>(json, 'centavos', base);
    }
    final r = json['rastro'];
    return LineaEvaluada(
      clave: _campo<String>(json, 'clave', base),
      nombre: _campo<String>(json, 'nombre', base),
      categoria: categoria,
      centavos: centavos,
      valorAuxiliar: auxiliar,
      aplica: _campo<bool>(json, 'aplica', base),
      origen: origen.first,
      visibleCliente: _campo<bool>(json, 'visible_cliente', base),
      rastro: r == null
          ? null
          : Rastro.fromJson(
              _mapa(r, _ruta(base, 'rastro')),
              _ruta(base, 'rastro'),
            ),
    );
  }

  final String clave;
  final String nombre;
  final Categoria categoria;

  /// Dinero, en centavos; `null` en una línea auxiliar.
  final int? centavos;

  /// Valor de una línea auxiliar (horas, por ejemplo); `null` si es dinero.
  final double? valorAuxiliar;
  final bool aplica;
  final OrigenLinea origen;
  final bool visibleCliente;

  /// `null` en líneas fijas y extra.
  final Rastro? rastro;

  /// Como lo ve una fórmula: centavos/100 (pesos) o el valor auxiliar.
  double get valor => centavos != null ? centavos! / 100 : valorAuxiliar!;

  Map<String, Object?> toJson() => {
    'clave': clave,
    'nombre': nombre,
    'categoria': categoria.clave,
    if (centavos != null) 'centavos': centavos else 'valor': valorAuxiliar,
    'aplica': aplica,
    'origen': origen.name,
    'visible_cliente': visibleCliente,
    if (rastro != null) 'rastro': rastro!.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is LineaEvaluada &&
      other.clave == clave &&
      other.nombre == nombre &&
      other.categoria == categoria &&
      other.centavos == centavos &&
      other.valorAuxiliar == valorAuxiliar &&
      other.aplica == aplica &&
      other.origen == origen &&
      other.visibleCliente == visibleCliente &&
      other.rastro == rastro;

  @override
  int get hashCode => Object.hash(
    clave,
    nombre,
    categoria,
    centavos,
    valorAuxiliar,
    aplica,
    origen,
    visibleCliente,
    rastro,
  );
}

/// Presupuesto calculado: líneas, agregados y total.
class Evaluacion {
  Evaluacion({
    required List<LineaEvaluada> lineas,
    required Map<String, int> agregados,
    required this.ajusteRedondeo,
    required this.total,
  }) : lineas = List.unmodifiable(lineas),
       agregados = Map.unmodifiable(agregados);

  factory Evaluacion.fromJson(Map<String, Object?> json) {
    final crudas = json['lineas'];
    if (crudas is! List) _invalida('lineas');
    final lineas = [
      for (var i = 0; i < crudas.length; i++)
        LineaEvaluada.fromJson(_mapa(crudas[i], 'lineas[$i]'), 'lineas[$i]'),
    ];
    final ag = _mapa(json['agregados_centavos'], 'agregados_centavos');
    final agregadosLeidos = <String, int>{};
    for (final k in _listaAgregados) {
      final v = ag[k];
      if (v is! int) _invalida('agregados_centavos.$k');
      agregadosLeidos[k] = v;
    }
    final suma = _campo<int>(json, 'suma_centavos', '');
    if (suma != agregadosLeidos['suma']) _invalida('suma_centavos');
    return Evaluacion(
      lineas: lineas,
      agregados: agregadosLeidos,
      ajusteRedondeo: _campo<int>(json, 'ajuste_redondeo_centavos', ''),
      total: _campo<int>(json, 'total_centavos', ''),
    );
  }

  /// En el orden de la receta; las extra, al final.
  final List<LineaEvaluada> lineas;

  /// Centavos, en el orden de `agregados` de `nombres.dart`.
  final Map<String, int> agregados;

  /// `total − suma`, en centavos.
  final int ajusteRedondeo;

  /// Total ya redondeado, en centavos.
  final int total;

  int get suma => agregados['suma']!;

  LineaEvaluada? linea(String clave) {
    for (final l in lineas) {
      if (l.clave == clave) return l;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'lineas': [for (final l in lineas) l.toJson()],
    'agregados_centavos': agregados,
    'suma_centavos': suma,
    'ajuste_redondeo_centavos': ajusteRedondeo,
    'total_centavos': total,
  };

  @override
  bool operator ==(Object other) =>
      other is Evaluacion &&
      other.ajusteRedondeo == ajusteRedondeo &&
      other.total == total &&
      _igualdad.equals(other.lineas, lineas) &&
      _igualdad.equals(other.agregados, agregados);

  @override
  int get hashCode => Object.hash(
    ajusteRedondeo,
    total,
    _igualdad.hash(lineas),
    _igualdad.hash(agregados),
  );
}

// `agregados` es también el nombre de un campo; este alias evita el choque.
const List<String> _listaAgregados = agregados;
