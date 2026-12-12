// Drift define los CHECK de una columna con su propio getter.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../convertidores.dart';

@DataClassName('FilaArticulo')
class Articulos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get clave => text().unique()();
  TextColumn get nombre => text()();
  TextColumn get tipo => text()();
  TextColumn get familia => text().nullable()();
  TextColumn get geometriaJson => text().map(const ValorJson())();
  TextColumn get unidadCompra => text()();
  RealColumn get largoTramoMm => real().nullable()();
  RealColumn get hojaAnchoMm => real().nullable()();
  RealColumn get hojaLargoMm => real().nullable()();
  RealColumn get pesoKgMManual => real().nullable()();

  /// Por unidad de compra, en centavos enteros.
  IntColumn get precioCentavos =>
      integer().check(precioCentavos.isBiggerOrEqualValue(0))();
  TextColumn get precioActualizadoEn => text().map(const FechaUtc())();
  TextColumn get proveedor => text().nullable()();
  TextColumn get notas => text().nullable()();
  BoolColumn get esEjemplo => boolean().withDefault(const Constant(false))();

  /// Un artículo usado no se borra: se desactiva.
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
}

@DataClassName('FilaPrecioHistorico')
@TableIndex(
  name: 'idx_historial_precios_articulo_fecha',
  columns: {#articuloId, #fecha},
)
class HistorialPrecios extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get articuloId =>
      integer().references(Articulos, #id, onDelete: KeyAction.cascade)();
  IntColumn get precioCentavos =>
      integer().check(precioCentavos.isBiggerOrEqualValue(0))();
  TextColumn get fecha => text().map(const FechaUtc())();
}

@DataClassName('FilaParametro')
class Parametros extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get clave => text().unique()();
  TextColumn get nombre => text()();
  TextColumn get tipo => text()();
  TextColumn get valorJson => text().map(const ValorJson())();
  TextColumn get unidad => text()();
  TextColumn get descripcion => text()();
  BoolColumn get esEjemplo => boolean().withDefault(const Constant(false))();
}

@DataClassName('FilaCampoTrabajo')
class CamposTrabajo extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get clave => text().unique()();
  TextColumn get nombre => text()();
  TextColumn get tipo => text()();
  TextColumn get opcionesJson => text()
      .map(NullAwareTypeConverter.wrap(const ValorJsonOpcional()))
      .nullable()();
  TextColumn get defectoJson => text()
      .map(NullAwareTypeConverter.wrap(const ValorJsonOpcional()))
      .nullable()();
  IntColumn get orden => integer().withDefault(const Constant(0))();
}
