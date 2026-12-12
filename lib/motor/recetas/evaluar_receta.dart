/// Evaluación de una receta (`docs/MOTOR_RECETAS.md` §5, pasos 4 a 6, y §6).
library;

import '../catalogo/catalogo.dart';
import '../error_motor.dart';
import '../medicion/medir.dart';
import '../numeros.dart';
import 'evaluacion.dart';
import 'evaluador.dart';
import 'nombres.dart';
import 'receta.dart';
import 'sintaxis.dart';
import 'validacion_receta.dart';

/// 2^53: desde aquí un `double` ya no distingue enteros.
const double _limiteEntero = 9007199254740992.0;

/// Calcula el presupuesto de [receta]. Valida primero (`validarReceta`) y
/// sigue con el orden, la evaluación y el total. Los [parametros] y los
/// [datosTrabajo] son los valores vigentes; [tipo] es el id de la plantilla.
Evaluacion evaluarReceta({
  required Receta receta,
  required Medicion medicion,
  required Catalogo catalogo,
  required Map<String, Object?> parametros,
  required Map<String, Object?> datosTrabajo,
  required String tipo,
  Ajustes ajustes = const Ajustes(),
}) {
  final v = validarReceta(
    receta,
    parametros: parametros,
    datosTrabajo: datosTrabajo,
    ajustes: ajustes,
  );

  // 4. orden por capas: nodos = conceptos, líneas extra y agregados.
  final porClave = <String, ConceptoValidado>{
    for (final c in v.conceptos) c.concepto.clave: c,
  };
  final extras = <String, LineaExtraValidada>{
    for (final e in v.lineasExtra) e.linea.clave: e,
  };
  final claves = [...porClave.keys, ...extras.keys];
  final nombresNodo = {...claves, ...agregados};
  final nodos = [...claves, ...agregados];

  final dependencias = <String, Set<String>>{};
  for (final c in v.conceptos) {
    final usados = <String>{};
    if (!c.fijo) {
      usados
        ..addAll(c.usadosFormula.variables.keys)
        ..addAll(c.usadosCondicion?.variables.keys ?? const []);
    }
    dependencias[c.concepto.clave] = usados.where(nombresNodo.contains).toSet();
  }
  for (final e in extras.keys) {
    dependencias[e] = {};
  }
  final categoriaDe = <String, Categoria>{
    for (final c in v.conceptos) c.concepto.clave: c.categoria,
    for (final e in v.lineasExtra) e.linea.clave: e.categoria,
  };
  for (final cat in Categoria.values) {
    final nombre = cat.agregado;
    if (nombre == null) continue;
    dependencias[nombre] = {
      for (final e in categoriaDe.entries)
        if (e.value == cat) e.key,
    };
  }
  for (final e in agregadosCompuestos.entries) {
    dependencias[e.key] = e.value.toSet();
  }

  final pendientes = {...dependencias};
  final orden = <String>[];
  while (pendientes.isNotEmpty) {
    final listos = [
      for (final n in nodos)
        if (pendientes.containsKey(n) &&
            !pendientes[n]!.any(pendientes.containsKey))
          n,
    ];
    if (listos.isEmpty) throw _ciclo(pendientes, dependencias, v);
    for (final n in listos) {
      orden.add(n);
      pendientes.remove(n);
    }
  }

  // 5. evaluación
  final variables = <String, Object>{
    ...medicion.cantidades,
    ...v.datosTrabajo,
    ...v.parametros,
    'tipo': tipo,
  };
  final lineas = <String, LineaEvaluada>{};
  final centavosDe = <String, int>{};

  void guardar(String clave, int c) {
    centavosDe[clave] = c;
    variables[clave] = c / 100;
  }

  for (final nodo in orden) {
    if (agregados.contains(nodo)) {
      final suma = [for (final d in dependencias[nodo]!) centavosDe[d]!]
          .fold<int>(0, (a, b) => a + b);
      if (suma.abs() >= _limiteEntero) {
        throw ErrorMotor('no_finito', detalle: nodo);
      }
      guardar(nodo, suma);
      continue;
    }
    final extra = extras[nodo];
    if (extra != null) {
      final i = v.lineasExtra.indexOf(extra);
      final c = _aCentavos(extra.linea.valor, nodo, 'lineas_extra[$i]');
      lineas[nodo] = LineaEvaluada(
        clave: nodo,
        nombre: extra.linea.nombre,
        categoria: extra.categoria,
        centavos: c,
        aplica: true,
        origen: OrigenLinea.extra,
        visibleCliente: true,
      );
      guardar(nodo, c);
      continue;
    }
    final c = porClave[nodo]!;
    final linea = _evaluarConcepto(
      c,
      v,
      _Contexto(variables, medicion, catalogo),
    );
    lineas[nodo] = linea;
    if (linea.centavos != null) {
      centavosDe[nodo] = linea.centavos!;
    }
    variables[nodo] = linea.valor;
  }

  // 6. total
  final suma = centavosDe['suma']!;
  final total = _redondearTotal(suma, receta.redondeoTotal);
  return Evaluacion(
    lineas: [for (final k in claves) lineas[k]!],
    agregados: {for (final k in agregados) k: centavosDe[k]!},
    ajusteRedondeo: total - suma,
    total: total,
  );
}

