/// Catálogo de acabados del visor 3D (`docs/VISUAL.md` §3). Dart puro: lo leen
/// el visor del teléfono y el servidor de render.
library;

/// Material con el que se muestra el trabajo.
class Acabado {
  const Acabado({
    required this.id,
    required this.nombre,
    required this.color,
    required this.rugosidad,
    required this.metalico,
  });

  /// Clave estable (`negro_mate`).
  final String id;

  /// Nombre para el usuario.
  final String nombre;

  /// Color en `#rrggbb`.
  final String color;

  /// De 0 (espejo) a 1 (mate total).
  final double rugosidad;

  /// De 0 (pintura) a 1 (metal desnudo).
  final double metalico;

  @override
  bool operator ==(Object other) =>
      other is Acabado &&
      id == other.id &&
      nombre == other.nombre &&
      color == other.color &&
      rugosidad == other.rugosidad &&
      metalico == other.metalico;

  @override
  int get hashCode => Object.hash(id, nombre, color, rugosidad, metalico);
}

/// Los acabados iniciales, en el orden en que se ofrecen.
const List<Acabado> acabados = [
  Acabado(
    id: 'negro_mate',
    nombre: 'Negro mate',
    color: '#1b1b1d',
    rugosidad: 0.8,
    metalico: 0.2,
  ),
  Acabado(
    id: 'negro_brillante',
    nombre: 'Negro brillante',
    color: '#101012',
    rugosidad: 0.25,
    metalico: 0.3,
  ),
  Acabado(
    id: 'blanco',
    nombre: 'Blanco',
    color: '#f2f2ee',
    rugosidad: 0.5,
    metalico: 0.1,
  ),
  Acabado(
    id: 'gris',
    nombre: 'Gris',
    color: '#7a7d82',
    rugosidad: 0.6,
    metalico: 0.3,
  ),
  Acabado(
    id: 'cafe_oxido',
    nombre: 'Café óxido',
    color: '#6b3a24',
    rugosidad: 0.85,
    metalico: 0.2,
  ),
  Acabado(
    id: 'verde',
    nombre: 'Verde',
    color: '#2f5d3a',
    rugosidad: 0.55,
    metalico: 0.2,
  ),
  Acabado(
    id: 'primario_rojo',
    nombre: 'Primario rojo',
    color: '#8c2f26',
    rugosidad: 0.9,
    metalico: 0.1,
  ),
  Acabado(
    id: 'galvanizado',
    nombre: 'Galvanizado',
    color: '#a9aeb3',
    rugosidad: 0.45,
    metalico: 0.9,
  ),
];

/// Acabado que se usa mientras el usuario no elija otro.
final Acabado acabadoPorDefecto = acabados.first;

/// El acabado con ese [id], o null si no existe.
Acabado? acabadoPorId(String id) {
  for (final a in acabados) {
    if (a.id == id) return a;
  }
  return null;
}
