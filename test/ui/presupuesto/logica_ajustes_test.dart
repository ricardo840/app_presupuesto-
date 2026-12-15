import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/motor/problema.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/presupuesto/logica_ajustes.dart';

const _desc = Tarifa(
  id: 1,
  clave: 'pct_descuento',
  nombre: 'Descuento',
  tipo: TipoTarifa.numero,
  valor: 0.0,
);

void main() {
  group('ajustes de tarifas', () {
    test('poner el valor normal quita el cambio', () {
      final a = ponerTarifa(const Ajustes(), _desc, 0.05);
      expect(a.parametros, {'pct_descuento': 0.05});
      expect(ponerTarifa(a, _desc, 0.0).estaVacio, isTrue);
      expect(quitarTarifa(a, 'pct_descuento').estaVacio, isTrue);
    });

    test('el descuento viaja como fracción y se muestra en por ciento', () {
      expect(fraccionDePorciento(5), 0.05);
      expect(porcientoDeFraccion(0.07), 7);
      expect(errorDeDescuento(101), isNotNull);
      expect(errorDeDescuento(-1), isNotNull);
      expect(errorDeDescuento(10), isNull);
    });
  });

  group('renglones fijos y extra', () {
    test('fijar y quitar un renglón', () {
      final a = ponerLineaFija(const Ajustes(), 'mano_obra', 300000);
      expect(a.lineasFijas, {'mano_obra': 3000.0});
      expect(quitarLineaFija(a, 'mano_obra').estaVacio, isTrue);
    });

    test('el renglón extra saca su clave del nombre y no repite', () {
      var a = agregarExtra(
        const Ajustes(),
        nombre: 'Retiro del portón',
        categoria: Categoria.extra,
        centavos: 40000,
      );
      expect(a.lineasExtra.single.clave, 'retiro_del_porton');
      expect(a.lineasExtra.single.valor, 400.0);
      a = agregarExtra(
        a,
        nombre: 'Retiro del portón',
        categoria: Categoria.extra,
        centavos: 100,
      );
      expect(a.lineasExtra.map((e) => e.clave), [
        'retiro_del_porton',
        'retiro_del_porton_2',
      ]);
      expect(quitarExtra(a, 'retiro_del_porton').lineasExtra, hasLength(1));
    });

    test('un nombre vacío o la categoría de apoyo no agregan nada', () {
      const base = Ajustes();
      expect(
        agregarExtra(
          base,
          nombre: ' ',
          categoria: Categoria.extra,
          centavos: 1,
        ),
        base,
      );
      expect(
        agregarExtra(
          base,
          nombre: 'x',
          categoria: Categoria.auxiliar,
          centavos: 1,
        ),
        base,
      );
      expect(categoriasParaExtra(), isNot(contains(Categoria.auxiliar)));
    });
  });

  test(
    'los errores del motor se reparten por ajuste, en palabras del taller',
    () {
      final e = erroresDeAjustes(const [
        Problema('parametro_desconocido', lugar: 'ajustes.parametros.merma'),
        Problema(
          'linea_fija_desconocida',
          lugar: 'ajustes.lineas_fijas.mano_obra',
        ),
        Problema('valor_invalido', lugar: 'lineas_extra[1]'),
        Problema('sintaxis', lugar: 'conceptos[2].formula'),
      ]);
      expect(e.porTarifa.keys, ['merma']);
      expect(e.porRenglon.keys, ['mano_obra']);
      expect(e.porExtra.keys, [1]);
      expect(e.generales, isEmpty);
      for (final m in [...e.porTarifa.values, ...e.porRenglon.values]) {
        expect(m, isNot(contains('_')));
      }
    },
  );
}
