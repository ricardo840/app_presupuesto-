/// Marcas del plano de armado (`docs/VISUAL.md` §2.1): letras para las piezas
/// iguales y la lista que las explica. Función pura sobre el modelo de piezas.
library;

import '../../motor/catalogo/catalogo.dart';
import '../../motor/catalogo/derivados.dart';
import '../../motor/medicion/modelo.dart';

/// Una fila de la lista de armado: piezas iguales juntas.
class MarcaArmado {
  const MarcaArmado({
    required this.marca,
    required this.nombre,
    required this.material,
    required this.cantidad,
    required this.largo,
    required this.corte,
    this.esHerraje = false,
  });

  /// `A`, `B`… o `null` si ninguna pieza del grupo tiene posición (anclas) o
  /// si es un herraje: van en la lista pero no en el dibujo.
  final String? marca;

  /// Nombre de la pieza en palabras del taller (`Barrote`, `Marco`).
  final String nombre;

  /// Nombre del material en el catálogo.
  final String material;
  final int cantidad;

  /// Largo ya escrito en la unidad del usuario (`37 3/8"`); en una lámina,
  /// `ancho × alto`. `null` en un herraje.
  final String? largo;

  /// Corte ya escrito (`recto`, `45°`); `null` en láminas y herrajes.
  final String? corte;
  final bool esHerraje;
}

/// Un grupo de piezas iguales de perfil (mismo artículo, largo y corte) con
/// la letra que le toca en el armado.
class GrupoArmado {
  const GrupoArmado({
    required this.marca,
    required this.articulo,
    required this.largo,
    required this.corte,
    required this.cantidad,
  });

  /// `null` si ninguna pieza del grupo tiene posición (anclas).
  final String? marca;
  final String articulo;

  /// Largo de corte, en mm.
  final double largo;
  final TipoCorte corte;
  final int cantidad;
}

/// Los grupos de piezas del [modelo] con su letra, igual que en el plano de
/// armado: se dibujan las barras con extremos y cara de perfil mayor a 0.
List<GrupoArmado> gruposDeArmado(ModeloPiezas modelo, Catalogo catalogo) {
  final dibujados = <String>{};
  for (final p in modelo.piezas) {
    if (p.p0 == null || p.p1 == null) continue;
    final d = catalogo.derivados(p.articulo);
    if (d is DerivadosPerfil && d.caraMm > 0) dibujados.add(p.id);
  }
  return armarMarcas(
    modelo,
    catalogo: catalogo,
    dibujados: dibujados,
    escribirMedida: (_) => '',
    escribirCorte: (_) => '',
  ).grupos;
}

/// Nombre de una pieza según su grupo en el modelo.
String nombreDePieza(String grupo) {
  switch (grupo) {
    case 'marco':
      return 'Marco';
    case 'barrotes':
      return 'Barrote';
    case 'travesanos':
      return 'Travesaño';
    case 'anclas':
      return 'Ancla';
    case 'bastidor':
      return 'Bastidor';
    case 'zoclo':
      return 'Zoclo';
    case 'tablero':
      return 'Tablero';
  }
  final t = grupo.replaceAll('_', ' ').trim();
  return t.isEmpty ? t : '${t[0].toUpperCase()}${t.substring(1)}';
}

String _letra(int i) {
  var s = '';
  var n = i;
  do {
    s = String.fromCharCode(65 + n % 26) + s;
    n = n ~/ 26 - 1;
  } while (n >= 0);
  return s;
}

/// Las marcas del [modelo]. [dibujados] son los ids de las piezas que sí
/// tienen forma en el plano; el resultado trae además la marca de cada id.
({
  List<MarcaArmado> lista,
  Map<String, String> marcaDeId,
  List<GrupoArmado> grupos,
})
armarMarcas(
  ModeloPiezas modelo, {
  required Catalogo catalogo,
  required Set<String> dibujados,
  required String Function(double mm) escribirMedida,
  required String Function(TipoCorte corte) escribirCorte,
}) {
  final claves = <String>[];
  final datos = <String, _Grupo>{};

  _Grupo grupo(String clave, _Grupo Function() crear) {
    final g = datos[clave];
    if (g != null) return g;
    claves.add(clave);
    return datos[clave] = crear();
  }

  String redondeo(double v) => v.toStringAsFixed(2);

  for (final p in modelo.piezas) {
    final g = grupo(
      'p|${p.articulo}|${redondeo(p.largo)}|${p.corte.name}',
      () => _Grupo(
        nombre: nombreDePieza(p.grupo),
        material: catalogo.articulo(p.articulo).nombre,
        largo: escribirMedida(p.largo),
        corte: escribirCorte(p.corte),
        articulo: p.articulo,
        largoMm: p.largo,
        tipoCorte: p.corte,
      ),
    );
    g.cantidad += p.cantidad;
    if (dibujados.contains(p.id)) g.ids.add(p.id);
  }
  for (final p in modelo.paneles) {
    final g = grupo(
      'l|${p.articulo}|${redondeo(p.ancho)}|${redondeo(p.alto)}',
      () => _Grupo(
        nombre: nombreDePieza(p.grupo),
        material: catalogo.articulo(p.articulo).nombre,
        largo: '${escribirMedida(p.ancho)} × ${escribirMedida(p.alto)}',
        corte: null,
      ),
    );
    g.cantidad += p.cantidad;
    if (dibujados.contains(p.id)) g.ids.add(p.id);
  }

  final lista = <MarcaArmado>[];
  final marcaDeId = <String, String>{};
  final grupos = <GrupoArmado>[];
  var siguiente = 0;
  for (final c in claves) {
    final g = datos[c]!;
    final marca = g.ids.isEmpty ? null : _letra(siguiente++);
    if (marca != null) {
      for (final id in g.ids) {
        marcaDeId[id] = marca;
      }
    }
    if (g.articulo != null) {
      grupos.add(
        GrupoArmado(
          marca: marca,
          articulo: g.articulo!,
          largo: g.largoMm!,
          corte: g.tipoCorte!,
          cantidad: g.cantidad,
        ),
      );
    }
    lista.add(
      MarcaArmado(
        marca: marca,
        nombre: g.nombre,
        material: g.material,
        cantidad: g.cantidad,
        largo: g.largo,
        corte: g.corte,
      ),
    );
  }
  for (final h in modelo.herrajes) {
    lista.add(
      MarcaArmado(
        marca: null,
        nombre: 'Herraje',
        material: catalogo.articulo(h.articulo).nombre,
        cantidad: h.cantidad,
        largo: null,
        corte: null,
        esHerraje: true,
      ),
    );
  }
  return (lista: lista, marcaDeId: marcaDeId, grupos: grupos);
}

class _Grupo {
  _Grupo({
    required this.nombre,
    required this.material,
    required this.largo,
    required this.corte,
    this.articulo,
    this.largoMm,
    this.tipoCorte,
  });

  final String? articulo;
  final double? largoMm;
  final TipoCorte? tipoCorte;
  final String nombre;
  final String material;
  final String largo;
  final String? corte;
  int cantidad = 0;
  final List<String> ids = [];
}
