/// Modelo de piezas: el contrato entre plantillas, medición y todo lo visual
/// (`docs/MOTOR_MEDICION.md` §3). Longitudes en mm.
library;

import 'package:collection/collection.dart';

import '../lectura_json.dart';

const DeepCollectionEquality _igualdad = DeepCollectionEquality();

/// Punto en el espacio, en mm. En JSON es `[x, y, z]`.
typedef Punto3 = ({double x, double y, double z});

Punto3? _punto(Object? json, String ruta) {
  if (json == null) return null;
  final l = listaJson(json, ruta);
  if (l.length < 3) jsonInvalido(ruta);
  return (
    x: realValor(l[0], '$ruta[0]'),
    y: realValor(l[1], '$ruta[1]'),
    z: realValor(l[2], '$ruta[2]'),
  );
}

List<double>? _puntoJson(Punto3? p) => p == null ? null : [p.x, p.y, p.z];

/// Tipo de corte de una barra.
enum TipoCorte {
  /// Corte a escuadra.
  recto,

  /// 45° en ambos extremos; el largo es el exterior.
  inglete,
}

/// Una barra. `p0` y `p1` son los extremos de su eje; sin ellos no se dibuja.
class Pieza {
  const Pieza({
    required this.id,
    required this.grupo,
    required this.articulo,
    required this.largo,
    required this.cantidad,
    required this.corte,
    this.p0,
    this.p1,
    this.hoja,
  });

  /// [base] es la ruta de este objeto, para los errores de lectura.
  factory Pieza.fromJson(Map<String, Object?> json, [String base = '']) =>
      Pieza(
        id: textoJson(json, 'id', base),
        grupo: textoJson(json, 'grupo', base),
        articulo: textoJson(json, 'articulo', base),
        largo: realJson(json, 'largo', base),
        cantidad: enteroJson(json, 'cantidad', base),
        corte: enumJson(TipoCorte.values, json, 'corte', base),
        p0: _punto(json['p0'], rutaJson(base, 'p0')),
        p1: _punto(json['p1'], rutaJson(base, 'p1')),
        hoja: enteroJsonOpc(json, 'hoja', base),
      );

  final String id;
  final String grupo;
  final String articulo;

  /// Largo de corte, en mm.
  final double largo;
  final int cantidad;
  final TipoCorte corte;

  /// Extremos del eje, en mm.
  final Punto3? p0;
  final Punto3? p1;

  /// Índice de la hoja a la que pertenece, o null.
  final int? hoja;

  Map<String, Object?> toJson() => {
    'id': id,
    'grupo': grupo,
    'articulo': articulo,
    'largo': largo,
    'cantidad': cantidad,
    'corte': corte.name,
    'p0': _puntoJson(p0),
    'p1': _puntoJson(p1),
    'hoja': hoja,
  };

  @override
  bool operator ==(Object other) =>
      other is Pieza &&
      id == other.id &&
      grupo == other.grupo &&
      articulo == other.articulo &&
      largo == other.largo &&
      cantidad == other.cantidad &&
      corte == other.corte &&
      p0 == other.p0 &&
      p1 == other.p1 &&
      hoja == other.hoja;

  @override
  int get hashCode =>
      Object.hash(id, grupo, articulo, largo, cantidad, corte, p0, p1, hoja);
}

/// Rectángulo de lámina en un plano paralelo a XY.
class Panel {
  const Panel({
    required this.id,
    required this.grupo,
    required this.articulo,
    required this.ancho,
    required this.alto,
    required this.cantidad,
    this.origen,
    this.hoja,
  });

  /// [base] es la ruta de este objeto, para los errores de lectura.
  factory Panel.fromJson(Map<String, Object?> json, [String base = '']) =>
      Panel(
        id: textoJson(json, 'id', base),
        grupo: textoJson(json, 'grupo', base),
        articulo: textoJson(json, 'articulo', base),
        ancho: realJson(json, 'ancho', base),
        alto: realJson(json, 'alto', base),
        cantidad: enteroJson(json, 'cantidad', base),
        origen: _punto(json['origen'], rutaJson(base, 'origen')),
        hoja: enteroJsonOpc(json, 'hoja', base),
      );

