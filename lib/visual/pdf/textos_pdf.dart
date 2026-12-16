/// Los textos del PDF reunidos en un paso puro, para probarlos sin abrir el
/// documento (con la letra incrustada no se pueden buscar en los bytes).
library;

import '../../motor/recetas/presentacion.dart';
import 'datos_pdf.dart';

const String leyendaIlustrativa = 'Imagen ilustrativa';
const String leyendaEjemplo = 'Precios de EJEMPLO';
const String avisoTaller = 'Para el taller · no entregar al cliente';

/// Lo que dice la hoja del cliente, ya ordenado.
class ContenidoHoja {
  const ContenidoHoja({
    required this.negocio,
    required this.contacto,
    required this.folio,
    required this.fecha,
    required this.cliente,
    required this.lugar,
    required this.titulo,
    required this.descripcion,
    required this.renglones,
    required this.total,
    required this.condiciones,
    required this.leyendas,
  });

  final String negocio;
  final List<String> contacto;

  /// `Folio X` o `Borrador`.
  final String folio;
  final String fecha;

  /// Vacíos si no hay dato; la hoja no los muestra.
  final String cliente;
  final String lugar;
  final String titulo;
  final String descripcion;

  /// Concepto e importe; con modo `total` no hay renglones. Si el impuesto no
  /// es 0, el último es `IVA`.
  final List<(String, String)> renglones;
  final (String, String) total;
  final List<(String, String)> condiciones;
  final List<String> leyendas;

  /// Todos los textos, en el orden de la hoja.
  List<String> get textos => [
    negocio,
    ...contacto,
    folio,
    fecha,
    if (cliente.isNotEmpty) cliente,
    if (lugar.isNotEmpty) lugar,
    titulo,
    descripcion,
    for (final r in renglones) ...[r.$1, r.$2],
    total.$1,
    total.$2,
    for (final c in condiciones) ...[c.$1, c.$2],
    ...leyendas,
  ];
}

/// Reúne los textos de la hoja del cliente.
ContenidoHoja contenidoHoja(DatosPdf d) {
  final p = d.presentacion;
  return ContenidoHoja(
    negocio: d.negocio,
    contacto: d.contacto,
    folio: d.folio.isEmpty ? 'Borrador' : 'Folio ${d.folio}',
    fecha: d.fecha,
    cliente: d.cliente.isEmpty ? '' : 'Cliente: ${d.cliente}',
    lugar: d.lugar.isEmpty ? '' : 'Lugar de la obra: ${d.lugar}',
    titulo: d.titulo,
    descripcion: d.descripcion,
    renglones: [
      if (p.modo != ModoPresentacion.total)
        for (final i in p.items) (i.nombre, d.escribirDinero(i.centavos)),
      if (p.impuesto != 0) ('IVA', d.escribirDinero(p.impuesto)),
    ],
    total: ('Total', d.escribirDinero(p.total)),
    condiciones: d.condiciones,
    leyendas: [
      if (d.plano != null || d.montaje != null) leyendaIlustrativa,
      if (d.ejemplo) leyendaEjemplo,
    ],
  );
}

/// Textos de la hoja del taller; vacío si no hay hoja interna.
List<String> textosInterna(DatosPdf d) {
  final i = d.interna;
  if (i == null) return const [];
  return [
    avisoTaller,
    if (i.armado != null) ...[
      for (final m in i.armado!.marcas)
        ...filaMarca(m.marca, [
          m.nombre,
          m.material,
          '${m.cantidad}',
          m.largo ?? '',
          m.corte ?? '',
        ]),
    ],
    for (final t in i.tablas) ...[
      t.titulo,
      ...t.columnas,
      for (final f in t.filas) ...f,
    ],
  ];
}

/// Una fila de la lista de marcas: la letra primero.
List<String> filaMarca(String? marca, List<String> resto) => [
  marca ?? '',
  ...resto,
];

/// Encabezado de la lista de marcas.
const List<String> columnasMarcas = [
  'Marca',
  'Pieza',
  'Material',
  'Cant.',
  'Largo',
  'Corte',
];
