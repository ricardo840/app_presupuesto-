/// Modelos de la configuración que guarda la base: catálogo, tarifas, campos
/// del trabajo y recetas (`docs/MODELO_DE_DATOS.md` §2). Son del dominio: la
/// interfaz nunca ve filas de Drift.
library;

import 'package:collection/collection.dart';

import '../../motor/catalogo/articulo.dart';
import '../../motor/recetas/receta.dart';

const ListEquality<String> _igualdadTextos = ListEquality<String>();

/// Un artículo del catálogo con lo que solo importa a la base.
class ArticuloGuardado {
  const ArticuloGuardado({
    required this.id,
    required this.articulo,
    required this.precioActualizadoEn,
    this.proveedor,
    this.notas,
    this.esEjemplo = false,
    this.activo = true,
  });

  final int id;
  final Articulo articulo;

  /// Cuándo se confirmó el precio por última vez (UTC).
  final DateTime precioActualizadoEn;
  final String? proveedor;
  final String? notas;
  final bool esEjemplo;

  /// Un artículo usado no se borra: se desactiva.
  final bool activo;

  ArticuloGuardado copyWith({
    Articulo? articulo,
    DateTime? precioActualizadoEn,
    String? proveedor,
    String? notas,
    bool? esEjemplo,
    bool? activo,
  }) => ArticuloGuardado(
    id: id,
    articulo: articulo ?? this.articulo,
    precioActualizadoEn: precioActualizadoEn ?? this.precioActualizadoEn,
    proveedor: proveedor ?? this.proveedor,
    notas: notas ?? this.notas,
    esEjemplo: esEjemplo ?? this.esEjemplo,
    activo: activo ?? this.activo,
  );

  @override
  bool operator ==(Object other) =>
      other is ArticuloGuardado &&
      other.id == id &&
      other.articulo == articulo &&
      other.precioActualizadoEn == precioActualizadoEn &&
      other.proveedor == proveedor &&
      other.notas == notas &&
      other.esEjemplo == esEjemplo &&
      other.activo == activo;

  @override
  int get hashCode => Object.hash(
    id,
    articulo,
    precioActualizadoEn,
    proveedor,
    notas,
    esEjemplo,
    activo,
  );
}

/// Un precio que tuvo un artículo.
class PrecioHistorico {
  const PrecioHistorico({required this.precioCentavos, required this.fecha});

  final int precioCentavos;
  final DateTime fecha;

  @override
  bool operator ==(Object other) =>
      other is PrecioHistorico &&
      other.precioCentavos == precioCentavos &&
      other.fecha == fecha;

  @override
  int get hashCode => Object.hash(precioCentavos, fecha);
}

enum TipoTarifa { numero, booleano }

/// Una tarifa del usuario (`parametros` en la base).
class Tarifa {
  const Tarifa({
    required this.id,
    required this.clave,
    required this.nombre,
    required this.tipo,
    required this.valor,
    this.unidad = '',
    this.descripcion = '',
    this.esEjemplo = false,
  });

  final int id;
  final String clave;
  final String nombre;
  final TipoTarifa tipo;

  /// `double` si el tipo es `numero`; `bool` si es `booleano`.
  final Object valor;
  final String unidad;
  final String descripcion;
  final bool esEjemplo;

  Tarifa copyWith({
    String? nombre,
    Object? valor,
    String? unidad,
    String? descripcion,
    bool? esEjemplo,
  }) => Tarifa(
    id: id,
    clave: clave,
    nombre: nombre ?? this.nombre,
    tipo: tipo,
    valor: valor ?? this.valor,
    unidad: unidad ?? this.unidad,
    descripcion: descripcion ?? this.descripcion,
    esEjemplo: esEjemplo ?? this.esEjemplo,
  );

  @override
  bool operator ==(Object other) =>
      other is Tarifa &&
      other.id == id &&
      other.clave == clave &&
      other.nombre == nombre &&
      other.tipo == tipo &&
      other.valor == valor &&
      other.unidad == unidad &&
      other.descripcion == descripcion &&
      other.esEjemplo == esEjemplo;

  @override
  int get hashCode => Object.hash(
    id,
    clave,
    nombre,
    tipo,
    valor,
    unidad,
    descripcion,
    esEjemplo,
  );
}

enum TipoCampo { numero, booleano, opcion }

/// Un dato que el usuario captura en cada trabajo.
class CampoTrabajo {
  CampoTrabajo({
    required this.id,
    required this.clave,
    required this.nombre,
    required this.tipo,
    List<String> opciones = const [],
    this.defecto,
    this.orden = 0,
  }) : opciones = List.unmodifiable(opciones);

  final int id;
  final String clave;
  final String nombre;
  final TipoCampo tipo;

  /// Solo en el tipo `opcion`.
  final List<String> opciones;

  /// `double`, `bool` o `String` según el tipo; `null` si no se fijó.
  final Object? defecto;
  final int orden;

  /// El defecto, o 0, falso o la primera opción según el tipo.
  Object get valorInicial =>
      defecto ??
      switch (tipo) {
        TipoCampo.numero => 0.0,
        TipoCampo.booleano => false,
        TipoCampo.opcion => opciones.first,
      };

  CampoTrabajo copyWith({
    String? nombre,
    List<String>? opciones,
    Object? defecto,
    int? orden,
  }) => CampoTrabajo(
    id: id,
    clave: clave,
    nombre: nombre ?? this.nombre,
    tipo: tipo,
    opciones: opciones ?? this.opciones,
    defecto: defecto ?? this.defecto,
    orden: orden ?? this.orden,
  );

  @override
  bool operator ==(Object other) =>
      other is CampoTrabajo &&
      other.id == id &&
      other.clave == clave &&
      other.nombre == nombre &&
      other.tipo == tipo &&
      _igualdadTextos.equals(other.opciones, opciones) &&
      other.defecto == defecto &&
      other.orden == orden;

  @override
  int get hashCode => Object.hash(
    id,
    clave,
    nombre,
    tipo,
    _igualdadTextos.hash(opciones),
    defecto,
    orden,
  );
}

/// Una versión guardada de una receta.
class RecetaGuardada {
  const RecetaGuardada({
    required this.id,
    required this.receta,
    required this.creadaEn,
    this.esEjemplo = false,
    this.archivada = false,
  });

  final int id;

  /// Su `version` es la de la fila.
  final Receta receta;
  final bool esEjemplo;
  final bool archivada;
  final DateTime creadaEn;

  @override
  bool operator ==(Object other) =>
      other is RecetaGuardada &&
      other.id == id &&
      other.receta == receta &&
      other.esEjemplo == esEjemplo &&
      other.archivada == archivada &&
      other.creadaEn == creadaEn;

  @override
  int get hashCode => Object.hash(id, receta, esEjemplo, archivada, creadaEn);
}