  final String id;
  final String grupo;
  final String articulo;

  /// Medidas en mm.
  final double ancho;
  final double alto;
  final int cantidad;

  /// Esquina inferior izquierda, en mm; `z` es el centro del espesor.
  /// Null en trabajos libres.
  final Punto3? origen;
  final int? hoja;

  Map<String, Object?> toJson() => {
    'id': id,
    'grupo': grupo,
    'articulo': articulo,
    'ancho': ancho,
    'alto': alto,
    'cantidad': cantidad,
    'origen': _puntoJson(origen),
    'hoja': hoja,
  };

  @override
  bool operator ==(Object other) =>
      other is Panel &&
      id == other.id &&
      grupo == other.grupo &&
      articulo == other.articulo &&
      ancho == other.ancho &&
      alto == other.alto &&
      cantidad == other.cantidad &&
      origen == other.origen &&
      hoja == other.hoja;

  @override
  int get hashCode =>
      Object.hash(id, grupo, articulo, ancho, alto, cantidad, origen, hoja);
}

/// Herraje contado por piezas.
class Herraje {
  const Herraje({required this.articulo, required this.cantidad});

  /// [base] es la ruta de este objeto, para los errores de lectura.
  factory Herraje.fromJson(Map<String, Object?> json, [String base = '']) =>
      Herraje(
        articulo: textoJson(json, 'articulo', base),
        cantidad: enteroJson(json, 'cantidad', base),
      );

  final String articulo;
  final int cantidad;

  Map<String, Object?> toJson() => {'articulo': articulo, 'cantidad': cantidad};

  @override
  bool operator ==(Object other) =>
      other is Herraje &&
      articulo == other.articulo &&
      cantidad == other.cantidad;

  @override
  int get hashCode => Object.hash(articulo, cantidad);
}

/// Aviso con un código estable y los datos que lo ubican (textos o números).
class Advertencia {
  Advertencia({required this.codigo, Map<String, Object> datos = const {}})
    : datos = Map.unmodifiable(datos);

  /// JSON plano: `{"codigo": ..., ...datos}`.
  ///
  /// [base] es la ruta de este objeto, para los errores de lectura.
  factory Advertencia.fromJson(Map<String, Object?> json, [String base = '']) {
    final datos = <String, Object>{};
    for (final e in json.entries) {
      if (e.key != 'codigo') {
        datos[e.key] = valorJson(e.value, rutaJson(base, e.key));
      }
    }
    return Advertencia(codigo: textoJson(json, 'codigo', base), datos: datos);
  }

  final String codigo;
  final Map<String, Object> datos;

  Map<String, Object?> toJson() => {'codigo': codigo, ...datos};

  @override
  bool operator ==(Object other) =>
      other is Advertencia &&
      codigo == other.codigo &&
      _igualdad.equals(datos, other.datos);

  @override
  int get hashCode => Object.hash(codigo, _igualdad.hash(datos));
}

Object _congelar(Object v) => v is List
    ? List<Object>.unmodifiable(v.map((e) => _congelar(e as Object)))
    : v;

/// Resultado de una plantilla: todo lo que se cotiza y se dibuja.
class ModeloPiezas {
  ModeloPiezas({
    required this.plantilla,
    required this.caja,
    required this.numHojas,
    List<Pieza> piezas = const [],
    List<Panel> paneles = const [],
    List<Herraje> herrajes = const [],
    Map<String, int> uniones = const {},
    Map<String, int> extras = const {},
    Map<String, Object> detalle = const {},
    List<Advertencia> advertencias = const [],
  }) : piezas = List.unmodifiable(piezas),
       paneles = List.unmodifiable(paneles),
       herrajes = List.unmodifiable(herrajes),
       uniones = Map.unmodifiable(uniones),
       extras = Map.unmodifiable(extras),
       detalle = Map.unmodifiable({
         for (final e in detalle.entries) e.key: _congelar(e.value),
       }),
       advertencias = List.unmodifiable(advertencias);

