/// Datos del taller y condiciones con que se cotiza. Los guardan los ajustes
/// (`negocio` y `condiciones`) y los usará el PDF. Leer es tolerante: lo que
/// falta o viene mal toma su valor por defecto, nunca se lanza.
library;

import 'dart:convert';
import 'dart:typed_data';

String _texto(Object? v) => v is String ? v : '';

Map<Object?, Object?>? _mapa(Object? v) => v is Map ? v : null;

const Object _sinCambio = Object();

class DatosNegocio {
  const DatosNegocio({
    this.nombre = '',
    this.responsable = '',
    this.telefono = '',
    this.correo = '',
    this.direccion = '',
    this.logo,
  });

  factory DatosNegocio.fromJson(Object? json) {
    final m = _mapa(json);
    if (m == null) return const DatosNegocio();
    final logo = m['logo'];
    return DatosNegocio(
      nombre: _texto(m['nombre']),
      responsable: _texto(m['responsable']),
      telefono: _texto(m['telefono']),
      correo: _texto(m['correo']),
      direccion: _texto(m['direccion']),
      logo: logo is String && logo.isNotEmpty ? logo : null,
    );
  }

  final String nombre;
  final String responsable;
  final String telefono;
  final String correo;
  final String direccion;

  /// El logo como PNG en base64, dentro del mismo documento para que viaje
  /// en el respaldo (D-045).
  final String? logo;

  /// Los bytes del logo, o `null` si no hay o no se pueden leer.
  Uint8List? get logoPng {
    final l = logo;
    if (l == null) return null;
    try {
      final b = base64Decode(l);
      return b.isEmpty ? null : b;
    } on FormatException {
      return null;
    }
  }

  /// `logo` admite `null` para quitarlo; si no se pasa, se conserva.
  DatosNegocio copyWith({
    String? nombre,
    String? responsable,
    String? telefono,
    String? correo,
    String? direccion,
    Object? logo = _sinCambio,
  }) => DatosNegocio(
    nombre: nombre ?? this.nombre,
    responsable: responsable ?? this.responsable,
    telefono: telefono ?? this.telefono,
    correo: correo ?? this.correo,
    direccion: direccion ?? this.direccion,
    logo: identical(logo, _sinCambio) ? this.logo : logo as String?,
  );

  Map<String, Object?> toJson() => {
    'nombre': nombre,
    'responsable': responsable,
    'telefono': telefono,
    'correo': correo,
    'direccion': direccion,
    'logo': logo,
  };

  @override
  bool operator ==(Object other) =>
      other is DatosNegocio &&
      other.nombre == nombre &&
      other.responsable == responsable &&
      other.telefono == telefono &&
      other.correo == correo &&
      other.direccion == direccion &&
      other.logo == logo;

  @override
  int get hashCode =>
      Object.hash(nombre, responsable, telefono, correo, direccion, logo);
}

class Condiciones {
  const Condiciones({
    this.anticipo = 0.50,
    this.vigenciaDias = 15,
    this.tiempoEntrega = '',
    this.garantia = '',
    this.notas = '',
  });

  factory Condiciones.fromJson(Object? json) {
    final m = _mapa(json);
    if (m == null) return const Condiciones();
    const base = Condiciones();
    final a = m['anticipo'];
    final d = m['vigencia_dias'];
    return Condiciones(
      anticipo: a is num && a.isFinite && a >= 0 && a <= 1
          ? a.toDouble()
          : base.anticipo,
      vigenciaDias:
          d is num && d.isFinite && d == d.truncate() && d >= 1 && d <= 365
          ? d.toInt()
          : base.vigenciaDias,
      tiempoEntrega: _texto(m['tiempo_entrega']),
      garantia: _texto(m['garantia']),
      notas: _texto(m['notas']),
    );
  }

  /// Fracción de 0 a 1 (0.50 es 50 %).
  final double anticipo;
  final int vigenciaDias;
  final String tiempoEntrega;
  final String garantia;
  final String notas;

  Condiciones copyWith({
    double? anticipo,
    int? vigenciaDias,
    String? tiempoEntrega,
    String? garantia,
    String? notas,
  }) => Condiciones(
    anticipo: anticipo ?? this.anticipo,
    vigenciaDias: vigenciaDias ?? this.vigenciaDias,
    tiempoEntrega: tiempoEntrega ?? this.tiempoEntrega,
    garantia: garantia ?? this.garantia,
    notas: notas ?? this.notas,
  );

  Map<String, Object?> toJson() => {
    'anticipo': anticipo,
    'vigencia_dias': vigenciaDias,
    'tiempo_entrega': tiempoEntrega,
    'garantia': garantia,
    'notas': notas,
  };

  @override
  bool operator ==(Object other) =>
      other is Condiciones &&
      other.anticipo == anticipo &&
      other.vigenciaDias == vigenciaDias &&
      other.tiempoEntrega == tiempoEntrega &&
      other.garantia == garantia &&
      other.notas == notas;

  @override
  int get hashCode =>
      Object.hash(anticipo, vigenciaDias, tiempoEntrega, garantia, notas);
}
