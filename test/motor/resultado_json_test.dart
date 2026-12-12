import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/presupuesto.dart';
import 'package:linforge/motor/problema.dart';

import '../soporte/fixtures.dart';

Map<String, Object?> _copia(Map<String, Object?> m) =>
    jsonDecode(jsonEncode(m)) as Map<String, Object?>;

final Map<String, Map<String, Object?>> _recetasJson = {
  for (final r
      in (cargarEntrada('recetas')['recetas']! as List<Object?>)
          .cast<Map<String, Object?>>())
    r['clave']! as String: r,
};

Map<String, Object?> _usuario() {
  final p = cargarEntrada('parametros')['parametros']! as Map<String, Object?>;
  return {
    for (final e in p.entries)
      e.key: (e.value! as Map<String, Object?>)['valor'],
  };
}

EntradaPresupuesto _entrada(
  String dorado,
  String evaluacion, {
  Map<String, Object?>? receta,
  Map<String, Object?>? parametros,
}) {
  final d = cargarDorado(dorado);
  final e = d['entrada']! as Map<String, Object?>;
  final ev =
      ((d['esperado']! as Map<String, Object?>)['evaluaciones']!
              as Map<String, Object?>)[evaluacion]!
          as Map<String, Object?>;
  return EntradaPresupuesto.fromJson({
    'plantilla': e['plantilla'],
    'parametros': _copia(
      parametros ?? e['parametros']! as Map<String, Object?>,
    ),
    'datos_trabajo': _copia(e['datos_trabajo']! as Map<String, Object?>),
    'ajustes': ev['ajustes'],
    'receta': receta ?? _recetasJson[ev['receta']]!,
    'parametros_usuario': _usuario(),
    'catalogo': cargarEntrada('catalogo'),
  });
}

/// Escribe y lee de regreso, pasando por texto como lo hará la base de datos.
ResultadoPresupuesto _viaje(ResultadoPresupuesto r) =>
    ResultadoPresupuesto.fromJson(
      jsonDecode(jsonEncode(r.toJson())) as Map<String, Object?>,
    );

const _raros = <Object?>[null, 'x', -1.5, true, [], {}];

Object? _reemplazar(Object? nodo, List<Object> ruta, Object? valor) {
  if (ruta.isEmpty) return valor;
  final k = ruta.first;
  if (nodo is Map) {
    return <String, Object?>{
      for (final e in nodo.entries)
        if (!(ruta.length == 1 && e.key == k && valor == _quitar))
          e.key as String: e.key == k
              ? _reemplazar(e.value, ruta.sublist(1), valor)
              : e.value,
    };
  }
  final l = nodo! as List;
  return [
    for (var i = 0; i < l.length; i++)
      i == k ? _reemplazar(l[i], ruta.sublist(1), valor) : l[i],
  ];
}

const Object _quitar = _Quitar();

class _Quitar {
  const _Quitar();
}

void _rutas(Object? nodo, List<Object> ruta, List<List<Object>> salida) {
  if (nodo is Map) {
    for (final e in nodo.entries) {
      final r = [...ruta, e.key as Object];
      salida.add(r);
      _rutas(e.value, r, salida);
    }
  } else if (nodo is List) {
    for (var i = 0; i < nodo.length; i++) {
      final r = [...ruta, i];
      salida.add(r);
      _rutas(nodo[i], r, salida);
    }
  }
}

