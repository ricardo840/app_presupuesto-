import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/plantillas/libre.dart';
import 'package:linforge/motor/plantillas/porton_abatible.dart';
import 'package:linforge/motor/plantillas/registro.dart';
import 'package:linforge/motor/plantillas/reja_ventana.dart';
import 'package:linforge/motor/plantillas/validacion.dart';
import 'package:linforge/motor/recetas/evaluacion.dart';
import 'package:linforge/motor/recetas/evaluar_receta.dart';
import 'package:linforge/motor/recetas/nombres.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../../soporte/fixtures.dart';

final Catalogo _catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
final RegistroPlantillas _registro = RegistroPlantillas([
  const PlantillaRejaVentana(),
  const PlantillaPortonAbatible(),
  const PlantillaLibre(),
]);

Map<String, Object?> _parametros() {
  final p = cargarEntrada('parametros')['parametros']! as Map<String, Object?>;
  return {
    for (final e in p.entries)
      e.key: (e.value! as Map<String, Object?>)['valor'],
  };
}

final Map<String, Receta> _recetas = {
  for (final r
      in (cargarEntrada('recetas')['recetas']! as List<Object?>)
          .cast<Map<String, Object?>>())
    r['clave']! as String: Receta.fromJson(r),
};

class _Trabajo {
  _Trabajo(this.tipo, this.medicion, this.datos);
  final String tipo;
  final Medicion medicion;
  final Map<String, Object?> datos;
}

_Trabajo _trabajo(String dorado) {
  final entrada = cargarDorado(dorado)['entrada']! as Map<String, Object?>;
  final tipo = entrada['plantilla']! as String;
  final r = aplicarPlantilla(
    _registro.porId(tipo),
    entrada['parametros']! as Map<String, Object?>,
    _catalogo,
  );
  return _Trabajo(
    tipo,
    medir(r.modelo!, _catalogo),
    entrada['datos_trabajo']! as Map<String, Object?>,
  );
}

final _Trabajo _reja = _trabajo('reja_1200x1000');

Evaluacion _evaluar(
  Receta receta,
  _Trabajo t, {
  Map<String, Object?>? parametros,
  Ajustes ajustes = const Ajustes(),
}) => evaluarReceta(
  receta: receta,
  medicion: t.medicion,
  catalogo: _catalogo,
  parametros: parametros ?? _parametros(),
  datosTrabajo: t.datos,
  tipo: t.tipo,
  ajustes: ajustes,
);

Concepto _c(
  String clave,
  String formula, {
  String categoria = 'material',
  String? condicion,
}) => Concepto(
  clave: clave,
  nombre: clave,
  categoria: categoria,
  formula: formula,
  condicion: condicion,
);

Receta _r(List<Concepto> cs, {RedondeoTotal? redondeo}) => Receta(
  clave: 'r',
  nombre: 'R',
  conceptos: cs,
  redondeoTotal: redondeo ?? const RedondeoTotal(),
);

Evaluacion _ev(
  List<Concepto> cs, {
  RedondeoTotal? redondeo,
  Ajustes ajustes = const Ajustes(),
}) => _evaluar(_r(cs, redondeo: redondeo), _reja, ajustes: ajustes);

ErrorMotor _error(
  List<Concepto> cs, {
  RedondeoTotal? redondeo,
  Ajustes ajustes = const Ajustes(),
}) {
  try {
    _ev(cs, redondeo: redondeo, ajustes: ajustes);
  } on ErrorMotor catch (e) {
    return e;
  }
  throw StateError('no lanzó ErrorMotor');
}

int _cent(Object? pesos) => ((pesos! as num) * 100).round();

/// Todas las evaluaciones de los dorados de trabajo.
List<(String, String, Map<String, Object?>)> _dorados() => [
  for (final d in nombresTrabajosDorados())
    for (final e
        in ((cargarDorado(d)['esperado']!
                    as Map<String, Object?>)['evaluaciones']!
                as Map<String, Object?>)
            .entries)
      (d, e.key, e.value! as Map<String, Object?>),
];

Evaluacion _evaluarDorado(String dorado, Map<String, Object?> esperado) =>
    _evaluar(
      _recetas[esperado['receta']]!,
      _trabajo(dorado),
      ajustes: Ajustes.fromJson(
        (esperado['ajustes'] as Map<String, Object?>?) ?? {},
      ),
    );

