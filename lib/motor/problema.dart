/// Problemas que el motor devuelve en lugar de lanzar (`docs/ARQUITECTURA.md` §3).
library;

import 'package:collection/collection.dart';

import 'lectura_json.dart';

/// Un error impide calcular; una advertencia solo avisa.
enum Gravedad { error, advertencia }

/// Error o advertencia con un código estable de la especificación.
///
/// No lleva texto para el usuario: la interfaz traduce [codigo].
class Problema {
  const Problema(
    this.codigo, {
    this.gravedad = Gravedad.error,
    this.parametro,
    this.detalle,
    this.lugar,
    this.posicion,
    this.datos = const {},
  });

  /// Lee lo que escribe [toJson]. [base] es la ruta de este objeto, para los
  /// errores de lectura (`resultado_invalido`).
  factory Problema.fromJson(Map<String, Object?> json, [String base = '']) {
    final datos = json['datos'] == null
        ? const <String, Object>{}
        : {
            for (final e in mapaCampo(json, 'datos', base).entries)
              e.key: valorJson(
                e.value,
                rutaJson(rutaJson(base, 'datos'), e.key),
              ),
          };
    return Problema(
      textoJson(json, 'codigo', base),
      gravedad: enumJson(Gravedad.values, json, 'gravedad', base),
      parametro: textoJsonOpc(json, 'parametro', base),
      detalle: textoJsonOpc(json, 'detalle', base),
      lugar: textoJsonOpc(json, 'lugar', base),
      posicion: enteroJsonOpc(json, 'posicion', base),
      datos: datos,
    );
  }

  /// Código estable, por ejemplo `fuera_de_rango`.
  final String codigo;
  final Gravedad gravedad;

  /// Parámetro al que se refiere; en listas, con índice: `piezas[2].largo`.
  final String? parametro;

  /// Dato técnico que ayuda a ubicarlo (una clave, un valor); no es para el usuario.
  final String? detalle;

  /// Dónde está, dentro de la forma de cobrar: `conceptos[2].formula`.
  final String? lugar;

  /// Posición dentro de la fórmula, cuando aplica.
  final int? posicion;

  /// Datos de una advertencia de medición (textos o números).
  final Map<String, Object> datos;

  bool get esError => gravedad == Gravedad.error;

  Map<String, Object?> toJson() => {
    'codigo': codigo,
    'gravedad': gravedad.name,
    if (parametro != null) 'parametro': parametro,
    if (detalle != null) 'detalle': detalle,
    if (lugar != null) 'lugar': lugar,
    if (posicion != null) 'posicion': posicion,
    if (datos.isNotEmpty) 'datos': datos,
  };

  @override
  bool operator ==(Object other) =>
      other is Problema &&
      codigo == other.codigo &&
      gravedad == other.gravedad &&
      parametro == other.parametro &&
      detalle == other.detalle &&
      lugar == other.lugar &&
      posicion == other.posicion &&
      const DeepCollectionEquality().equals(datos, other.datos);

  @override
  int get hashCode => Object.hash(
    codigo,
    gravedad,
    parametro,
    detalle,
    lugar,
    posicion,
    const DeepCollectionEquality().hash(datos),
  );

  @override
  String toString() =>
      'Problema($codigo, ${gravedad.name}'
      '${parametro != null ? ', $parametro' : ''}'
      '${detalle != null ? ', $detalle' : ''}'
      '${lugar != null ? ', $lugar' : ''}'
      '${posicion != null ? ', pos $posicion' : ''}'
      '${datos.isNotEmpty ? ', $datos' : ''})';
}
