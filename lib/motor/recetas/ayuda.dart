/// Descripción de cada nombre que una fórmula puede usar (`docs/MOTOR_RECETAS.md`
/// §2.4, §3 y §4). La app la muestra como ayuda; el motor no la usa para calcular.
library;

/// Clase de nombre: de dónde sale su valor.
enum TipoAyuda { cantidad, dato, agregado, funcion }

/// Un nombre de la ayuda. [unidad] va vacía si no aplica; [uso] solo en funciones.
class AyudaNombre {
  const AyudaNombre({
    required this.nombre,
    required this.etiqueta,
    required this.tipo,
    required this.unidad,
    required this.descripcion,
    this.uso,
  });

  final String nombre;

  /// Cómo se lee el nombre en el desglose: corta, en minúsculas, sin jerga.
  final String etiqueta;
  final TipoAyuda tipo;
  final String unidad;
  final String descripcion;
  final String? uso;

  Map<String, Object?> toJson() => {
    'nombre': nombre,
    'etiqueta': etiqueta,
    'tipo': tipo.name,
    'unidad': unidad,
    'descripcion': descripcion,
    if (uso != null) 'uso': uso,
  };
}

/// Las cantidades de `cantidadesEstandar`, `tipo`, los `agregados` y las
/// `funcionesFormula`, en ese orden.
const List<AyudaNombre> ayudaNombres = [
  AyudaNombre(
    nombre: 'ancho_m',
    etiqueta: 'ancho del trabajo',
    tipo: TipoAyuda.cantidad,
    unidad: 'm',
    descripcion: 'Ancho total del trabajo, en metros.',
  ),
  AyudaNombre(
    nombre: 'alto_m',
    etiqueta: 'alto del trabajo',
    tipo: TipoAyuda.cantidad,
    unidad: 'm',
    descripcion: 'Alto total del trabajo, en metros.',
  ),
  AyudaNombre(
    nombre: 'largo_m',
    etiqueta: 'largo del trabajo',
    tipo: TipoAyuda.cantidad,
    unidad: 'm',
    descripcion:
        'Largo lineal del trabajo, en metros. Por defecto es igual al ancho.',
  ),
  AyudaNombre(
    nombre: 'area_m2',
    etiqueta: 'área del trabajo',
    tipo: TipoAyuda.cantidad,
    unidad: 'm²',
    descripcion: 'Área del trabajo: ancho por alto, en metros cuadrados.',
  ),
  AyudaNombre(
    nombre: 'perimetro_m',
    etiqueta: 'perímetro del trabajo',
    tipo: TipoAyuda.cantidad,
    unidad: 'm',
    descripcion: 'Perímetro del trabajo: dos veces la suma de ancho y alto.',
  ),
  AyudaNombre(
    nombre: 'num_hojas',
    etiqueta: 'número de hojas',
    tipo: TipoAyuda.cantidad,
    unidad: 'hojas',
    descripcion:
        'Hojas del portón o de la puerta; 0 si el trabajo no tiene hojas.',
  ),
  AyudaNombre(
    nombre: 'kg_acero',
    etiqueta: 'kilos de acero',
    tipo: TipoAyuda.cantidad,
    unidad: 'kg',
    descripcion: 'Peso total del acero: perfiles más láminas.',
  ),
  AyudaNombre(
    nombre: 'kg_perfiles',
    etiqueta: 'kilos de perfil',
    tipo: TipoAyuda.cantidad,
    unidad: 'kg',
    descripcion: 'Peso de todos los perfiles del trabajo.',
  ),
  AyudaNombre(
    nombre: 'kg_laminas',
    etiqueta: 'kilos de lámina',
    tipo: TipoAyuda.cantidad,
    unidad: 'kg',
    descripcion: 'Peso de todas las láminas del trabajo.',
  ),
  AyudaNombre(
    nombre: 'm_perfiles',
    etiqueta: 'metros de perfil',
    tipo: TipoAyuda.cantidad,
    unidad: 'm',
    descripcion: 'Metros de perfil que lleva el trabajo.',
  ),
  AyudaNombre(
    nombre: 'tramos',
    etiqueta: 'tramos de perfil',
    tipo: TipoAyuda.cantidad,
    unidad: 'tramos',
    descripcion:
        'Tramos de perfil que hay que comprar, sumando todos los perfiles.',
  ),
  AyudaNombre(
    nombre: 'm2_lamina',
    etiqueta: 'metros cuadrados de lámina',
    tipo: TipoAyuda.cantidad,
    unidad: 'm²',
    descripcion: 'Área de lámina del trabajo, sin contar desperdicio.',
  ),
  AyudaNombre(
    nombre: 'hojas_lamina',
    etiqueta: 'hojas de lámina',
    tipo: TipoAyuda.cantidad,
    unidad: 'hojas',
    descripcion:
        'Hojas de lámina que hay que comprar, con el desperdicio incluido.',
  ),
  AyudaNombre(
    nombre: 'piezas',
    etiqueta: 'piezas de perfil',
    tipo: TipoAyuda.cantidad,
    unidad: 'piezas',
    descripcion: 'Piezas de perfil que lleva el trabajo.',
  ),
  AyudaNombre(
    nombre: 'paneles',
    etiqueta: 'paneles de lámina',
    tipo: TipoAyuda.cantidad,
    unidad: 'paneles',
    descripcion: 'Paneles de lámina del trabajo.',
  ),
  AyudaNombre(
    nombre: 'cortes',
    etiqueta: 'cortes',
    tipo: TipoAyuda.cantidad,
    unidad: 'cortes',
    descripcion: 'Cortes que hay que hacer en los perfiles.',
  ),
  AyudaNombre(
    nombre: 'ingletes',
    etiqueta: 'cortes a inglete',
    tipo: TipoAyuda.cantidad,
    unidad: 'ingletes',
    descripcion:
        'Extremos a 45 grados: dos por cada pieza con corte a inglete.',
  ),
  AyudaNombre(
    nombre: 'uniones',
    etiqueta: 'uniones soldadas',
    tipo: TipoAyuda.cantidad,
    unidad: 'uniones',
    descripcion: 'Uniones soldadas del trabajo, más los empalmes si los hubo.',
  ),
  AyudaNombre(
    nombre: 'm2_pintura',
    etiqueta: 'metros cuadrados a pintar',
    tipo: TipoAyuda.cantidad,
    unidad: 'm²',
    descripcion: 'Área a pintar: perímetro de cada perfil por su largo, más dos caras de cada lámina.',
  ),
  AyudaNombre(
    nombre: 'costo_perfiles_compra',
    etiqueta: 'perfiles comprados',
    tipo: TipoAyuda.cantidad,
    unidad: '\$',
    descripcion:
        'Lo que se paga en la tienda por los perfiles, con tramos completos.',
  ),
  AyudaNombre(
    nombre: 'costo_perfiles_usado',
    etiqueta: 'perfiles usados',
    tipo: TipoAyuda.cantidad,
    unidad: '\$',
    descripcion: 'Solo la parte de los perfiles que lleva el trabajo.',
  ),
  AyudaNombre(
    nombre: 'costo_laminas_compra',
    etiqueta: 'láminas compradas',
    tipo: TipoAyuda.cantidad,
    unidad: '\$',
    descripcion:
        'Lo que se paga en la tienda por las láminas, con hojas completas.',
  ),
  AyudaNombre(
    nombre: 'costo_laminas_usado',
    etiqueta: 'láminas usadas',
    tipo: TipoAyuda.cantidad,
    unidad: '\$',
    descripcion: 'Solo la parte de las láminas que lleva el trabajo.',
  ),
  AyudaNombre(
    nombre: 'costo_herrajes',
    etiqueta: 'herrajes',
    tipo: TipoAyuda.cantidad,
    unidad: '\$',
    descripcion: 'Costo de los herrajes: cantidad por precio.',
  ),
  AyudaNombre(
    nombre: 'costo_material_compra',
    etiqueta: 'material comprado',
    tipo: TipoAyuda.cantidad,
    unidad: '\$',
    descripcion: 'Lo que se paga en la tienda por todo el material, con tramos y hojas completos.',
  ),
  AyudaNombre(
    nombre: 'costo_material_usado',
    etiqueta: 'material usado',
    tipo: TipoAyuda.cantidad,
    unidad: '\$',
    descripcion: 'Solo la parte del material que lleva el trabajo.',
  ),
  AyudaNombre(
    nombre: 'tipo',
    etiqueta: 'tipo de trabajo',
    tipo: TipoAyuda.dato,
    unidad: '',
    descripcion: 'Tipo de trabajo. Se compara entre comillas: tipo == "porton_abatible".',
  ),
  AyudaNombre(
    nombre: 'total_material',
    etiqueta: 'total de material',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion: 'Suma de los conceptos de categoría material, en pesos.',
  ),
  AyudaNombre(
    nombre: 'total_mano_obra',
    etiqueta: 'total de mano de obra',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion: 'Suma de los conceptos de mano de obra, en pesos.',
  ),
  AyudaNombre(
    nombre: 'total_global',
    etiqueta: 'total de precio todo incluido',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion: 'Suma de lo que se cobra con precio todo incluido (por m², por kilo), en pesos.',
  ),
  AyudaNombre(
    nombre: 'total_extra',
    etiqueta: 'total de extras',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion:
        'Suma de los conceptos extra, como instalación o motor, en pesos.',
  ),
  AyudaNombre(
    nombre: 'total_utilidad',
    etiqueta: 'total de utilidad',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion: 'Suma de los conceptos de utilidad, en pesos.',
  ),
  AyudaNombre(
    nombre: 'total_descuento',
    etiqueta: 'total de descuento',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion: 'Suma de los descuentos, en pesos; sale negativa.',
  ),
  AyudaNombre(
    nombre: 'total_impuesto',
    etiqueta: 'total de impuestos',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion: 'Suma de los impuestos, como el IVA, en pesos.',
  ),
  AyudaNombre(
    nombre: 'costo_directo',
    etiqueta: 'costo directo',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion: 'Material, mano de obra, precios todo incluido y extras, antes de la utilidad.',
  ),
  AyudaNombre(
    nombre: 'subtotal',
    etiqueta: 'subtotal',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion: 'Costo directo más utilidad, antes de descuento e impuestos.',
  ),
  AyudaNombre(
    nombre: 'base_impuesto',
    etiqueta: 'base del impuesto',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion:
        'Subtotal menos descuento: sobre esta cantidad se calcula el IVA.',
  ),
  AyudaNombre(
    nombre: 'suma',
    etiqueta: 'suma',
    tipo: TipoAyuda.agregado,
    unidad: '\$',
    descripcion:
        'Base del impuesto más impuestos, antes de redondear el total.',
  ),
  AyudaNombre(
    nombre: 'si',
    etiqueta: 'si',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion: 'Devuelve a si la condición es verdadera; si no, devuelve b.',
    uso: 'si(condición, a, b)',
  ),
  AyudaNombre(
    nombre: 'min',
    etiqueta: 'mínimo',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion: 'Devuelve el menor de los números que reciba.',
    uso: 'min(a, b, …)',
  ),
  AyudaNombre(
    nombre: 'max',
    etiqueta: 'máximo',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion: 'Devuelve el mayor de los números que reciba.',
    uso: 'max(a, b, …)',
  ),
  AyudaNombre(
    nombre: 'abs',
    etiqueta: 'valor absoluto',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion: 'Quita el signo: abs(-5) da 5.',
    uso: 'abs(x)',
  ),
  AyudaNombre(
    nombre: 'redondear',
    etiqueta: 'redondear',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion: 'Redondeo comercial de x a d decimales, de 0 a 6.',
    uso: 'redondear(x, d)',
  ),
  AyudaNombre(
    nombre: 'techo',
    etiqueta: 'redondear hacia arriba',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion: 'Redondea x hacia arriba, al entero siguiente.',
    uso: 'techo(x)',
  ),
  AyudaNombre(
    nombre: 'piso',
    etiqueta: 'redondear hacia abajo',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion: 'Redondea x hacia abajo, al entero anterior.',
    uso: 'piso(x)',
  ),
  AyudaNombre(
    nombre: 'multiplo_arriba',
    etiqueta: 'múltiplo hacia arriba',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion:
        'Redondea x hacia arriba al múltiplo m; m debe ser mayor que cero.',
    uso: 'multiplo_arriba(x, m)',
  ),
  AyudaNombre(
    nombre: 'multiplo_abajo',
    etiqueta: 'múltiplo hacia abajo',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion:
        'Redondea x hacia abajo al múltiplo m; m debe ser mayor que cero.',
    uso: 'multiplo_abajo(x, m)',
  ),
  AyudaNombre(
    nombre: 'multiplo_cercano',
    etiqueta: 'múltiplo más cercano',
    tipo: TipoAyuda.funcion,
    unidad: '',
    descripcion:
        'Redondea x al múltiplo m más cercano; m debe ser mayor que cero.',
    uso: 'multiplo_cercano(x, m)',
  ),
  AyudaNombre(
    nombre: 'art_kg',
    etiqueta: 'kilos de',
    tipo: TipoAyuda.funcion,
    unidad: 'kg',
    descripcion:
        'Kilos de ese artículo en este trabajo; 0 si el trabajo no lo usa.',
    uso: 'art_kg("clave")',
  ),
  AyudaNombre(
    nombre: 'art_metros',
    etiqueta: 'metros de',
    tipo: TipoAyuda.funcion,
    unidad: 'm',
    descripcion:
        'Metros de ese artículo en este trabajo; 0 si el trabajo no lo usa.',
    uso: 'art_metros("clave")',
  ),
  AyudaNombre(
    nombre: 'art_tramos',
    etiqueta: 'tramos de',
    tipo: TipoAyuda.funcion,
    unidad: 'tramos',
    descripcion:
        'Tramos de ese perfil en este trabajo; 0 si el trabajo no lo usa.',
    uso: 'art_tramos("clave")',
  ),
  AyudaNombre(
    nombre: 'art_m2',
    etiqueta: 'metros cuadrados de',
    tipo: TipoAyuda.funcion,
    unidad: 'm²',
    descripcion:
        'Metros cuadrados de esa lámina en este trabajo; 0 si no la usa.',
    uso: 'art_m2("clave")',
  ),
  AyudaNombre(
    nombre: 'art_hojas',
    etiqueta: 'hojas de',
    tipo: TipoAyuda.funcion,
    unidad: 'hojas',
    descripcion:
        'Hojas de esa lámina que hacen falta; 0 si el trabajo no la usa.',
    uso: 'art_hojas("clave")',
  ),
  AyudaNombre(
    nombre: 'art_cantidad',
    etiqueta: 'piezas de',
    tipo: TipoAyuda.funcion,
    unidad: 'piezas',
    descripcion:
        'Piezas de ese herraje en este trabajo; 0 si el trabajo no lo usa.',
    uso: 'art_cantidad("clave")',
  ),
  AyudaNombre(
    nombre: 'art_precio',
    etiqueta: 'precio de',
    tipo: TipoAyuda.funcion,
    unidad: '\$',
    descripcion: 'Precio de ese artículo en el catálogo, en pesos.',
    uso: 'art_precio("clave")',
  ),
];

/// La ayuda de [nombre], o `null` si no existe.
AyudaNombre? ayudaDe(String nombre) {
  for (final a in ayudaNombres) {
    if (a.nombre == nombre) return a;
  }
  return null;
}
