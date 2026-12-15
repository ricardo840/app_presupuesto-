import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/textos.dart';
import 'package:linforge/visual/error_visual.dart';
import 'package:linforge/visual/montaje/homografia.dart';

void main() {
  const origen = Size(2000, 1000);
  final trapecio = [
    const Offset(120, 80),
    const Offset(700, 140),
    const Offset(660, 520),
    const Offset(90, 480),
  ];
  final esquinas = [
    Offset.zero,
    Offset(origen.width, 0),
    Offset(origen.width, origen.height),
    Offset(0, origen.height),
  ];

  void espera(Offset a, Offset b) {
    expect(a.dx, closeTo(b.dx, 1e-6));
    expect(a.dy, closeTo(b.dy, 1e-6));
  }

  void invalido(List<Offset> pts) {
    expect(
      () => calcularHomografia(origen, pts),
      throwsA(
        isA<ErrorVisual>().having(
          (e) => e.codigo,
          'codigo',
          'puntos_invalidos',
        ),
      ),
    );
  }

  test('las cuatro esquinas del origen caen en los cuatro puntos', () {
    final m = calcularHomografia(origen, trapecio);
    for (var i = 0; i < 4; i++) {
      espera(MatrixUtils.transformPoint(m, esquinas[i]), trapecio[i]);
    }
  });

  test('un rectángulo igual al origen da la identidad', () {
    final m = calcularHomografia(origen, esquinas);
    final id = Matrix4.identity();
    for (var i = 0; i < 16; i++) {
      expect(m.storage[i], closeTo(id.storage[i], 1e-9));
    }
  });

  test('tres puntos en línea dan puntos_invalidos', () {
    invalido(const [
      Offset(0, 0),
      Offset(100, 0),
      Offset(200, 0),
      Offset(0, 100),
    ]);
  });

  test('puntos repetidos dan puntos_invalidos', () {
    invalido([trapecio[0], trapecio[0], trapecio[2], trapecio[3]]);
  });

  test('un cuadrilátero cruzado (moño) da puntos_invalidos', () {
    invalido([trapecio[0], trapecio[1], trapecio[3], trapecio[2]]);
  });

  test('un cuadrilátero cóncavo da puntos_invalidos', () {
    invalido(const [
      Offset(0, 0),
      Offset(400, 0),
      Offset(200, 100),
      Offset(0, 400),
    ]);
  });

  test('un cuadrilátero en sentido contrario al reloj se acepta', () {
    // Imagen reflejada: mismo trapecio con izquierda y derecha cambiadas.
    final reflejado = [trapecio[1], trapecio[0], trapecio[3], trapecio[2]];
    final m = calcularHomografia(origen, reflejado);
    for (var i = 0; i < 4; i++) {
      espera(MatrixUtils.transformPoint(m, esquinas[i]), reflejado[i]);
    }
  });

  test('un origen sin tamaño o menos de cuatro puntos dan error', () {
    expect(
      () => calcularHomografia(Size.zero, trapecio),
      throwsA(isA<ErrorVisual>()),
    );
    invalido(trapecio.take(3).toList());
  });

  test(
    'un trapecio de perspectiva manda el centro dentro del cuadrilátero',
    () {
      final m = calcularHomografia(origen, trapecio);
      final c = MatrixUtils.transformPoint(m, const Offset(1000, 500));
      expect(c.dx, inExclusiveRange(90, 700));
      expect(c.dy, inExclusiveRange(80, 520));
      final izq = MatrixUtils.transformPoint(m, const Offset(0, 500));
      final der = MatrixUtils.transformPoint(m, Offset(origen.width, 500));
      expect(c.dx, greaterThan(izq.dx));
      expect(c.dx, lessThan(der.dx));
    },
  );

  test('la Matrix4 da lo mismo que la fórmula de §4', () {
    final m = calcularHomografia(origen, trapecio);
    // Las h salen de la propia matriz: filas de §4.
    final s = m.storage; // por columnas
    final h11 = s[0], h21 = s[1], h31 = s[3];
    final h12 = s[4], h22 = s[5], h32 = s[7];
    final h13 = s[12], h23 = s[13];
    for (final p in const [
      Offset(300, 200),
      Offset(1700, 900),
      Offset(5, 990),
    ]) {
      final d = h31 * p.dx + h32 * p.dy + 1;
      final esperado = Offset(
        (h11 * p.dx + h12 * p.dy + h13) / d,
        (h21 * p.dx + h22 * p.dy + h23) / d,
      );
      espera(MatrixUtils.transformPoint(m, p), esperado);
    }
  });

  test('puntos_invalidos tiene mensaje claro para el usuario', () {
    final msg = mensajeDeError(const ErrorVisual('puntos_invalidos'));
    expect(msg, mensajesPorCodigo['puntos_invalidos']);
    expect(msg, isNot(Textos.errorGenerico));
    expect(
      RegExp(
        r'receta|par[aá]metro|\bnull\b|homograf',
        caseSensitive: false,
      ).hasMatch(msg),
      isFalse,
    );
    expect(msg.trim().endsWith('.'), isTrue);
  });
}
