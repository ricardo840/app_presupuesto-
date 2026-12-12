/// Receta: la forma de cobrar de un trabajo (`docs/MOTOR_RECETAS.md` §3 y §5).
/// Aquí solo se lee y se escribe; la validación está en `validacion_receta.dart`.
library;

import 'package:collection/collection.dart';

import '../error_motor.dart';

const DeepCollectionEquality _igualdad = DeepCollectionEquality();

/// Categoría de un concepto y el agregado donde suma.
enum Categoria {
  material('material', true, 'total_material'),
  manoObra('mano_obra', true, 'total_mano_obra'),
  global('global', true, 'total_global'),
  extra('extra', true, 'total_extra'),
  utilidad('utilidad', true, 'total_utilidad'),
  descuento('descuento', true, 'total_descuento'),
  impuesto('impuesto', true, 'total_impuesto'),
  auxiliar('auxiliar', false, null);

  const Categoria(this.clave, this.esDinero, this.agregado);

  /// Texto que se escribe en el JSON.
  final String clave;

  /// Si su valor es dinero (todas menos `auxiliar`).
  final bool esDinero;

  /// Agregado donde suma; `null` en `auxiliar`.
  final String? agregado;

  static Categoria? porClave(String clave) {
    for (final c in values) {
      if (c.clave == clave) return c;
    }
    return null;
  }
}

/// Cómo se redondea el total (§6).
enum ModoRedondeo { ninguno, arriba, abajo, cercano }

// --- lectura de JSON con rutas -------------------------------------------

String _ruta(String base, String campo) =>
    base.isEmpty ? campo : '$base.$campo';

Never _fallo(String codigo, String ruta) =>
    throw ErrorMotor(codigo, detalle: ruta);

T _obligatorio<T extends Object>(
  Map<String, Object?> json,
  String campo,
  String base,
  String codigo,
) {
  final v = json[campo];
  if (v is! T) _fallo(codigo, _ruta(base, campo));
  return v;
}

T? _opcional<T extends Object>(
  Map<String, Object?> json,
  String campo,
  String base,
  String codigo,
) {
  final v = json[campo];
  if (v == null) return null;
  if (v is! T) _fallo(codigo, _ruta(base, campo));
  return v;
}

Map<String, Object?> _mapa(Object? v, String ruta, String codigo) {
  if (v is! Map) _fallo(codigo, ruta);
  final salida = <String, Object?>{};
  for (final e in v.entries) {
    final k = e.key;
    if (k is! String) _fallo(codigo, ruta);
    salida[k] = e.value;
  }
  return salida;
}

List<Object?> _lista(Object? v, String ruta, String codigo) {
  if (v is! List) _fallo(codigo, ruta);
  return v;
}

/// Redondeo del total. [multiplo] va en pesos.
class RedondeoTotal {
  const RedondeoTotal({this.modo = ModoRedondeo.ninguno, this.multiplo = 1});

  factory RedondeoTotal.fromJson(Map<String, Object?> json) {
    const base = 'redondeo_total';
    final nombre = _obligatorio<String>(json, 'modo', base, 'receta_invalida');
    final modo = ModoRedondeo.values.where((m) => m.name == nombre);
    if (modo.isEmpty) {
      throw ErrorMotor(
        'redondeo_invalido',
        detalle: nombre,
        lugar: 'redondeo_total',
      );
    }
    final m = _opcional<num>(json, 'multiplo', base, 'receta_invalida');
    return RedondeoTotal(modo: modo.first, multiplo: m?.toDouble() ?? 1);
  }

  final ModoRedondeo modo;

  /// En pesos.
  final double multiplo;

  Map<String, Object?> toJson() => {'modo': modo.name, 'multiplo': multiplo};

  @override
  bool operator ==(Object other) =>
      other is RedondeoTotal &&
      other.modo == modo &&
      other.multiplo == multiplo;

  @override
  int get hashCode => Object.hash(modo, multiplo);
}

/// Una línea del presupuesto. [categoria] es texto: se valida después.
class Concepto {
  const Concepto({
    required this.clave,
    required this.nombre,
    required this.categoria,
    required this.formula,
    this.condicion,
    this.visibleCliente = true,
  });