/// Convierte pesos a centavos; `no_finito` si no cabe en 2^53 centavos.
int _aCentavos(double pesos, String clave, String? lugar) {
  final x = pesos.abs() * 100;
  if (!x.isFinite || x >= _limiteEntero) {
    throw ErrorMotor('no_finito', detalle: clave, lugar: lugar);
  }
  return centavos(pesos);
}

LineaEvaluada _evaluarConcepto(
  ConceptoValidado c,
  RecetaValidada v,
  _Contexto ctx,
) {
  final clave = c.concepto.clave;
  final auxiliar = c.categoria == Categoria.auxiliar;
  LineaEvaluada armar({
    required double pesos,
    required bool aplica,
    required OrigenLinea origen,
    Rastro? rastro,
    String? lugarLimite,
  }) => LineaEvaluada(
    clave: clave,
    nombre: c.concepto.nombre,
    categoria: c.categoria,
    centavos: auxiliar ? null : _aCentavos(pesos, clave, lugarLimite),
    valorAuxiliar: auxiliar ? pesos : null,
    aplica: aplica,
    origen: origen,
    visibleCliente: c.concepto.visibleCliente,
    rastro: rastro,
  );

  if (c.fijo) {
    return armar(
      pesos: v.lineasFijas[clave]!,
      aplica: true,
      origen: OrigenLinea.fijo,
      lugarLimite: 'ajustes.lineas_fijas.$clave',
    );
  }

  final lugarF = 'conceptos[${c.indice}].formula';
  final lugarC = 'conceptos[${c.indice}].condicion';
  Object evaluar(Nodo nodo, String lugar) {
    try {
      return evaluarFormula(nodo, ctx);
    } on ErrorMotor catch (e) {
      throw e.en(lugar);
    }
  }

  Rastro rastro() => Rastro(
    formula: c.concepto.formula,
    condicion: c.condicion == null ? null : c.concepto.condicion,
    valores: ctx.consultas,
  );

  if (c.condicion != null) {
    final r = evaluar(c.condicion!, lugarC);
    if (r is! bool) {
      throw ErrorMotor('tipo', detalle: clave, lugar: lugarC);
    }
    if (!r) {
      return armar(
        pesos: 0,
        aplica: false,
        origen: OrigenLinea.formula,
        rastro: rastro(),
      );
    }
  }
  final r = evaluar(c.formula, lugarF);
  if (r is! double) {
    throw ErrorMotor('tipo', detalle: clave, lugar: lugarF);
  }
  return armar(
    pesos: r,
    aplica: true,
    origen: OrigenLinea.formula,
    rastro: rastro(),
    lugarLimite: lugarF,
  );
}

