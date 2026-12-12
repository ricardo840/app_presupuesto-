import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/recetas/evaluacion.dart';
import 'package:linforge/motor/recetas/nombres.dart';
import 'package:linforge/motor/recetas/receta.dart';

Map<String, Object?> _json() => {
  'lineas': [
    {
      'clave': 'mano_obra',
      'nombre': 'Mano de obra',
      'categoria': 'mano_obra',
      'centavos': 49410,
      'aplica': true,
      'origen': 'formula',
      'visible_cliente': true,
      'rastro': {
        'formula': 'horas * tarifa_hora',
        'condicion': null,
        'valores': {'horas': 3.294, 'tarifa_hora': 150.0},
      },
    },
    {
      'clave': 'horas',
      'nombre': 'Horas',
      'categoria': 'auxiliar',
      'valor': 3.294,
      'aplica': true,
      'origen': 'fijo',
      'visible_cliente': false,
    },
    {
      'clave': 'flete',
      'nombre': 'Flete',
      'categoria': 'extra',
      'centavos': 1000,
      'aplica': true,
      'origen': 'extra',
      'visible_cliente': true,
    },
  ],
  'agregados_centavos': {
    for (var i = 0; i < agregados.length; i++) agregados[i]: i * 10,
  },
  'suma_centavos': 100,
  'ajuste_redondeo_centavos': 5,
  'total_centavos': 105,
};

Evaluacion _leer(Map<String, Object?> j) => Evaluacion.fromJson(j);

Map<String, Object?> _copia() =>
    jsonDecode(jsonEncode(_json())) as Map<String, Object?>;

ErrorMotor _error(Map<String, Object?> j) {
  try {
    _leer(j);
  } on ErrorMotor catch (e) {
    return e;
  }
  throw StateError('no lanzó ErrorMotor');
}