void main() {
  group('evaluaciones doradas', () {
    final todas = _dorados();

    test('se recorren las evaluaciones, incluidas las de ajustes', () {
      final ids = [for (final (_, id, _) in todas) id];
      expect(todas.length, greaterThanOrEqualTo(15));
      expect(ids, contains('despiece_iva_descuento'));
      expect(ids, contains('despiece_ajustes_manuales'));
    });

    test('cada línea, agregado, suma, ajuste y total coinciden', () {
      for (final (dorado, id, esperado) in todas) {
        final razon = '$dorado/$id';
        final ev = _evaluarDorado(dorado, esperado);
        final lineas = (esperado['lineas']! as List<Object?>)
            .cast<Map<String, Object?>>();
        expect(
          [for (final l in ev.lineas) l.clave],
          [for (final l in lineas) l['clave']],
          reason: '$razon: orden',
        );
        for (var i = 0; i < lineas.length; i++) {
          final e = lineas[i];
          final l = ev.lineas[i];
          final r = '$razon/${e['clave']}';
          expect(l.nombre, e['nombre'], reason: r);
          expect(l.categoria.clave, e['categoria'], reason: r);
          expect(l.aplica, e['aplica'], reason: r);
          expect(l.origen.name, e['origen'], reason: r);
          expect(l.visibleCliente, e['visible_cliente'], reason: r);
          if (l.categoria == Categoria.auxiliar) {
            expect(l.centavos, isNull, reason: r);
            expect(
              l.valorAuxiliar,
              closeTo((e['valor']! as num).toDouble(), 1e-5),
              reason: r,
            );
          } else {
            expect(l.valorAuxiliar, isNull, reason: r);
            expect(l.centavos, _cent(e['valor']), reason: r);
          }
        }
        final ag = esperado['agregados']! as Map<String, Object?>;
        expect(ev.agregados.keys.toList(), agregados, reason: razon);
        for (final k in agregados) {
          expect(ev.agregados[k], _cent(ag[k]), reason: '$razon/$k');
        }
        expect(ev.suma, _cent(esperado['suma']), reason: razon);
        expect(
          ev.ajusteRedondeo,
          _cent(esperado['ajuste_redondeo']),
          reason: razon,
        );
        expect(ev.total, _cent(esperado['total']), reason: razon);
      }
    });

    test('lo que se ve suma exacto: categorías, compuestos y total', () {
      for (final (dorado, id, esperado) in todas) {
        final ev = _evaluarDorado(dorado, esperado);
        final r = '$dorado/$id';
        for (final cat in Categoria.values.where((c) => c.esDinero)) {
          final suma = ev.lineas
              .where((l) => l.categoria == cat)
              .fold<int>(0, (a, l) => a + l.centavos!);
          expect(ev.agregados[cat.agregado], suma, reason: '$r/${cat.clave}');
        }
        final a = ev.agregados;
        expect(
          a['costo_directo'],
          a['total_material']! +
              a['total_mano_obra']! +
              a['total_global']! +
              a['total_extra']!,
          reason: r,
        );
        expect(
          a['subtotal'],
          a['costo_directo']! + a['total_utilidad']!,
          reason: r,
        );
        expect(
          a['base_impuesto'],
          a['subtotal']! + a['total_descuento']!,
          reason: r,
        );
        expect(
          a['suma'],
          a['base_impuesto']! + a['total_impuesto']!,
          reason: r,
        );
        expect(ev.total, ev.suma + ev.ajusteRedondeo, reason: r);
      }
    });

    test('ida y vuelta de JSON, también por jsonEncode', () {
      for (final (dorado, id, esperado) in todas) {
        final ev = _evaluarDorado(dorado, esperado);
        final viaTexto = Evaluacion.fromJson(
          jsonDecode(jsonEncode(ev.toJson())) as Map<String, Object?>,
        );
        expect(viaTexto, ev, reason: '$dorado/$id');
        expect(viaTexto.toJson(), ev.toJson(), reason: '$dorado/$id');
      }
    });

    test('toda línea de fórmula trae su rastro; las fijas y extra, no', () {
      for (final (d, id, e) in _dorados()) {
        final receta = _recetas[e['receta']! as String]!;
        final ev = _evaluar(
          receta,
          _trabajo(d),
          ajustes: Ajustes.fromJson(e['ajustes']! as Map<String, Object?>),
        );
        for (final l in ev.lineas) {
          final reason = '$d/$id/${l.clave}';
          if (l.origen != OrigenLinea.formula) {
            expect(l.rastro, isNull, reason: reason);
            continue;
          }
          final c = receta.conceptos.firstWhere((c) => c.clave == l.clave);
          expect(l.rastro!.formula, c.formula, reason: reason);
          expect(l.rastro!.condicion, c.condicion, reason: reason);
          expect(l.rastro!.valores, isNotEmpty, reason: reason);
        }
      }
    });

    test('dos llamadas iguales dan el mismo JSON', () {
      final (dorado, _, esperado) = todas.first;
      expect(
        jsonEncode(_evaluarDorado(dorado, esperado).toJson()),
        jsonEncode(_evaluarDorado(dorado, esperado).toJson()),
      );
    });
  });

  group('casos de recetas mal formadas y válidas', () {
    final entradas =
        (cargarEntrada('casos_recetas_error')['casos']! as List<Object?>)
            .cast<Map<String, Object?>>();
    final dorados =
        (cargarDorado('casos_recetas_error')['casos']! as List<Object?>)
            .cast<Map<String, Object?>>();

    test('todos se recorren: error esperado o valores esperados', () {
      var recorridos = 0;
      var conError = 0;
      var validos = 0;
      for (var i = 0; i < entradas.length; i++) {
        final entrada = entradas[i];
        final dorado = dorados[i];
        expect(entrada['id'], dorado['id']);
        final receta = _r([
          for (final c in entrada['conceptos']! as List<Object?>)
            Concepto.fromJson(c! as Map<String, Object?>),
        ]);
        final ajustes = Ajustes.fromJson(
          (entrada['ajustes'] as Map<String, Object?>?) ?? {},
        );
        final id = entrada['id'];
        final esperadoError = dorado['error'] as String?;
        if (esperadoError != null) {
          conError++;
          try {
            _evaluar(receta, _reja, ajustes: ajustes);
            fail('$id debía fallar con $esperadoError');
          } on ErrorMotor catch (e) {
            expect(e.codigo, esperadoError, reason: '$id');
          }
        } else {
          validos++;
          final ev = _evaluar(receta, _reja, ajustes: ajustes);
          final esperado = dorado['esperado']! as Map<String, Object?>;
          expect(ev.total, _cent(esperado['total']), reason: '$id');
          final lineas = esperado['lineas']! as Map<String, Object?>;
          for (final e in lineas.entries) {
            expect(
              ev.linea(e.key)!.valor,
              closeTo((e.value! as num).toDouble(), 1e-5),
              reason: '$id/${e.key}',
            );
          }
        }
        recorridos++;
      }
      expect(recorridos, dorados.length);
      expect(conError, greaterThan(15));
      expect(validos, 2);
    });
  });

  group('ejemplo resuelto de la sección 10', () {
    final ev = _evaluar(_recetas['despiece']!, _reja);
    test('valores de cada línea y total', () {
      expect(ev.linea('material')!.centavos, 96075);
      expect(ev.linea('consumibles')!.centavos, 9491);
      expect(ev.linea('pintura')!.centavos, 8292);
      expect(ev.linea('horas')!.valorAuxiliar, closeTo(3.294, 1e-3));
      expect(ev.linea('mano_obra')!.centavos, 49410);
      expect(ev.linea('instalacion')!.centavos, 50000);
      expect(ev.agregados['costo_directo'], 213268);
      expect(ev.linea('utilidad')!.centavos, 63980);
      expect(ev.suma, 277248);
      expect(ev.total, 280000);
      expect(ev.ajusteRedondeo, 2752);
    });
    test('el rastro de mano_obra trae fórmula y valores en orden', () {
      final r = ev.linea('mano_obra')!.rastro!;
      expect(r.formula, 'horas * tarifa_hora * personas');
      expect(r.condicion, isNull);
      expect(r.valores.keys.toList(), ['horas', 'tarifa_hora', 'personas']);
      expect(r.valores['horas'], closeTo(3.294, 1e-3));
      expect(r.valores['tarifa_hora'], 150.0);
      expect(r.valores['personas'], 1.0);
    });
    test('el dinero del rastro va en pesos', () {
      final r = ev.linea('utilidad')!.rastro!;
      expect(r.valores['costo_directo'], 2132.68);
    });
  });

  group('rastro', () {
    test('la rama de si que no se toma no aparece ni se evalúa', () {
      final ev = _ev([_c('a', 'si(con_instalacion, 10, x_no_existe + merma)')]);
      final r = ev.linea('a')!.rastro!;
      expect(r.valores, {'con_instalacion': true});
      expect(ev.linea('a')!.centavos, 1000);
    });
    test('una x_ inexistente que sí se consulta da variable_desconocida', () {
      final e = _error([_c('a', 'x_no_existe')]);
      expect(e.codigo, 'variable_desconocida');
      expect(e.detalle, 'x_no_existe');
      expect(e.lugar, 'conceptos[0].formula');
      expect(e.posicion, 0);
    });
    test('una x_ de la plantilla se consulta y se anota', () {
      final ev = _ev([_c('a', 'x_barrotes')]);
      expect(ev.linea('a')!.rastro!.valores.keys, ['x_barrotes']);
    });
    test('un artículo lleva su llave y el precio sale del catálogo', () {
      final ev = _ev([
        _c(
          'a',
          'art_kg("angulo-1x1-8") + art_precio("angulo-1x1-8") '
              '+ art_kg("angulo-1x1-8")',
        ),
      ]);
      final r = ev.linea('a')!.rastro!;
      expect(r.valores.keys.toList(), [
        'art_kg("angulo-1x1-8")',
        'art_precio("angulo-1x1-8")',
      ]);
      expect(
        r.valores['art_precio("angulo-1x1-8")'],
        _catalogo.articulo('angulo-1x1-8').precio,
      );
      expect(
        r.valores['art_kg("angulo-1x1-8")'],
        _reja.medicion.porArticulo['angulo-1x1-8']!.kg,
      );
    });
    test('un artículo del catálogo que el trabajo no usa vale 0', () {
      final sinUso = _catalogo.articulos
          .map((a) => a.clave)
          .firstWhere((k) => !_reja.medicion.porArticulo.containsKey(k));
      final ev = _ev([_c('a', 'art_kg("$sinUso") + art_tramos("$sinUso")')]);
      expect(ev.linea('a')!.centavos, 0);
    });
    test('un artículo fuera del catálogo da articulo_desconocido', () {
      final e = _error([_c('a', '1 + art_kg("no-existe")')]);
      expect(e.codigo, 'articulo_desconocido');
      expect(e.detalle, 'no-existe');
      expect(e.lugar, 'conceptos[0].formula');
      expect(e.posicion, isNotNull);
    });
    test('sin repetir y en el orden de la primera consulta', () {
      final ev = _ev([_c('a', 'merma + kg_acero + merma * kg_acero')]);
      expect(ev.linea('a')!.rastro!.valores.keys, ['merma', 'kg_acero']);
    });
    test('condición y fórmula comparten un solo mapa, condición primero', () {
      final ev = _ev([
        _c('a', 'merma + kg_acero', condicion: 'con_instalacion'),
      ]);
      final l = ev.linea('a')!;
      expect(l.rastro!.condicion, 'con_instalacion');
      expect(l.rastro!.formula, 'merma + kg_acero');
      expect(l.rastro!.valores.keys.toList(), [
        'con_instalacion',
        'merma',
        'kg_acero',
      ]);
    });
    test(
      'condición falsa: vale 0, no aplica y el rastro es el de la condición',
      () {
        final ev = _ev([
          _c('a', 'merma * kg_acero', condicion: 'con_iva'),
          _c('h', 'merma', categoria: 'auxiliar', condicion: 'con_iva'),
        ]);
        final l = ev.linea('a')!;
        expect(l.aplica, isFalse);
        expect(l.centavos, 0);
        expect(l.rastro!.valores, {'con_iva': false});
        expect(l.rastro!.formula, 'merma * kg_acero');
        expect(l.rastro!.condicion, 'con_iva');
        final h = ev.linea('h')!;
        expect(h.valorAuxiliar, 0.0);
        expect(h.centavos, isNull);
        expect(h.valor, 0.0);
      },
    );
    test('una condición vacía no es condición', () {
      final ev = _ev([_c('a', '1', condicion: '  ')]);
      expect(ev.linea('a')!.rastro!.condicion, isNull);
    });
    test('fijas y extra no llevan rastro; las extra van al final', () {
      final ev = _ev(
        [_c('a', 'merma'), _c('b', '2')],
        ajustes: const Ajustes(
          lineasFijas: {'a': 123.456},
          lineasExtra: [
            LineaExtra(
              clave: 'flete',
              nombre: 'Flete',
              categoria: 'extra',
              valor: 10.005,
            ),
          ],
        ),
      );
      expect([for (final l in ev.lineas) l.clave], ['a', 'b', 'flete']);
      expect(ev.linea('a')!.origen, OrigenLinea.fijo);
      expect(ev.linea('a')!.rastro, isNull);
      expect(ev.linea('a')!.centavos, 12346);
      expect(ev.linea('flete')!.origen, OrigenLinea.extra);
      expect(ev.linea('flete')!.rastro, isNull);
      expect(ev.linea('flete')!.centavos, 1001);
      expect(ev.linea('flete')!.visibleCliente, isTrue);
      expect(ev.linea('flete')!.aplica, isTrue);
      expect(ev.agregados['total_extra'], 1001);
    });
    test('un auxiliar fijado guarda el valor tal cual', () {
      final ev = _ev([
        _c('h', '1', categoria: 'auxiliar'),
      ], ajustes: const Ajustes(lineasFijas: {'h': 3.14159}));
      expect(ev.linea('h')!.valorAuxiliar, 3.14159);
      expect(ev.linea('h')!.centavos, isNull);
    });
    test('una fórmula puede usar una línea extra y recibe pesos', () {
      final ev = _ev(
        [_c('a', 'flete * 2')],
        ajustes: const Ajustes(
          lineasExtra: [
            LineaExtra(
              clave: 'flete',
              nombre: 'Flete',
              categoria: 'extra',
              valor: 10.5,
            ),
          ],
        ),
      );
      expect(ev.linea('a')!.centavos, 2100);
    });
    test('visible_cliente sale del concepto', () {
      final ev = _ev([
        const Concepto(
          clave: 'a',
          nombre: 'A',
          categoria: 'material',
          formula: '1',
          visibleCliente: false,
        ),
      ]);
      expect(ev.linea('a')!.visibleCliente, isFalse);
    });
  });

  group('errores al evaluar', () {
    test('la fórmula que no da número es tipo con la clave en detalle', () {
      final e = _error([_c('a', 'con_instalacion')]);
      expect(
        e,
        const ErrorMotor('tipo', detalle: 'a', lugar: 'conceptos[0].formula'),
      );
    });
    test('la condición que no da booleano es tipo', () {
      final e = _error([_c('x', '1'), _c('a', '1', condicion: '1 + 1')]);
      expect(
        e,
        const ErrorMotor('tipo', detalle: 'a', lugar: 'conceptos[1].condicion'),
      );
    });
    test('un error del evaluador trae lugar y posición', () {
      final e = _error([_c('a', '1'), _c('b', '1 / 0')]);
      expect(e.codigo, 'division_entre_cero');
      expect(e.lugar, 'conceptos[1].formula');
      expect(e.posicion, 2);
      final c = _error([_c('a', '1', condicion: '1 / 0 > 1')]);
      expect(c.lugar, 'conceptos[0].condicion');
    });
    test('los errores de validación pasan tal cual', () {
      expect(_error([_c('a', 'nada')]).codigo, 'variable_desconocida');
    });
  });

  group('ciclos', () {
    test('detalle con los conceptos del ciclo y lugar del primero', () {
      final e = _error([_c('z', '1'), _c('a', 'b + 1'), _c('b', 'a * 2')]);
      expect(
        e,
        const ErrorMotor('ciclo', detalle: 'a, b', lugar: 'conceptos[1]'),
      );
    });
    test('un concepto que solo depende del ciclo no aparece', () {
      final e = _error([
        _c('colgado', 'b + 1'),
        _c('a', 'b + 1'),
        _c('b', 'a * 2'),
      ]);
      expect(e.codigo, 'ciclo');
      expect(e.detalle, 'a, b');
      expect(e.lugar, 'conceptos[1]');
    });
    test('con dos ciclos encadenados solo se reporta el primero', () {
      final e = _error([
        _c('puente', 'e + 1'),
        _c('a', 'b + puente'),
        _c('b', 'a'),
        _c('e', 'f'),
        _c('f', 'e'),
      ]);
      expect(
        e,
        const ErrorMotor('ciclo', detalle: 'a, b', lugar: 'conceptos[1]'),
      );
    });
    test('el detalle va en el orden de la receta', () {
      final e = _error([_c('b', 'a'), _c('a', 'b')]);
      expect(e.detalle, 'b, a');
      expect(e.lugar, 'conceptos[0]');
    });
    test('se refiere a sí mismo', () {
      final e = _error([_c('material', 'material + 10')]);
      expect(
        e,
        const ErrorMotor('ciclo', detalle: 'material', lugar: 'conceptos[0]'),
      );
    });
    test('un ciclo por un agregado', () {
      final e = _error([
        _c('material', 'costo_material_compra'),
        _c('extra_raro', 'costo_directo * 0.1', categoria: 'extra'),
      ]);
      expect(e.codigo, 'ciclo');
      expect(e.detalle, 'extra_raro');
    });
    test('una línea fijada rompe el ciclo', () {
      final ev = _ev([
        _c('a', 'b + 1'),
        _c('b', 'a * 2'),
      ], ajustes: const Ajustes(lineasFijas: {'a': 5}));
      expect(ev.linea('b')!.centavos, 1000);
    });
    test('el orden de la receta no importa: se calcula por dependencias', () {
      final ev = _ev([
        _c('utilidad', 'costo_directo * 0.5', categoria: 'utilidad'),
        _c('b', 'a * 2'),
        _c('a', '10'),
      ]);
      expect(ev.linea('b')!.centavos, 2000);
      expect(ev.linea('utilidad')!.centavos, 1500);
      expect([for (final l in ev.lineas) l.clave], ['utilidad', 'b', 'a']);
    });
    test('en la misma capa el primer error es el del primer nodo', () {
      final e = _error([_c('a', '1 / 0'), _c('b', 'con_iva')]);
      expect(e.codigo, 'division_entre_cero');
    });
  });

  group('límite de 2^53 centavos', () {
    const grande = 100000000000000.0; // 1e14 pesos = 1e16 centavos
    test('en una línea de fórmula', () {
      expect(
        _error([_c('a', '100000000000000')]),
        const ErrorMotor(
          'no_finito',
          detalle: 'a',
          lugar: 'conceptos[0].formula',
        ),
      );
    });
    test('justo debajo del límite pasa', () {
      final ev = _ev([_c('a', '90000000000000')]);
      expect(ev.linea('a')!.centavos, 9000000000000000);
    });
    test('en una línea fija', () {
      expect(
        _error([
          _c('a', '1'),
        ], ajustes: const Ajustes(lineasFijas: {'a': grande})),
        const ErrorMotor(
          'no_finito',
          detalle: 'a',
          lugar: 'ajustes.lineas_fijas.a',
        ),
      );
      expect(
        _error([
          _c('a', '1'),
        ], ajustes: const Ajustes(lineasFijas: {'a': -grande})).codigo,
        'no_finito',
      );
    });
    test('en una línea extra', () {
      expect(
        _error(
          [_c('a', '1')],
          ajustes: const Ajustes(
            lineasExtra: [
              LineaExtra(
                clave: 'f',
                nombre: 'F',
                categoria: 'extra',
                valor: grande,
              ),
            ],
          ),
        ),
        const ErrorMotor('no_finito', detalle: 'f', lugar: 'lineas_extra[0]'),
      );
    });
    test('en un agregado, sin lugar', () {
      final e = _error([_c('a', '50000000000000'), _c('b', '50000000000000')]);
      expect(e, const ErrorMotor('no_finito', detalle: 'total_material'));
    });
    test('en un auxiliar no aplica el límite', () {
      final ev = _ev([_c('h', '100000000000000', categoria: 'auxiliar')]);
      expect(ev.linea('h')!.valorAuxiliar, grande);
    });
    test('en el total redondeado', () {
      final e = _error(
        [_c('a', '90000000000000')],
        redondeo: const RedondeoTotal(
          modo: ModoRedondeo.arriba,
          multiplo: 100000000000000,
        ),
      );
      expect(e.codigo, 'no_finito');
      expect(e.detalle, 'total');
      expect(e.lugar, isNull);
    });
    test('un cociente enorme se protege como en el evaluador', () {
      final ev = _ev(
        [_c('a', '90000000000000')],
        redondeo: const RedondeoTotal(
          modo: ModoRedondeo.arriba,
          multiplo: 0.001,
        ),
      );
      expect(ev.total, ev.suma);
    });
  });

  group('redondeo del total', () {
    int total(String formula, ModoRedondeo modo, [double m = 50]) => _ev([
      _c('a', formula),
    ], redondeo: RedondeoTotal(modo: modo, multiplo: m)).total;

    test('ninguno deja la suma y el ajuste en 0', () {
      final ev = _ev([_c('a', '2772.48')]);
      expect(ev.total, 277248);
      expect(ev.ajusteRedondeo, 0);
    });
    test('arriba, abajo y cercano con suma positiva', () {
      expect(total('2772.48', ModoRedondeo.arriba), 280000);
      expect(total('2772.48', ModoRedondeo.abajo), 275000);
      expect(total('2772.48', ModoRedondeo.cercano), 275000);
      expect(total('2790', ModoRedondeo.cercano), 280000);
      expect(total('2775', ModoRedondeo.cercano), 280000);
    });
    test('con suma negativa', () {
      expect(total('-2772.48', ModoRedondeo.arriba), -275000);
      expect(total('-2772.48', ModoRedondeo.abajo), -280000);
      expect(total('-2772.48', ModoRedondeo.cercano), -275000);
    });
    test('cercano con un empate negativo sube, como piso(x + 0.5)', () {
      final ev = _ev(
        [_c('d', '-2775', categoria: 'descuento')],
        redondeo: const RedondeoTotal(modo: ModoRedondeo.cercano, multiplo: 50),
      );
      expect(ev.total, -275000);
    });
    test('con suma que ya es múltiplo exacto', () {
      for (final modo in ModoRedondeo.values) {
        expect(total('2800', modo), 280000, reason: '$modo');
        expect(total('-2800', modo), -280000, reason: '$modo');
      }
    });
    test('el ajuste es total menos suma y el múltiplo puede ser decimal', () {
      final ev = _ev(
        [_c('a', '10.03')],
        redondeo: const RedondeoTotal(modo: ModoRedondeo.arriba, multiplo: 0.5),
      );
      expect(ev.total, 1050);
      expect(ev.ajusteRedondeo, 47);
      expect(ev.suma, 1003);
    });
    test('la suma 0 da total 0', () {
      expect(total('0', ModoRedondeo.arriba), 0);
    });
  });

  group('agregados y estructura', () {
    test('los agregados salen en el orden de `agregados`', () {
      final ev = _ev([_c('a', '1')]);
      expect(ev.agregados.keys.toList(), agregados);
      expect(ev.agregados['total_material'], 100);
      expect(ev.agregados['suma'], 100);
    });
    test('una receta sin conceptos da todo en cero', () {
      final ev = _ev([]);
      expect(ev.lineas, isEmpty);
      expect(ev.total, 0);
      expect(ev.agregados.values.every((v) => v == 0), isTrue);
    });
    test('una condición puede usar un agregado', () {
      final ev = _ev([
        _c(
          'flete',
          '50',
          categoria: 'utilidad',
          condicion: 'costo_directo > 100',
        ),
        _c('material', '101'),
      ]);
      expect(ev.linea('flete')!.aplica, isTrue);
      expect(ev.total, 15100);
    });
    test('un empate negativo en centavos se aleja de cero', () {
      final ev = _ev([_c('d', '-10.005', categoria: 'descuento')]);
      expect(ev.linea('d')!.centavos, -1001);
    });
    test('una línea auxiliar no entra a ningún agregado', () {
      final ev = _ev([_c('h', '5', categoria: 'auxiliar'), _c('a', 'h')]);
      expect(ev.linea('a')!.centavos, 500);
      expect(ev.suma, 500);
    });
    test('los ajustes de parámetros cambian el cálculo', () {
      final base = _evaluar(_recetas['despiece']!, _reja);
      final ev = _evaluar(
        _recetas['despiece']!,
        _reja,
        ajustes: const Ajustes(parametros: {'merma': 0.5}),
      );
      expect(
        ev.linea('material')!.centavos,
        isNot(base.linea('material')!.centavos),
      );
    });
    test('la evaluación es inmodificable', () {
      final ev = _ev([_c('a', 'merma')]);
      expect(() => ev.lineas.clear(), throwsUnsupportedError);
      expect(() => ev.agregados['suma'] = 1, throwsUnsupportedError);
      expect(
        () => ev.linea('a')!.rastro!.valores['x'] = 1.0,
        throwsUnsupportedError,
      );
    });
    test('linea() devuelve null si no existe', () {
      expect(_ev([_c('a', '1')]).linea('zz'), isNull);
    });
  });
}
