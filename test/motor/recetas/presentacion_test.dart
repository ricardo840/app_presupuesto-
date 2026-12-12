import 'dart:convert';
import 'dart:math';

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
import 'package:linforge/motor/recetas/presentacion.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../../soporte/fixtures.dart';

// ---------------------------------------------------------------------------
// Ayudantes para los dorados.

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

Evaluacion _evaluarDorado(String dorado, Map<String, Object?> esperado) {
  final entrada = cargarDorado(dorado)['entrada']! as Map<String, Object?>;
  final tipo = entrada['plantilla']! as String;
  final r = aplicarPlantilla(
    _registro.porId(tipo),
    entrada['parametros']! as Map<String, Object?>,
    _catalogo,
  );
  return evaluarReceta(
    receta: _recetas[esperado['receta']]!,
    medicion: medir(r.modelo!, _catalogo),
    catalogo: _catalogo,
    parametros: _parametros(),
    datosTrabajo: entrada['datos_trabajo']! as Map<String, Object?>,
    tipo: tipo,
    ajustes: Ajustes.fromJson(
      (esperado['ajustes'] as Map<String, Object?>?) ?? {},
    ),
  );
}

int _cent(Object? pesos) => ((pesos! as num) * 100).round();

// ---------------------------------------------------------------------------
// Evaluaciones armadas a mano.

class _L {
  const _L(
    this.categoria,
    this.centavos, {
    this.nombre,
    this.aplica = true,
    this.visible = true,
  });
  final Categoria categoria;
  final int centavos;
  final String? nombre;
  final bool aplica;
  final bool visible;
}

/// Evaluación coherente: los agregados salen de las líneas que aplican y
/// `total = suma + ajuste`.
Evaluacion _ev(List<_L> ls, {int ajuste = 0}) {
  final ag = {for (final k in agregados) k: 0};
  final lineas = <LineaEvaluada>[];
  for (var i = 0; i < ls.length; i++) {
    final l = ls[i];
    final nombre = l.nombre ?? 'L$i';
    if (l.categoria == Categoria.auxiliar) {
      lineas.add(
        LineaEvaluada(
          clave: 'l$i',
          nombre: nombre,
          categoria: l.categoria,
          valorAuxiliar: 3.2,
          aplica: l.aplica,
          origen: OrigenLinea.formula,
          visibleCliente: l.visible,
        ),
      );
      continue;
    }
    lineas.add(
      LineaEvaluada(
        clave: 'l$i',
        nombre: nombre,
        categoria: l.categoria,
        centavos: l.centavos,
        aplica: l.aplica,
        origen: OrigenLinea.formula,
        visibleCliente: l.visible,
      ),
    );
    if (l.aplica) {
      final k = l.categoria.agregado!;
      ag[k] = ag[k]! + l.centavos;
    }
  }
  ag['costo_directo'] =
      ag['total_material']! +
      ag['total_mano_obra']! +
      ag['total_global']! +
      ag['total_extra']!;
  ag['subtotal'] = ag['costo_directo']! + ag['total_utilidad']!;
  ag['base_impuesto'] = ag['subtotal']! + ag['total_descuento']!;
  ag['suma'] = ag['base_impuesto']! + ag['total_impuesto']!;
  return Evaluacion(
    lineas: lineas,
    agregados: ag,
    ajusteRedondeo: ajuste,
    total: ag['suma']! + ajuste,
  );
}

List<(String, int)> _items(Presentacion p) => [
  for (final i in p.items) (i.nombre, i.centavos),
];

const _mat = Categoria.material;
const _mo = Categoria.manoObra;
const _glob = Categoria.global;
const _ext = Categoria.extra;
const _util = Categoria.utilidad;
const _desc = Categoria.descuento;
const _imp = Categoria.impuesto;
const _aux = Categoria.auxiliar;

ErrorMotor _errorJson(Map<String, Object?> json) {
  try {
    Presentacion.fromJson(json);
  } on ErrorMotor catch (e) {
    return e;
  }
  throw StateError('no lanzó ErrorMotor');
}

Map<String, Object?> _jsonBueno() => {
  'modo': 'conceptos',
  'items': [
    {'nombre': 'A', 'centavos': 100},
    {'nombre': 'B', 'centavos': -20},
  ],
  'impuesto_centavos': 5,
  'total_centavos': 85,
};

