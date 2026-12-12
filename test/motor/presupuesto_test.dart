import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/motor/plantillas/plantilla.dart';
import 'package:linforge/motor/plantillas/registro.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';
import 'package:linforge/motor/presupuesto.dart';
import 'package:linforge/motor/problema.dart';
import 'package:linforge/motor/recetas/nombres.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../soporte/comparadores.dart';
import '../soporte/fixtures.dart';

Map<String, Object?> _catalogoJson() => cargarEntrada('catalogo');

Map<String, Object?> _usuario() {
  final p = cargarEntrada('parametros')['parametros']! as Map<String, Object?>;
  return {
    for (final e in p.entries)
      e.key: (e.value! as Map<String, Object?>)['valor'],
  };
}

final Map<String, Map<String, Object?>> _recetasJson = {
  for (final r
      in (cargarEntrada('recetas')['recetas']! as List<Object?>)
          .cast<Map<String, Object?>>())
    r['clave']! as String: r,
};

Map<String, Object?> _copia(Map<String, Object?> m) =>
    jsonDecode(jsonEncode(m)) as Map<String, Object?>;

/// Entrada de un dorado con la receta y los ajustes de [evaluacion].
EntradaPresupuesto _entrada(
  String dorado, {
  String evaluacion = 'despiece',
  Map<String, Object?>? receta,
}) {
  final d = cargarDorado(dorado);
  final e = d['entrada']! as Map<String, Object?>;
  final ev =
      ((d['esperado']! as Map<String, Object?>)['evaluaciones']!
              as Map<String, Object?>)[evaluacion]!
          as Map<String, Object?>;
  return EntradaPresupuesto.fromJson({
    'plantilla': e['plantilla'],
    'parametros': _copia(e['parametros']! as Map<String, Object?>),
    'datos_trabajo': _copia(e['datos_trabajo']! as Map<String, Object?>),
    'ajustes': ev['ajustes'],
    'receta': receta ?? _recetasJson[ev['receta']]!,
    'parametros_usuario': _usuario(),
    'catalogo': _catalogoJson(),
  });
}

Map<String, Object?> _recetaCon(String formula) => {
  'clave': 'x',
  'nombre': 'X',
  'conceptos': [
    {
      'clave': 'material',
      'nombre': 'Material',
      'categoria': 'material',
      'formula': formula,
    },
  ],
};

int _cent(Object? pesos) => ((pesos! as num) * 100).round();

List<String> _codigos(ResultadoPresupuesto r) => [
  for (final p in r.problemas) p.codigo,
];

/// Plantilla que genera una pieza de un artículo que no existe: la
/// validación pasa y `medir` falla.
class _Rota implements Plantilla {
  @override
  String get id => 'rota';
  @override
  String get nombre => 'Rota';
  @override
  List<ParametroDef> get esquema => const [];
  @override
  List<Problema> validarReglas(Map<String, Object?> p, Catalogo c) => const [];
  @override
  ModeloPiezas generar(Map<String, Object?> p, Catalogo c) => ModeloPiezas(
    plantilla: 'rota',
    caja: (ancho: 1000, alto: 1000),
    numHojas: 0,
    piezas: [
      Pieza(
        id: 'p',
        grupo: 'g',
        articulo: 'no-existe',
        largo: 100,
        cantidad: 1,
        corte: TipoCorte.recto,
      ),
    ],
    advertencias: [Advertencia(codigo: 'sin_barrotes')],
  );
}

