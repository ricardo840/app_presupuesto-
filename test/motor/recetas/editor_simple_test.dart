import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/numeros.dart';
import 'package:linforge/motor/plantillas/libre.dart';
import 'package:linforge/motor/plantillas/porton_abatible.dart';
import 'package:linforge/motor/plantillas/registro.dart';
import 'package:linforge/motor/plantillas/reja_ventana.dart';
import 'package:linforge/motor/plantillas/validacion.dart';
import 'package:linforge/motor/recetas/editor_simple.dart';
import 'package:linforge/motor/recetas/evaluacion.dart';
import 'package:linforge/motor/recetas/evaluar_receta.dart';
import 'package:linforge/motor/recetas/lexico.dart';
import 'package:linforge/motor/recetas/nombres.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/motor/recetas/sintaxis.dart';

import '../../soporte/fixtures.dart';

final Catalogo _catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
final RegistroPlantillas _registro = RegistroPlantillas([
  const PlantillaRejaVentana(),
  const PlantillaPortonAbatible(),
  const PlantillaLibre(),
]);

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

final List<_Trabajo> _trabajos = [
  for (final d in nombresTrabajosDorados()) _trabajo(d),
];

Map<String, Object?> _leerSemilla(String nombre) =>
    jsonDecode(File('assets/semillas/$nombre.json').readAsStringSync())
        as Map<String, Object?>;

/// Parámetros de las semillas: nombre → valor.
Map<String, Object?> _parametros() {
  final p = _leerSemilla('parametros')['parametros']! as Map<String, Object?>;
  return {
    for (final e in p.entries)
      e.key: (e.value! as Map<String, Object?>)['valor'],
  };
}

Set<String> _tarifasSemilla() {
  final p = _leerSemilla('parametros')['parametros']! as Map<String, Object?>;
  return {
    for (final e in p.entries)
      if ((e.value! as Map<String, Object?>)['tipo'] == 'numero') e.key,
  };
}

Set<String> _siNoSemilla() {
  final s = _leerSemilla('parametros');
  final p = s['parametros']! as Map<String, Object?>;
  final c = s['campos_trabajo']! as Map<String, Object?>;
  return {
    for (final m in [p, c])
      for (final e in m.entries)
        if ((e.value! as Map<String, Object?>)['tipo'] == 'booleano') e.key,
  };
}

Evaluacion _evaluar(
  Receta receta,
  _Trabajo t, {
  Map<String, Object?>? parametros,
}) => evaluarReceta(
  receta: receta,
  medicion: t.medicion,
  catalogo: _catalogo,
  parametros: parametros ?? _parametros(),
  datosTrabajo: t.datos,
  tipo: t.tipo,
);

Receta _receta(List<Concepto> cs) =>
    Receta(clave: 'r', nombre: 'R', conceptos: cs);

// Conjuntos de nombres para reconocer en las pruebas sintéticas.
const _tarifas = {
  'merma',
  'tarifa_m2_porton',
  'tarifa_m2_reja',
  'precio_motor',
  'pct_descuento',
  'pct_utilidad',
  'tasa_iva',
  'costo_km',
  'instalacion_base',
};
const _siNo = {'con_instalacion', 'lleva_motor', 'con_iva'};
const _datos = {'distancia_km', 'altura_obra'};

LineaSimple? _reconocer(
  String formula, {
  String categoria = 'extra',
  String? condicion,
  bool visible = true,
}) => lineaSimpleDe(
  Concepto(
    clave: 'c',
    nombre: 'C',
    categoria: categoria,
    formula: formula,
    condicion: condicion,
    visibleCliente: visible,
  ),
  datosNumericos: _datos,
  nombresSiNo: _siNo,
  tarifas: _tarifas,
);

LineaSimple _linea(
  List<TerminoSimple> terminos, {
  Categoria categoria = Categoria.extra,
  CondicionSimple condicion = const Siempre(),
}) => LineaSimple(
  nombre: 'Línea',
  categoria: categoria,
  terminos: terminos,
  condicion: condicion,
);

const _cantidadDe = {
  BaseSimple.area: 'area_m2',
  BaseSimple.largo: 'largo_m',
  BaseSimple.peso: 'kg_acero',
  BaseSimple.hojas: 'num_hojas',
  BaseSimple.pintura: 'm2_pintura',
  BaseSimple.uniones: 'uniones',
  BaseSimple.cortes: 'cortes',
  BaseSimple.material: 'costo_material_compra',
  BaseSimple.herrajes: 'costo_herrajes',
};

double _numerico(ValorSimple v, String tipo, Map<String, Object?> params) =>
    switch (v) {
      NumeroSimple() => v.valor,
      PorcentajeSimple() => v.porcentaje / 100,
      TarifaSimple() => (params[v.clave]! as num).toDouble(),
      MasPorcentaje() => 1 + _numerico(v.extra, tipo, params),
      PorTipo() => _numerico(v.casos[tipo] ?? v.otro, tipo, params),
    };

