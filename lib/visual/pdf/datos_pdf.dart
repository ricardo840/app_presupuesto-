/// Datos del PDF del presupuesto (`docs/VISUAL.md` §5). Todo llega ya escrito
/// por la interfaz: lo puro no lee el reloj ni formatea por su cuenta.
library;

import 'dart:typed_data';

import '../../motor/recetas/presentacion.dart';
import '../cortes/dibujo_cortes.dart';
import '../plano/plano.dart';

/// Letra incluida en `assets/fuentes/`, con acentos, ñ y el signo de pesos.
class FuentesPdf {
  const FuentesPdf({required this.normal, required this.negrita});

  final ByteData normal;
  final ByteData negrita;
}

/// Una tabla ya escrita para la hoja del taller.
class TablaPdf {
  const TablaPdf({
    required this.titulo,
    required this.columnas,
    required this.filas,
  });

  final String titulo;
  final List<String> columnas;
  final List<List<String>> filas;
}

/// Hoja solo para el herrero.
class PaginaInternaPdf {
  const PaginaInternaPdf({
    this.armado,
    this.tablas = const [],
    this.tramos = const [],
    this.esquinas = const [],
    this.escribirMedida,
  });

  /// Plano hecho con `OpcionesPlano.armado`: el dibujo con sus marcas y la
  /// lista de `plano.marcas`.
  final Plano? armado;

  /// Lista de compra y cortes por tramo con sobrantes.
  final List<TablaPdf> tablas;

  /// Dibujo de cada tramo y de cada esquina a inglete (D-047); van después
  /// de las tablas.
  final List<DibujoTramo> tramos;
  final List<EsquinaInglete> esquinas;

  /// Cómo se escribe una medida en los dibujos; sin ella, en milímetros.
  final String Function(double mm)? escribirMedida;
}

/// Todo lo que lleva el PDF del presupuesto.
class DatosPdf {
  const DatosPdf({
    required this.negocio,
    this.contacto = const [],
    this.logo,
    required this.folio,
    required this.fecha,
    this.cliente = '',
    this.lugar = '',
    required this.titulo,
    required this.descripcion,
    this.plano,
    this.montaje,
    required this.presentacion,
    required this.escribirDinero,
    this.condiciones = const [],
    this.ejemplo = false,
    this.interna,
  });

  /// Nombre del taller.
  final String negocio;

  /// Responsable, teléfono, correo, dirección; ya sin vacíos.
  final List<String> contacto;

  /// PNG o JPEG.
  final Uint8List? logo;

  /// Vacío = borrador: donde va el folio dice "Borrador".
  final String folio;
  final String fecha;
  final String cliente;
  final String lugar;
  final String titulo;
  final String descripcion;

  /// Plano del modo cliente, dibujado en vectores.
  final Plano? plano;

  /// Si viene, va en lugar del plano.
  final Uint8List? montaje;
  final Presentacion presentacion;
  final String Function(int centavos) escribirDinero;

  /// Ya escritas: `('Anticipo', '50 %')`.
  final List<(String, String)> condiciones;

  /// Agrega la leyenda "Precios de EJEMPLO".
  final bool ejemplo;

  /// `null` = una sola hoja.
  final PaginaInternaPdf? interna;
}