void main() {
  group('dorados de punta a punta', () {
    final casos = <(String, String, Map<String, Object?>)>[
      for (final d in nombresTrabajosDorados())
        for (final e
            in (((cargarDorado(d)['esperado']!
                        as Map<String, Object?>)['evaluaciones'])!
                    as Map<String, Object?>)
                .entries)
          (d, e.key, e.value! as Map<String, Object?>),
    ];

    test('se recorren todas las evaluaciones de los 5 trabajos', () {
      expect(nombresTrabajosDorados().length, 5);
      expect(casos, hasLength(16));
    });

    test('modelo, medición y evaluación coinciden con el dorado', () {
      for (final (dorado, id, esperado) in casos) {
        final razon = '$dorado/$id';
        final trabajo =
            cargarDorado(dorado)['esperado']! as Map<String, Object?>;
        final r = calcularPresupuesto(_entrada(dorado, evaluacion: id));
        expect(r.hayErrores, false, reason: razon);
        expect(r.evaluacion, isNotNull, reason: razon);
        final med = r.medicion!.toJson();
        expect(r.modelo!.toJson(), coincideJson(trabajo['modelo']));
        for (final k in const [
          'despiece',
          'cortes',
          'por_articulo',
          'uniones',
          'cantidades',
          'advertencias',
        ]) {
          expect(
            comoDorado(k, med[k]),
            coincideJson(trabajo[k]),
            reason: '$razon/$k',
          );
        }

        final ev = r.evaluacion!;
        final lineas = (esperado['lineas']! as List<Object?>)
            .cast<Map<String, Object?>>();
        expect(
          [for (final l in ev.lineas) l.clave],
          [for (final l in lineas) l['clave']],
          reason: razon,
        );
        for (var i = 0; i < lineas.length; i++) {
          final e = lineas[i];
          final l = ev.lineas[i];
          final rl = '$razon/${e['clave']}';
          expect(l.aplica, e['aplica'], reason: rl);
          expect(l.categoria.clave, e['categoria'], reason: rl);
          if (l.categoria == Categoria.auxiliar) {
            expect(l.valorAuxiliar, cercaDe(e['valor']! as num), reason: rl);
          } else {
            expect(l.centavos, _cent(e['valor']), reason: rl);
          }
        }
        final ag = esperado['agregados']! as Map<String, Object?>;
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
  });

  group('cada etapa que falla', () {
    test('plantilla desconocida: solo problemas', () {
      final r = calcularPresupuesto(
        _entrada('reja_1200x1000').copyWith(plantilla: 'catapulta'),
      );
      expect(r.problemas, [
        const Problema('plantilla_desconocida', detalle: 'catapulta'),
      ]);
      expect(r.modelo, isNull);
      expect(r.medicion, isNull);
      expect(r.evaluacion, isNull);
      expect(r.hayErrores, true);
    });

    test('parámetro faltante y fuera de rango, con su parámetro', () {
      final base = _entrada('reja_1200x1000');
      final sin = {...base.parametros}..remove('marco');
      final r1 = calcularPresupuesto(base.copyWith(parametros: sin));
      expect(r1.problemas.single.codigo, 'parametro_faltante');
      expect(r1.problemas.single.parametro, 'marco');
      expect(r1.modelo, isNull);

      final r2 = calcularPresupuesto(
        base.copyWith(parametros: {...base.parametros, 'separacion_max': 5000}),
      );
      expect(r2.problemas.single.codigo, 'fuera_de_rango');
      expect(r2.problemas.single.parametro, 'separacion_max');
      expect(r2.evaluacion, isNull);
    });

    test('claro_insuficiente sale como problema de la plantilla', () {
      final cat = _catalogoJson();
      (cat['articulos']! as List<Object?>).add({
        'clave': 'ptr-grande',
        'nombre': 'PTR de prueba',
        'tipo': 'perfil',
        'familia': 'tubular',
        'geometria': {'a': 150.0, 'b': 150.0, 'e': 3.0},
        'unidad_compra': 'tramo',
        'largo_tramo_mm': 6000,
        'precio': 1.0,
      });
      final base = _entrada('reja_1200x1000');
      final r = calcularPresupuesto(
        base.copyWith(
          catalogo: Catalogo.fromJson(cat),
          parametros: {
            ...base.parametros,
            'marco': 'ptr-grande',
            'ancho': 300,
            'alto': 300,
          },
        ),
      );
      expect(_codigos(r), ['claro_insuficiente', 'claro_insuficiente']);
      expect([for (final p in r.problemas) p.parametro], ['ancho', 'alto']);
      expect(r.modelo, isNull);
    });

    test('receta con error de sintaxis: conserva modelo y medición', () {
      final r = calcularPresupuesto(
        _entrada('reja_1200x1000', receta: _recetaCon('1 +')),
      );
      expect(r.hayErrores, true);
      final p = r.problemas.firstWhere((p) => p.esError);
      expect(p.codigo, 'sintaxis');
      expect(p.lugar, 'conceptos[0].formula');
      expect(p.posicion, isNotNull);
      expect(r.modelo, isNotNull);
      expect(r.medicion, isNotNull);
      expect(r.evaluacion, isNull);
    });

    test('un ciclo en la receta es un problema, no una excepción', () {
      final receta = _recetaCon('b + 1');
      (receta['conceptos']! as List<Object?>).add({
        'clave': 'b',
        'nombre': 'B',
        'categoria': 'material',
        'formula': 'material * 2',
      });
      final r = calcularPresupuesto(_entrada('reja_1200x1000', receta: receta));
      expect(_codigos(r), contains('ciclo'));
      expect(r.medicion, isNotNull);
      expect(r.evaluacion, isNull);
    });

    test('un parámetro de ajuste desconocido es un problema', () {
      final base = _entrada('reja_1200x1000');
      final r = calcularPresupuesto(
        base.copyWith(
          ajustes: Ajustes.fromJson({
            'parametros': {'no_existe': 3},
          }),
        ),
      );
      expect(r.hayErrores, true);
      expect(r.evaluacion, isNull);
      expect(r.modelo, isNotNull);
      expect(r.medicion, isNotNull);
    });
  });

  group('advertencias de la medición', () {
    void espera(ResultadoPresupuesto r, String codigo) {
      final avisos = r.problemas.where((p) => p.codigo == codigo).toList();
      expect(avisos.length, 1, reason: '$codigo ${r.problemas}');
      expect(avisos.single.gravedad, Gravedad.advertencia);
      expect(r.hayErrores, false);
      expect(r.evaluacion, isNotNull);
    }

    test('pieza_mayor_que_tramo, con el artículo y sus datos', () {
      final r = calcularPresupuesto(_entrada('libre_barandal_7500'));
      espera(r, 'pieza_mayor_que_tramo');
      final p = r.problemas.single;
      expect(p.detalle, 'ptr-2x2-c14');
      expect(p.datos, {'articulo': 'ptr-2x2-c14'});
    });

    test('hoja_ancha', () {
      final base = _entrada('porton_3000x2200');
      final r = calcularPresupuesto(
        base.copyWith(parametros: {...base.parametros, 'ancho': 5400}),
      );
      espera(r, 'hoja_ancha');
    });

    test('sin_barrotes', () {
      final base = _entrada('reja_1200x1000');
      final r = calcularPresupuesto(
        base.copyWith(
          parametros: {...base.parametros, 'ancho': 300, 'separacion_max': 300},
        ),
      );
      espera(r, 'sin_barrotes');
    });

    test('con medición fallida usa las del modelo, una sola vez', () {
      final r = calcularPresupuesto(
        _entrada('reja_1200x1000').copyWith(plantilla: 'rota'),
        plantillas: RegistroPlantillas([_Rota()]),
      );
      expect(_codigos(r), ['articulo_desconocido', 'sin_barrotes']);
      expect(r.problemas.last.gravedad, Gravedad.advertencia);
      expect(r.modelo, isNotNull);
      expect(r.medicion, isNull);
    });
  });

  group('datos raros', () {
    const raros = <Object?>[
      null,
      '',
      'x',
      -1,
      0,
      0.5,
      1e12,
      1e300,
      double.nan,
      double.infinity,
      true,
      [],
      {},
      [1],
    ];

    Object? reemplazar(Object? nodo, List<Object> ruta, Object? valor) {
      if (ruta.isEmpty) return valor;
      final k = ruta.first;
      if (nodo is Map) {
        return <String, Object?>{
          for (final e in nodo.entries)
            e.key as String: e.key == k
                ? reemplazar(e.value, ruta.sublist(1), valor)
                : e.value,
        };
      }
      final l = nodo! as List;
      return [
        for (var i = 0; i < l.length; i++)
          i == k ? reemplazar(l[i], ruta.sublist(1), valor) : l[i],
      ];
    }

    void rutas(Object? nodo, List<Object> ruta, List<List<Object>> salida) {
      if (nodo is Map) {
        for (final e in nodo.entries) {
          final r = [...ruta, e.key as Object];
          salida.add(r);
          rutas(e.value, r, salida);
        }
      } else if (nodo is List) {
        for (var i = 0; i < nodo.length; i++) {
          final r = [...ruta, i];
          salida.add(r);
          rutas(nodo[i], r, salida);
        }
      }
    }

    void recorre(
      String dorado,
      Map<String, Object?> Function(EntradaPresupuesto) campo,
      EntradaPresupuesto Function(EntradaPresupuesto, Map<String, Object?>)
      poner,
    ) {
      final base = _entrada(dorado);
      final mapa = campo(base);
      final todas = <List<Object>>[];
      rutas(mapa, [], todas);
      for (final ruta in todas) {
        for (final valor in raros) {
          final nuevo = reemplazar(mapa, ruta, valor)! as Map<String, Object?>;
          final r = calcularPresupuesto(poner(base, nuevo));
          expect(
            r.evaluacion != null || r.hayErrores,
            true,
            reason: '$dorado $ruta = $valor: sin evaluación ni error',
          );
        }
      }
    }

    for (final dorado in const [
      'reja_1200x1000',
      'porton_3000x2200',
      'libre_barandal_7500',
    ]) {
      test('parámetros de $dorado', () {
        recorre(
          dorado,
          (e) => e.parametros,
          (e, m) => e.copyWith(parametros: m),
        );
      });
    }

    test('constantes del catálogo: dentro calcula, fuera da su error', () {
      final base = _entrada('porton_lamina_2400x2000');
      ResultadoPresupuesto con(Constantes c) => calcularPresupuesto(
        base.copyWith(
          catalogo: Catalogo(base.catalogo.articulos, constantes: c),
        ),
      );
      for (final c in const [
        Constantes(densidadKgM3: 1000),
        Constantes(densidadKgM3: 25000),
        Constantes(kerfMm: 0),
        Constantes(kerfMm: 50),
        Constantes(desperdicioLamina: 0),
        Constantes(desperdicioLamina: 1),
      ]) {
        expect(con(c).evaluacion, isNotNull, reason: '${c.toJson()}');
      }
      for (final v in [-1.0, 1e12, 1e300, double.nan, double.infinity]) {
        for (final (clave, c) in [
          ('densidad_kg_m3', Constantes(densidadKgM3: v)),
          ('kerf_mm', Constantes(kerfMm: v)),
          ('desperdicio_lamina', Constantes(desperdicioLamina: v)),
        ]) {
          final r = con(c);
          expect(r.problemas, [
            Problema(
              'constante_invalida',
              detalle: clave,
              lugar: 'catalogo.constantes.$clave',
            ),
          ], reason: '$clave = $v');
          expect(r.modelo, isNull);
        }
      }
    });

    test('artículos: cada campo raro se rechaza al leer o al calcular', () {
      final base = _entrada('porton_3000x2200').toJson();
      final lista = (base['catalogo']! as Map)['articulos'];
      final todas = <List<Object>>[];
      rutas(lista, [], todas);
      var leidos = 0;
      for (final ruta in todas) {
        for (final valor in raros) {
          final json = reemplazar(base, [
            'catalogo',
            'articulos',
            ...ruta,
          ], valor);
          final EntradaPresupuesto entrada;
          try {
            entrada = EntradaPresupuesto.fromJson(
              json! as Map<String, Object?>,
            );
          } on ErrorMotor {
            continue;
          }
          leidos++;
          final r = calcularPresupuesto(entrada);
          expect(
            r.evaluacion != null || r.hayErrores,
            true,
            reason: '$ruta = $valor',
          );
        }
      }
      expect(leidos, greaterThan(100));
    });

    test('datos del trabajo y parámetros del usuario', () {
      recorre(
        'porton_3000x2200',
        (e) => e.datosTrabajo,
        (e, m) => e.copyWith(datosTrabajo: m),
      );
      recorre(
        'porton_3000x2200',
        (e) => e.parametrosUsuario,
        (e, m) => e.copyWith(parametrosUsuario: m),
      );
    });
  });

  test('una receta que falla no pierde las advertencias de la medición', () {
    final base = _entrada('libre_barandal_7500');
    final r = calcularPresupuesto(
      base.copyWith(ajustes: const Ajustes(lineasFijas: {'no_existe': 1})),
    );
    expect(
      [for (final p in r.problemas) p.codigo],
      ['linea_fija_desconocida', 'pieza_mayor_que_tramo'],
    );
    expect(r.evaluacion, isNull);
    expect(r.medicion, isNotNull);
  });

  test('dos entradas con un dato anidado distinto no son iguales', () {
    final a = _entrada('libre_barandal_7500');
    final json = jsonDecode(jsonEncode(a.toJson())) as Map<String, Object?>;
    final piezas = (json['parametros']! as Map)['piezas'] as List;
    (piezas.first as Map)['cantidad'] = 99;
    expect(EntradaPresupuesto.fromJson(json), isNot(a));
  });

  group('determinismo y JSON', () {
    test('dos llamadas con la misma entrada dan el mismo JSON', () {
      for (final d in nombresTrabajosDorados()) {
        final e = _entrada(d);
        expect(
          jsonEncode(calcularPresupuesto(e).toJson()),
          jsonEncode(calcularPresupuesto(e).toJson()),
          reason: d,
        );
      }
    });

    test('la entrada va y vuelve por JSON con el mismo resultado', () {
      for (final d in nombresTrabajosDorados()) {
        final e = _entrada(d);
        final vuelta = EntradaPresupuesto.fromJson(
          jsonDecode(jsonEncode(e.toJson())) as Map<String, Object?>,
        );
        expect(vuelta, e, reason: d);
        expect(vuelta.hashCode, e.hashCode, reason: d);
        expect(
          jsonEncode(calcularPresupuesto(vuelta).toJson()),
          jsonEncode(calcularPresupuesto(e).toJson()),
          reason: d,
        );
      }
    });

    test('las claves de entrada van en el orden de la instantánea', () {
      expect(_entrada('reja_1200x1000').toJson().keys.toList(), [
        'plantilla',
        'parametros',
        'datos_trabajo',
        'ajustes',
        'receta',
        'parametros_usuario',
        'catalogo',
      ]);
    });

    test('toJson del resultado trae sus cuatro partes, null si faltan', () {
      final r = calcularPresupuesto(
        _entrada('reja_1200x1000').copyWith(plantilla: 'x'),
      );
      final j = r.toJson();
      expect(j.keys.toList(), [
        'problemas',
        'modelo',
        'medicion',
        'evaluacion',
      ]);
      expect(j['modelo'], isNull);
      expect(j['evaluacion'], isNull);
    });

    test('un registro propio sustituye al estándar', () {
      final e = _entrada('reja_1200x1000');
      final r = calcularPresupuesto(e, plantillas: plantillasEstandar);
      expect(r.evaluacion, isNotNull);
    });
  });

  group('entrada inválida', () {
    Map<String, Object?> json() => _copia(_entrada('reja_1200x1000').toJson());

    String? detalle(Map<String, Object?> j) {
      try {
        EntradaPresupuesto.fromJson(j);
      } on ErrorMotor catch (e) {
        expect(e.codigo, 'entrada_invalida');
        return e.detalle;
      }
      return null;
    }

    test('cada campo obligatorio ausente o de otro tipo', () {
      for (final k in const [
        'plantilla',
        'parametros',
        'receta',
        'parametros_usuario',
        'catalogo',
      ]) {
        expect(detalle(json()..remove(k)), k, reason: 'ausente $k');
        expect(detalle(json()..[k] = 5), k, reason: 'tipo $k');
      }
      expect(detalle(json()..['datos_trabajo'] = 'x'), 'datos_trabajo');
      expect(detalle(json()..['ajustes'] = []), 'ajustes');
    });

    test('ajustes y datos_trabajo ausentes equivalen a vacíos', () {
      final j = json()
        ..remove('ajustes')
        ..remove('datos_trabajo');
      final e = EntradaPresupuesto.fromJson(j);
      expect(e.datosTrabajo, isEmpty);
      expect(e.ajustes.estaVacio, true);
    });

    test('rutas dentro del catálogo', () {
      Map<String, Object?> con(void Function(Map<String, Object?>) f) {
        final j = json();
        f(j['catalogo']! as Map<String, Object?>);
        return j;
      }

      expect(detalle(con((c) => c.remove('articulos'))), 'catalogo.articulos');
      expect(detalle(con((c) => c['articulos'] = 'x')), 'catalogo.articulos');
      expect(
        detalle(con((c) => (c['articulos']! as List<Object?>)[0] = 3)),
        'catalogo.articulos[0]',
      );
      expect(
        detalle(
          con(
            (c) => (c['constantes']! as Map<String, Object?>)['kerf_mm'] = 'x',
          ),
        ),
        'catalogo.constantes.kerf_mm',
      );
      expect(detalle(con((c) => c['constantes'] = 7)), 'catalogo.constantes');
      expect(
        EntradaPresupuesto.fromJson(con((c) => c.remove('constantes'))),
        isNotNull,
      );
    });

    test('los errores de receta, ajustes y artículos pasan tal cual', () {
      String codigo(Map<String, Object?> j) {
        try {
          EntradaPresupuesto.fromJson(j);
        } on ErrorMotor catch (e) {
          return e.codigo;
        }
        return 'nada';
      }

      expect(
        codigo(json()..['receta'] = <String, Object?>{}),
        'receta_invalida',
      );
      expect(
        codigo(
          json()
            ..['ajustes'] = {
              'lineas_fijas': {'a': 'x'},
            },
        ),
        'ajustes_invalidos',
      );
      final j = json();
      ((j['catalogo']! as Map<String, Object?>)['articulos']!
          as List<Object?>)[0] = <String, Object?>{
        'clave': 'a',
      };
      expect(codigo(j), 'articulo_invalido');
    });
  });

  group('inmutabilidad', () {
    test('los mapas originales no se alteran ni se pueden modificar', () {
      final params = <String, Object?>{
        ...(_entrada('reja_1200x1000').parametros),
        'extra': [1, 2],
      };
      final original = jsonEncode(params);
      final e = _entrada('reja_1200x1000').copyWith(parametros: params);
      calcularPresupuesto(e);
      expect(jsonEncode(params), original);
      expect(() => e.parametros['ancho'] = 1, throwsUnsupportedError);
      expect(() => e.datosTrabajo['x'] = 1, throwsUnsupportedError);
      expect(() => e.parametrosUsuario['x'] = 1, throwsUnsupportedError);
      expect(
        () => (e.parametros['extra']! as List<Object?>).add(3),
        throwsUnsupportedError,
      );
      // Cambiar el mapa original después no toca la entrada.
      params['ancho'] = 1;
      expect(e.parametros['ancho'], isNot(1));
    });
  });

  group('tiempo', () {
    test('la mediana de 50 llamadas del portón es menor que 50 ms', () {
      final e = _entrada('porton_3000x2200');
      for (var i = 0; i < 20; i++) {
        calcularPresupuesto(e);
      }
      final tiempos = <int>[];
      final reloj = Stopwatch();
      for (var i = 0; i < 50; i++) {
        reloj
          ..reset()
          ..start();
        calcularPresupuesto(e);
        reloj.stop();
        tiempos.add(reloj.elapsedMicroseconds);
      }
      tiempos.sort();
      final mediana = (tiempos[24] + tiempos[25]) / 2;
      expect(mediana, lessThan(50000));
      expect(mediana, greaterThan(0));
    });
  });
}