/// Contexto de las fórmulas: registra lo que se consulta de verdad.
class _Contexto implements ContextoFormula {
  _Contexto(this._variables, this._medicion, this._catalogo);

  final Map<String, Object> _variables;
  final Medicion _medicion;
  final Catalogo _catalogo;

  /// Consultas en orden y sin repetir.
  final Map<String, Object> consultas = {};

  @override
  Object variable(String nombre) {
    final valor = _variables[nombre];
    if (valor == null) {
      throw ErrorMotor('variable_desconocida', detalle: nombre);
    }
    consultas.putIfAbsent(nombre, () => valor);
    return valor;
  }

  @override
  double articulo(String clave, DatoArticulo dato) {
    if (!_catalogo.contiene(clave)) {
      throw ErrorMotor('articulo_desconocido', detalle: clave);
    }
    final m = _medicion.porArticulo[clave];
    final valor = switch (dato) {
      DatoArticulo.precio => _catalogo.articulo(clave).precio,
      _ when m == null => 0.0,
      DatoArticulo.kg => m.kg,
      DatoArticulo.metros => m.metros,
      DatoArticulo.tramos => m.tramos.toDouble(),
      DatoArticulo.m2 => m.m2,
      DatoArticulo.hojas => m.hojas.toDouble(),
      DatoArticulo.cantidad => m.cantidad.toDouble(),
    };
    consultas.putIfAbsent('art_${dato.name}("$clave")', () => valor);
    return valor;
  }
}

/// Error con los conceptos del primer ciclo, en el orden de la receta. Los que
/// solo dependen de él, o llevan a otro ciclo, no van.
ErrorMotor _ciclo(
  Map<String, Set<String>> pendientes,
  Map<String, Set<String>> dependencias,
  RecetaValidada v,
) {
  Set<String> alcanza(String origen) {
    final vistos = <String>{};
    final porVer = [...dependencias[origen]!];
    while (porVer.isNotEmpty) {
      final n = porVer.removeLast();
      if (vistos.add(n)) porVer.addAll(dependencias[n]!);
    }
    return vistos;
  }

  final alcance = {
    for (final c in v.conceptos)
      if (pendientes.containsKey(c.concepto.clave))
        c.concepto.clave: alcanza(c.concepto.clave),
  };
  // Los agregados no forman ciclos entre sí: siempre hay un concepto en medio.
  final primero = v.conceptos.firstWhere(
    (c) => alcance[c.concepto.clave]?.contains(c.concepto.clave) ?? false,
  );
  final clave = primero.concepto.clave;
  final enCiclo = [
    for (final e in alcance.entries)
      if (alcance[clave]!.contains(e.key) && e.value.contains(clave)) e.key,
  ];
  return ErrorMotor(
    'ciclo',
    detalle: enCiclo.join(', '),
    lugar: 'conceptos[${primero.indice}]',
  );
}

/// Redondeo del total (§6). Con `ninguno` el total es la suma.
int _redondearTotal(int suma, RedondeoTotal regla) {
  if (regla.modo == ModoRedondeo.ninguno) return suma;
  final pesos = suma / 100;
  final m = regla.multiplo;
  final cociente = pesos / m;
  double proteger(double x, double Function(double) f) =>
      x.abs() >= _limiteEntero ? x : f(x);
  final n = switch (regla.modo) {
    ModoRedondeo.arriba => proteger(cociente, (x) => techo(x).toDouble()),
    ModoRedondeo.abajo => proteger(cociente, (x) => piso(x).toDouble()),
    _ => proteger(cociente + 0.5, (x) => piso(x).toDouble()),
  };
  return _aCentavos(n * m, 'total', null);
}
