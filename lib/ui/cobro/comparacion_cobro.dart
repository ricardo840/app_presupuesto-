/// Comparar dos formas de cobrar sobre el mismo trabajo, renglón por
/// renglón y por categoría. Solo reparte lo que ya calculó el motor: los
/// totales salen de `Evaluacion.agregados` y `Evaluacion.total`; aquí no se
/// suma dinero.
library;

import '../../motor/recetas/evaluacion.dart';
import '../../motor/recetas/receta.dart';

/// Un renglón de la comparación; `null` en un lado si esa forma no lo tiene
/// o no aplicó. Se identifica por su clave, no por el nombre.
class RenglonComparado {
  const RenglonComparado(
    this.clave,
    this.nombre,
    this.centavosA,
    this.centavosB,
  );

  final String clave;
  final String nombre;
  final int? centavosA;
  final int? centavosB;

  /// Resta de dos enteros del motor.
  int get diferencia => (centavosB ?? 0) - (centavosA ?? 0);
}

class GrupoComparado {
  const GrupoComparado(
    this.categoria,
    this.totalA,
    this.totalB,
    this.renglones,
  );

  final Categoria categoria;

  /// `total_<categoría>` de cada evaluación, tal como lo dio el motor.
  final int totalA;
  final int totalB;
  final List<RenglonComparado> renglones;
}

class ComparacionFormas {
  const ComparacionFormas({
    required this.totalA,
    required this.totalB,
    required this.ajusteA,
    required this.ajusteB,
    required this.grupos,
  });

  /// Totales del motor, ya redondeados.
  final int totalA;
  final int totalB;

  /// Lo que el redondeo del total sumó o restó en cada forma.
  final int ajusteA;
  final int ajusteB;
  final List<GrupoComparado> grupos;

  /// Lo que cobra de más la forma B frente a la A.
  int get diferencia => totalB - totalA;
}

/// Junta los renglones de [a] y [b] por categoría y clave. Una línea que no
/// aplica o no es dinero (`auxiliar`) no se lista.
ComparacionFormas compararEvaluaciones(Evaluacion a, Evaluacion b) {
  final nombres = <String, String>{};
  final grupos = <Categoria, Map<String, (int?, int?)>>{};
  void juntar(Evaluacion ev, bool esA) {
    for (final l in ev.lineas) {
      final c = l.centavos;
      if (c == null || !l.aplica) continue;
      nombres[l.clave] = l.nombre;
      final m = grupos.putIfAbsent(l.categoria, () => {});
      final (x, y) = m[l.clave] ?? (null, null);
      m[l.clave] = esA ? (c, y) : (x, c);
    }
  }

  juntar(a, true);
  juntar(b, false);
  return ComparacionFormas(
    totalA: a.total,
    totalB: b.total,
    ajusteA: a.ajusteRedondeo,
    ajusteB: b.ajusteRedondeo,
    grupos: [
      for (final cat in Categoria.values)
        if (grupos[cat] != null && cat.agregado != null)
          GrupoComparado(
            cat,
            a.agregados[cat.agregado] ?? 0,
            b.agregados[cat.agregado] ?? 0,
            [
              for (final e in grupos[cat]!.entries)
                RenglonComparado(
                  e.key,
                  nombres[e.key]!,
                  e.value.$1,
                  e.value.$2,
                ),
            ],
          ),
    ],
  );
}
