/// Reglas puras de nombres, usos y opciones para tarifas y datos del trabajo.
/// Las claves internas nunca llegan a la pantalla.
library;

import 'dart:collection';

import '../../datos/modelos/configuracion.dart';
import '../../motor/error_motor.dart';
import '../../motor/recetas/nombres.dart';
import '../../motor/recetas/sintaxis.dart';

enum ProblemaNombre { vacio, sinLetras, repetido, reservado }

final RegExp _letraONumero = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Anota la primera clave que `clavePara` prueba: la del nombre tal cual,
/// antes de añadirle `_2` por estar ocupada o reservada.
class _PrimeraClave extends SetBase<String> {
  String? primera;

  @override
  bool contains(Object? valor) {
    primera ??= valor as String;
    return false;
  }

  @override
  bool add(String valor) => false;

  @override
  Iterator<String> get iterator => const <String>[].iterator;

  @override
  int get length => 0;

  @override
  String? lookup(Object? valor) => null;

  @override
  bool remove(Object? valor) => false;

  @override
  Set<String> toSet() => <String>{};
}

/// La clave que daría [nombre] sin sufijos de desempate.
String claveBase(String nombre) {
  final registro = _PrimeraClave();
  clavePara(nombre, registro);
  return registro.primera!;
}

/// Revisa un nombre nuevo contra las claves [ocupadas]. `null` si sirve.
ProblemaNombre? revisarNombre(String nombre, Set<String> ocupadas) {
  final t = nombre.trim();
  if (t.isEmpty) return ProblemaNombre.vacio;
  if (!_letraONumero.hasMatch(t)) return ProblemaNombre.sinLetras;
  final clave = claveBase(t);
  if (esNombreReservado(clave)) return ProblemaNombre.reservado;
  if (ocupadas.contains(clave)) return ProblemaNombre.repetido;
  return null;
}

/// Claves ya tomadas: tarifas, datos del trabajo y conceptos de las formas.
Set<String> clavesOcupadas({
  required List<Tarifa> tarifas,
  required List<CampoTrabajo> campos,
  required List<RecetaGuardada> formas,
}) => {
  // También el nombre que ve el usuario: dos nombres que se leen igual no
  // pueden convivir aunque su clave interna sea otra.
  for (final t in tarifas) ...[t.clave, claveBase(t.nombre)],
  for (final c in campos) ...[c.clave, claveBase(c.nombre)],
  for (final f in formas)
    for (final c in f.receta.conceptos) c.clave,
};

/// Nombres (ordenados) de las formas de cobrar cuyas fórmulas usan [clave].
List<String> formasQueUsan(String clave, List<RecetaGuardada> formas) {
  final nombres = <String>[];
  for (final f in formas) {
    final usa = f.receta.conceptos.any(
      (c) =>
          _nombra(c.formula, clave) ||
          (c.condicion != null && _nombra(c.condicion!, clave)),
    );
    if (usa) nombres.add(f.receta.nombre);
  }
  nombres.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return nombres;
}

bool _nombra(String formula, String clave) {
  try {
    return nombresDe(analizarFormula(formula)).variables.containsKey(clave);
  } on ErrorMotor {
    return false;
  }
}

enum ProblemaOpciones { sinOpciones, vacia, repetida }

/// Revisa las opciones de una lista: al menos una, ninguna vacía, sin
/// repetir (sin importar mayúsculas).
ProblemaOpciones? revisarOpciones(List<String> opciones) {
  if (opciones.isEmpty) return ProblemaOpciones.sinOpciones;
  final vistas = <String>{};
  for (final o in opciones) {
    final t = o.trim();
    if (t.isEmpty) return ProblemaOpciones.vacia;
    if (!vistas.add(t.toLowerCase())) return ProblemaOpciones.repetida;
  }
  return null;
}
