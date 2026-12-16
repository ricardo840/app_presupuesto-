/// Lógica pura del montaje sobre la foto: puntos iniciales, conversión entre
/// pantalla, foto y fracciones, y los datos que se guardan con la foto.
library;

import 'dart:math' as math;
import 'dart:ui';

import '../../visual/plano/pintor_plano.dart';

/// Qué tanto de la foto ocupa el rectángulo inicial.
const double _ocupacionInicial = 0.6;

/// Acabados del dibujo: solo cambian el color de relleno de los perfiles.
enum Acabado {
  negro('negro', Color(0xFF1B1B1B)),
  gris('gris', Color(0xFF7A7F85)),
  blanco('blanco', Color(0xFFF2F2F2)),
  cafe('cafe', Color(0xFF6B4226));

  const Acabado(this.clave, this.color);

  /// Lo que se guarda en `datos`.
  final String clave;
  final Color color;
}

/// Rectángulo centrado en la foto, con la proporción del dibujo, que ocupa a
/// lo mucho el 60 % del ancho y del alto. Puntos en píxeles de la foto, en el
/// orden sup-izq, sup-der, inf-der, inf-izq.
List<Offset> puntosIniciales(Size foto, Size dibujo) {
  final k = math.min(
    foto.width * _ocupacionInicial / dibujo.width,
    foto.height * _ocupacionInicial / dibujo.height,
  );
  return Rect.fromCenter(
    center: Offset(foto.width / 2, foto.height / 2),
    width: dibujo.width * k,
    height: dibujo.height * k,
  ).esquinas;
}

extension on Rect {
  List<Offset> get esquinas => [topLeft, topRight, bottomRight, bottomLeft];
}

/// Dónde cae la foto, ajustada y centrada en [area] sin recortarse.
Rect rectDeLaFoto(Size foto, Size area) {
  final k = math.min(area.width / foto.width, area.height / foto.height);
  return Rect.fromCenter(
    center: Offset(area.width / 2, area.height / 2),
    width: foto.width * k,
    height: foto.height * k,
  );
}

/// De un punto de la pantalla a píxeles de la foto, dentro de ella.
Offset pantallaAFoto(Offset p, Rect rectFoto, Size foto) => Offset(
  ((p.dx - rectFoto.left) / rectFoto.width * foto.width).clamp(0, foto.width),
  ((p.dy - rectFoto.top) / rectFoto.height * foto.height).clamp(0, foto.height),
);

/// De píxeles de la foto a un punto de la pantalla.
Offset fotoAPantalla(Offset p, Rect rectFoto, Size foto) => Offset(
  rectFoto.left + p.dx / foto.width * rectFoto.width,
  rectFoto.top + p.dy / foto.height * rectFoto.height,
);

/// De píxeles de la foto a fracciones (0 a 1) de su ancho y alto.
List<Offset> aFracciones(List<Offset> puntos, Size foto) => [
  for (final p in puntos) Offset(p.dx / foto.width, p.dy / foto.height),
];

/// De fracciones a píxeles de la foto.
List<Offset> dePixeles(List<Offset> fracciones, Size foto) => [
  for (final f in fracciones) Offset(f.dx * foto.width, f.dy * foto.height),
];

/// `datos` de la foto `montaje`: los cuatro puntos en fracciones, en el orden
/// sup-izq, sup-der, inf-der, inf-izq, la opacidad y el acabado.
Map<String, Object?> datosDelMontaje({
  required List<Offset> puntos,
  required Size foto,
  required double opacidad,
  required Acabado acabado,
}) => {
  'puntos': [
    for (final f in aFracciones(puntos, foto)) [f.dx, f.dy],
  ],
  'opacidad': opacidad,
  'acabado': acabado.clave,
};

/// Colores del dibujo según el acabado: perfiles del color elegido, láminas
/// un poco más claras y un contorno que se distingue del relleno.
EstiloPlano estiloDeAcabado(Acabado a) {
  final claro = a.color.computeLuminance() > 0.3;
  final contorno = claro ? const Color(0xFF202020) : const Color(0xFFB0B0B0);
  return EstiloPlano(
    perfil: a.color,
    lamina: Color.lerp(a.color, const Color(0xFFFFFFFF), 0.3)!,
    contorno: contorno,
    cota: contorno,
    texto: contorno,
    fondo: const Color(0x00000000),
  );
}