void main() {
  group('el editor simple produce fórmulas válidas para cada base', () {
    final valores = <ValorSimple>[
      const NumeroSimple(1850.5),
      const NumeroSimple(0),
      const NumeroSimple(1),
      const PorcentajeSimple(30),
      const PorcentajeSimple(12.5),
      const TarifaSimple('tarifa_m2_porton'),
      const TarifaSimple('merma'),
      const MasPorcentaje(PorcentajeSimple(5)),
      const MasPorcentaje(TarifaSimple('merma')),
      PorTipo(
        casos: const {
          'porton_abatible': TarifaSimple('tarifa_m2_porton'),
          'reja_ventana': NumeroSimple(1100),
        },
        otro: const PorcentajeSimple(8),
      ),
    ];

    test('se prueba con los cinco trabajos dorados', () {
      expect(_trabajos, hasLength(5));
    });

    for (final base in BaseSimple.values) {
      test('base ${base.clave}: cada valor evalúa a la cuenta esperada', () {
        final params = _parametros();
        var probados = 0;
        for (final valor in valores) {
          // `(1 + x)` solo se acepta multiplicando, nunca como cantidad fija.
          if (base == BaseSimple.fija && valor is MasPorcentaje) continue;
          final termino = TerminoSimple(
            base: base,
            valor: valor,
            dato: base == BaseSimple.dato ? 'distancia_km' : null,
          );
          final linea = _linea([termino], categoria: base.categoriaSugerida);
          expect(revisarLinea(linea), isEmpty, reason: '${base.clave} $valor');
          final concepto = conceptoDeLinea(linea, clave: 'prueba');
          final dependiente = const {
            BaseSimple.sobreMaterial,
            BaseSimple.sobreCosto,
            BaseSimple.descuento,
            BaseSimple.impuesto,
          }.contains(base);
          final receta = _receta([
            if (dependiente)
              const Concepto(
                clave: 'base_mat',
                nombre: 'Base',
                categoria: 'material',
                formula: 'costo_material_compra',
              ),
            concepto,
          ]);
          for (final t in _trabajos) {
            final ev = _evaluar(receta, t);
            final obtenido = ev.lineas
                .firstWhere((l) => l.clave == 'prueba')
                .centavos;
            final v = _numerico(valor, t.tipo, params);
            final double cantidad;
            if (base == BaseSimple.fija) {
              cantidad = 1;
            } else if (base == BaseSimple.dato) {
              cantidad = (t.datos['distancia_km']! as num).toDouble();
            } else if (dependiente) {
              cantidad =
                  centavos(t.medicion.cantidades['costo_material_compra']!) /
                  100;
            } else {
              cantidad = t.medicion.cantidades[_cantidadDe[base]!]!;
            }
            final esperado = centavos(
              base == BaseSimple.descuento ? -cantidad * v : cantidad * v,
            );
            expect(
              obtenido,
              esperado,
              reason: '${base.clave} ${concepto.formula} en ${t.tipo}',
            );
            probados++;
          }
        }
        expect(probados, greaterThan(0));
      });
    }

    test('con condición, la línea vale 0 si no aplica', () {
      final linea = _linea([
        const TerminoSimple(base: BaseSimple.fija, valor: NumeroSimple(500)),
      ], condicion: const SiActivo('con_instalacion'));
      final receta = _receta([conceptoDeLinea(linea, clave: 'inst')]);
      for (final t in _trabajos) {
        final ev = _evaluar(receta, t);
        final activa = t.datos['con_instalacion']! as bool;
        expect(ev.lineas.single.centavos, activa ? 50000 : 0, reason: t.tipo);
      }
    });
  });

  group('número en la fórmula', () {
    String texto(double v) => formulaDeLinea(
      _linea([TerminoSimple(base: BaseSimple.fija, valor: NumeroSimple(v))]),
    );

    test('enteros sin .0 y decimales sin notación científica', () {
      expect(texto(1850), '1850');
      expect(texto(0), '0');
      expect(texto(0.1), '0.1');
      expect(texto(1e-7), '0.0000001');
      expect(texto(1.5e-10), '0.00000000015');
      expect(texto(1e21), '1000000000000000000000');
      expect(texto(123456789.125), '123456789.125');
      expect(texto(0.1 + 0.2), '0.30000000000000004');
    });

    test('el texto vuelve a leerse como el mismo double', () {
      for (final v in [
        0.1 + 0.2,
        1e-7,
        1.5e-10,
        1e21,
        1.2345678901234567e22,
        double.maxFinite,
        double.minPositive,
        5e-324,
        1 / 3,
        99999999999999.9,
      ]) {
        final nodo = analizarFormula(texto(v));
        expect(nodo, isA<NodoNumero>(), reason: '$v');
        expect((nodo as NodoNumero).valor, v, reason: texto(v));
        expect(texto(v), isNot(contains('e')), reason: '$v');
      }
    });

    test('un porcentaje se escribe con % y se lee igual', () {
      final l = _linea([
        const TerminoSimple(
          base: BaseSimple.sobreCosto,
          valor: PorcentajeSimple(12.5),
        ),
      ], categoria: Categoria.utilidad);
      expect(formulaDeLinea(l), 'costo_directo * 12.5%');
      expect(
        _reconocer(formulaDeLinea(l), categoria: 'utilidad')!.terminos,
        l.terminos,
      );
    });
  });

  group('forma de las fórmulas', () {
    test('cada forma de la tabla de §12', () {
      String f(BaseSimple b, ValorSimple v, {String? dato}) => formulaDeLinea(
        _linea([TerminoSimple(base: b, valor: v, dato: dato)]),
      );
      const v = NumeroSimple(2);
      expect(f(BaseSimple.fija, v), '2');
      expect(f(BaseSimple.area, v), 'area_m2 * 2');
      expect(f(BaseSimple.largo, v), 'largo_m * 2');
      expect(f(BaseSimple.peso, v), 'kg_acero * 2');
      expect(f(BaseSimple.hojas, v), 'num_hojas * 2');
      expect(f(BaseSimple.pintura, v), 'm2_pintura * 2');
      expect(f(BaseSimple.uniones, v), 'uniones * 2');
      expect(f(BaseSimple.cortes, v), 'cortes * 2');
      expect(f(BaseSimple.material, v), 'costo_material_compra * 2');
      expect(f(BaseSimple.herrajes, v), 'costo_herrajes * 2');
      expect(f(BaseSimple.dato, v, dato: 'distancia_km'), 'distancia_km * 2');
      expect(f(BaseSimple.sobreMaterial, v), 'total_material * 2');
      expect(f(BaseSimple.sobreCosto, v), 'costo_directo * 2');
      expect(f(BaseSimple.descuento, v), '-subtotal * 2');
      expect(f(BaseSimple.impuesto, v), 'base_impuesto * 2');
    });

    test('material y herrajes con valor 1 se escriben solos', () {
      const uno = NumeroSimple(1);
      expect(
        formulaDeLinea(
          _linea([const TerminoSimple(base: BaseSimple.material, valor: uno)]),
        ),
        'costo_material_compra',
      );
      expect(
        formulaDeLinea(
          _linea([const TerminoSimple(base: BaseSimple.herrajes, valor: uno)]),
        ),
        'costo_herrajes',
      );
      expect(
        formulaDeLinea(
          _linea([const TerminoSimple(base: BaseSimple.area, valor: uno)]),
        ),
        'area_m2 * 1',
      );
    });

    test('mas porcentaje, por tipo y términos sumados', () {
      final l = _linea([
        const TerminoSimple(
          base: BaseSimple.material,
          valor: MasPorcentaje(TarifaSimple('merma')),
        ),
        TerminoSimple(
          base: BaseSimple.area,
          valor: PorTipo(
            casos: const {'a': NumeroSimple(1), 'b': PorcentajeSimple(5)},
            otro: const MasPorcentaje(PorcentajeSimple(5)),
          ),
        ),
      ]);
      expect(
        formulaDeLinea(l),
        'costo_material_compra * (1 + merma) + area_m2 * '
        'si(tipo == "a", 1, si(tipo == "b", 5%, (1 + 5%)))',
      );
    });

    test('la condición se escribe como texto o no se escribe', () {
      expect(condicionDeLinea(_linea([])), isNull);
      expect(
        condicionDeLinea(_linea([], condicion: const SiActivo('con_iva'))),
        'con_iva',
      );
      expect(
        condicionDeLinea(
          _linea([], condicion: const SiMayorQueCero('pct_descuento')),
        ),
        'pct_descuento > 0',
      );
    });

    test('conceptoDeLinea trae clave, nombre, categoría y visibilidad', () {
      final l = LineaSimple(
        nombre: 'Motor',
        categoria: Categoria.extra,
        terminos: const [
          TerminoSimple(
            base: BaseSimple.fija,
            valor: TarifaSimple('precio_motor'),
          ),
        ],
        condicion: const SiActivo('lleva_motor'),
        visibleCliente: false,
      );
      expect(
        conceptoDeLinea(l, clave: 'motor'),
        const Concepto(
          clave: 'motor',
          nombre: 'Motor',
          categoria: 'extra',
          formula: 'precio_motor',
          condicion: 'lleva_motor',
          visibleCliente: false,
        ),
      );
    });
  });

  group('ida y vuelta', () {
    test('2000 líneas generadas se reconocen igual que se escribieron', () {
      final azar = Random(20260101);
      T uno<T>(List<T> l) => l[azar.nextInt(l.length)];

      double numero() => switch (azar.nextInt(6)) {
        0 => azar.nextInt(5000).toDouble(),
        1 => azar.nextInt(1000000) / 100,
        2 => azar.nextDouble() * 1000,
        3 => azar.nextInt(1000) * 1e-7,
        4 => azar.nextInt(100) * 1e21,
        _ => uno([0.0, 1.0, 0.5, 12.5, 1850.0, 0.1 + 0.2]),
      };
      double porcentaje() => switch (azar.nextInt(4)) {
        0 => azar.nextInt(101).toDouble(),
        1 => azar.nextInt(10000) / 100,
        2 => azar.nextDouble() * 100,
        _ => uno([12.5, 0.0001, 16.0, 100.0]),
      };
      ValorSimple simple({bool mas = true}) {
        final k = azar.nextInt(mas ? 4 : 3);
        return switch (k) {
          0 => NumeroSimple(numero()),
          1 => PorcentajeSimple(porcentaje()),
          2 => TarifaSimple(uno(_tarifas.toList())),
          _ => MasPorcentaje(
            azar.nextBool()
                ? PorcentajeSimple(porcentaje())
                : TarifaSimple(uno(_tarifas.toList())),
          ),
        };
      }

      ValorSimple valor() {
        if (azar.nextInt(5) != 0) return simple();
        final casos = <String, ValorSimple>{};
        final n = 1 + azar.nextInt(3);
        for (var i = 0; i < n; i++) {
          casos[uno([
                'porton_abatible',
                'reja_ventana',
                'libre',
                't$i',
                "a'b",
              ])] =
              simple();
        }
        return PorTipo(casos: casos, otro: simple());
      }

      var aceptadas = 0;
      final basesVistas = <BaseSimple>{};
      var intentos = 0;
      while (aceptadas < 2000) {
        intentos++;
        expect(intentos, lessThan(200000), reason: 'el generador no avanza');
        final base = uno(BaseSimple.values);
        final n = 1 + azar.nextInt(4);
        final terminos = [
          for (var i = 0; i < n; i++)
            () {
              final b = i == 0 ? base : uno(BaseSimple.values);
              return TerminoSimple(
                base: b,
                valor: valor(),
                dato: b == BaseSimple.dato ? uno(_datos.toList()) : null,
              );
            }(),
        ];
        final categoria = azar.nextInt(3) == 0
            ? uno(Categoria.values)
            : base.categoriaSugerida;
        final condicion = switch (azar.nextInt(3)) {
          0 => const Siempre(),
          1 => SiActivo(uno(_siNo.toList())),
          _ => SiMayorQueCero(uno(_tarifas.toList())),
        };
        final linea = LineaSimple(
          nombre: 'Línea $intentos',
          categoria: categoria,
          terminos: terminos,
          condicion: condicion,
          visibleCliente: azar.nextBool(),
        );
        if (revisarLinea(linea).isNotEmpty) continue;
        aceptadas++;
        for (final t in terminos) {
          basesVistas.add(t.base);
        }
        final concepto = conceptoDeLinea(linea, clave: 'c');
        final vuelta = lineaSimpleDe(
          concepto,
          datosNumericos: _datos,
          nombresSiNo: _siNo,
          tarifas: _tarifas,
        );
        expect(vuelta, linea, reason: concepto.formula);
        // Reconocer y volver a escribir da el mismo texto.
        expect(
          conceptoDeLinea(vuelta!, clave: 'c'),
          concepto,
          reason: concepto.formula,
        );
      }
      expect(basesVistas, BaseSimple.values.toSet());
    });
  });

  group('las recetas semilla', () {
    final recetas = {
      for (final r
          in (_leerSemilla('recetas')['recetas']! as List<Object?>)
              .cast<Map<String, Object?>>())
        r['clave']! as String: Receta.fromJson(r),
    };
    final datosNum = {'distancia_km'};

    LineaSimple? reconocer(Concepto c) => lineaSimpleDe(
      c,
      datosNumericos: datosNum,
      nombresSiNo: _siNoSemilla(),
      tarifas: _tarifasSemilla(),
    );

    const esperados = {
      'despiece': {
        'material',
        'consumibles',
        'pintura',
        'instalacion',
        'motor',
        'utilidad',
        'descuento',
        'iva',
      },
      'por_m2': {'trabajo', 'motor', 'instalacion'},
      'por_kilo': {'acero', 'herrajes', 'motor', 'instalacion'},
      'material_por_factor': {'material', 'motor', 'instalacion'},
    };

    test('se reconocen justo los conceptos esperados', () {
      expect(recetas.keys.toSet(), esperados.keys.toSet());
      for (final e in recetas.entries) {
        final reconocidos = {
          for (final c in e.value.conceptos)
            if (reconocer(c) != null) c.clave,
        };
        expect(reconocidos, esperados[e.key], reason: e.key);
      }
    });

    test('no se reconocen horas, mano de obra ni material por factor', () {
      final despiece = recetas['despiece']!.conceptos;
      for (final k in ['horas', 'mano_obra']) {
        expect(reconocer(despiece.firstWhere((c) => c.clave == k)), isNull);
      }
      final factor = recetas['material_por_factor']!.conceptos;
      expect(reconocer(factor.firstWhere((c) => c.clave == 'trabajo')), isNull);
    });

    test('la instalación son dos términos y la materia lleva merma', () {
      final despiece = recetas['despiece']!.conceptos;
      final inst = reconocer(
        despiece.firstWhere((c) => c.clave == 'instalacion'),
      );
      expect(inst!.terminos, const [
        TerminoSimple(
          base: BaseSimple.fija,
          valor: TarifaSimple('instalacion_base'),
        ),
        TerminoSimple(
          base: BaseSimple.dato,
          valor: TarifaSimple('costo_km'),
          dato: 'distancia_km',
        ),
      ]);
      expect(inst.condicion, const SiActivo('con_instalacion'));
      final mat = reconocer(despiece.firstWhere((c) => c.clave == 'material'));
      expect(
        mat!.terminos.single.valor,
        const MasPorcentaje(TarifaSimple('merma')),
      );
      final desc = reconocer(
        despiece.firstWhere((c) => c.clave == 'descuento'),
      );
      expect(desc!.condicion, const SiMayorQueCero('pct_descuento'));
      expect(desc.categoria, Categoria.descuento);
    });

    test(
      'reescribir los reconocidos da el mismo resultado en los 5 trabajos',
      () {
        final variantes = <Map<String, Object?>>[
          _parametros(),
          {..._parametros(), 'pct_descuento': 0.1, 'con_iva': true},
        ];
        for (final e in recetas.entries) {
          final receta = e.value;
          final nueva = Receta(
            clave: receta.clave,
            nombre: receta.nombre,
            redondeoTotal: receta.redondeoTotal,
            conceptos: [
              for (final c in receta.conceptos)
                if (reconocer(c) case final l?)
                  conceptoDeLinea(l, clave: c.clave)
                else
                  c,
            ],
          );
          for (final p in variantes) {
            for (final t in _trabajos) {
              final a = _evaluar(receta, t, parametros: p);
              final b = _evaluar(nueva, t, parametros: p);
              final razon = '${e.key} ${t.tipo}';
              expect(b.total, a.total, reason: razon);
              expect(b.agregados, a.agregados, reason: razon);
              expect(
                [
                  for (final l in b.lineas)
                    (l.clave, l.centavos, l.valorAuxiliar, l.aplica),
                ],
                [
                  for (final l in a.lineas)
                    (l.clave, l.centavos, l.valorAuxiliar, l.aplica),
                ],
                reason: razon,
              );
            }
          }
        }
      },
    );
  });

  group('lo que no debe reconocerse', () {
    test('cambia el orden o la operación', () {
      for (final f in [
        'merma * area_m2',
        '1850 * area_m2',
        'area_m2 / 2',
        'area_m2 - 5',
        'area_m2 * 2 * 3',
        'area_m2 * 2 - 1',
        'area_m2 + 5 * 2',
        '5 - area_m2',
        '2 * 3',
        'area_m2 + (500 + 600)',
        'area_m2 * (1 + merma) * 2',
        'area_m2 * (merma + 1)',
        'area_m2 * (2 + merma)',
        'area_m2 * (1 + 0.05)',
        'area_m2 * (1 + (1 + merma))',
        'area_m2 * (1 - merma)',
        'area_m2 * -5',
        '-5',
        'abs(precio_motor)',
        'area_m2 * min(1, 2)',
      ]) {
        expect(_reconocer(f), isNull, reason: f);
      }
    });

    test('area_m2 sola no, pero el costo del material y de herrajes sí', () {
      expect(_reconocer('area_m2'), isNull);
      expect(_reconocer('largo_m'), isNull);
      final m = _reconocer('costo_material_compra', categoria: 'material')!;
      expect(
        m.terminos.single,
        const TerminoSimple(base: BaseSimple.material, valor: NumeroSimple(1)),
      );
      final h = _reconocer('costo_herrajes', categoria: 'material')!;
      expect(h.terminos.single.base, BaseSimple.herrajes);
      expect(
        _reconocer('area_m2 * 1')!.terminos.single,
        const TerminoSimple(base: BaseSimple.area, valor: NumeroSimple(1)),
      );
    });

    test('nombre desconocido o de otro tipo', () {
      for (final f in [
        'area_m2 * desconocida',
        'desconocida * 2',
        'desconocida',
        'con_iva',
        'area_m2 * con_iva',
        'total * 2',
        'area_m2 * area_m2',
      ]) {
        expect(_reconocer(f), isNull, reason: f);
      }
      expect(
        _reconocer('altura_obra * 2')!.terminos.single.dato,
        'altura_obra',
      );
      expect(_reconocer('desconocido * 2'), isNull);
    });

    test('sintaxis inválida', () {
      for (final f in [
        '',
        'area_m2 *',
        'area_m2 * (1 + merma',
        'area_m2 * 1,5',
        'area_m2 * 5 %',
        'area_m2 * año',
        'area_m2 * 1e3',
        '"texto"',
        'si(tipo == "a", 1, 2',
      ]) {
        expect(_reconocer(f), isNull, reason: f);
      }
    });

    test('condiciones compuestas u otras comparaciones', () {
      for (final c in [
        'con_iva && lleva_motor',
        'con_iva || lleva_motor',
        '!con_iva',
        'pct_descuento > 1',
        'pct_descuento >= 0',
        '0 < pct_descuento',
        'pct_descuento > 0%',
        'pct_descuento > 0 && con_iva',
        'desconocido',
        'con_iva == verdadero',
        'area_m2 > 0',
        'merma',
        'con_iva >',
        'verdadero',
      ]) {
        expect(_reconocer('precio_motor', condicion: c), isNull, reason: c);
      }
      expect(
        _reconocer('precio_motor', condicion: '  ')!.condicion,
        const Siempre(),
      );
      expect(
        _reconocer('precio_motor', condicion: null)!.condicion,
        const Siempre(),
      );
    });

    test('si() con otra forma', () {
      for (final f in [
        'area_m2 * si(tipo != "a", 1, 2)',
        'area_m2 * si(tipo == "a", 1)',
        'area_m2 * si(tipo < "a", 1, 2)',
        'area_m2 * si(area_m2 > 1, 1, 2)',
        'area_m2 * si(tipo == 5, 1, 2)',
        'area_m2 * si("a" == tipo, 1, 2)',
        'area_m2 * si(otro == "a", 1, 2)',
        'area_m2 * si(tipo == "a", 1, 2, 3)',
        'area_m2 * si(tipo == "a", 1, 2) * 2',
        'area_m2 * si(tipo == "a", 1, si(tipo == "a", 2, 3))',
        'area_m2 * si(tipo == "a", 1, si(tipo != "b", 2, 3))',
        'area_m2 * si(tipo == "a", si(tipo == "b", 1, 2), 3)',
        'area_m2 * si(tipo == "a", 1 + 2, 3)',
        'area_m2 * si(tipo == "a", 1, desconocida)',
        'area_m2 * max(1, 2)',
      ]) {
        expect(_reconocer(f), isNull, reason: f);
      }
      final ok = _reconocer(
        'area_m2 * si(tipo == "a", 1, si(tipo == \'b\', merma, 5%))',
      )!;
      expect(
        ok.terminos.single.valor,
        PorTipo(
          casos: const {'a': NumeroSimple(1), 'b': TarifaSimple('merma')},
          otro: const PorcentajeSimple(5),
        ),
      );
    });

    test('categoría que no corresponde a la base', () {
      expect(
        _reconocer('costo_directo * pct_utilidad', categoria: 'global'),
        isNull,
      );
      expect(
        _reconocer('costo_directo * pct_utilidad', categoria: 'utilidad'),
        isNotNull,
      );
      expect(
        _reconocer('-subtotal * pct_descuento', categoria: 'extra'),
        isNull,
      );
      expect(
        _reconocer('-subtotal * pct_descuento', categoria: 'descuento'),
        isNotNull,
      );
      expect(
        _reconocer('base_impuesto * tasa_iva', categoria: 'material'),
        isNull,
      );
      expect(
        _reconocer('base_impuesto * tasa_iva', categoria: 'impuesto'),
        isNotNull,
      );
      expect(_reconocer('total_material * 0.1', categoria: 'material'), isNull);
      expect(
        _reconocer('total_material * 0.1', categoria: 'mano_obra'),
        isNotNull,
      );
      expect(_reconocer('precio_motor', categoria: 'inventada'), isNull);
    });

    test('descuento e impuesto no van con otros términos', () {
      expect(
        _reconocer('-subtotal * 5% + 100', categoria: 'descuento'),
        isNull,
      );
      expect(
        _reconocer('100 + -subtotal * 5%', categoria: 'descuento'),
        isNull,
      );
      expect(
        _reconocer('base_impuesto * 16% + 1', categoria: 'impuesto'),
        isNull,
      );
      expect(
        _reconocer('1 + base_impuesto * 16%', categoria: 'impuesto'),
        isNull,
      );
      expect(_reconocer('-subtotal * 150%', categoria: 'descuento'), isNull);
      expect(
        _reconocer('-total_material * 5%', categoria: 'descuento'),
        isNull,
      );
    });

    test('0.3 y 30% son valores distintos', () {
      final n = _reconocer('area_m2 * 0.3')!;
      final p = _reconocer('area_m2 * 30%')!;
      expect(n.terminos.single.valor, const NumeroSimple(0.3));
      expect(p.terminos.single.valor, const PorcentajeSimple(30));
      expect(formulaDeLinea(n), 'area_m2 * 0.3');
      expect(formulaDeLinea(p), 'area_m2 * 30%');
      // Con varios números mezclados, cada uno conserva su forma.
      final m = _reconocer('area_m2 * si(tipo == "a", 0.3, 30%) + 5% + 0.5')!;
      expect(m.terminos, hasLength(3));
      expect(
        m.terminos[0].valor,
        PorTipo(
          casos: const {'a': NumeroSimple(0.3)},
          otro: const PorcentajeSimple(30),
        ),
      );
      expect(m.terminos[1].valor, const PorcentajeSimple(5));
      expect(m.terminos[2].valor, const NumeroSimple(0.5));
    });

    test('espacios y paréntesis de sobra no importan', () {
      final a = _reconocer('((area_m2)*( 1850 ))')!;
      final b = _reconocer('area_m2*1850')!;
      expect(a, b);
      expect(
        _reconocer('(500) + ((distancia_km) * (12))')!.terminos,
        hasLength(2),
      );
    });

    test('un número que no cabe en un double no se reconoce', () {
      expect(_reconocer('area_m2 * ${'9' * 400}'), isNull);
    });
  });

  group('revisarLinea', () {
    const base = TerminoSimple(base: BaseSimple.fija, valor: NumeroSimple(5));

    List<ProblemaLinea> r(LineaSimple l) => revisarLinea(l);

    test('una línea buena no tiene problemas', () {
      expect(r(_linea([base])), isEmpty);
    });

    test('sinNombre y sinTerminos', () {
      final l = LineaSimple(
        nombre: '   ',
        categoria: Categoria.extra,
        terminos: const [],
      );
      expect(r(l), [ProblemaLinea.sinNombre, ProblemaLinea.sinTerminos]);
    });

    test('valorNegativo y valorNoFinito', () {
      for (final v in [-1.0, -0.001]) {
        expect(
          r(
            _linea([
              TerminoSimple(base: BaseSimple.fija, valor: NumeroSimple(v)),
            ]),
          ),
          [ProblemaLinea.valorNegativo],
        );
      }
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.fija,
              valor: PorcentajeSimple(-5),
            ),
          ]),
        ),
        [ProblemaLinea.valorNegativo],
      );
      for (final v in [double.nan, double.infinity, double.negativeInfinity]) {
        expect(
          r(
            _linea([
              TerminoSimple(base: BaseSimple.area, valor: NumeroSimple(v)),
            ]),
          ),
          [ProblemaLinea.valorNoFinito],
        );
      }
      expect(
        r(
          _linea([
            TerminoSimple(
              base: BaseSimple.area,
              valor: PorcentajeSimple(double.nan),
            ),
          ]),
        ),
        [ProblemaLinea.valorNoFinito],
      );
    });

    test(
      'un valor malo dentro de mas porcentaje o por tipo también cuenta',
      () {
        expect(
          r(
            _linea([
              const TerminoSimple(
                base: BaseSimple.area,
                valor: MasPorcentaje(PorcentajeSimple(-5)),
              ),
            ]),
          ),
          [ProblemaLinea.valorNegativo],
        );
        expect(
          r(
            _linea([
              TerminoSimple(
                base: BaseSimple.area,
                valor: PorTipo(
                  casos: const {'a': NumeroSimple(-1)},
                  otro: const NumeroSimple(1),
                ),
              ),
            ]),
          ),
          [ProblemaLinea.valorNegativo],
        );
      },
    );

    test('porcentajeFueraDeRango', () {
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.descuento,
              valor: PorcentajeSimple(101),
            ),
          ], categoria: Categoria.descuento),
        ),
        [ProblemaLinea.porcentajeFueraDeRango],
      );
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.descuento,
              valor: PorcentajeSimple(100),
            ),
          ], categoria: Categoria.descuento),
        ),
        isEmpty,
      );
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.sobreCosto,
              valor: PorcentajeSimple(10001),
            ),
          ], categoria: Categoria.utilidad),
        ),
        [ProblemaLinea.porcentajeFueraDeRango],
      );
    });

    test('baseNoVaConOtras', () {
      for (final (b, c) in [
        (BaseSimple.descuento, Categoria.descuento),
        (BaseSimple.impuesto, Categoria.impuesto),
      ]) {
        final t = TerminoSimple(base: b, valor: const PorcentajeSimple(5));
        expect(r(_linea([t], categoria: c)), isEmpty);
        expect(r(_linea([t, t], categoria: c)), [
          ProblemaLinea.baseNoVaConOtras,
        ]);
        expect(r(_linea([base, t], categoria: c)), [
          ProblemaLinea.baseNoVaConOtras,
        ]);
      }
    });

    test('categoriaNoPermitida', () {
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.descuento,
              valor: PorcentajeSimple(5),
            ),
          ]),
        ),
        [ProblemaLinea.categoriaNoPermitida],
      );
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.impuesto,
              valor: PorcentajeSimple(5),
            ),
          ], categoria: Categoria.descuento),
        ),
        [ProblemaLinea.categoriaNoPermitida],
      );
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.sobreCosto,
              valor: PorcentajeSimple(5),
            ),
          ], categoria: Categoria.global),
        ),
        [ProblemaLinea.categoriaNoPermitida],
      );
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.sobreMaterial,
              valor: PorcentajeSimple(5),
            ),
          ], categoria: Categoria.material),
        ),
        [ProblemaLinea.categoriaNoPermitida],
      );
    });

    test('faltaDato', () {
      for (final d in [null, '', 'Mal Nombre', 'area_m2']) {
        expect(
          r(
            _linea([
              TerminoSimple(
                base: BaseSimple.dato,
                valor: const NumeroSimple(1),
                dato: d,
              ),
            ]),
          ),
          [ProblemaLinea.faltaDato],
          reason: '$d',
        );
      }
      expect(
        r(
          _linea([
            const TerminoSimple(
              base: BaseSimple.dato,
              valor: NumeroSimple(1),
              dato: 'distancia_km',
            ),
          ]),
        ),
        isEmpty,
      );
    });

    test('valorNoPermitido', () {
      List<ProblemaLinea> con(
        ValorSimple v, {
        BaseSimple b = BaseSimple.area,
      }) => r(_linea([TerminoSimple(base: b, valor: v)]));
      const no = [ProblemaLinea.valorNoPermitido];
      expect(con(const MasPorcentaje(NumeroSimple(5))), no);
      expect(con(const MasPorcentaje(MasPorcentaje(PorcentajeSimple(5)))), no);
      expect(
        con(const MasPorcentaje(PorcentajeSimple(5)), b: BaseSimple.fija),
        no,
      );
      expect(con(const TarifaSimple('Mal')), no);
      expect(con(const TarifaSimple('kg_acero')), no);
      expect(con(const TarifaSimple('')), no);
      expect(con(PorTipo(casos: const {}, otro: const NumeroSimple(1))), no);
      expect(
        con(
          PorTipo(
            casos: {'a': PorTipo(casos: const {}, otro: const NumeroSimple(1))},
            otro: const NumeroSimple(1),
          ),
        ),
        no,
      );
      expect(
        con(
          PorTipo(
            casos: const {'a"b\'c': NumeroSimple(1)},
            otro: const NumeroSimple(1),
          ),
        ),
        no,
      );
      expect(r(_linea([base], condicion: const SiActivo('Mal'))), no);
      expect(r(_linea([base], condicion: const SiMayorQueCero('total'))), no);
    });

    test('varios problemas salen una vez y en el orden del enum', () {
      final l = LineaSimple(
        nombre: '',
        categoria: Categoria.global,
        terminos: const [
          TerminoSimple(base: BaseSimple.descuento, valor: NumeroSimple(-1)),
          TerminoSimple(base: BaseSimple.descuento, valor: NumeroSimple(-2)),
        ],
      );
      expect(r(l), [
        ProblemaLinea.sinNombre,
        ProblemaLinea.valorNegativo,
        ProblemaLinea.baseNoVaConOtras,
        ProblemaLinea.categoriaNoPermitida,
      ]);
    });
  });

  group('clavePara', () {
    String c(String n, [Set<String> ocupados = const {}]) =>
        clavePara(n, ocupados);

    test('minúsculas, sin acentos ni ñ, símbolos como guion bajo', () {
      expect(c('Mano de obra'), 'mano_de_obra');
      expect(c('Instalación'), 'instalacion');
      expect(c('Año nuevo ÑANDÚ'), 'ano_nuevo_nandu');
      expect(c('Pintura & primario (2 manos)'), 'pintura_primario_2_manos');
      expect(c('  --Flete--  '), 'flete');
      expect(c('a___b'), 'a_b');
      expect(c('Cañón Güero Ünico'), 'canon_guero_unico');
    });

    test('vacía, solo símbolos o emojis', () {
      expect(c(''), 'c_');
      expect(c('   '), 'c_');
      expect(c('!!!'), 'c_');
      expect(c('😀'), 'c_');
      expect(c('😀 Flete 🚚'), 'flete');
      expect(c('', {'c_'}), 'c_2');
    });

    test('dígito inicial', () {
      expect(c('2da mano'), 'c_2da_mano');
      expect(c('123'), 'c_123');
    });

    test('reservadas', () {
      expect(c('Total'), 'total_2');
      expect(c('kg_acero'), 'kg_acero_2');
      expect(c('Si'), 'si_2');
      expect(c('Tipo'), 'tipo_2');
      expect(c('Subtotal'), 'subtotal_2');
      expect(c('x_algo'), 'c_x_algo');
      expect(c('X algo'), 'c_x_algo');
      expect(c('Ajuste redondeo'), 'ajuste_redondeo_2');
    });

    test('ocupadas en cadena', () {
      expect(c('Flete', {'flete'}), 'flete_2');
      expect(c('Flete', {'flete', 'flete_2'}), 'flete_3');
      expect(c('Flete', {'flete', 'flete_2', 'flete_3', 'flete_4'}), 'flete_5');
      expect(c('Flete', {'otro'}), 'flete');
      expect(c('Total', {'total_2'}), 'total_3');
    });

    test('no modifica ocupados', () {
      final o = {'flete'};
      c('Flete', o);
      expect(o, {'flete'});
    });

    test('nombres larguísimos', () {
      final largo = 'palabra ' * 500;
      final k = c(largo);
      expect(k.length, lessThanOrEqualTo(40));
      expect(esClaveValida(k), isTrue);
      expect(c(largo, {k}), '${k}_2');
      expect(esClaveValida(c('a' * 100000)), isTrue);
    });

    test('siempre cumple esClaveValida y no es reservada', () {
      for (final n in [
        '',
        'Ñ',
        'x_',
        'X_',
        '1',
        '_',
        'total',
        'si',
        'área m²',
        '😀😀',
        'Mano de obra',
        'ß',
        'x',
        'kg_acero',
        'TOTAL_MATERIAL',
        'a\nb',
        'ﬁ',
      ]) {
        final k = c(n);
        expect(esClaveValida(k), isTrue, reason: '"$n" → "$k"');
        expect(esNombreReservado(k), isFalse, reason: '"$n" → "$k"');
      }
    });
  });

  test('el léxico distingue 30% de 0.3 en el texto', () {
    final porc = separarComponentes('30%').first;
    final num = separarComponentes('0.3').first;
    expect(porc.numero, num.numero);
    expect(porc.texto, isNot(num.texto));
  });
}
