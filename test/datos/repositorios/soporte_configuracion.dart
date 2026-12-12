/// Ayudas de las pruebas de los repositorios de configuración.
library;

import 'package:linforge/datos/reloj.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/recetas/receta.dart';

/// Reloj fijo que la prueba adelanta a mano.
class RelojFijo {
  DateTime instante = DateTime.utc(2026, 11, 13, 18);

  Reloj get reloj =>
      () => instante;

  void adelantar([Duration d = const Duration(hours: 1)]) {
    instante = instante.add(d);
  }
}

const Articulo perfilTubular = Articulo(
  clave: 'ptr-2x2-c14',
  nombre: 'PTR 2x2 cal 14',
  tipo: TipoArticulo.perfil,
  familia: Familia.tubular,
  geometria: {'a': 50.8, 'b': 50.8, 'e': 1.905},
  unidadCompra: UnidadCompra.tramo,
  largoTramoMm: 6000,
  precio: 450,
);

const Articulo laminaLisa = Articulo(
  clave: 'lamina-c14',
  nombre: 'Lámina lisa cal 14',
  tipo: TipoArticulo.lamina,
  familia: Familia.lamina,
  geometria: {'e': 1.905},
  unidadCompra: UnidadCompra.hoja,
  hojaMm: (ancho: 1220, largo: 2440),
  precio: 980.5,
);

const Articulo herrajeBisagra = Articulo(
  clave: 'bisagra-3',
  nombre: 'Bisagra de 3 pulgadas',
  tipo: TipoArticulo.herraje,
  unidadCompra: UnidadCompra.pieza,
  precio: 35.25,
);

const Articulo consumiblePintura = Articulo(
  clave: 'pintura-negra',
  nombre: 'Pintura negra',
  tipo: TipoArticulo.consumible,
  unidadCompra: UnidadCompra.litro,
  precio: 120,
);

/// Una pieza de cada familia de perfil, más lámina, herraje y consumible.
final List<Articulo> articulosDeTodasLasFamilias = [
  perfilTubular,
  laminaLisa,
  herrajeBisagra,
  consumiblePintura,
  const Articulo(
    clave: 'cuadrado-1-2',
    nombre: 'Cuadrado 1/2',
    tipo: TipoArticulo.perfil,
    familia: Familia.cuadrado,
    geometria: {'a': 12.7},
    unidadCompra: UnidadCompra.tramo,
    largoTramoMm: 6000,
    precio: 95,
  ),
  const Articulo(
    clave: 'redondo-3-8',
    nombre: 'Redondo 3/8',
    tipo: TipoArticulo.perfil,
    familia: Familia.redondo,
    geometria: {'d': 9.525},
    unidadCompra: UnidadCompra.kg,
    largoTramoMm: 6000,
    precio: 28.4,
  ),
  const Articulo(
    clave: 'solera-1x1-8',
    nombre: 'Solera 1 x 1/8',
    tipo: TipoArticulo.perfil,
    familia: Familia.solera,
    geometria: {'a': 25.4, 'e': 3.175},
    unidadCompra: UnidadCompra.m,
    largoTramoMm: 6000,
    precio: 21,
  ),
  const Articulo(
    clave: 'angulo-1x1-8',
    nombre: 'Ángulo 1 x 1/8',
    tipo: TipoArticulo.perfil,
    familia: Familia.angulo,
    geometria: {'a': 25.4, 'e': 3.175},
    unidadCompra: UnidadCompra.tramo,
    largoTramoMm: 6000,
    precio: 285,
  ),
  const Articulo(
    clave: 'tubo-1-c14',
    nombre: 'Tubo redondo 1 pulgada',
    tipo: TipoArticulo.perfil,
    familia: Familia.tubo,
    geometria: {'d': 25.4, 'e': 1.905},
    unidadCompra: UnidadCompra.tramo,
    largoTramoMm: 6000,
    precio: 310,
  ),
  const Articulo(
    clave: 'canal-especial',
    nombre: 'Canal especial',
    tipo: TipoArticulo.perfil,
    familia: Familia.otro,
    geometria: {'cara': 40, 'fondo': 20},
    unidadCompra: UnidadCompra.tramo,
    largoTramoMm: 6000,
    pesoKgMManual: 1.8,
    precio: 400,
  ),
  const Articulo(
    clave: 'lamina-por-kg',
    nombre: 'Lámina por kilo',
    tipo: TipoArticulo.lamina,
    familia: Familia.lamina,
    geometria: {'e': 3},
    unidadCompra: UnidadCompra.kg,
    hojaMm: (ancho: 1000, largo: 2000),
    precio: 22,
  ),
  const Articulo(
    clave: 'soldadura-kg',
    nombre: 'Soldadura',
    tipo: TipoArticulo.consumible,
    unidadCompra: UnidadCompra.kg,
    precio: 80,
  ),
];

Concepto concepto(
  String clave,
  String formula, {
  String categoria = 'material',
  String? condicion,
}) => Concepto(
  clave: clave,
  nombre: clave,
  categoria: categoria,
  formula: formula,
  condicion: condicion,
);

Receta receta(
  String clave, {
  String? nombre,
  List<Concepto>? conceptos,
  int version = 1,
  String descripcion = '',
}) => Receta(
  clave: clave,
  nombre: nombre ?? 'Receta $clave',
  version: version,
  descripcion: descripcion,
  conceptos: conceptos ?? [concepto('material', '100')],
);
