import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../../soporte/comparadores.dart';
import '../../soporte/fixtures.dart';

ErrorMotor _error(void Function() f) {
  try {
    f();
  } on ErrorMotor catch (e) {
    return e;
  }
  throw StateError('no lanzó ErrorMotor');
}

Map<String, Object?> _receta([Map<String, Object?> cambios = const {}]) => {
  'clave': 'r',
  'nombre': 'R',
  'conceptos': [
    {'clave': 'a', 'nombre': 'A', 'categoria': 'material', 'formula': '1'},
    {'clave': 'b', 'nombre': 'B', 'categoria': 'material', 'formula': '2'},
  ],
  ...cambios,
};

void main() {
  group('Categoria', () {
    test('clave, esDinero y agregado', () {
      expect(Categoria.manoObra.clave, 'mano_obra');
      expect(Categoria.manoObra.agregado, 'total_mano_obra');
      expect(Categoria.auxiliar.esDinero, isFalse);
      expect(Categoria.auxiliar.agregado, isNull);
      expect(Categoria.values.where((c) => c.esDinero), hasLength(7));
    });
    test('porClave', () {
      expect(Categoria.porClave('mano_obra'), Categoria.manoObra);
      expect(Categoria.porClave('manoObra'), isNull);
      expect(Categoria.porClave('materiales'), isNull);
    });
  });

  group('Receta', () {
    final recetas = (cargarEntrada('recetas')['recetas']! as List<Object?>)
        .cast<Map<String, Object?>>();

    test('hay cuatro recetas de ejemplo y todas hacen ida y vuelta', () {
      expect(recetas, hasLength(4));
      for (final json in recetas) {
        final receta = Receta.fromJson(json);
        expect(receta.toJson(), coincideJson(json), reason: receta.clave);
        expect(Receta.fromJson(receta.toJson()), receta);
      }
    });

    test('valores por defecto de los campos ausentes', () {
      final r = Receta.fromJson(_receta());
      expect(r.version, 1);
      expect(r.descripcion, '');
      expect(r.redondeoTotal, const RedondeoTotal());
      expect(r.redondeoTotal.modo, ModoRedondeo.ninguno);
      expect(r.redondeoTotal.multiplo, 1);
      expect(r.conceptos[0].visibleCliente, isTrue);
      expect(r.conceptos[0].condicion, isNull);
    });

    test('toJson omite condicion nula y visible_cliente verdadero', () {
      final j = Receta.fromJson(_receta()).toJson();
      final c = (j['conceptos']! as List).first as Map<String, Object?>;
      expect(c.keys, ['clave', 'nombre', 'categoria', 'formula']);
      expect(j.keys, [
        'clave',
        'nombre',
        'version',
        'descripcion',
        'redondeo_total',
        'conceptos',
      ]);
      const oculto = Concepto(
        clave: 'a',
        nombre: 'A',
        categoria: 'material',
        formula: '1',
        condicion: 'x',
        visibleCliente: false,
      );
      expect(oculto.toJson().keys.toList().sublist(4), [
        'condicion',
        'visible_cliente',
      ]);
    });

    test('los números se leen como num', () {
      final r = Receta.fromJson(
        _receta({
          'version': 2.0,
          'redondeo_total': {'modo': 'arriba', 'multiplo': 50},
        }),
      );
      expect(r.version, 2);
      expect(r.redondeoTotal.multiplo, 50.0);
    });

    test('igualdad por valor y conceptos inmodificables', () {
      final a = Receta.fromJson(_receta());
      final b = Receta.fromJson(_receta());
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(Receta.fromJson(_receta({'version': 2}))));
      expect(() => a.conceptos.add(a.conceptos.first), throwsUnsupportedError);
    });

    group('receta_invalida con la ruta en detalle', () {
      void casoMalo(String ruta, Map<String, Object?> json) {
        test(ruta, () {
          final e = _error(() => Receta.fromJson(json));
          expect(e.codigo, 'receta_invalida');
          expect(e.detalle, ruta);
        });
      }

      casoMalo('clave', {..._receta()}..remove('clave'));
      casoMalo('nombre', _receta({'nombre': 3}));
      casoMalo('version', _receta({'version': '1'}));
      casoMalo('version', _receta({'version': 1.5}));
      // Un `1e999` en un JSON se lee como infinito.
      casoMalo('version', _receta({'version': double.infinity}));
      casoMalo('version', _receta({'version': 1e300}));
      casoMalo('descripcion', _receta({'descripcion': 1}));
      casoMalo('conceptos', {..._receta()}..remove('conceptos'));
      casoMalo('conceptos', _receta({'conceptos': {}}));
      casoMalo(
        'conceptos[0]',
        _receta({
          'conceptos': [1],
        }),
      );
      casoMalo('redondeo_total', _receta({'redondeo_total': 'arriba'}));
      casoMalo(
        'redondeo_total',
        _receta({
          'redondeo_total': {1: 'arriba'},
        }),
      );
      casoMalo(
        'conceptos[0]',
        _receta({
          'conceptos': [
            {1: 'a'},
          ],
        }),
      );
      casoMalo(
        'redondeo_total.modo',
        _receta({
          'redondeo_total': {'multiplo': 5},
        }),
      );
      casoMalo(
        'redondeo_total.multiplo',
        _receta({
          'redondeo_total': {'modo': 'arriba', 'multiplo': 'x'},
        }),
      );
      for (final campo in ['clave', 'nombre', 'categoria', 'formula']) {
        casoMalo(
          'conceptos[1].$campo',
          _receta({
            'conceptos': [
              {
                'clave': 'a',
                'nombre': 'A',
                'categoria': 'material',
                'formula': '1',
              },
              {
                'clave': 'b',
                'nombre': 'B',
                'categoria': 'material',
                'formula': '2',
              }..remove(campo),
            ],
          }),
        );
      }
      casoMalo(
        'conceptos[0].condicion',
        _receta({
          'conceptos': [
            {
              'clave': 'a',
              'nombre': 'A',
              'categoria': 'material',
              'formula': '1',
              'condicion': 5,
            },
          ],
        }),
      );
      casoMalo(
        'conceptos[0].visible_cliente',
        _receta({
          'conceptos': [
            {
              'clave': 'a',
              'nombre': 'A',
              'categoria': 'material',
              'formula': '1',
              'visible_cliente': 'no',
            },
          ],
        }),
      );
    });

    test('un modo desconocido da redondeo_invalido con su lugar', () {
      final e = _error(
        () => Receta.fromJson(
          _receta({
            'redondeo_total': {'modo': 'techo', 'multiplo': 5},
          }),
        ),
      );
      expect(
        e,
        const ErrorMotor(
          'redondeo_invalido',
          detalle: 'techo',
          lugar: 'redondeo_total',
        ),
      );
    });
  });

  group('Ajustes', () {
    final json = {
      'parametros': {'merma': 0.1, 'con_iva': true, 'etiqueta': 'x'},
      'lineas_fijas': {'mano_obra': 1200.0},
      'lineas_extra': [
        {
          'clave': 'flete',
          'nombre': 'Flete',
          'categoria': 'extra',
          'valor': 300.0,
        },
      ],
    };

    test('ida y vuelta y vacíos omitidos', () {
      final a = Ajustes.fromJson(json);
      expect(a.toJson(), coincideJson(json));
      expect(Ajustes.fromJson(a.toJson()), a);
      expect(const Ajustes().toJson(), isEmpty);
      expect(const Ajustes().estaVacio, isTrue);
      expect(a.estaVacio, isFalse);
      expect(Ajustes.fromJson({}).estaVacio, isTrue);
      expect(
        Ajustes.fromJson({
          'lineas_fijas': {'a': 1},
        }).toJson().keys,
        ['lineas_fijas'],
      );
    });

    test('igualdad por valor y colecciones inmodificables', () {
      final a = Ajustes.fromJson(json);
      final b = Ajustes.fromJson(json);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const Ajustes()));
      expect(() => a.parametros['x'] = 1, throwsUnsupportedError);
      expect(() => a.lineasFijas['x'] = 1, throwsUnsupportedError);
      expect(() => a.lineasExtra.clear(), throwsUnsupportedError);
    });

    test('los números de parámetros se guardan como double', () {
      final a = Ajustes.fromJson({
        'parametros': {'n': 3},
      });
      expect(a.parametros['n'], isA<double>());
    });

    group('ajustes_invalidos con la ruta en detalle', () {
      void casoMalo(String ruta, Map<String, Object?> j) {
        test(ruta, () {
          final e = _error(() => Ajustes.fromJson(j));
          expect(e.codigo, 'ajustes_invalidos');
          expect(e.detalle, ruta);
        });
      }

      casoMalo('parametros', {'parametros': []});
      casoMalo('parametros.merma', {
        'parametros': {'merma': null},
      });
      casoMalo('lineas_fijas', {'lineas_fijas': 3});
      casoMalo('lineas_fijas.a', {
        'lineas_fijas': {'a': 'x'},
      });
      casoMalo('lineas_extra', {'lineas_extra': {}});
      casoMalo('lineas_extra[0]', {
        'lineas_extra': [1],
      });
      for (final campo in ['clave', 'nombre', 'categoria', 'valor']) {
        casoMalo('lineas_extra[1].$campo', {
          'lineas_extra': [
            {'clave': 'a', 'nombre': 'A', 'categoria': 'extra', 'valor': 1},
            {'clave': 'b', 'nombre': 'B', 'categoria': 'extra', 'valor': 2}
              ..remove(campo),
          ],
        });
      }
      casoMalo('lineas_extra[0].valor', {
        'lineas_extra': [
          {'clave': 'a', 'nombre': 'A', 'categoria': 'extra', 'valor': '5'},
        ],
      });
    });
  });

  group('RedondeoTotal y LineaExtra', () {
    test('igualdad, hashCode y toJson', () {
      const a = RedondeoTotal(modo: ModoRedondeo.cercano, multiplo: 10);
      expect(a, const RedondeoTotal(modo: ModoRedondeo.cercano, multiplo: 10));
      expect(
        a.hashCode,
        const RedondeoTotal(modo: ModoRedondeo.cercano, multiplo: 10).hashCode,
      );
      expect(a, isNot(const RedondeoTotal()));
      expect(a.toJson(), {'modo': 'cercano', 'multiplo': 10.0});
      const l = LineaExtra(
        clave: 'a',
        nombre: 'A',
        categoria: 'extra',
        valor: 1,
      );
      expect(LineaExtra.fromJson(l.toJson()), l);
      expect(l.hashCode, LineaExtra.fromJson(l.toJson()).hashCode);
    });
  });
}
