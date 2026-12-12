/// Las plantillas que trae la app (`docs/ARQUITECTURA.md` §3).
library;

import 'libre.dart';
import 'porton_abatible.dart';
import 'registro.dart';
import 'reja_ventana.dart';

/// Registro por defecto de `calcularPresupuesto`.
final RegistroPlantillas plantillasEstandar = RegistroPlantillas(const [
  PlantillaRejaVentana(),
  PlantillaPortonAbatible(),
  PlantillaLibre(),
]);
