/// Error esperado de la capa visual, con un código estable.
class ErrorVisual implements Exception {
  const ErrorVisual(this.codigo, {this.detalle});

  /// Código estable (p. ej. `puntos_invalidos`).
  final String codigo;

  /// Dato técnico; nunca texto para el usuario.
  final String? detalle;

  @override
  bool operator ==(Object other) =>
      other is ErrorVisual &&
      other.codigo == codigo &&
      other.detalle == detalle;

  @override
  int get hashCode => Object.hash(codigo, detalle);

  @override
  String toString() =>
      'ErrorVisual($codigo${detalle != null ? ', detalle: $detalle' : ''})';
}
