import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/plantillas/plantilla.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';

/// Todos los parámetros, también los de dentro de las listas.
Iterable<ParametroDef> _todos(List<ParametroDef> esquema) sync* {
  for (final d in esquema) {
    yield d;
    yield* _todos(d.campos);
  }
}

void main() {
  group('lo que se lee en pantalla', () {
    for (final p in plantillasEstandar.todas) {
      test('${p.id}: sin claves ni milímetros en las ayudas', () {
        for (final d in _todos(p.esquema)) {
          final textos = [d.etiqueta, d.ayuda, ...d.etiquetasOpciones.values];
          for (final t in textos) {
            expect(t.trim(), isNotEmpty, reason: d.clave);
            expect(
              RegExp(r'\bmm\b|[Cc]lave|_').hasMatch(t),
              isFalse,
              reason: '${d.clave}: $t',
            );
          }
          expect(d.ayuda, endsWith('.'), reason: d.clave);
        }
      });

      test('${p.id}: cada opción tiene su etiqueta', () {
        for (final d in _todos(p.esquema)) {
          if (d.tipo != TipoParametro.opcion) continue;
          expect(
            d.etiquetasOpciones.keys.toList(),
            d.opciones,
            reason: d.clave,
          );
        }
      });

      test('${p.id}: lo esencial queda a la vista', () {
        // Las medidas principales nunca van bajo "Más opciones".
        final escondidos = {
          for (final d in p.esquema)
            if (d.avanzado) d.clave,
        };
        expect(escondidos, isNot(contains('ancho')));
        expect(escondidos, isNot(contains('alto')));
      });
    }
  });

  test('el registro estándar trae las tres plantillas, en orden', () {
    expect(
      [for (final p in plantillasEstandar.todas) p.id],
      ['reja_ventana', 'porton_abatible', 'libre'],
    );
  });
}
