import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/problema.dart';
import 'package:linforge/motor/recetas/editor_simple.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/cobro/descripcion_cobro.dart';

const _n = NombresDeCobro(
  tarifas: {'tarifa_m2': 'Precio por m²', 'costo_km': 'Traslado por km'},
  datos: {
    'con_instalacion': 'Incluye instalación',
    'distancia_km': 'Distancia',
  },
  tipos: {'porton_abatible': 'Portón abatible'},
);

LineaSimple _l(List<TerminoSimple> t, {CondicionSimple c = const Siempre()}) =>
    LineaSimple(
      nombre: 'x',
      categoria: Categoria.extra,
      terminos: t,
      condicion: c,
    );

void main() {
  group('describir una línea simple', () {
    test('un valor distinto por tipo de trabajo', () {
      final l = _l([
        TerminoSimple(
          base: BaseSimple.area,
          valor: PorTipo(
            casos: {'porton_abatible': const NumeroSimple(1850)},
            otro: const NumeroSimple(1100),
          ),
        ),
      ]);
      expect(
        describirLinea(l, _n),
        r'$1,850 por metro cuadrado si es portón abatible; si no, $1,100',
      );
    });

    test('porcentaje sobre el material y condición', () {
      expect(
        describirLinea(
          _l([
            const TerminoSimple(
              base: BaseSimple.material,
              valor: PorcentajeSimple(5),
            ),
          ]),
          _n,
        ),
        '5 % sobre el material comprado',
      );
      expect(
        describirLinea(
          _l([
            const TerminoSimple(
              base: BaseSimple.fija,
              valor: NumeroSimple(500),
            ),
            const TerminoSimple(
              base: BaseSimple.dato,
              dato: 'distancia_km',
              valor: TarifaSimple('costo_km'),
            ),
          ], c: const SiActivo('con_instalacion')),
          _n,
        ),
        r'$500 fijos + «Traslado por km» por cada distancia, '
        'solo si incluye instalación',
      );
    });

    test('el material y los herrajes con valor 1 llevan su artículo', () {
      String de(BaseSimple b) => describirLinea(
        _l([TerminoSimple(base: b, valor: const NumeroSimple(1))]),
        _n,
      );
      expect(de(BaseSimple.material), 'El material comprado');
      expect(de(BaseSimple.herrajes), 'Los herrajes');
      final otro = describirLinea(
        _l([
          const TerminoSimple(
            base: BaseSimple.herrajes,
            valor: NumeroSimple(2),
          ),
        ]),
        _n,
      );
      expect(otro, '2 veces los herrajes');
    });

    test('redondeo en palabras', () {
      expect(
        describirRedondeo(
          const RedondeoTotal(modo: ModoRedondeo.arriba, multiplo: 50),
        ),
        r'Sube al siguiente múltiplo de $50',
      );
    });
  });

  group('errores de una fórmula en español', () {
    ErrorDeFormula e(String c, {String? d, int? p, String f = ''}) =>
        explicarErrorDeFormula(codigo: c, detalle: d, posicion: p, formula: f);

    test('cada código de la sección 2.5', () {
      expect(e('sintaxis', d: 'ñ', p: 2, f: 'a+ñ').mensaje, contains('ñ'));
      expect(
        e('sintaxis', p: 5, f: '(1 + 2').mensaje,
        'Falta cerrar un paréntesis',
      );
      expect(
        e('sintaxis', d: ',', p: 1, f: '1,5').mensaje,
        contains('punto decimal'),
      );
      expect(
        e('variable_desconocida', d: 'tarifa_mano', p: 0).mensaje,
        startsWith('No conozco «tarifa_mano»'),
      );
      expect(
        e('funcion_desconocida', d: 'raiz', p: 0).mensaje,
        contains('«raiz»'),
      );
      expect(e('argumentos', d: 'redondear').mensaje, contains('«redondear»'));
      expect(e('tipo').mensaje, contains('no se pueden combinar'));
      expect(e('division_entre_cero').mensaje, contains('entre cero'));
      expect(e('no_finito').mensaje, contains('imposible'));
      expect(e('articulo_desconocido', d: 'x').mensaje, contains('catálogo'));
    });

    test('marca el lugar del error', () {
      final r = e('sintaxis', d: ')', p: 3, f: '1 + )');
      expect((r.inicio, r.fin), (3, 4));
    });

    test('revisar el texto encuentra nombres desconocidos', () {
      final r = revisarTextoDeFormula('area_m2 * tarifa_mano', conocidos: {});
      expect(r!.mensaje, startsWith('No conozco «tarifa_mano»'));
      expect(r.inicio, 10);
      expect(revisarTextoDeFormula('area_m2 * 2', conocidos: {}), isNull);
    });

    test('un ciclo dice qué renglones', () {
      final receta = Receta(
        clave: 'a',
        nombre: 'A',
        conceptos: const [
          Concepto(
            clave: 'uno',
            nombre: 'Uno',
            categoria: 'extra',
            formula: 'dos',
          ),
          Concepto(
            clave: 'dos',
            nombre: 'Dos',
            categoria: 'extra',
            formula: 'uno',
          ),
        ],
      );
      final t = describirProblemaDeCobro(
        const Problema('ciclo', detalle: 'uno, dos'),
        receta,
      );
      expect(t, contains('Uno, Dos'));
    });
  });
}
