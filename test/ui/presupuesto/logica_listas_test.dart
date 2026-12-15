import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/motor/plantillas/libre.dart';
import 'package:linforge/motor/problema.dart';
import 'package:linforge/ui/presupuesto/logica_formulario.dart';

void main() {
  final esquema = const PlantillaLibre().esquema;
  final piezas = esquema.firstWhere((d) => d.clave == 'piezas');

  group('elementos de una lista', () {
    test('uno nuevo trae los defectos y la cantidad mínima', () {
      expect(elementoNuevo(piezas), {
        'grupo': 'piezas',
        'articulo': null,
        'largo': null,
        'cantidad': 1,
        'corte': 'recto',
      });
    });

    test('uno recién agregado no cuenta como con datos', () {
      expect(elementoConDatos(piezas, elementoNuevo(piezas)), isFalse);
    });

    test('uno con un material o una medida sí cuenta', () {
      expect(
        elementoConDatos(piezas, {...elementoNuevo(piezas), 'largo': 900.0}),
        isTrue,
      );
      expect(
        elementoConDatos(piezas, {
          ...elementoNuevo(piezas),
          'articulo': 'ptr-2x2-c14',
        }),
        isTrue,
      );
    });

    test('lo que no es una lista de mapas se ignora', () {
      expect(elementosDe(null), isEmpty);
      expect(
        elementosDe([
          1,
          <String, Object?>{'a': 1},
        ]),
        [
          {'a': 1},
        ],
      );
    });
  });

  group('errores de un elemento', () {
    ErroresFormulario resumir(List<Problema> problemas) => resumirErrores(
      esquema: esquema,
      problemas: problemas,
      vacios: const {},
      datosVacios: const {},
      unidadPreferida: UnidadMedida.milimetros,
    );

    test('el problema de un elemento se pone junto a su campo', () {
      final r = resumir(const [
        Problema('parametro_faltante', parametro: 'piezas[2].largo'),
        Problema('parametro_faltante', parametro: 'piezas[2].articulo'),
      ]);
      expect(r.porCampo['piezas[2].largo'], 'Falta largo');
      expect(r.porCampo['piezas[2].articulo'], 'Elige artículo');
      expect(r.porCampo.containsKey('piezas'), isFalse);
      expect(r.faltan, isTrue);
      expect(r.cantidad, 2);
    });

    test('un valor fuera de rango no cuenta como dato que falta', () {
      final r = resumir(const [
        Problema('fuera_de_rango', parametro: 'piezas[0].cantidad'),
      ]);
      expect(r.porCampo['piezas[0].cantidad'], isNotNull);
      expect(r.faltan, isFalse);
    });
  });
}
