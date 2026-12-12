import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/motor/recetas/validacion_receta.dart';

import '../../soporte/comparadores.dart';
import '../../soporte/fixtures.dart';

Map<String, Object?> _valoresParametros() {
  final p = cargarEntrada('parametros')['parametros']! as Map<String, Object?>;
  return {
    for (final e in p.entries)
      e.key: (e.value! as Map<String, Object?>)['valor'],
  };
}

Map<String, Object?> _datosReja() =>
    ((cargarDorado('reja_1200x1000')['entrada']!
            as Map<String, Object?>)['datos_trabajo']!
        as Map<String, Object?>);

Concepto _c(
  String clave, {
  String categoria = 'material',
  String formula = '1',
  String? condicion,
}) => Concepto(
  clave: clave,
  nombre: clave,
  categoria: categoria,
  formula: formula,
  condicion: condicion,
);

Receta _r(List<Concepto> conceptos, {RedondeoTotal? redondeo}) => Receta(
  clave: 'r',
  nombre: 'R',
  conceptos: conceptos,
  redondeoTotal: redondeo ?? const RedondeoTotal(),
);

RecetaValidada _validar(
  List<Concepto> conceptos, {
  Map<String, Object?> parametros = const {'merma': 0.05, 'con_iva': false},
  Map<String, Object?> datos = const {'distancia_km': 0},
  Ajustes ajustes = const Ajustes(),
  RedondeoTotal? redondeo,
}) => validarReceta(
  _r(conceptos, redondeo: redondeo),
  parametros: parametros,
  datosTrabajo: datos,
  ajustes: ajustes,
);

ErrorMotor _error(void Function() f) {
  try {
    f();
  } on ErrorMotor catch (e) {
    return e;
  }
  throw StateError('no lanzó ErrorMotor');
}

ErrorMotor _falla(
  List<Concepto> conceptos, {
  Map<String, Object?> parametros = const {'merma': 0.05},
  Map<String, Object?> datos = const {'distancia_km': 0},
  Ajustes ajustes = const Ajustes(),
  RedondeoTotal? redondeo,
}) => _error(
  () => _validar(
    conceptos,
    parametros: parametros,
    datos: datos,
    ajustes: ajustes,
    redondeo: redondeo,
  ),
);