  /// [base] es la ruta de este objeto, para los errores de lectura.
  factory ModeloPiezas.fromJson(Map<String, Object?> json, [String base = '']) {
    final caja = mapaCampo(json, 'caja', base);
    final rutaCaja = rutaJson(base, 'caja');
    final detalle = mapaCampo(json, 'detalle', base);
    final rutaDetalle = rutaJson(base, 'detalle');
    return ModeloPiezas(
      plantilla: textoJson(json, 'plantilla', base),
      caja: (
        ancho: realJson(caja, 'ancho', rutaCaja),
        alto: realJson(caja, 'alto', rutaCaja),
      ),
      numHojas: enteroJson(json, 'num_hojas', base),
      piezas: listaDeMapas(json, 'piezas', base, Pieza.fromJson),
      paneles: listaDeMapas(json, 'paneles', base, Panel.fromJson),
      herrajes: listaDeMapas(json, 'herrajes', base, Herraje.fromJson),
      uniones: conteosJson(json, 'uniones', base),
      extras: conteosJson(json, 'extras', base),
      detalle: {
        for (final e in detalle.entries)
          e.key: valorJson(e.value, rutaJson(rutaDetalle, e.key)),
      },
      advertencias: listaDeMapas(
        json,
        'advertencias',
        base,
        Advertencia.fromJson,
      ),
    );
  }

  final String plantilla;

  /// Caja envolvente del trabajo, en mm.
  final ({double ancho, double alto}) caja;
  final int numHojas;
  final List<Pieza> piezas;
  final List<Panel> paneles;
  final List<Herraje> herrajes;

  /// Concepto → número de uniones soldadas.
  final Map<String, int> uniones;

  /// Conteos propios de la plantilla; llegan a las recetas como `x_<clave>`.
  final Map<String, int> extras;

  /// Valores intermedios (num o lista de num); no se usan para cotizar.
  final Map<String, Object> detalle;
  final List<Advertencia> advertencias;

  /// Suma de todas las uniones.
  int get totalUniones => uniones.values.fold(0, (a, b) => a + b);

  Map<String, Object?> toJson() => {
    'plantilla': plantilla,
    'caja': {'ancho': caja.ancho, 'alto': caja.alto},
    'num_hojas': numHojas,
    'piezas': [for (final p in piezas) p.toJson()],
    'paneles': [for (final p in paneles) p.toJson()],
    'herrajes': [for (final h in herrajes) h.toJson()],
    'uniones': uniones,
    'extras': extras,
    'detalle': detalle,
    'advertencias': [for (final a in advertencias) a.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is ModeloPiezas &&
      plantilla == other.plantilla &&
      caja == other.caja &&
      numHojas == other.numHojas &&
      _igualdad.equals(piezas, other.piezas) &&
      _igualdad.equals(paneles, other.paneles) &&
      _igualdad.equals(herrajes, other.herrajes) &&
      _igualdad.equals(uniones, other.uniones) &&
      _igualdad.equals(extras, other.extras) &&
      _igualdad.equals(detalle, other.detalle) &&
      _igualdad.equals(advertencias, other.advertencias);

  @override
  int get hashCode => Object.hash(
    plantilla,
    caja,
    numHojas,
    _igualdad.hash(piezas),
    _igualdad.hash(paneles),
    _igualdad.hash(herrajes),
    _igualdad.hash(uniones),
    _igualdad.hash(extras),
    _igualdad.hash(detalle),
    _igualdad.hash(advertencias),
  );
}
