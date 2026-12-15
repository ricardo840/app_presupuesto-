import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/recetas/evaluacion.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/cobro/comparacion_cobro.dart';

LineaEvaluada _d(String clave, String nombre, Categoria c, int centavos) =>
    LineaEvaluada(
      clave: clave,
      nombre: nombre,
      categoria: c,
      centavos: centavos,
      aplica: true,
      origen: OrigenLinea.formula,
      visibleCliente: true,
    );

void main() {
  group('comparar dos evaluaciones', () {
    final a = Evaluacion(
      lineas: [
        _d('m1', 'Material', Categoria.material, 10000),
        _d('m2', 'Material', Categoria.material, 5000),
        LineaEvaluada(
          clave: 'horas',
          nombre: 'Horas',
          categoria: Categoria.auxiliar,
          valorAuxiliar: 3,
          aplica: true,
          origen: OrigenLinea.formula,
          visibleCliente: false,
        ),
      ],
      // Distinto de la suma de las líneas a propósito: se toma del motor.
      agregados: {'total_material': 15500},
      ajusteRedondeo: 500,
      total: 16000,
    );
    final b = Evaluacion(
      lineas: [_d('m1', 'Material', Categoria.material, 12000)],
      agregados: {'total_material': 12000},
      ajusteRedondeo: -100,
      total: 11900,
    );

    test('los totales salen del motor y no se vuelven a sumar', () {
      final c = compararEvaluaciones(a, b);
      expect((c.totalA, c.totalB, c.diferencia), (16000, 11900, -4100));
      expect((c.ajusteA, c.ajusteB), (500, -100));
      final g = c.grupos.single;
      expect((g.totalA, g.totalB), (15500, 12000));
    });

    test('dos líneas con el mismo nombre quedan en renglones distintos', () {
      final g = compararEvaluaciones(a, b).grupos.single;
      expect(g.renglones.map((r) => r.clave), ['m1', 'm2']);
      final m1 = g.renglones.first;
      expect((m1.centavosA, m1.centavosB, m1.diferencia), (10000, 12000, 2000));
      final m2 = g.renglones.last;
      expect((m2.centavosA, m2.centavosB), (5000, null));
    });

    test('una línea auxiliar no se lista como dinero', () {
      final c = compararEvaluaciones(a, b);
      expect(c.grupos.map((g) => g.categoria), [Categoria.material]);
    });
  });
}