  factory Concepto.fromJson(
    Map<String, Object?> json, [
    String base = '',
  ]) => Concepto(
    clave: _obligatorio<String>(json, 'clave', base, 'receta_invalida'),
    nombre: _obligatorio<String>(json, 'nombre', base, 'receta_invalida'),
    categoria: _obligatorio<String>(json, 'categoria', base, 'receta_invalida'),
    formula: _obligatorio<String>(json, 'formula', base, 'receta_invalida'),
    condicion: _opcional<String>(json, 'condicion', base, 'receta_invalida'),
    visibleCliente:
        _opcional<bool>(json, 'visible_cliente', base, 'receta_invalida') ??
        true,
  );

  final String clave;
  final String nombre;
  final String categoria;
  final String formula;

  /// Debe dar un booleano; vacía equivale a no tenerla.
  final String? condicion;
  final bool visibleCliente;

  Map<String, Object?> toJson() => {
    'clave': clave,
    'nombre': nombre,
    'categoria': categoria,
    'formula': formula,
    if (condicion != null) 'condicion': condicion,
    if (!visibleCliente) 'visible_cliente': false,
  };

  @override
  bool operator ==(Object other) =>
      other is Concepto &&
      other.clave == clave &&
      other.nombre == nombre &&
      other.categoria == categoria &&
      other.formula == formula &&
      other.condicion == condicion &&
      other.visibleCliente == visibleCliente;

  @override
  int get hashCode =>
      Object.hash(clave, nombre, categoria, formula, condicion, visibleCliente);
}

/// Una forma de cobrar: lista ordenada de conceptos y regla de redondeo.
class Receta {
  Receta({
    required this.clave,
    required this.nombre,
    this.version = 1,
    this.descripcion = '',
    this.redondeoTotal = const RedondeoTotal(),
    required List<Concepto> conceptos,
  }) : conceptos = List.unmodifiable(conceptos);

  factory Receta.fromJson(Map<String, Object?> json) {
    final version = _opcional<num>(json, 'version', '', 'receta_invalida');
    // Comparar contra su propio entero descarta fracciones y valores enormes.
    if (version != null &&
        (!version.isFinite || version != version.toInt() || version < 1)) {
      _fallo('receta_invalida', 'version');
    }
    final crudo = json['redondeo_total'];
    final lista = _lista(json['conceptos'], 'conceptos', 'receta_invalida');
    return Receta(
      clave: _obligatorio<String>(json, 'clave', '', 'receta_invalida'),
      nombre: _obligatorio<String>(json, 'nombre', '', 'receta_invalida'),
      version: version?.toInt() ?? 1,
      descripcion:
          _opcional<String>(json, 'descripcion', '', 'receta_invalida') ?? '',
      redondeoTotal: crudo == null
          ? const RedondeoTotal()
          : RedondeoTotal.fromJson(
              _mapa(crudo, 'redondeo_total', 'receta_invalida'),
            ),
      conceptos: [
        for (var i = 0; i < lista.length; i++)
          Concepto.fromJson(
            _mapa(lista[i], 'conceptos[$i]', 'receta_invalida'),
            'conceptos[$i]',
          ),
      ],
    );
  }

  final String clave;
  final String nombre;
  final int version;
  final String descripcion;
  final RedondeoTotal redondeoTotal;
  final List<Concepto> conceptos;