void main() {
  group('recetas de ejemplo', () {
    final recetas = (cargarEntrada('recetas')['recetas']! as List<Object?>)
        .cast<Map<String, Object?>>();
    test('las cuatro se validan con los parámetros y datos de ejemplo', () {
      final campos =
          cargarEntrada('parametros')['campos_trabajo']!
              as Map<String, Object?>;
      final datos = {
        for (final e in campos.entries)
          e.key: (e.value! as Map<String, Object?>)['defecto'],
      };
      expect(recetas, hasLength(4));
      for (final json in recetas) {
        final v = validarReceta(
          Receta.fromJson(json),
          parametros: _valoresParametros(),
          datosTrabajo: datos,
        );
        expect(v.conceptos.length, (json['conceptos']! as List).length);
        expect(v.conceptos.every((c) => !c.fijo), isTrue);
      }
    });
  });

  group('casos dorados de recetas mal formadas', () {
    final entradas =
        (cargarEntrada('casos_recetas_error')['casos']! as List<Object?>)
            .cast<Map<String, Object?>>();
    final dorados =
        (cargarDorado('casos_recetas_error')['casos']! as List<Object?>)
            .cast<Map<String, Object?>>();
    // Estos dependen de ordenar o evaluar, o de las cantidades de la plantilla:
    // son de F2-T4.
    const deF2T4 = {'ciclo', 'tipo', 'division_entre_cero'};

    test('el dorado y la entrada traen los mismos casos', () {
      expect(
        [for (final c in dorados) c['id']],
        [for (final c in entradas) c['id']],
      );
    });

    test('todos se recorren: cada uno da su código o valida', () {
      var recorridos = 0;
      for (var i = 0; i < entradas.length; i++) {
        final entrada = entradas[i];
        final esperado = dorados[i]['error'] as String?;
        final receta = _r([
          for (final c in entrada['conceptos']! as List<Object?>)
            Concepto.fromJson(c! as Map<String, Object?>),
        ]);
        final ajustes = Ajustes.fromJson(
          (entrada['ajustes'] as Map<String, Object?>?) ?? {},
        );
        void validar() => validarReceta(
          receta,
          parametros: _valoresParametros(),
          datosTrabajo: _datosReja(),
          ajustes: ajustes,
        );
        final id = entrada['id'];
        if (esperado == null ||
            deF2T4.contains(esperado) ||
            id == 'extra_de_plantilla_ausente') {
          expect(validar, returnsNormally, reason: '$id');
        } else {
          expect(_error(validar).codigo, esperado, reason: '$id');
        }
        recorridos++;
      }
      expect(recorridos, dorados.length);
    });
  });

  group('lugar, detalle y posición', () {
    test('clave_invalida de un concepto', () {
      expect(
        _falla([_c('a'), _c('Mal')]),
        const ErrorMotor(
          'clave_invalida',
          detalle: 'Mal',
          lugar: 'conceptos[1]',
        ),
      );
    });
    test('categoria_invalida de un concepto', () {
      expect(
        _falla([_c('a', categoria: 'materiales')]),
        const ErrorMotor(
          'categoria_invalida',
          detalle: 'materiales',
          lugar: 'conceptos[0]',
        ),
      );
    });
    test('nombre_reservado y nombre_duplicado de conceptos', () {
      expect(
        _falla([_c('kg_acero')]),
        const ErrorMotor(
          'nombre_reservado',
          detalle: 'kg_acero',
          lugar: 'conceptos[0]',
        ),
      );
      expect(
        _falla([_c('a'), _c('a')]),
        const ErrorMotor(
          'nombre_duplicado',
          detalle: 'a',
          lugar: 'conceptos[1]',
        ),
      );
      expect(_falla([_c('merma')]).lugar, 'conceptos[0]');
    });
    test('un concepto no puede llamarse total ni ajuste_redondeo', () {
      expect(_falla([_c('total')]).codigo, 'nombre_reservado');
      expect(_falla([_c('ajuste_redondeo')]).codigo, 'nombre_reservado');
    });
    test('sintaxis en fórmula y en condición, con posición', () {
      final f = _falla([_c('a', formula: '1 +')]);
      expect(f.codigo, 'sintaxis');
      expect(f.lugar, 'conceptos[0].formula');
      expect(f.posicion, isNotNull);
      final c = _falla([_c('a'), _c('b', condicion: 'merma &&')]);
      expect(c.codigo, 'sintaxis');
      expect(c.lugar, 'conceptos[1].condicion');
    });
    test('funcion_desconocida con posición de su primera aparición', () {
      expect(
        _falla([_c('a', formula: '1 + raiz(2) + raiz(3)')]),
        const ErrorMotor(
          'funcion_desconocida',
          detalle: 'raiz',
          posicion: 4,
          lugar: 'conceptos[0].formula',
        ),
      );
      expect(
        _falla([_c('a', condicion: 'verdadero && raiz(1)')]).lugar,
        'conceptos[0].condicion',
      );
    });
    test('variable_desconocida con posición de su primera aparición', () {
      expect(
        _falla([_c('a', formula: 'merma + nada + nada')]),
        const ErrorMotor(
          'variable_desconocida',
          detalle: 'nada',
          posicion: 8,
          lugar: 'conceptos[0].formula',
        ),
      );
      expect(
        _falla([_c('a', condicion: 'nada')]).lugar,
        'conceptos[0].condicion',
      );
    });
    test('total y ajuste_redondeo no se pueden usar en fórmulas', () {
      expect(
        _falla([_c('a', formula: 'total')]).codigo,
        'variable_desconocida',
      );
      expect(
        _falla([_c('a', formula: 'ajuste_redondeo')]).codigo,
        'variable_desconocida',
      );
    });
    test('se aceptan x_*, tipo, agregados, cantidades y todos los nombres', () {
      final v = _validar([
        _c(
          'a',
          formula: 'x_barrotes + kg_acero + suma + merma + distancia_km',
          condicion: 'tipo == "reja" && con_iva',
        ),
        _c('b', formula: 'a + total_material'),
      ]);
      expect(v.conceptos, hasLength(2));
    });
    test('un concepto puede nombrar otro, aunque aparezca después', () {
      expect(
        _validar([_c('a', formula: 'b'), _c('b')]).conceptos,
        hasLength(2),
      );
    });
    test('una línea extra se puede nombrar', () {
      final v = _validar(
        [_c('a', formula: 'flete * 2')],
        ajustes: const Ajustes(
          lineasExtra: [
            LineaExtra(
              clave: 'flete',
              nombre: 'Flete',
              categoria: 'extra',
              valor: 100,
            ),
          ],
        ),
      );
      expect(v.lineasExtra.single.categoria, Categoria.extra);
    });
    test('parámetros y datos del trabajo', () {
      expect(
        _falla([], parametros: {'Mal': 1}),
        const ErrorMotor(
          'clave_invalida',
          detalle: 'Mal',
          lugar: 'parametros.Mal',
        ),
      );
      expect(
        _falla([], datos: {'kg_acero': 1}),
        const ErrorMotor(
          'nombre_reservado',
          detalle: 'kg_acero',
          lugar: 'datos_trabajo.kg_acero',
        ),
      );
      expect(
        _falla([], parametros: {'a': 1}, datos: {'a': 1}),
        const ErrorMotor(
          'nombre_duplicado',
          detalle: 'a',
          lugar: 'datos_trabajo.a',
        ),
      );
    });
    test('valor_invalido en parámetros y datos', () {
      for (final malo in <Object?>[
        null,
        double.nan,
        double.infinity,
        double.negativeInfinity,
        <Object?>[1],
        <String, Object?>{},
      ]) {
        expect(
          _falla([], parametros: {'p': malo}),
          const ErrorMotor(
            'valor_invalido',
            detalle: 'p',
            lugar: 'parametros.p',
          ),
          reason: '$malo',
        );
        expect(
          _falla([], datos: {'d': malo}),
          const ErrorMotor(
            'valor_invalido',
            detalle: 'd',
            lugar: 'datos_trabajo.d',
          ),
          reason: '$malo',
        );
      }
      expect(
        () =>
            _validar([], parametros: {'a': 1, 'b': true, 'c': 'x', 'd': -2.5}),
        returnsNormally,
      );
    });
    test('líneas extra: clave, categoría, reservado, duplicado y valor', () {
      LineaExtra l(String clave, {String cat = 'extra', double v = 1}) =>
          LineaExtra(clave: clave, nombre: clave, categoria: cat, valor: v);
      ErrorMotor con(LineaExtra x, [List<Concepto> cs = const []]) =>
          _falla(cs, ajustes: Ajustes(lineasExtra: [l('ok'), x]));
      expect(
        con(l('Mal')),
        const ErrorMotor(
          'clave_invalida',
          detalle: 'Mal',
          lugar: 'lineas_extra[1]',
        ),
      );
      expect(
        con(l('flete', cat: 'auxiliar')),
        const ErrorMotor(
          'categoria_invalida',
          detalle: 'auxiliar',
          lugar: 'lineas_extra[1]',
        ),
      );
      expect(con(l('flete', cat: 'otra')).codigo, 'categoria_invalida');
      expect(con(l('suma')).codigo, 'nombre_reservado');
      expect(con(l('a'), [_c('a')]).codigo, 'nombre_duplicado');
      expect(con(l('ok')).codigo, 'nombre_duplicado');
      expect(con(l('merma')).codigo, 'nombre_duplicado');
      for (final v in [double.nan, double.infinity]) {
        expect(
          con(l('flete', v: v)),
          const ErrorMotor(
            'valor_invalido',
            detalle: 'flete',
            lugar: 'lineas_extra[1]',
          ),
        );
      }
    });
    test('ajustes.parametros: desconocido y valor inválido', () {
      expect(
        _falla([], ajustes: const Ajustes(parametros: {'nada': 1})),
        const ErrorMotor(
          'parametro_desconocido',
          detalle: 'nada',
          lugar: 'ajustes.parametros.nada',
        ),
      );
      expect(
        _falla(
          [],
          ajustes: const Ajustes(parametros: {'distancia_km': 1}),
        ).codigo,
        'parametro_desconocido',
        reason: 'un dato del trabajo no es parámetro',
      );
      for (final malo in <Object>[double.nan, <Object?>[]]) {
        expect(
          _falla([], ajustes: Ajustes(parametros: {'merma': malo})),
          const ErrorMotor(
            'valor_invalido',
            detalle: 'merma',
            lugar: 'ajustes.parametros.merma',
          ),
        );
      }
    });
    test('ajustes.lineas_fijas: desconocida (también una extra) y valor', () {
      expect(
        _falla([_c('a')], ajustes: const Ajustes(lineasFijas: {'b': 1})),
        const ErrorMotor(
          'linea_fija_desconocida',
          detalle: 'b',
          lugar: 'ajustes.lineas_fijas.b',
        ),
      );
      expect(
        _falla(
          [_c('a')],
          ajustes: const Ajustes(
            lineasExtra: [
              LineaExtra(
                clave: 'flete',
                nombre: 'F',
                categoria: 'extra',
                valor: 1,
              ),
            ],
            lineasFijas: {'flete': 1},
          ),
        ).codigo,
        'linea_fija_desconocida',
      );
      expect(
        _falla([
          _c('a'),
        ], ajustes: const Ajustes(lineasFijas: {'a': double.infinity})),
        const ErrorMotor(
          'valor_invalido',
          detalle: 'a',
          lugar: 'ajustes.lineas_fijas.a',
        ),
      );
    });
    test(
      'redondeo_invalido: múltiplo no positivo o no finito, con cualquier modo',
      () {
        for (final modo in ModoRedondeo.values) {
          for (final m in [0.0, -5.0, double.nan, double.infinity]) {
            final e = _falla(
              [],
              redondeo: RedondeoTotal(modo: modo, multiplo: m),
            );
            expect(e.codigo, 'redondeo_invalido', reason: '$modo $m');
            expect(e.lugar, 'redondeo_total');
          }
        }
      },
    );
  });

  group('orden entre errores', () {
    test('el redondeo se revisa antes que todo', () {
      final e = _falla(
        [_c('Mal')],
        parametros: {'Mal': 1},
        redondeo: const RedondeoTotal(multiplo: 0),
      );
      expect(e.codigo, 'redondeo_invalido');
    });
    test('parámetro reservado antes que concepto inválido', () {
      final e = _falla([_c('Mal')], parametros: {'kg_acero': 1});
      expect(e.lugar, 'parametros.kg_acero');
    });
    test('en un parámetro, el nombre se revisa antes que el valor', () {
      expect(
        _falla([], parametros: {'Mal': double.nan}).codigo,
        'clave_invalida',
      );
    });
    test('parámetros antes que datos del trabajo', () {
      final e = _falla([], parametros: {'Mal': 1}, datos: {'Peor': 1});
      expect(e.lugar, 'parametros.Mal');
    });
    test('categoría antes que reservado', () {
      expect(
        _falla([_c('kg_acero', categoria: 'otra')]).codigo,
        'categoria_invalida',
      );
    });
    test('clave inválida antes que categoría', () {
      expect(_falla([_c('Mal', categoria: 'otra')]).codigo, 'clave_invalida');
    });
    test('nombres de conceptos antes que líneas extra y ajustes', () {
      final e = _falla(
        [_c('Mal')],
        ajustes: const Ajustes(
          parametros: {'nada': 1},
          lineasExtra: [
            LineaExtra(
              clave: 'Peor',
              nombre: 'P',
              categoria: 'extra',
              valor: 1,
            ),
          ],
        ),
      );
      expect(e.lugar, 'conceptos[0]');
    });
    test('líneas extra antes que ajustes de parámetros y líneas fijas', () {
      final e = _falla(
        [_c('a')],
        ajustes: const Ajustes(
          parametros: {'nada': 1},
          lineasFijas: {'zz': 1},
          lineasExtra: [
            LineaExtra(
              clave: 'Peor',
              nombre: 'P',
              categoria: 'extra',
              valor: 1,
            ),
          ],
        ),
      );
      expect(e.lugar, 'lineas_extra[0]');
    });
    test('parámetros de ajustes antes que líneas fijas', () {
      final e = _falla(
        [_c('a')],
        ajustes: const Ajustes(parametros: {'nada': 1}, lineasFijas: {'zz': 1}),
      );
      expect(e.codigo, 'parametro_desconocido');
    });
    test('estructura (paso 1) antes que sintaxis', () {
      final e = _falla([_c('a', formula: '1 +'), _c('Mal')]);
      expect(e.codigo, 'clave_invalida');
    });
    test('sintaxis del concepto 2 antes que referencia del concepto 1', () {
      final e = _falla([_c('a', formula: 'nada'), _c('b', formula: '1 +')]);
      expect(e.lugar, 'conceptos[1].formula');
      expect(e.codigo, 'sintaxis');
    });
    test('la fórmula se analiza antes que la condición', () {
      final e = _falla([_c('a', formula: '1 +', condicion: 'merma &&')]);
      expect(e.lugar, 'conceptos[0].formula');
    });
    test('función antes que variable, aunque la variable aparezca antes', () {
      final e = _falla([_c('a', formula: 'nada + raiz(1)')]);
      expect(e.codigo, 'funcion_desconocida');
    });
    test('función de la condición antes que variable de la fórmula', () {
      final e = _falla([_c('a', formula: 'nada', condicion: 'raiz(1)')]);
      expect(e.lugar, 'conceptos[0].condicion');
      expect(e.codigo, 'funcion_desconocida');
    });
    test('referencias por concepto en orden', () {
      final e = _falla([_c('a', formula: 'nada'), _c('b', formula: 'raiz(1)')]);
      expect(e.lugar, 'conceptos[0].formula');
    });
  });

  group('conceptos fijados', () {
    test('con una referencia desconocida validan', () {
      final v = _validar([
        _c('a', formula: 'nada + raiz(1)', condicion: 'tambien_nada'),
      ], ajustes: const Ajustes(lineasFijas: {'a': 100}));
      expect(v.conceptos.single.fijo, isTrue);
      expect(v.lineasFijas, {'a': 100.0});
    });
    test('con un error de sintaxis no', () {
      final e = _falla([
        _c('a', formula: '1 +'),
      ], ajustes: const Ajustes(lineasFijas: {'a': 100}));
      expect(e.codigo, 'sintaxis');
      expect(
        _falla([
          _c('a', condicion: '&&'),
        ], ajustes: const Ajustes(lineasFijas: {'a': 100})).lugar,
        'conceptos[0].condicion',
      );
    });
    test('los demás conceptos sí se revisan', () {
      final e = _falla([
        _c('a', formula: 'nada'),
        _c('b', formula: 'nada'),
      ], ajustes: const Ajustes(lineasFijas: {'a': 100}));
      expect(e.lugar, 'conceptos[1].formula');
    });
  });

  group('resultado', () {
    test('condición nula, vacía o de espacios es sin condición', () {
      final v = _validar([
        _c('a'),
        _c('b', condicion: ''),
        _c('c', condicion: '   '),
        _c('d', condicion: 'con_iva'),
      ]);
      expect(v.conceptos.map((c) => c.condicion == null), [
        true,
        true,
        true,
        false,
      ]);
      expect(v.conceptos[0].usadosCondicion, isNull);
      expect(v.conceptos[3].usadosCondicion!.variables.keys, ['con_iva']);
      expect(v.conceptos.map((c) => c.indice), [0, 1, 2, 3]);
      expect(v.conceptos[3].categoria, Categoria.material);
      expect(v.conceptos[0].usadosFormula.variables, isEmpty);
    });
    test(
      'los ajustes de parámetros quedan encima sin alterar los originales',
      () {
        final parametros = <String, Object?>{'merma': 0.05, 'con_iva': false};
        final ajustes = Ajustes.fromJson({
          'parametros': {'merma': 0.1, 'con_iva': true},
        });
        final v = _validar([_c('a')], parametros: parametros, ajustes: ajustes);
        expect(v.parametros, {'merma': 0.1, 'con_iva': true});
        expect(parametros, {'merma': 0.05, 'con_iva': false});
        expect(ajustes.parametros['merma'], 0.1);
      },
    );
    test('los números se normalizan a double y los datos se conservan', () {
      final v = _validar(
        [],
        parametros: {'p': 3, 'q': 'x'},
        datos: {'d': 2, 'e': true},
      );
      expect(v.parametros['p'], isA<double>());
      expect(v.parametros['q'], 'x');
      expect(v.datosTrabajo['d'], isA<double>());
      expect(v.datosTrabajo['e'], true);
    });
    test('las colecciones expuestas son inmodificables', () {
      final v = _validar(
        [_c('a')],
        ajustes: const Ajustes(
          lineasFijas: {'a': 1},
          lineasExtra: [
            LineaExtra(clave: 'f', nombre: 'F', categoria: 'extra', valor: 1),
          ],
        ),
      );
      expect(() => v.conceptos.clear(), throwsUnsupportedError);
      expect(() => v.lineasExtra.clear(), throwsUnsupportedError);
      expect(() => v.parametros['x'] = 1, throwsUnsupportedError);
      expect(() => v.datosTrabajo['x'] = 1, throwsUnsupportedError);
      expect(() => v.lineasFijas['x'] = 1, throwsUnsupportedError);
    });
    test(
      'la receta se devuelve igual y el mismo dorado valida igual dos veces',
      () {
        final receta = _r([_c('a')]);
        final a = validarReceta(receta, parametros: {}, datosTrabajo: {});
        final b = validarReceta(receta, parametros: {}, datosTrabajo: {});
        expect(a.receta, receta);
        expect(a.conceptos.single.concepto, b.conceptos.single.concepto);
      },
    );
  });

  test('el JSON de la receta ya validada sigue igual', () {
    final json =
        (cargarEntrada('recetas')['recetas']! as List<Object?>).first!
            as Map<String, Object?>;
    expect(Receta.fromJson(json).toJson(), coincideJson(json));
  });
}
