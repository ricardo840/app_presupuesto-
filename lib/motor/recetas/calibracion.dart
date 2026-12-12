/// Calibración de un parámetro de receta contra precios ya cobrados
/// (`docs/MOTOR_RECETAS.md` §8).
library;

import 'package:collection/collection.dart';

import '../catalogo/catalogo.dart';
import '../error_motor.dart';
import '../medicion/medir.dart';
import 'evaluar_receta.dart';
import 'receta.dart';

const DeepCollectionEquality _igualdad = DeepCollectionEquality();

/// Un trabajo pasado: su medición, sus datos y lo que se cobró.
class CasoCalibracion {
  const CasoCalibracion({
    required this.nombre,
    required this.medicion,
    required this.datosTrabajo,
    required this.tipo,
    required this.cobrado,
    this.ajustes = const Ajustes(),
  });

  final String nombre;
  final Medicion medicion;
  final Map<String, Object?> datosTrabajo;

  /// Id de la plantilla del trabajo.
  final String tipo;

  /// Precio cobrado, en centavos; debe ser mayor que cero.
  final int cobrado;

  /// Si trae el parámetro calibrado, manda sobre el valor candidato.
  final Ajustes ajustes;
}

/// Resultado de un caso con el valor calibrado. Todo en centavos.
class ResultadoCaso {
  const ResultadoCaso({
    required this.nombre,
    required this.calculado,
    required this.cobrado,
  });

  final String nombre;

  /// `suma` de la evaluación, sin el redondeo del total, en centavos.
  final int calculado;

  /// Precio cobrado, en centavos.
  final int cobrado;

  /// `calculado − cobrado`, en centavos.
  int get diferencia => calculado - cobrado;

  /// `diferencia / cobrado · 100`, con signo.
  double get errorPct => diferencia / cobrado * 100;

  @override
  bool operator ==(Object other) =>
      other is ResultadoCaso &&
      other.nombre == nombre &&
      other.calculado == calculado &&
      other.cobrado == cobrado;

  @override
  int get hashCode => Object.hash(nombre, calculado, cobrado);
}

/// Valor encontrado, error por caso y error medio.
class Calibracion {
  Calibracion({
    required this.valor,
    required List<ResultadoCaso> casos,
    required this.errorMedioPct,
  }) : casos = List.unmodifiable(casos);

  /// Valor del parámetro con el menor error cuadrático.
  final double valor;
  final List<ResultadoCaso> casos;

  /// Promedio de `|errorPct|` de los casos.
  final double errorMedioPct;

  @override
  bool operator ==(Object other) =>
      other is Calibracion &&
      other.valor == valor &&
      other.errorMedioPct == errorMedioPct &&
      _igualdad.equals(other.casos, casos);

  @override
  int get hashCode => Object.hash(valor, errorMedioPct, _igualdad.hash(casos));
}

/// Busca el valor de [parametro] entre [minimo] y [maximo] que minimiza
/// `Σ ((suma − cobrado) / cobrado)²`. Los [parametros] no se alteran.
Calibracion calibrar({
  required Receta receta,
  required String parametro,
  required List<CasoCalibracion> casos,
  required Map<String, Object?> parametros,
  required Catalogo catalogo,
  required double minimo,
  required double maximo,
}) {
  if (casos.isEmpty) throw const ErrorMotor('sin_casos');
  for (final c in casos) {
    if (c.cobrado <= 0) {
      throw ErrorMotor('caso_invalido', detalle: c.nombre);
    }
  }
  final rango = maximo - minimo; // infinito si un extremo lo es o desborda
  if (!rango.isFinite || rango <= 0) {
    throw const ErrorMotor('rango_invalido');
  }
  if (parametros[parametro] is! num) {
    throw ErrorMotor('parametro_desconocido', detalle: parametro);
  }

  ErrorMotor? primerError;

  /// Sumas por caso con el candidato [x]; `null` si algún caso falla.
  List<int>? sumas(double x) {
    final copia = Map<String, Object?>.of(parametros)..[parametro] = x;
    final salida = <int>[];
    try {
      for (final c in casos) {
        salida.add(
          evaluarReceta(
            receta: receta,
            medicion: c.medicion,
            catalogo: catalogo,
            parametros: copia,
            datosTrabajo: c.datosTrabajo,
            tipo: c.tipo,
            ajustes: c.ajustes,
          ).suma,
        );
      }
    } on ErrorMotor catch (e) {
      primerError ??= e;
      return null;
    }
    return salida;
  }

  double objetivo(List<int> s) {
    var total = 0.0;
    for (var i = 0; i < s.length; i++) {
      final e = (s[i] - casos[i].cobrado) / casos[i].cobrado;
      total += e * e;
    }
    return total;
  }

  var mejorX = minimo;
  var mejorF = double.infinity;
  var hayMejor = false;

  /// Error del candidato [x], cuyas sumas son [s]; recuerda el mejor.
  double anotar(double x, List<int>? s) {
    if (s == null) return double.infinity;
    final f = objetivo(s);
    // En empate gana el primero; el infinito nunca desplaza a nadie.
    if (!hayMejor || f < mejorF) {
      hayMejor = true;
      mejorF = f;
      mejorX = x;
    }
    return f;
  }

  double evaluar(double x) => anotar(x, sumas(x));

  const puntos = 200;
  List<int>? primeras;
  var cambia = false;
  for (var i = 0; i < puntos; i++) {
    final x = i == puntos - 1 ? maximo : minimo + rango * i / (puntos - 1);
    final s = sumas(x);
    if (s == null) {
      continue;
    }
    if (primeras == null) {
      primeras = s;
    } else if (!cambia && !const ListEquality<int>().equals(primeras, s)) {
      cambia = true;
    }
    anotar(x, s);
  }
  if (primeras == null) throw primerError!;
  if (!cambia) throw ErrorMotor('parametro_sin_efecto', detalle: parametro);

  // Refinamiento por sección áurea entre los vecinos del mejor punto.
  final paso = rango / (puntos - 1);
  var a = (mejorX - paso) < minimo ? minimo : mejorX - paso;
  var b = (mejorX + paso) > maximo ? maximo : mejorX + paso;
  const razon = 0.6180339887498949;
  final tolerancia = 1e-6 * rango;
  var c = b - razon * (b - a);
  var d = a + razon * (b - a);
  var fc = evaluar(c);
  var fd = evaluar(d);
  // Bastan unas 20 vueltas; el tope evita no terminar nunca si el rango es tan
  // angosto que un `double` ya no puede partirlo.
  for (var vuelta = 0; vuelta < 100 && b - a > tolerancia; vuelta++) {
    if (fc <= fd) {
      b = d;
      d = c;
      fd = fc;
      c = b - razon * (b - a);
      fc = evaluar(c);
    } else {
      a = c;
      c = d;
      fc = fd;
      d = a + razon * (b - a);
      fd = evaluar(d);
    }
  }

  final finales = sumas(mejorX)!;
  final resultados = [
    for (var i = 0; i < casos.length; i++)
      ResultadoCaso(
        nombre: casos[i].nombre,
        calculado: finales[i],
        cobrado: casos[i].cobrado,
      ),
  ];
  final medio =
      resultados.fold<double>(0, (t, r) => t + r.errorPct.abs()) /
      resultados.length;
  return Calibracion(valor: mejorX, casos: resultados, errorMedioPct: medio);
}
