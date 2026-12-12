import 'package:drift/drift.dart';

import '../convertidores.dart';

/// Datos del negocio, condiciones, constantes, unidades, tema, modelos de IA.
@DataClassName('FilaAjuste')
class AjustesApp extends Table {
  TextColumn get clave => text()();
  TextColumn get valorJson => text().map(const ValorJson())();

  @override
  Set<Column> get primaryKey => {clave};
}
