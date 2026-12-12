/// Validación de una receta (`docs/MOTOR_RECETAS.md` §5, pasos 1 a 3):
/// estructura, nombres, sintaxis y referencias. No ordena ni evalúa.
library;

import '../error_motor.dart';
import 'evaluador.dart' show funcionesFormula;
import 'nombres.dart';
import 'receta.dart';
import 'sintaxis.dart';

/// Un concepto ya revisado.
class ConceptoValidado {
  ConceptoValidado({
    required this.indice,
    required this.concepto,
    required this.categoria,
    required this.formula,
    required this.condicion,
    required this.usadosFormula,
    required this.usadosCondicion,
    required this.fijo,
  });

  /// Lugar del concepto en la receta.
  final int indice;
  final Concepto concepto;
  final Categoria categoria;
  final Nodo formula;

  /// `null` si no tiene condición, o si está vacía.
  final Nodo? condicion;
  final NombresFormula usadosFormula;
  final NombresFormula? usadosCondicion;

  /// Si los ajustes lo fijan a mano: su fórmula y su condición se ignoran.
  final bool fijo;
}

class LineaExtraValidada {
  const LineaExtraValidada(this.linea, this.categoria);
  final LineaExtra linea;
  final Categoria categoria;
}

/// Resultado de [validarReceta]; listo para ordenar y evaluar.
class RecetaValidada {
  RecetaValidada({
    required this.receta,
    required List<ConceptoValidado> conceptos,
    required List<LineaExtraValidada> lineasExtra,
    required Map<String, Object> parametros,
    required Map<String, Object> datosTrabajo,
    required Map<String, double> lineasFijas,
  }) : conceptos = List.unmodifiable(conceptos),
       lineasExtra = List.unmodifiable(lineasExtra),
       parametros = Map.unmodifiable(parametros),
       datosTrabajo = Map.unmodifiable(datosTrabajo),
       lineasFijas = Map.unmodifiable(lineasFijas);

  final Receta receta;
  final List<ConceptoValidado> conceptos;
  final List<LineaExtraValidada> lineasExtra;

  /// Con los ajustes ya encima. Los números van como `double`.
  final Map<String, Object> parametros;
  final Map<String, Object> datosTrabajo;

  /// Valor fijado a mano por clave de concepto, en pesos.
  final Map<String, double> lineasFijas;
}

/// Número finito, booleano o cadena; `null` si el valor no sirve.
Object? _valorValido(Object? v) {
  if (v is num) return v.isFinite ? v.toDouble() : null;
  if (v is bool || v is String) return v;
  return null;
}

Never _fallar(String codigo, String lugar, {String? detalle, int? posicion}) =>
    throw ErrorMotor(
      codigo,
      detalle: detalle,
      posicion: posicion,
      lugar: lugar,
    );

void _nombre(String nombre, Set<String> ocupados, String lugar) {
  try {
    comprobarNombre(nombre, ocupados);
  } on ErrorMotor catch (e) {
    throw e.en(lugar);
  }
}

