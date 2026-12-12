/// Error esperado de la capa de datos, con un código estable.
class ErrorDatos implements Exception {
  const ErrorDatos(this.codigo, {this.detalle});

  /// Código estable (p. ej. `documento_invalido`, `documento_mas_nuevo`).
  final String codigo;

  /// Dato técnico; nunca texto para el usuario.
  final String? detalle;

  @override
  bool operator ==(Object other) =>
      other is ErrorDatos && other.codigo == codigo && other.detalle == detalle;

  @override
  int get hashCode => Object.hash(codigo, detalle);

  @override
  String toString() =>
      'ErrorDatos($codigo${detalle != null ? ', detalle: $detalle' : ''})';
}