void main() {
  group('presentaciones doradas', () {
    test('coinciden en centavos, nombres y orden, y se recorren las 5', () {
      var recorridas = 0;
      final modos = <String>{};
      for (final dorado in nombresTrabajosDorados()) {
        final evs =
            (cargarDorado(dorado)['esperado']!
                    as Map<String, Object?>)['evaluaciones']!
                as Map<String, Object?>;
        for (final e in evs.entries) {
          final esperado = e.value! as Map<String, Object?>;
          final pres = esperado['presentaciones'] as Map<String, Object?>?;
          if (pres == null || pres.isEmpty) continue;
          final ev = _evaluarDorado(dorado, esperado);
          for (final p in pres.entries) {
            final modo = ModoPresentacion.values.byName(p.key);
            final dato = p.value! as Map<String, Object?>;
            final r = presentar(ev, modo);
            final razon = '$dorado/${e.key}/${p.key}';
            expect(dato['modo'], p.key, reason: razon);
            expect(_items(r), [
              for (final i
                  in (dato['items']! as List<Object?>)
                      .cast<Map<String, Object?>>())
                (i['nombre']! as String, _cent(i['valor'])),
            ], reason: razon);
            expect(r.impuesto, _cent(dato['impuesto']), reason: razon);
            expect(r.total, _cent(dato['total']), reason: razon);
            modos.add(p.key);
            recorridas++;
          }
        }
      }
      expect(recorridas, 5);
      expect(modos, {'total', 'categorias', 'conceptos'});
    });
  });

  group('propiedades con evaluaciones generadas', () {
    final azar = Random(20260512);

    int monto() {
      switch (azar.nextInt(4)) {
        case 0:
          return 1 + azar.nextInt(100); // de 1 centavo
        case 1:
          return 1 + azar.nextInt(100000);
        case 2:
          return 1 + azar.nextInt(10000000);
        default:
          return 1 + azar.nextInt(500000000); // varios millones de pesos
      }
    }

    Evaluacion generar() {
      final n = azar.nextInt(13);
      final ls = <_L>[];
      for (var i = 0; i < n; i++) {
        final cat = Categoria.values[azar.nextInt(Categoria.values.length)];
        if (cat == _imp) continue; // el impuesto se agrega al final
        var c = azar.nextInt(6) == 0 ? 0 : monto();
        if (cat == _desc || azar.nextInt(8) == 0) c = -c;
        ls.add(
          _L(
            cat,
            c,
            nombre: 'L$i',
            aplica: azar.nextInt(5) != 0,
            visible: azar.nextInt(4) != 0,
          ),
        );
      }
      if (azar.nextBool()) {
        // Con impuesto: cerca del 16 % de la base, o fijado a mano.
        final base = _ev(ls).agregados['base_impuesto']!;
        final c = base > 0 && azar.nextBool()
            ? (base * 16 / 100).round()
            : azar.nextInt(100000) - 50000;
        ls.add(_L(_imp, c, nombre: 'Impuesto', visible: azar.nextBool()));
      }
      return _ev(ls, ajuste: azar.nextInt(101) - 50);
    }

    /// Renglones antes de repartir, calculados aparte con la regla del §7.3-4.
    List<(String, int)> brutos(Evaluacion ev, ModoPresentacion modo) {
      const etiquetas = {
        Categoria.material: 'Materiales',
        Categoria.manoObra: 'Mano de obra',
        Categoria.global: 'Trabajo de herrería',
        Categoria.extra: 'Extras',
        Categoria.descuento: 'Descuento',
      };
      final vis = ev.lineas.where(
        (l) =>
            etiquetas.containsKey(l.categoria) &&
            l.aplica &&
            l.visibleCliente &&
            l.centavos != 0,
      );
      if (modo == ModoPresentacion.conceptos) {
        return [for (final l in vis) (l.nombre, l.centavos!)];
      }
      return [
        for (final e in etiquetas.entries)
          if (vis.where((l) => l.categoria == e.key).isNotEmpty &&
              vis
                      .where((l) => l.categoria == e.key)
                      .fold<int>(0, (a, l) => a + l.centavos!) !=
                  0)
            (
              e.value,
              vis
                  .where((l) => l.categoria == e.key)
                  .fold<int>(0, (a, l) => a + l.centavos!),
            ),
      ];
    }

    test('2000 casos: suma exacta, parte proporcional y determinismo', () {
      var conPositivos = 0;
      var conImpuesto = 0;
      for (var caso = 0; caso < 2000; caso++) {
        final ev = generar();
        final razon = 'caso $caso';
        if (ev.agregados['total_impuesto'] != 0) conImpuesto++;

        final pt = presentar(ev, ModoPresentacion.total);
        expect(pt.items, isEmpty, reason: razon);
        expect(pt.total, ev.total, reason: razon);

        for (final modo in [
          ModoPresentacion.conceptos,
          ModoPresentacion.categorias,
        ]) {
          final p = presentar(ev, modo);
          final r = '$razon/${modo.name}';
          expect(p.total, ev.total, reason: r);
          expect(
            p.items.fold<int>(0, (a, i) => a + i.centavos) + p.impuesto,
            p.total,
            reason: r,
          );
          expect(presentar(ev, modo), p, reason: r);
          expect(presentar(ev, modo).toJson(), p.toJson(), reason: r);

          final b = brutos(ev, modo);
          final positivos = [
            for (var k = 0; k < b.length; k++)
              if (b[k].$2 > 0) k,
          ];
          if (positivos.isEmpty) {
            expect(p.items.length, 1, reason: r);
            expect(p.items.single.nombre, 'Trabajo de herrería', reason: r);
            continue;
          }
          conPositivos++;
          expect(p.items.length, b.length, reason: r);
          final base = p.total - p.impuesto;
          final por = BigInt.from((base - b.fold<int>(0, (a, x) => a + x.$2)));
          final peso = BigInt.from(
            positivos.fold<int>(0, (a, k) => a + b[k].$2),
          );
          for (var k = 0; k < b.length; k++) {
            expect(p.items[k].nombre, b[k].$1, reason: r);
            if (b[k].$2 <= 0) {
              expect(p.items[k].centavos, b[k].$2, reason: r);
              continue;
            }
            final parte = BigInt.from((p.items[k].centavos - b[k].$2).abs());
            final exacto = por.abs() * BigInt.from(b[k].$2); // × peso
            // piso(exacto/peso) <= parte <= piso(exacto/peso) + 1
            expect(parte * peso <= exacto + peso, isTrue, reason: r);
            expect(parte * peso > exacto - peso, isTrue, reason: r);
            // Una parte de 0 centavos es válida; si no, lleva el signo.
            final delta = p.items[k].centavos - b[k].$2;
            if (delta != 0) {
              expect(delta.sign, por.sign, reason: r);
            }
          }
        }
      }
      expect(conPositivos, greaterThan(1000));
      expect(conImpuesto, greaterThan(300));
    });
  });

  group('bordes', () {
    test('sin renglones visibles positivos queda "Trabajo de herrería"', () {
      // Material invisible 1000 + utilidad 300 = 1300; ajuste +50 → total 1350.
      // Sin positivos visibles: un solo renglón con la base mostrada (1350).
      final p = presentar(
        _ev([_L(_mat, 1000, visible: false), _L(_util, 300)], ajuste: 50),
        ModoPresentacion.conceptos,
      );
      expect(_items(p), [('Trabajo de herrería', 1350)]);
      expect(p.impuesto, 0);
      expect(p.total, 1350);
    });

    test('solo un descuento visible', () {
      // Material invisible 2000, descuento visible −500: suma 1500.
      // El descuento no es positivo → un solo renglón con 1500.
      final ev = _ev([_L(_mat, 2000, visible: false), _L(_desc, -500)]);
      for (final modo in [
        ModoPresentacion.conceptos,
        ModoPresentacion.categorias,
      ]) {
        final p = presentar(ev, modo);
        expect(_items(p), [('Trabajo de herrería', 1500)], reason: modo.name);
      }
    });

    test('diferencia negativa: el redondeo baja el total', () {
      // 1000 + 1000 = 2000; ajuste −50 → total 1950. diferencia −50,
      // positivos 1000 y 1000: 25 cada uno → 975 y 975.
      final p = presentar(
        _ev([
          _L(_mat, 1000, nombre: 'a'),
          _L(_mo, 1000, nombre: 'b'),
        ], ajuste: -50),
        ModoPresentacion.conceptos,
      );
      expect(_items(p), [('a', 975), ('b', 975)]);
    });

    test('empate de residuos: el primero se queda el centavo', () {
      // 100 + 100 + 100 visibles, utilidad invisible 1: base 301, diferencia 1.
      // Cada cociente 100/300 = 0 con residuo 100 (empate): gana el primero.
      final p = presentar(
        _ev([
          _L(_mat, 100, nombre: 'a'),
          _L(_mo, 100, nombre: 'b'),
          _L(_ext, 100, nombre: 'c'),
          _L(_util, 1),
        ]),
        ModoPresentacion.conceptos,
      );
      expect(_items(p), [('a', 101), ('b', 100), ('c', 100)]);
    });

    test('el resto mayor premia al residuo más grande, no al primero', () {
      // 100 y 200 visibles, utilidad 1: diferencia 1, peso 300.
      // residuos: 100·1 % 300 = 100; 200·1 % 300 = 200 → gana el segundo.
      final p = presentar(
        _ev([
          _L(_mat, 100, nombre: 'a'),
          _L(_mo, 200, nombre: 'b'),
          _L(_util, 1),
        ]),
        ModoPresentacion.conceptos,
      );
      expect(_items(p), [('a', 100), ('b', 201)]);
    });

    test('impuesto fijado a mano con base 0: no hay tasa', () {
      // Solo un impuesto de 160 sobre nada: B = 0, T = 160.
      // impuesto_mostrado = 160, base_mostrada = 160 − 160 = 0.
      final p = presentar(
        _ev([_L(_mat, 0), _L(_imp, 160)]),
        ModoPresentacion.conceptos,
      );
      expect(_items(p), [('Trabajo de herrería', 0)]);
      expect(p.impuesto, 160);
      expect(p.total, 160);
    });

    test('impuesto con base negativa: no hay tasa', () {
      // Material 100, descuento −300: B = −200; impuesto fijo 50; T = −150.
      // impuesto_mostrado = 50, base_mostrada = −200 = 100 − 300 (sin reparto).
      final p = presentar(
        _ev([_L(_mat, 100), _L(_desc, -300), _L(_imp, 50)]),
        ModoPresentacion.categorias,
      );
      expect(_items(p), [('Materiales', 100), ('Descuento', -300)]);
      expect(p.impuesto, 50);
      expect(p.total, -150);
    });

    test('impuesto con tasa: la base mostrada sale del total', () {
      // Material 1000 visible + utilidad 200 invisible: base 1200; IVA 192.
      // T = 1392; tasa 0.16; base_mostrada = 1392 / 1.16 = 1200; impuesto 192.
      // Diferencia 1200 − 1000 = 200 al único positivo → 1200.
      final p = presentar(
        _ev([_L(_mat, 1000), _L(_util, 200), _L(_imp, 192)]),
        ModoPresentacion.categorias,
      );
      expect(_items(p), [('Materiales', 1200)]);
      expect(p.impuesto, 192);
      expect(p.total, 1392);
    });

    test('modo total: sin renglones, con impuesto y total', () {
      final p = presentar(
        _ev([_L(_mat, 1000), _L(_util, 200), _L(_imp, 192)]),
        ModoPresentacion.total,
      );
      expect(p.items, isEmpty);
      expect(p.impuesto, 192);
      expect(p.total, 1392);
      expect(p.modo, ModoPresentacion.total);
    });

    test('una categoría que suma 0 no aparece', () {
      // Material +500 y −500 suman 0; mano de obra 300.
      final ev = _ev([_L(_mat, 500), _L(_mat, -500), _L(_mo, 300)]);
      expect(_items(presentar(ev, ModoPresentacion.categorias)), [
        ('Mano de obra', 300),
      ]);
      // En conceptos cada línea va aparte; la negativa no recibe reparto.
      expect(
        _items(presentar(ev, ModoPresentacion.conceptos)).map((e) => e.$2),
        [500, -500, 300],
      );
    });

    test('auxiliar, utilidad e impuesto nunca son renglón', () {
      final ev = _ev([
        _L(_aux, 0, nombre: 'horas'),
        _L(_mat, 1000, nombre: 'm'),
        _L(_util, 300, nombre: 'u'),
        _L(_imp, 208, nombre: 'i'),
      ]);
      for (final modo in [
        ModoPresentacion.conceptos,
        ModoPresentacion.categorias,
      ]) {
        final nombres = presentar(ev, modo).items.map((i) => i.nombre);
        expect(nombres, hasLength(1), reason: modo.name);
        expect(nombres, isNot(contains('horas')));
        expect(nombres, isNot(contains('u')));
        expect(nombres, isNot(contains('i')));
      }
    });

    test('las líneas que no aplican o son invisibles no son renglón', () {
      final p = presentar(
        _ev([
          _L(_mat, 700, nombre: 'a', aplica: false),
          _L(_mo, 400, nombre: 'b', visible: false),
          _L(_glob, 100, nombre: 'c'),
          _L(_ext, 0, nombre: 'd'),
        ]),
        ModoPresentacion.conceptos,
      );
      // Visibles: solo c; la diferencia (400) se le suma: 500.
      expect(_items(p), [('c', 500)]);
    });

    test('etiquetas de categoría con acentos y en orden', () {
      final p = presentar(
        _ev([
          _L(_desc, -10),
          _L(_ext, 20),
          _L(_glob, 30),
          _L(_mo, 40),
          _L(_mat, 50),
        ]),
        ModoPresentacion.categorias,
      );
      expect(p.items.map((i) => i.nombre), [
        'Materiales',
        'Mano de obra',
        'Trabajo de herrería',
        'Extras',
        'Descuento',
      ]);
    });
  });

  group('montos grandes', () {
    test('el reparto sigue exacto donde double perdería centavos', () {
      // Dos renglones de 5e13; utilidad invisible 1e13 + 1.
      // Base = 1.1e14 + 1; diferencia 1e13 + 1; peso 1e14.
      // Cada cociente = 5e26 + 5e13 ÷ 1e14 → 5e12, residuo 5e13 (empate).
      // Sobra 1 centavo: va al primero.
      const g = 50000000000000;
      final p = presentar(
        _ev([
          _L(_mat, g, nombre: 'a'),
          _L(_mo, g, nombre: 'b'),
          _L(_util, 10000000000001),
        ]),
        ModoPresentacion.conceptos,
      );
      expect(_items(p), [
        ('a', g + 5000000000000 + 1),
        ('b', g + 5000000000000),
      ]);
      expect(p.total, 2 * g + 10000000000001);
    });
  });

  group('JSON', () {
    test('ida y vuelta por jsonEncode y jsonDecode', () {
      final evs = [
        _ev([_L(_mat, 1000), _L(_util, 200), _L(_imp, 192)]),
        _ev([_L(_mat, 100), _L(_desc, -300), _L(_imp, 50)]),
      ];
      for (final ev in evs) {
        for (final modo in ModoPresentacion.values) {
          final p = presentar(ev, modo);
          final texto = jsonEncode(p.toJson());
          final de = Presentacion.fromJson(
            jsonDecode(texto) as Map<String, Object?>,
          );
          expect(de, p);
          expect(de.hashCode, p.hashCode);
          expect(jsonEncode(de.toJson()), texto);
        }
      }
    });

    test('la forma del JSON y la lista inmodificable', () {
      final p = Presentacion.fromJson(_jsonBueno());
      expect(p.toJson().keys, [
        'modo',
        'items',
        'impuesto_centavos',
        'total_centavos',
      ]);
      expect(
        () => p.items.add(const ItemPresentacion(nombre: 'x', centavos: 1)),
        throwsUnsupportedError,
      );
      expect(
        const ItemPresentacion(nombre: 'a', centavos: 1),
        const ItemPresentacion(nombre: 'a', centavos: 1),
      );
      expect(
        const ItemPresentacion(nombre: 'a', centavos: 1) ==
            const ItemPresentacion(nombre: 'a', centavos: 2),
        isFalse,
      );
    });

    test('un documento mal formado da presentacion_invalida con su ruta', () {
      final casos = <String, Map<String, Object?> Function()>{
        'modo': () => _jsonBueno()..['modo'] = 'otro',
        'items': () => _jsonBueno()..['items'] = 'x',
        'items[0]': () => _jsonBueno()..['items'] = [3],
        'items[1].nombre': () => _jsonBueno()
          ..['items'] = [
            {'nombre': 'A', 'centavos': 1},
            {'nombre': 2, 'centavos': 1},
          ],
        'items[0].centavos': () => _jsonBueno()
          ..['items'] = [
            {'nombre': 'A', 'centavos': 1.5},
          ],
        'impuesto_centavos': () => _jsonBueno()..remove('impuesto_centavos'),
        'total_centavos': () => _jsonBueno()..['total_centavos'] = '85',
      };
      for (final e in casos.entries) {
        final err = _errorJson(e.value());
        expect(err.codigo, 'presentacion_invalida', reason: e.key);
        expect(err.detalle, e.key, reason: e.key);
      }
    });
  });
}
