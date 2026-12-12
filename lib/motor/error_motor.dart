/// Error esperado del motor, con un código estable de la especificación.
class ErrorMotor implements Exception {
  const ErrorMotor(this.codigo, {this.detalle, this.posicion, this.lugar});

  /// Código estable (p. ej. `sintaxis`, `articulo_desconocido`).
  final String codigo;

  /// Dato técnico (nombre, clave); nunca texto para el usuario.
  final String? detalle;

  /// Posición en la fórmula, cuando aplica.
  final int? posicion;

  /// Dónde ocurrió, con el formato del documento: `conceptos[2].formula`,
  /// `parametros.merma`, `redondeo_total`.
  final String? lugar;

  /// Copia con [lugar]; conserva la posición propia si ya la trae.
  ErrorMotor en(String lugar, {int? posicion}) => ErrorMotor(
    codigo,
    detalle: detalle,
    posicion: this.posicion ?? posicion,
    lugar: lugar,
  );

  @override
  bool operator ==(Object other) =>
      other is ErrorMotor &&
      other.codigo == codigo &&
      other.detalle == detalle &&
      other.posicion == posicion &&
      other.lugar == lugar;

  @override
  int get hashCode => Object.hash(codigo, detalle, posicion, lugar);

  @override
  String toString() =>
      'ErrorMotor($codigo${detalle != null ? ', detalle: $detalle' : ''}'
      '${posicion != null ? ', posicion: $posicion' : ''}'
      '${lugar != null ? ', lugar: $lugar' : ''})';
}