/// Revisa [receta] con los valores de [parametros] y [datosTrabajo] y los
/// [ajustes] del presupuesto. El primer error detiene el proceso y trae su
/// `lugar`.
RecetaValidada validarReceta(
  Receta receta, {
  required Map<String, Object?> parametros,
  required Map<String, Object?> datosTrabajo,
  Ajustes ajustes = const Ajustes(),
}) {
  // 1a. redondeo del total
  final m = receta.redondeoTotal.multiplo;
  if (!(m.isFinite && m > 0)) {
    _fallar('redondeo_invalido', 'redondeo_total', detalle: '$m');
  }

  // 1b. parámetros y datos del trabajo
  final ocupados = <String>{};
  Map<String, Object> leer(Map<String, Object?> origen, String prefijo) {
    final salida = <String, Object>{};
    for (final e in origen.entries) {
      final lugar = '$prefijo.${e.key}';
      _nombre(e.key, ocupados, lugar);
      final v = _valorValido(e.value);
      if (v == null) _fallar('valor_invalido', lugar, detalle: e.key);
      ocupados.add(e.key);
      salida[e.key] = v;
    }
    return salida;
  }

  final params = leer(parametros, 'parametros');
  final datos = leer(datosTrabajo, 'datos_trabajo');

  // 1c. conceptos
  final categorias = <Categoria>[];
  final clavesConcepto = <String>{};
  for (var i = 0; i < receta.conceptos.length; i++) {
    final c = receta.conceptos[i];
    final lugar = 'conceptos[$i]';
    if (!esClaveValida(c.clave)) {
      _fallar('clave_invalida', lugar, detalle: c.clave);
    }
    final cat = Categoria.porClave(c.categoria);
    if (cat == null) _fallar('categoria_invalida', lugar, detalle: c.categoria);
    _nombre(c.clave, ocupados, lugar);
    ocupados.add(c.clave);
    clavesConcepto.add(c.clave);
    categorias.add(cat);
  }

  // 1d. líneas extra
  final extras = <LineaExtraValidada>[];
  for (var i = 0; i < ajustes.lineasExtra.length; i++) {
    final l = ajustes.lineasExtra[i];
    final lugar = 'lineas_extra[$i]';
    if (!esClaveValida(l.clave)) {
      _fallar('clave_invalida', lugar, detalle: l.clave);
    }
    final cat = Categoria.porClave(l.categoria);
    if (cat == null || !cat.esDinero) {
      _fallar('categoria_invalida', lugar, detalle: l.categoria);
    }
    _nombre(l.clave, ocupados, lugar);
    if (!l.valor.isFinite) _fallar('valor_invalido', lugar, detalle: l.clave);
    ocupados.add(l.clave);
    extras.add(LineaExtraValidada(l, cat));
  }

  // 1e. ajustes de parámetros y líneas fijas
  final finales = Map<String, Object>.of(params);
  for (final e in ajustes.parametros.entries) {
    final lugar = 'ajustes.parametros.${e.key}';
    if (!params.containsKey(e.key)) {
      _fallar('parametro_desconocido', lugar, detalle: e.key);
    }
    final v = _valorValido(e.value);
    if (v == null) _fallar('valor_invalido', lugar, detalle: e.key);
    finales[e.key] = v;
  }
  final fijas = <String, double>{};
  for (final e in ajustes.lineasFijas.entries) {
    final lugar = 'ajustes.lineas_fijas.${e.key}';
    if (!clavesConcepto.contains(e.key)) {
      _fallar('linea_fija_desconocida', lugar, detalle: e.key);
    }
    if (!e.value.isFinite) _fallar('valor_invalido', lugar, detalle: e.key);
    fijas[e.key] = e.value;
  }

  // 2. sintaxis de todos los conceptos
  final arboles = <(Nodo, Nodo?)>[];
  for (var i = 0; i < receta.conceptos.length; i++) {
    final c = receta.conceptos[i];
    Nodo formula;
    try {
      formula = analizarFormula(c.formula);
    } on ErrorMotor catch (e) {
      throw e.en('conceptos[$i].formula');
    }
    Nodo? condicion;
    final texto = c.condicion;
    if (texto != null && texto.trim().isNotEmpty) {
      try {
        condicion = analizarFormula(texto);
      } on ErrorMotor catch (e) {
        throw e.en('conceptos[$i].condicion');
      }
    }
    arboles.add((formula, condicion));
  }

  // 3. referencias
  final conocidos = <String>{
    ...ocupados,
    ...agregados,
    ...cantidadesEstandar,
    'tipo',
  };
  final validados = <ConceptoValidado>[];
  for (var i = 0; i < receta.conceptos.length; i++) {
    final c = receta.conceptos[i];
    final (formula, condicion) = arboles[i];
    final usadosF = nombresDe(formula);
    final usadosC = condicion == null ? null : nombresDe(condicion);
    final fijo = fijas.containsKey(c.clave);
    if (!fijo) {
      final partes = [
        ('formula', usadosF),
        if (usadosC != null) ('condicion', usadosC),
      ];
      for (final (donde, usados) in partes) {
        for (final f in usados.funciones.entries) {
          if (!funcionesFormula.contains(f.key)) {
            _fallar(
              'funcion_desconocida',
              'conceptos[$i].$donde',
              detalle: f.key,
              posicion: f.value,
            );
          }
        }
      }
      for (final (donde, usados) in partes) {
        for (final v in usados.variables.entries) {
          if (!conocidos.contains(v.key) && !v.key.startsWith('x_')) {
            _fallar(
              'variable_desconocida',
              'conceptos[$i].$donde',
              detalle: v.key,
              posicion: v.value,
            );
          }
        }
      }
    }
    validados.add(
      ConceptoValidado(
        indice: i,
        concepto: c,
        categoria: categorias[i],
        formula: formula,
        condicion: condicion,
        usadosFormula: usadosF,
        usadosCondicion: usadosC,
        fijo: fijo,
      ),
    );
  }

  return RecetaValidada(
    receta: receta,
    conceptos: validados,
    lineasExtra: extras,
    parametros: finales,
    datosTrabajo: datos,
    lineasFijas: fijas,
  );
}