void main() {
  group('leer de regreso un resultado guardado', () {
    final casos = <(String, String)>[
      for (final d in nombresTrabajosDorados())
        for (final e
            in (((cargarDorado(d)['esperado']!
                        as Map<String, Object?>)['evaluaciones'])!
                    as Map<String, Object?>)
                .keys)
          (d, e),
    ];

    test('los 16 casos de los 5 trabajos dorados se leen idénticos', () {
      expect(casos, hasLength(16));
      for (final (dorado, id) in casos) {
        final r = calcularPresupuesto(_entrada(dorado, id));
        expect(r.evaluacion, isNotNull, reason: '$dorado/$id');
        final leido = _viaje(r);
        expect(leido, r, reason: '$dorado/$id');
        expect(leido.hashCode, r.hashCode, reason: '$dorado/$id');
        expect(jsonEncode(leido.toJson()), jsonEncode(r.toJson()));
      }
    });

    test('una plantilla inválida (solo problemas) se lee idéntica', () {
      final r = calcularPresupuesto(
        _entrada(
          'reja_1200x1000',
          'despiece',
          parametros: {'ancho': -5, 'alto': 'x'},
        ),
      );
      expect(r.modelo, isNull);
      expect(r.problemas, isNotEmpty);
      final leido = _viaje(r);
      expect(leido, r);
      expect(jsonEncode(leido.toJson()), jsonEncode(r.toJson()));
    });

    test('una receta inválida (sin evaluación) se lee idéntica', () {
      final r = calcularPresupuesto(
        _entrada(
          'reja_1200x1000',
          'despiece',
          receta: {
            'clave': 'x',
            'nombre': 'X',
            'conceptos': [
              {
                'clave': 'material',
                'nombre': 'Material',
                'categoria': 'material',
                'formula': 'no_existe + 1',
              },
            ],
          },
        ),
      );
      expect(r.evaluacion, isNull);
      expect(r.medicion, isNotNull);
      expect(r.hayErrores, true);
      final leido = _viaje(r);
      expect(leido, r);
      expect(jsonEncode(leido.toJson()), jsonEncode(r.toJson()));
    });

    test('las advertencias de la medición se leen idénticas', () {
      final r = calcularPresupuesto(
        _entrada('libre_barandal_7500', 'despiece'),
      );
      expect(r.problemas.any((p) => !p.esError), true);
      final leido = _viaje(r);
      expect(leido, r);
      expect(leido.problemas, r.problemas);
      expect(jsonEncode(leido.toJson()), jsonEncode(r.toJson()));
    });
  });

  group('datos raros al leer un resultado', () {
    const codigos = {'resultado_invalido', 'evaluacion_invalida'};

    test('cada campo quitado o sustituido se lee o da un error del motor', () {
      final base = _copia(
        calcularPresupuesto(_entrada('reja_1200x1000', 'despiece')).toJson(),
      );
      final todas = <List<Object>>[];
      _rutas(base, [], todas);
      var invalidos = 0;
      for (final ruta in todas) {
        for (final valor in [..._raros, _quitar]) {
          final json = _reemplazar(base, ruta, valor)! as Map<String, Object?>;
          try {
            ResultadoPresupuesto.fromJson(json);
          } on ErrorMotor catch (e) {
            invalidos++;
            expect(codigos, contains(e.codigo), reason: '$ruta = $valor');
            expect(e.detalle, isNotNull, reason: '$ruta = $valor');
          }
        }
      }
      expect(invalidos, greaterThan(todas.length));
    });

    test('un conteo con decimales se rechaza; 3.0 cuenta como 3', () {
      final base = _copia(
        calcularPresupuesto(_entrada('reja_1200x1000', 'despiece')).toJson(),
      );
      ResultadoPresupuesto con(Object n) => ResultadoPresupuesto.fromJson(
        _reemplazar(base, ['modelo', 'piezas', 0, 'cantidad'], n)!
            as Map<String, Object?>,
      );
      expect(con(3.0).modelo!.piezas.first.cantidad, 3);
      expect(
        () => con(1.5),
        throwsA(
          const ErrorMotor(
            'resultado_invalido',
            detalle: 'modelo.piezas[0].cantidad',
          ),
        ),
      );
    });

    test('la ruta del error dice dónde está el dato', () {
      final base = _copia(
        calcularPresupuesto(_entrada('reja_1200x1000', 'despiece')).toJson(),
      );
      final clave =
          ((base['medicion']! as Map)['cortes']! as Map).keys.first as String;
      final json =
          _reemplazar(base, ['medicion', 'cortes', clave, 'barras', 0], 'x')!
              as Map<String, Object?>;
      expect(
        () => ResultadoPresupuesto.fromJson(json),
        throwsA(
          ErrorMotor(
            'resultado_invalido',
            detalle: 'medicion.cortes.$clave.barras[0]',
          ),
        ),
      );
    });
  });

  group('igualdad de resultados', () {
    final base = _copia(
      calcularPresupuesto(_entrada('porton_3000x2200', 'despiece')).toJson(),
    );
    ResultadoPresupuesto leer(List<Object> ruta, Object? valor) =>
        ResultadoPresupuesto.fromJson(
          _reemplazar(base, ruta, valor)! as Map<String, Object?>,
        );
    final igual = ResultadoPresupuesto.fromJson(base);

    test('cambiar una sola cosa lo vuelve distinto', () {
      expect(leer(['modelo', 'piezas', 0, 'cantidad'], 99), isNot(igual));
      expect(leer(['modelo', 'piezas', 0, 'largo'], 1.5), isNot(igual));
      expect(leer(['medicion', 'despiece', 0, 'largo'], 1.5), isNot(igual));
      final clave =
          ((base['medicion']! as Map)['cortes']! as Map).keys.first as String;
      expect(leer(['medicion', 'cortes', clave, 'empalmes'], 7), isNot(igual));
      expect(
        leer(['medicion', 'cortes', clave, 'barras', 0, 0], 1.5),
        isNot(igual),
      );
      final art =
          ((base['medicion']! as Map)['por_articulo']! as Map).keys.first
              as String;
      expect(
        leer(['medicion', 'por_articulo', art, 'costo_compra'], 1.5),
        isNot(igual),
      );
      expect(leer(['medicion', 'uniones'], {}), isNot(igual));
      expect(leer(['evaluacion', 'total_centavos'], 1), isNot(igual));
      expect(leer(['evaluacion', 'lineas', 0, 'nombre'], 'otro'), isNot(igual));
      expect(
        leer(
          ['problemas'],
          [
            {'codigo': 'x', 'gravedad': 'error'},
          ],
        ),
        isNot(igual),
      );
      expect(leer(['evaluacion'], null), isNot(igual));
    });

    test('un problema distinto en cualquier campo no es igual', () {
      const p = Problema(
        'a',
        parametro: 'p',
        detalle: 'd',
        lugar: 'l',
        posicion: 1,
        datos: {'k': 1},
      );
      Map<String, Object?> j(String campo, Object? v) => {
        ...p.toJson(),
        campo: v,
      };
      expect(Problema.fromJson(p.toJson()), p);
      for (final (campo, v) in [
        ('codigo', 'b'),
        ('gravedad', 'advertencia'),
        ('parametro', 'q'),
        ('detalle', 'e'),
        ('lugar', 'm'),
        ('posicion', 2),
        ('datos', {'k': 2}),
      ]) {
        expect(Problema.fromJson(j(campo, v)), isNot(p), reason: campo);
      }
      expect(
        Problema.fromJson({'codigo': 'z', 'gravedad': 'error'}).datos,
        isEmpty,
      );
    });

    test('un entero de datos conserva su tipo', () {
      final p = Problema.fromJson(
        jsonDecode('{"codigo":"a","gravedad":"error","datos":{"n":3,"d":2.5}}')
            as Map<String, Object?>,
      );
      expect(p.datos['n'], isA<int>());
      expect(p.datos['d'], isA<double>());
    });
  });
}
