/// Instantánea de una opción congelada (`docs/MODELO_DE_DATOS.md` §4):
/// todo lo necesario para reproducir el presupuesto sin depender de nada más.
library;

import '../../motor/error_motor.dart';
import '../../motor/presupuesto.dart';
import '../../motor/recetas/presentacion.dart';
import '../convertidores.dart';
import '../error_datos.dart';

/// Versión del documento que esta app escribe y sabe leer.
const int versionInstantanea = 1;

Never _invalida(String detalle) =>
    throw ErrorDatos('instantanea_invalida', detalle: detalle);

Map<String, Object?> _objeto(Object? v, String ruta) {
  if (v is! Map || v.keys.any((k) => k is! String)) _invalida(ruta);
  return v.cast<String, Object?>();
}

class Instantanea {
  /// La fecha se trunca a milisegundos para que escribir y leer dé lo mismo.
  Instantanea({
    required DateTime congeladaEn,
    required this.entrada,
    required this.resultado,
    this.presentacion,
  }) : congeladaEn = DateTime.fromMillisecondsSinceEpoch(
         congeladaEn.millisecondsSinceEpoch,
         isUtc: true,
       );

  /// Una versión mayor da `documento_mas_nuevo`; un documento mal formado,
  /// `instantanea_invalida` con el código y la ruta del error del motor.
  factory Instantanea.fromJson(Map<String, Object?> json) {
    final version = json['version'];
    if (version != null && version is! num) _invalida('version');
    if (version is num && version > versionInstantanea) {
      throw ErrorDatos('documento_mas_nuevo', detalle: '$version');
    }
    final fecha = json['congelada_en'];
    final instante = fecha is String ? DateTime.tryParse(fecha) : null;
    if (instante == null) _invalida('congelada_en');
    try {
      final pres = json['presentacion'];
      return Instantanea(
        congeladaEn: instante,
        entrada: EntradaPresupuesto.fromJson(
          _objeto(json['entrada'], 'entrada'),
        ),
        resultado: ResultadoPresupuesto.fromJson(
          _objeto(json['resultado'], 'resultado'),
        ),
        presentacion: pres == null
            ? null
            : Presentacion.fromJson(_objeto(pres, 'presentacion')),
      );
    } on ErrorMotor catch (e) {
      _invalida('${e.codigo}${e.detalle == null ? '' : ' ${e.detalle}'}');
    } on TypeError {
      _invalida('forma');
    }
  }

  final DateTime congeladaEn;
  final EntradaPresupuesto entrada;
  final ResultadoPresupuesto resultado;

  /// `null` si el resultado tiene errores.
  final Presentacion? presentacion;

  Map<String, Object?> toJson() => {
    'version': versionInstantanea,
    'congelada_en': const FechaUtc().toSql(congeladaEn),
    'entrada': entrada.toJson(),
    'resultado': resultado.toJson(),
    'presentacion': presentacion?.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is Instantanea &&
      other.congeladaEn == congeladaEn &&
      other.entrada == entrada &&
      other.resultado == resultado &&
      other.presentacion == presentacion;

  @override
  int get hashCode =>
      Object.hash(congeladaEn, entrada, resultado, presentacion);
}
