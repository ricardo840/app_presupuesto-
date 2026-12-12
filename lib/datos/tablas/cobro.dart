// Drift define los CHECK de una columna con su propio getter.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../convertidores.dart';

/// Formas de cobrar, con versiones. No tiene llaves foráneas: los
/// presupuestos apuntan por (`clave`, `version`).
@DataClassName('FilaReceta')
class Recetas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get clave => text()();
  IntColumn get version => integer()();
  TextColumn get nombre => text()();
  TextColumn get documentoJson => text().map(const DocumentoJson())();
  BoolColumn get esEjemplo => boolean().withDefault(const Constant(false))();
  BoolColumn get archivada => boolean().withDefault(const Constant(false))();
  TextColumn get creadaEn => text().map(const FechaUtc())();

  @override
  List<Set<Column>> get uniqueKeys => [
    {clave, version},
  ];
}

/// La forma de cobrar por defecto de cada tipo de trabajo.
@DataClassName('FilaRecetaPorPlantilla')
class RecetaPorPlantilla extends Table {
  TextColumn get plantilla => text()();
  TextColumn get recetaClave => text()();

  @override
  Set<Column> get primaryKey => {plantilla};
}

/// Trabajos pasados que sirven de prueba para las recetas.
@DataClassName('FilaCasoCalibracion')
class CasosCalibracion extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get plantilla => text()();
  TextColumn get parametrosJson => text().map(const DocumentoJson())();
  TextColumn get datosTrabajoJson => text().map(const DocumentoJson())();
  IntColumn get precioCobradoCentavos =>
      integer().check(precioCobradoCentavos.isBiggerOrEqualValue(0))();
  TextColumn get fecha => text().map(const FechaUtc())();
  TextColumn get notas => text().nullable()();
}
