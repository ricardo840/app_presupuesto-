import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

/// Abre la base `linforge` en la carpeta privada de la app del teléfono.
QueryExecutor abrirConexion() => driftDatabase(
  name: 'linforge',
  native: DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
);
