import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';

void main() {
  test('el registro estándar trae las tres plantillas, en orden', () {
    expect(
      [for (final p in plantillasEstandar.todas) p.id],
      ['reja_ventana', 'porton_abatible', 'libre'],
    );
  });
}
