/// Textos de la pantalla de montaje sobre la foto.
library;

abstract final class TextosMontaje {
  static const String titulo = 'Montaje sobre la foto';
  static const String preguntaFoto = '¿De dónde sale la foto del lugar?';
  static const String tomarFoto = 'Tomar foto';
  static const String elegirGaleria = 'Elegir de la galería';
  static const String cambiarFoto = 'Cambiar foto';
  static const String sinSelector =
      'En este equipo no se puede tomar ni elegir una foto. Usa el teléfono.';
  static const String sinTrabajo =
      'No se encontró el dibujo de este trabajo. Revisa sus medidas.';
  static const String cargando = 'Cargando…';
  static const String ayuda =
      'Arrastra cada punto a una esquina del hueco. Se mira con lupa.';
  static const String opacidad = 'Opacidad';
  static const String acabado = 'Acabado';
  static const String leyenda = 'Imagen ilustrativa';
  static const String guardar = 'Guardar';
  static const String guardando = 'Guardando…';
  static const String guardado = 'Montaje guardado';
  static const String fotoInvalida =
      'No se pudo leer esa foto. Prueba con otra.';
  static const String noSeGuardo =
      'No se pudo guardar el montaje. Inténtalo otra vez.';

  static String etiquetaPunto(int numero) => 'Esquina $numero de 4';

  static const Map<String, String> acabados = {
    'negro': 'Negro',
    'gris': 'Gris',
    'blanco': 'Blanco',
    'cafe': 'Café',
  };
}
