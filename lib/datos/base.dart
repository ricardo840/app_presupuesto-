import 'package:drift/drift.dart';

import 'convertidores.dart';
import 'tablas/ajustes.dart';
import 'tablas/catalogo.dart';
import 'tablas/cobro.dart';
import 'tablas/proyectos.dart';

part 'base.g.dart';

/// Base de datos de la app (docs/MODELO_DE_DATOS.md §2).
@DriftDatabase(
  tables: [
    Articulos,
    HistorialPrecios,
    Parametros,
    CamposTrabajo,
    Recetas,
    RecetaPorPlantilla,
    Clientes,
    Proyectos,
    Opciones,
    Fotos,
    RegistrosHoras,
    CasosCalibracion,
    AjustesApp,
  ],
)
class BaseDatos extends _$BaseDatos {
  BaseDatos(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (detalles) async {
      // SQLite no vigila las relaciones si no se le pide en cada apertura.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
