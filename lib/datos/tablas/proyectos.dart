// Drift define los CHECK de una columna con su propio getter.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../convertidores.dart';

@DataClassName('FilaCliente')
class Clientes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get telefono => text().nullable()();
  TextColumn get direccion => text().nullable()();
  TextColumn get notas => text().nullable()();
}

@DataClassName('FilaProyecto')
@TableIndex(
  name: 'idx_proyectos_estado_actualizado',
  columns: {#estado, #actualizadoEn},
)
class Proyectos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get folio => text().unique()();
  TextColumn get titulo => text()();

  /// `trabajo` (real) o `modelo` (simulación o ejemplo reutilizable).
  TextColumn get tipoRegistro => text()();
  IntColumn get clienteId => integer().nullable().references(
    Clientes,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Un `trabajo` siempre tiene estado y un `modelo` nunca.
  TextColumn get estado => text().nullable()();
  TextColumn get direccionObra => text().nullable()();
  TextColumn get notas => text().nullable()();
  IntColumn get opcionElegidaId => integer().nullable().references(
    Opciones,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get creadoEn => text().map(const FechaUtc())();
  TextColumn get actualizadoEn => text().map(const FechaUtc())();
  TextColumn get enviadoEn => text().map(const FechaUtc()).nullable()();
  TextColumn get aprobadoEn => text().map(const FechaUtc()).nullable()();
  TextColumn get terminadoEn => text().map(const FechaUtc()).nullable()();

  @override
  List<String> get customConstraints => [
    "CHECK ((tipo_registro = 'trabajo' AND estado IS NOT NULL) OR "
        "(tipo_registro = 'modelo' AND estado IS NULL))",
  ];
}

/// Cada alternativa de un proyecto.
@DataClassName('FilaOpcion')
@TableIndex(name: 'idx_opciones_proyecto_orden', columns: {#proyectoId, #orden})
class Opciones extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get proyectoId =>
      integer().references(Proyectos, #id, onDelete: KeyAction.cascade)();
  TextColumn get nombre => text()();
  IntColumn get orden => integer().withDefault(const Constant(0))();
  TextColumn get plantilla => text()();
  TextColumn get parametrosJson => text().map(const DocumentoJson())();
  TextColumn get datosTrabajoJson => text().map(const DocumentoJson())();
  TextColumn get ajustesJson => text().map(const DocumentoJson())();
  TextColumn get recetaClave => text()();
  IntColumn get recetaVersion => integer()();
  TextColumn get presentacion =>
      text().withDefault(const Constant('categorias'))();
  TextColumn get acabado => text().withDefault(const Constant('negro_mate'))();
  BoolColumn get congelada => boolean().withDefault(const Constant(false))();
  TextColumn get instantaneaJson =>
      text().map(const InstantaneaJson()).nullable()();

  /// Copia del total para las listas; vacío si la opción tiene errores. Sin
  /// CHECK: un descuento excesivo da un total negativo y el borrador se guarda.
  IntColumn get totalCentavos => integer().nullable()();
  TextColumn get actualizadoEn => text().map(const FechaUtc())();
}

@DataClassName('FilaFoto')
@TableIndex(name: 'idx_fotos_proyecto', columns: {#proyectoId})
class Fotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get proyectoId =>
      integer().references(Proyectos, #id, onDelete: KeyAction.cascade)();
  IntColumn get opcionId => integer().nullable().references(
    Opciones,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get tipo => text()();

  /// Relativa a la carpeta de la app.
  TextColumn get ruta => text()();
  TextColumn get datosJson => text().map(const DocumentoJson()).nullable()();
  TextColumn get creadaEn => text().map(const FechaUtc())();
}

@DataClassName('FilaRegistroHoras')
@TableIndex(name: 'idx_registros_horas_proyecto', columns: {#proyectoId})
class RegistrosHoras extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get proyectoId =>
      integer().references(Proyectos, #id, onDelete: KeyAction.cascade)();
  TextColumn get fecha => text().map(const FechaUtc())();
  RealColumn get horas => real().check(horas.isBiggerThanValue(0))();
  IntColumn get personas => integer().check(personas.isBiggerThanValue(0))();
  TextColumn get nota => text().nullable()();
}
