/// Operaciones puras sobre la forma de cobrar que se está editando.
library;

import '../../motor/recetas/nombres.dart';
import '../../motor/recetas/receta.dart';

Receta copiarReceta(
  Receta r, {
  String? clave,
  String? nombre,
  String? descripcion,
  RedondeoTotal? redondeo,
  List<Concepto>? conceptos,
}) => Receta(
  clave: clave ?? r.clave,
  nombre: nombre ?? r.nombre,
  version: r.version,
  descripcion: descripcion ?? r.descripcion,
  redondeoTotal: redondeo ?? r.redondeoTotal,
  conceptos: conceptos ?? r.conceptos,
);

/// Sube (`-1`) o baja (`1`) el renglón [i]; no hace nada en los extremos.
Receta moverRenglon(Receta r, int i, int paso) {
  final j = i + paso;
  if (i < 0 || i >= r.conceptos.length || j < 0 || j >= r.conceptos.length) {
    return r;
  }
  final l = [...r.conceptos];
  final c = l.removeAt(i);
  l.insert(j, c);
  return copiarReceta(r, conceptos: l);
}

Receta quitarRenglon(Receta r, int i) =>
    copiarReceta(r, conceptos: [...r.conceptos]..removeAt(i));

/// Reemplaza el renglón [i], o agrega al final si [i] es `null`.
Receta ponerRenglon(Receta r, int? i, Concepto c) {
  final l = [...r.conceptos];
  if (i == null) {
    l.add(c);
  } else {
    l[i] = c;
  }
  return copiarReceta(r, conceptos: l);
}

/// Lo mismo que [Receta.==] pero sin mirar la versión.
bool mismaReceta(Receta a, Receta b) =>
    Receta(
      clave: a.clave,
      nombre: a.nombre,
      version: b.version,
      descripcion: a.descripcion,
      redondeoTotal: a.redondeoTotal,
      conceptos: a.conceptos,
    ) ==
    b;

/// Clave nueva para un renglón: sale del nombre y no choca con [ocupadas].
String claveDeRenglon(String nombre, Set<String> ocupadas) =>
    clavePara(nombre, ocupadas);
