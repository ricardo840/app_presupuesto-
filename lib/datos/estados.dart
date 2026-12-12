import 'error_datos.dart';

/// Un registro es un trabajo real o un modelo reutilizable (sin estado).
enum TipoRegistro {
  trabajo('trabajo'),
  modelo('modelo');

  const TipoRegistro(this.clave);

  /// Texto que se guarda en la base.
  final String clave;

  static TipoRegistro? porClave(String? clave) {
    for (final t in values) {
      if (t.clave == clave) return t;
    }
    return null;
  }
}

/// Estados de un trabajo (docs/MODELO_DE_DATOS.md §3).
enum EstadoTrabajo {
  borrador('borrador'),
  enviado('enviado'),
  aprobado('aprobado'),
  enProceso('en_proceso'),
  terminado('terminado'),
  rechazado('rechazado');

  const EstadoTrabajo(this.clave);

  /// Texto que se guarda en la base.
  final String clave;

  static EstadoTrabajo? porClave(String? clave) {
    for (final e in values) {
      if (e.clave == clave) return e;
    }
    return null;
  }

  /// `terminado` y `rechazado` no avanzan más.
  bool get esFinal => this == terminado || this == rechazado;
}

const Map<EstadoTrabajo, Set<EstadoTrabajo>> _siguientes = {
  EstadoTrabajo.borrador: {EstadoTrabajo.enviado},
  EstadoTrabajo.enviado: {EstadoTrabajo.aprobado, EstadoTrabajo.rechazado},
  EstadoTrabajo.aprobado: {EstadoTrabajo.enProceso, EstadoTrabajo.rechazado},
  EstadoTrabajo.enProceso: {EstadoTrabajo.terminado},
};

bool transicionValida(EstadoTrabajo de, EstadoTrabajo a) =>
    _siguientes[de]?.contains(a) ?? false;

/// Rechaza con `transicion_invalida` cualquier paso que no esté en §3.
void comprobarTransicion(EstadoTrabajo de, EstadoTrabajo a) {
  if (!transicionValida(de, a)) {
    throw ErrorDatos(
      'transicion_invalida',
      detalle: '${de.clave} → ${a.clave}',
    );
  }
}
