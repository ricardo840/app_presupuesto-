/// Lo que la app le dice al visor 3D y lo que el visor le contesta
/// (`docs/VISUAL.md` §3). Funciones puras: dan el texto de JavaScript que se
/// ejecuta en la página y leen los mensajes que ella manda de vuelta.
library;

import 'dart:convert';

import 'acabados.dart';
import 'escena.dart';

/// Posiciones de cámara que conoce el visor.
enum VistaVisor {
  frente('frente'),
  tresCuartos('tres_cuartos');

  const VistaVisor(this.clave);

  /// Lo que entiende `visor.fijarVista`.
  final String clave;
}

/// `visor.cargarEscena(...)`: reemplaza todo lo dibujado.
String llamadaCargarEscena(Escena escena) =>
    'visor.cargarEscena(${jsonEncode(escena.toJson())})';

/// `visor.fijarAcabado(...)`: cambia el material sin recargar.
String llamadaFijarAcabado(Acabado acabado) =>
    'visor.fijarAcabado(${jsonEncode({'id': acabado.id, 'color': acabado.color, 'rugosidad': acabado.rugosidad, 'metalico': acabado.metalico})})';

/// `visor.fijarVista(...)`: mueve la cámara.
String llamadaFijarVista(VistaVisor vista) =>
    'visor.fijarVista(${jsonEncode(vista.clave)})';

/// `visor.abrirHojas(...)`: [grados] de 0 a 90.
String llamadaAbrirHojas(double grados) =>
    'visor.abrirHojas(${jsonEncode(grados)})';

/// `visor.capturar(...)`: el visor contesta con un [MensajeCaptura].
String llamadaCapturar({
  required int ancho,
  required int alto,
  bool transparente = false,
}) =>
    'visor.capturar(${jsonEncode({'ancho': ancho, 'alto': alto, 'transparente': transparente})})';

/// Mensaje que manda el visor a la app.
sealed class MensajeVisor {
  const MensajeVisor();
}

/// La página cargó y ya acepta llamadas.
class MensajeListo extends MensajeVisor {
  const MensajeListo();
}

/// La escena se dibujó con [elementos] elementos.
class MensajeEscenaCargada extends MensajeVisor {
  const MensajeEscenaCargada(this.elementos);

  final int elementos;
}

/// Respuesta de `capturar`: un PNG en base64.
class MensajeCaptura extends MensajeVisor {
  const MensajeCaptura(this.png);

  final String png;
}

/// Algo falló dentro del visor.
class MensajeError extends MensajeVisor {
  const MensajeError(this.mensaje);

  final String mensaje;
}

/// Lee un mensaje del visor, o `null` si no es uno de los cuatro conocidos o
/// viene mal formado.
MensajeVisor? leerMensajeVisor(String texto) {
  final Object? dato;
  try {
    dato = jsonDecode(texto);
  } on FormatException {
    return null;
  }
  if (dato is! Map) return null;
  switch (dato['tipo']) {
    case 'listo':
      return const MensajeListo();
    case 'escena_cargada':
      final n = dato['elementos'];
      return n is num ? MensajeEscenaCargada(n.toInt()) : null;
    case 'captura':
      final png = dato['png'];
      return png is String ? MensajeCaptura(png) : null;
    case 'error':
      final m = dato['mensaje'];
      return m is String ? MensajeError(m) : null;
    default:
      return null;
  }
}
