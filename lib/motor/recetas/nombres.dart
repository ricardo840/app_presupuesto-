/// Nombres que una receta puede usar y reglas para elegirlos
/// (`docs/MOTOR_RECETAS.md` §3 y §4).
library;

import '../error_motor.dart';
import 'evaluador.dart' show funcionesFormula;

/// Las 26 cantidades estándar de `docs/MOTOR_MEDICION.md` §6, en el orden en
/// que las entrega `medir()`. Las `x_*` de cada plantilla no están aquí.
const Set<String> cantidadesEstandar = {
  'ancho_m',
  'alto_m',
  'largo_m',
  'area_m2',
  'perimetro_m',
  'num_hojas',
  'kg_acero',
  'kg_perfiles',
  'kg_laminas',
  'm_perfiles',
  'tramos',
  'm2_lamina',
  'hojas_lamina',
  'piezas',
  'paneles',
  'cortes',
  'ingletes',
  'uniones',
  'm2_pintura',
  'costo_perfiles_compra',
  'costo_perfiles_usado',
  'costo_laminas_compra',
  'costo_laminas_usado',
  'costo_herrajes',
  'costo_material_compra',
  'costo_material_usado',
};

/// Agregados que se calculan sumando otros agregados, con sus partes en orden.
const Map<String, List<String>> agregadosCompuestos = {
  'costo_directo': [
    'total_material',
    'total_mano_obra',
    'total_global',
    'total_extra',
  ],
  'subtotal': ['costo_directo', 'total_utilidad'],
  'base_impuesto': ['subtotal', 'total_descuento'],
  'suma': ['base_impuesto', 'total_impuesto'],
};

/// Los 7 `total_<categoría>` y después los 4 compuestos.
const List<String> agregados = [
  'total_material',
  'total_mano_obra',
  'total_global',
  'total_extra',
  'total_utilidad',
  'total_descuento',
  'total_impuesto',
  'costo_directo',
  'subtotal',
  'base_impuesto',
  'suma',
];

const Set<String> _palabras = {
  'total',
  'ajuste_redondeo',
  'tipo',
  'verdadero',
  'falso',
};

bool _minuscula(int c) => c >= 0x61 && c <= 0x7a;
bool _digito(int c) => c >= 0x30 && c <= 0x39;

/// Minúscula inicial y después minúsculas, dígitos o `_`.
bool esClaveValida(String clave) {
  if (clave.isEmpty || !_minuscula(clave.codeUnitAt(0))) return false;
  for (final c in clave.codeUnits) {
    if (!(_minuscula(c) || _digito(c) || c == 0x5f)) return false;
  }
  return true;
}

/// Nombres que ningún concepto, parámetro ni campo puede usar (§4).
bool esNombreReservado(String nombre) =>
    cantidadesEstandar.contains(nombre) ||
    agregados.contains(nombre) ||
    _palabras.contains(nombre) ||
    funcionesFormula.contains(nombre) ||
    nombre.startsWith('x_');

/// Lanza `clave_invalida`, `nombre_reservado` o `nombre_duplicado` (detalle:
/// el nombre). No agrega [nombre] a [ocupados]: lo hace quien llama.
void comprobarNombre(String nombre, Set<String> ocupados) {
  if (!esClaveValida(nombre)) {
    throw ErrorMotor('clave_invalida', detalle: nombre);
  }
  if (esNombreReservado(nombre)) {
    throw ErrorMotor('nombre_reservado', detalle: nombre);
  }
  if (ocupados.contains(nombre)) {
    throw ErrorMotor('nombre_duplicado', detalle: nombre);
  }
}