  Map<String, Object?> toJson() => {
    'clave': clave,
    'nombre': nombre,
    'version': version,
    'descripcion': descripcion,
    'redondeo_total': redondeoTotal.toJson(),
    'conceptos': [for (final c in conceptos) c.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is Receta &&
      other.clave == clave &&
      other.nombre == nombre &&
      other.version == version &&
      other.descripcion == descripcion &&
      other.redondeoTotal == redondeoTotal &&
      _igualdad.equals(other.conceptos, conceptos);

  @override
  int get hashCode => Object.hash(
    clave,
    nombre,
    version,
    descripcion,
    redondeoTotal,
    _igualdad.hash(conceptos),
  );
}

/// Línea de dinero que se agrega solo a un presupuesto.
class LineaExtra {
  const LineaExtra({
    required this.clave,
    required this.nombre,
    required this.categoria,
    required this.valor,
  });

  factory LineaExtra.fromJson(Map<String, Object?> json, [String base = '']) =>
      LineaExtra(
        clave: _obligatorio<String>(json, 'clave', base, 'ajustes_invalidos'),
        nombre: _obligatorio<String>(json, 'nombre', base, 'ajustes_invalidos'),
        categoria: _obligatorio<String>(
          json,
          'categoria',
          base,
          'ajustes_invalidos',
        ),
        valor: _obligatorio<num>(
          json,
          'valor',
          base,
          'ajustes_invalidos',
        ).toDouble(),
      );

  final String clave;
  final String nombre;
  final String categoria;

  /// En pesos.
  final double valor;

  Map<String, Object?> toJson() => {
    'clave': clave,
    'nombre': nombre,
    'categoria': categoria,
    'valor': valor,
  };

  @override
  bool operator ==(Object other) =>
      other is LineaExtra &&
      other.clave == clave &&
      other.nombre == nombre &&
      other.categoria == categoria &&
      other.valor == valor;

  @override
  int get hashCode => Object.hash(clave, nombre, categoria, valor);
}

/// Ajustes de un presupuesto (§5). Todo es opcional.
class Ajustes {
  /// Quien pase mapas o listas propios debe entregarlos inmodificables;
  /// `fromJson` ya lo hace.
  const Ajustes({
    this.parametros = const {},
    this.lineasFijas = const {},
    this.lineasExtra = const [],
  });

  factory Ajustes.fromJson(Map<String, Object?> json) {
    final parametros = <String, Object>{};
    final crudos = json['parametros'];
    if (crudos != null) {
      final m = _mapa(crudos, 'parametros', 'ajustes_invalidos');
      for (final e in m.entries) {
        final v = e.value;
        if (v == null) _fallo('ajustes_invalidos', 'parametros.${e.key}');
        parametros[e.key] = v is num ? v.toDouble() : v;
      }
    }
    final fijas = <String, double>{};
    final crudasFijas = json['lineas_fijas'];
    if (crudasFijas != null) {
      final m = _mapa(crudasFijas, 'lineas_fijas', 'ajustes_invalidos');
      for (final e in m.entries) {
        final v = e.value;
        if (v is! num) _fallo('ajustes_invalidos', 'lineas_fijas.${e.key}');
        fijas[e.key] = v.toDouble();
      }
    }
    final extras = <LineaExtra>[];
    final crudasExtra = json['lineas_extra'];
    if (crudasExtra != null) {
      final l = _lista(crudasExtra, 'lineas_extra', 'ajustes_invalidos');
      for (var i = 0; i < l.length; i++) {
        extras.add(
          LineaExtra.fromJson(
            _mapa(l[i], 'lineas_extra[$i]', 'ajustes_invalidos'),
            'lineas_extra[$i]',
          ),
        );
      }
    }
    return Ajustes(
      parametros: Map.unmodifiable(parametros),
      lineasFijas: Map.unmodifiable(fijas),
      lineasExtra: List.unmodifiable(extras),
    );
  }

  /// Sustituyen parámetros solo para este presupuesto.
  final Map<String, Object> parametros;

  /// Valor fijado a mano de un concepto, en pesos.
  final Map<String, double> lineasFijas;
  final List<LineaExtra> lineasExtra;

  bool get estaVacio =>
      parametros.isEmpty && lineasFijas.isEmpty && lineasExtra.isEmpty;

  Map<String, Object?> toJson() => {
    if (parametros.isNotEmpty) 'parametros': parametros,
    if (lineasFijas.isNotEmpty) 'lineas_fijas': lineasFijas,
    if (lineasExtra.isNotEmpty)
      'lineas_extra': [for (final l in lineasExtra) l.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is Ajustes &&
      _igualdad.equals(other.parametros, parametros) &&
      _igualdad.equals(other.lineasFijas, lineasFijas) &&
      _igualdad.equals(other.lineasExtra, lineasExtra);

  @override
  int get hashCode => Object.hash(
    _igualdad.hash(parametros),
    _igualdad.hash(lineasFijas),
    _igualdad.hash(lineasExtra),
  );
}