void main() {
  group('Evaluacion JSON', () {
    test('ida y vuelta, con claves y orden del documento', () {
      final ev = _leer(_json());
      expect(ev.toJson(), _json());
      expect(ev.toJson().keys, [
        'lineas',
        'agregados_centavos',
        'suma_centavos',
        'ajuste_redondeo_centavos',
        'total_centavos',
      ]);
      final l = (ev.toJson()['lineas']! as List).first as Map<String, Object?>;
      expect(l.keys, [
        'clave',
        'nombre',
        'categoria',
        'centavos',
        'aplica',
        'origen',
        'visible_cliente',
        'rastro',
      ]);
      expect(
        ((ev.toJson()['lineas']! as List)[1] as Map).containsKey('valor'),
        isTrue,
      );
      expect(ev.suma, 100);
      expect(ev.total, 105);
    });
    test('pasa por jsonEncode y jsonDecode sin cambios', () {
      final ev = _leer(_json());
      expect(_leer(_copia()), ev);
      expect(
        _leer(jsonDecode(jsonEncode(ev.toJson())) as Map<String, Object?>),
        ev,
      );
    });
    test('lectura de los tipos de cada línea', () {
      final ev = _leer(_json());
      expect(ev.lineas[0].categoria, Categoria.manoObra);
      expect(ev.lineas[0].valor, 494.10);
      expect(ev.lineas[1].valorAuxiliar, 3.294);
      expect(ev.lineas[1].valor, 3.294);
      expect(ev.lineas[1].centavos, isNull);
      expect(ev.lineas[1].origen, OrigenLinea.fijo);
      expect(ev.lineas[1].visibleCliente, isFalse);
      expect(ev.lineas[2].rastro, isNull);
      expect(ev.lineas[0].rastro!.valores['horas'], 3.294);
      expect(ev.linea('flete'), ev.lineas[2]);
    });
    test('el rastro admite booleanos y cadenas', () {
      final j = _copia();
      ((j['lineas']! as List).first as Map)['rastro'] = {
        'formula': 'f',
        'condicion': 'c',
        'valores': {'a': true, 'b': 'x', 'c': 2},
      };
      final r = _leer(j).lineas.first.rastro!;
      expect(r.condicion, 'c');
      expect(r.valores, {'a': true, 'b': 'x', 'c': 2.0});
      expect(r.valores['c'], isA<double>());
    });
  });

  group('igualdad e inmutabilidad', () {
    test('igualdad por valor y hashCode', () {
      final a = _leer(_json());
      final b = _leer(_copia());
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.lineas[0], b.lineas[0]);
      expect(a.lineas[0].hashCode, b.lineas[0].hashCode);
      expect(a.lineas[0].rastro, b.lineas[0].rastro);
      expect(a.lineas[0].rastro.hashCode, b.lineas[0].rastro.hashCode);
    });
    test('difieren si cambia un dato', () {
      final j = _copia()..['total_centavos'] = 106;
      expect(_leer(j), isNot(_leer(_json())));
      final k = _copia();
      ((k['lineas']! as List).first as Map)['centavos'] = 1;
      expect(_leer(k), isNot(_leer(_json())));
      final r = _copia();
      (((r['lineas']! as List).first as Map)['rastro']! as Map)['formula'] =
          'z';
      expect(_leer(r), isNot(_leer(_json())));
    });
    test('las colecciones son inmodificables', () {
      final ev = _leer(_json());
      expect(() => ev.lineas.clear(), throwsUnsupportedError);
      expect(() => ev.agregados['suma'] = 1, throwsUnsupportedError);
      expect(
        () => ev.lineas[0].rastro!.valores['x'] = 1.0,
        throwsUnsupportedError,
      );
    });
    test('una línea trae centavos o valor auxiliar, exactamente uno', () {
      expect(
        () => LineaEvaluada(
          clave: 'a',
          nombre: 'A',
          categoria: Categoria.material,
          aplica: true,
          origen: OrigenLinea.formula,
          visibleCliente: true,
        ),
        throwsA(anything),
      );
    });
  });

  group('evaluacion_invalida con la ruta en detalle', () {
    void malo(String ruta, void Function(Map<String, Object?> j) cambio) {
      test(ruta, () {
        final j = _copia();
        cambio(j);
        final e = _error(j);
        expect(e.codigo, 'evaluacion_invalida');
        expect(e.detalle, ruta);
      });
    }

    Map<String, Object?> linea(Map<String, Object?> j, int i) =>
        (j['lineas']! as List)[i] as Map<String, Object?>;

    malo('lineas', (j) => j.remove('lineas'));
    malo('lineas', (j) => j['lineas'] = {});
    malo('lineas[1]', (j) => (j['lineas']! as List<Object?>)[1] = 3);
    malo('lineas[0].clave', (j) => linea(j, 0).remove('clave'));
    malo('lineas[0].nombre', (j) => linea(j, 0)['nombre'] = 1);
    malo('lineas[0].categoria', (j) => linea(j, 0)['categoria'] = 'otra');
    malo('lineas[0].categoria', (j) => linea(j, 0).remove('categoria'));
    malo('lineas[0].centavos', (j) => linea(j, 0).remove('centavos'));
    malo('lineas[0].centavos', (j) => linea(j, 0)['centavos'] = 1.5);
    malo('lineas[0].centavos', (j) => linea(j, 0)['centavos'] = 'x');
    malo('lineas[1].valor', (j) => linea(j, 1).remove('valor'));
    malo('lineas[1].valor', (j) => linea(j, 1)['valor'] = 'x');
    malo('lineas[0].aplica', (j) => linea(j, 0)['aplica'] = 1);
    malo('lineas[0].origen', (j) => linea(j, 0)['origen'] = 'magia');
    malo('lineas[0].origen', (j) => linea(j, 0).remove('origen'));
    malo(
      'lineas[0].visible_cliente',
      (j) => linea(j, 0).remove('visible_cliente'),
    );
    malo('lineas[0].rastro', (j) => linea(j, 0)['rastro'] = 3);
    malo(
      'lineas[0].rastro.formula',
      (j) => (linea(j, 0)['rastro']! as Map).remove('formula'),
    );
    malo(
      'lineas[0].rastro.condicion',
      (j) => (linea(j, 0)['rastro']! as Map)['condicion'] = 4,
    );
    malo(
      'lineas[0].rastro.valores',
      (j) => (linea(j, 0)['rastro']! as Map)['valores'] = <Object?>[],
    );
    malo(
      'lineas[0].rastro.valores.horas',
      (j) =>
          ((linea(j, 0)['rastro']! as Map)['valores']! as Map)['horas'] = null,
    );
    malo(
      'lineas[0].rastro.valores.horas',
      (j) =>
          ((linea(j, 0)['rastro']! as Map)['valores']! as Map)['horas'] = [1],
    );
    malo('agregados_centavos', (j) => j.remove('agregados_centavos'));
    malo('agregados_centavos', (j) => j['agregados_centavos'] = []);
    malo(
      'agregados_centavos.suma',
      (j) => (j['agregados_centavos']! as Map).remove('suma'),
    );
    malo(
      'agregados_centavos.subtotal',
      (j) => (j['agregados_centavos']! as Map)['subtotal'] = 1.5,
    );
    malo('suma_centavos', (j) => j.remove('suma_centavos'));
    malo('suma_centavos', (j) => j['suma_centavos'] = 'x');
    malo('suma_centavos', (j) => j['suma_centavos'] = 999);
    malo(
      'ajuste_redondeo_centavos',
      (j) => j.remove('ajuste_redondeo_centavos'),
    );
    malo('total_centavos', (j) => j['total_centavos'] = null);
  });
}
