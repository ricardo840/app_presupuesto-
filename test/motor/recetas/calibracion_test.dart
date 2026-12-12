import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/plantillas/libre.dart';
import 'package:linforge/motor/plantillas/porton_abatible.dart';
import 'package:linforge/motor/plantillas/registro.dart';
import 'package:linforge/motor/plantillas/reja_ventana.dart';
import 'package:linforge/motor/plantillas/validacion.dart';
import 'package:linforge/motor/recetas/calibracion.dart';
import 'package:linforge/motor/recetas/evaluar_receta.dart';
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

const List<String> _dorados = [
  'reja_1200x1000',
  'libre_barandal_7500',
  'porton_1hoja_barrotes_1000x2100',
  'porton_3000x2200',
  'porton_lamina_2400x2000',
];

class _Trabajo {
  _Trabajo(this.nombre, this.tipo, this.medicion, this.datos);
  final String nombre;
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
    dorado,
    tipo,
    medir(r.modelo!, _catalogo),
    entrada['datos_trabajo']! as Map<String, Object?>,
  );
}

final Map<String, _Trabajo> _trabajos = {
  for (final d in _dorados) d: _trabajo(d),
};

int _suma(
  Receta receta,
  _Trabajo t,
  String parametro,
  double valor, {
  Ajustes ajustes = const Ajustes(),
}) => evaluarReceta(
  receta: receta,
  medicion: t.medicion,
  catalogo: _catalogo,
  parametros: {..._parametros(), parametro: valor},
  datosTrabajo: t.datos,
  tipo: t.tipo,
  ajustes: ajustes,
).suma;

/// Casos con el precio que daría [valor] en [parametro].
List<CasoCalibracion> _casosCon(
  Receta receta,
  String parametro,
  double valor,
  Iterable<String> nombres,
) => [
  for (final n in nombres)
    CasoCalibracion(
      nombre: n,
      medicion: _trabajos[n]!.medicion,
      datosTrabajo: _trabajos[n]!.datos,
      tipo: _trabajos[n]!.tipo,
      cobrado: _suma(receta, _trabajos[n]!, parametro, valor),
    ),
];

Calibracion _calibrar(
  Receta receta,
  String parametro,
  List<CasoCalibracion> casos,
  double minimo,
  double maximo, {
  Map<String, Object?>? parametros,
}) => calibrar(
  receta: receta,
  parametro: parametro,
  casos: casos,
  parametros: parametros ?? _parametros(),
  catalogo: _catalogo,
  minimo: minimo,
  maximo: maximo,
);

ErrorMotor _error(void Function() f) {
  try {
    f();
  } on ErrorMotor catch (e) {
    return e;
  }
  throw StateError('no lanzó ErrorMotor');
}

Receta _recetaSimple(String formula) => Receta(
  clave: 'r',
  nombre: 'R',
  conceptos: [
    Concepto(
      clave: 'trabajo',
      nombre: 'Trabajo',
      categoria: 'global',
      formula: formula,
    ),
  ],
  redondeoTotal: const RedondeoTotal(),
);

CasoCalibracion _caso(String dorado, int cobrado, {Ajustes? ajustes}) {
  final t = _trabajos[dorado]!;
  return CasoCalibracion(
    nombre: dorado,
    medicion: t.medicion,
    datosTrabajo: t.datos,
    tipo: t.tipo,
    cobrado: cobrado,
    ajustes: ajustes ?? const Ajustes(),
  );
}

void main() {
  final porM2 = _recetas['por_m2']!;
  // La tarifa de reja solo mueve el precio de los que no son portón.
  final noPorton = [
    for (final t in _trabajos.entries)
      if (t.value.tipo != 'porton_abatible') t.key,
  ];

  group('calibración sintética', () {
    for (final valor in [1234.56, 300.0, 5000.0, 777.77, 4999.5]) {
      test('recupera tarifa_m2_reja = $valor en por_m2', () {
        final casos = _casosCon(porM2, 'tarifa_m2_reja', valor, noPorton);
        final r = _calibrar(porM2, 'tarifa_m2_reja', casos, 300, 5000);
        expect((r.valor - valor).abs() / valor, lessThan(1e-4));
        expect([for (final c in r.casos) c.nombre], noPorton);
        for (final c in r.casos) {
          expect(c.diferencia.abs(), lessThanOrEqualTo(1), reason: c.nombre);
        }
        expect(r.errorMedioPct, lessThan(1e-3));
      });
    }

    test('recupera tarifa_hora en despiece con los 5 dorados', () {
      final receta = _recetas['despiece']!;
      final casos = _casosCon(receta, 'tarifa_hora', 187.5, _dorados);
      final r = _calibrar(receta, 'tarifa_hora', casos, 50, 600);
      expect((r.valor - 187.5).abs() / 187.5, lessThan(1e-4));
      expect(r.casos, hasLength(5));
    });

    test('recupera factor_material en material_por_factor', () {
      final receta = _recetas['material_por_factor']!;
      final casos = _casosCon(receta, 'factor_material', 2.35, _dorados);
      final r = _calibrar(receta, 'factor_material', casos, 1.1, 4);
      expect((r.valor - 2.35).abs() / 2.35, lessThan(1e-4));
    });
  });

  group('casos que no cuadran entre sí', () {
    test(
      'el valor queda entre las tarifas y los errores son los correctos',
      () {
        // Misma reja (1.2 m², con instalación de $500): suma = 50000 + 120·t
        // centavos. A t=1000 se cobró 170000 y a t=2000, 290000. Como suma es
        // lineal en t, el mínimo de Σ(u/c − 1)² es u = Σ(1/c)/Σ(1/c²)
        // = 9.33063e-6 / 4.64926e-11 ≈ 200690 cent, o sea t ≈ 1255.75.
        // Errores: 200690/170000 − 1 = +18.05 %; 200690/290000 − 1 = −30.80 %;
        // error medio = 24.43 %.
        final t = _trabajos['reja_1200x1000']!;
        final casos = [
          CasoCalibracion(
            nombre: 'barato',
            medicion: t.medicion,
            datosTrabajo: t.datos,
            tipo: t.tipo,
            cobrado: _suma(porM2, t, 'tarifa_m2_reja', 1000),
          ),
          CasoCalibracion(
            nombre: 'caro',
            medicion: t.medicion,
            datosTrabajo: t.datos,
            tipo: t.tipo,
            cobrado: _suma(porM2, t, 'tarifa_m2_reja', 2000),
          ),
        ];
        final c0 = casos[0].cobrado;
        final c1 = casos[1].cobrado;
        final r = _calibrar(porM2, 'tarifa_m2_reja', casos, 300, 5000);
        final s0 = r.casos[0].calculado;
        expect(r.casos[1].calculado, s0);
        expect(r.valor, greaterThan(1000));
        expect(r.valor, lessThan(2000));
        expect(r.valor, closeTo(1255.75, 0.05));
        expect(r.casos[0].diferencia, s0 - c0);
        expect(r.casos[1].diferencia, s0 - c1);
        expect(r.casos[0].errorPct, closeTo(18.05, 0.05));
        expect(r.casos[1].errorPct, closeTo(-30.80, 0.05));
        expect(r.errorMedioPct, closeTo(24.43, 0.05));
        expect(
          r.errorMedioPct,
          closeTo(
            (r.casos[0].errorPct.abs() + r.casos[1].errorPct.abs()) / 2,
            1e-9,
          ),
        );
      },
    );

    test('el ajuste del caso manda sobre el valor candidato', () {
      final t = _trabajos['reja_1200x1000']!;
      final fijo = Ajustes(parametros: {'tarifa_m2_reja': 1500.0});
      final cobrado = _suma(porM2, t, 'tarifa_m2_reja', 1500);
      final r = _calibrar(
        porM2,
        'tarifa_m2_reja',
        [
          _caso('reja_1200x1000', cobrado, ajustes: fijo),
          _caso('reja_1200x1000', _suma(porM2, t, 'tarifa_m2_reja', 900)),
        ],
        300,
        5000,
      );
      // El primer caso no depende del candidato: queda exacto.
      expect(r.casos[0].diferencia, 0);
      expect(r.valor, closeTo(900, 0.5));
    });
  });

  group('validación', () {
    final t = _trabajos['reja_1200x1000']!;
    final bueno = _caso('reja_1200x1000', 100000);

    test('sin_casos', () {
      final e = _error(() => _calibrar(porM2, 'tarifa_m2_reja', [], 1, 2));
      expect(e.codigo, 'sin_casos');
    });

    test('caso_invalido con el nombre del caso', () {
      final malo = CasoCalibracion(
        nombre: 'cero',
        medicion: t.medicion,
        datosTrabajo: t.datos,
        tipo: t.tipo,
        cobrado: 0,
      );
      final e = _error(
        () => _calibrar(porM2, 'tarifa_m2_reja', [bueno, malo], 1, 2),
      );
      expect(e.codigo, 'caso_invalido');
      expect(e.detalle, 'cero');
    });

    test('rango_invalido: igual, invertido o no finito', () {
      for (final (a, b) in [
        (5.0, 5.0),
        (6.0, 5.0),
        (double.nan, 5.0),
        (1.0, double.infinity),
        (double.negativeInfinity, 5.0),
        (-1e308, 1e308), // la resta desborda
      ]) {
        final e = _error(
          () => _calibrar(porM2, 'tarifa_m2_reja', [bueno], a, b),
        );
        expect(e.codigo, 'rango_invalido', reason: '$a $b');
      }
    });

    test('parametro_desconocido: no existe o no es número', () {
      var e = _error(() => _calibrar(porM2, 'nada', [bueno], 1, 2));
      expect(e.codigo, 'parametro_desconocido');
      expect(e.detalle, 'nada');
      e = _error(
        () => _calibrar(
          porM2,
          'tarifa_m2_reja',
          [bueno],
          1,
          2,
          parametros: {..._parametros(), 'tarifa_m2_reja': 'x'},
        ),
      );
      expect(e.codigo, 'parametro_desconocido');
      expect(e.detalle, 'tarifa_m2_reja');
    });

    test('el orden: sin_casos antes que rango, caso antes que rango', () {
      expect(
        _error(() => _calibrar(porM2, 'nada', [], 2, 1)).codigo,
        'sin_casos',
      );
      final malo = CasoCalibracion(
        nombre: 'x',
        medicion: t.medicion,
        datosTrabajo: t.datos,
        tipo: t.tipo,
        cobrado: -1,
      );
      expect(
        _error(() => _calibrar(porM2, 'nada', [malo], 2, 1)).codigo,
        'caso_invalido',
      );
      expect(
        _error(() => _calibrar(porM2, 'nada', [bueno], 2, 1)).codigo,
        'rango_invalido',
      );
    });

    test('parametro_sin_efecto si ningún precio se mueve', () {
      // Los trabajos de reja no usan la tarifa del portón.
      final e = _error(
        () => _calibrar(porM2, 'tarifa_m2_porton', [bueno], 100, 5000),
      );
      expect(e.codigo, 'parametro_sin_efecto');
      expect(e.detalle, 'tarifa_m2_porton');
    });
  });

  group('rangos extremos', () {
    test('termina aunque el rango sea tan angosto que no se pueda partir', () {
      // Cerca de 1e6 un double avanza de 1.2e-10 en 1.2e-10: en este rango hay
      // unos 9 valores distintos. La fórmula los separa en cientos de pesos.
      final r = _calibrar(
        _recetaSimple('(tarifa_m2_reja - 1000000) * 1000000000000'),
        'tarifa_m2_reja',
        [_caso('reja_1200x1000', 50000)],
        1e6,
        1e6 + 1e-9,
      );
      expect(r.valor, inInclusiveRange(1e6, 1e6 + 1e-9));
      expect(r.casos.single.errorPct.abs(), lessThan(15));
    });

    test('un rango enorme también encuentra el valor', () {
      final r = _calibrar(
        _recetaSimple('tarifa_m2_reja'),
        'tarifa_m2_reja',
        [_caso('reja_1200x1000', 400000000000000)],
        0,
        1e13,
      );
      expect(r.valor, closeTo(4e12, 1e13 * 1e-6));
    });

    test('con el precio fuera del alcance se queda en el extremo', () {
      final caso = [_caso('reja_1200x1000', 100000000)];
      final r = _calibrar(porM2, 'tarifa_m2_reja', caso, 300, 5000);
      expect(r.valor, 5000);
    });
  });

  group('candidatos que fallan', () {
    final receta = _recetaSimple('area_m2 * 100000 / (tarifa_m2_reja - 1000)');

    test('un valor con división entre cero se descarta sin romper', () {
      // Con rango 0..1990 el punto 100 del barrido cae justo en 1000.
      final t = _trabajos['reja_1200x1000']!;
      final cobrado = _suma(receta, t, 'tarifa_m2_reja', 1500);
      final r = _calibrar(
        receta,
        'tarifa_m2_reja',
        [_caso('reja_1200x1000', cobrado)],
        0,
        1990,
      );
      expect(r.valor, closeTo(1500, 1.5));
    });

    test('si todos fallan sale el primer error', () {
      final siempre = _recetaSimple('area_m2 / 0');
      final e = _error(
        () => _calibrar(
          siempre,
          'tarifa_m2_reja',
          [_caso('reja_1200x1000', 100000)],
          1,
          2,
        ),
      );
      expect(e.codigo, 'division_entre_cero');
    });
  });

  group('pureza e igualdad', () {
    test('el mapa de parámetros no cambia y dos llamadas dan lo mismo', () {
      final p = _parametros();
      final copia = {...p};
      final casos = _casosCon(porM2, 'tarifa_m2_reja', 1234.56, noPorton);
      final a = _calibrar(
        porM2,
        'tarifa_m2_reja',
        casos,
        300,
        5000,
        parametros: p,
      );
      final b = _calibrar(
        porM2,
        'tarifa_m2_reja',
        casos,
        300,
        5000,
        parametros: p,
      );
      expect(p, copia);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('igualdad por valor en ResultadoCaso y Calibracion', () {
      const x = ResultadoCaso(nombre: 'a', calculado: 110, cobrado: 100);
      const y = ResultadoCaso(nombre: 'a', calculado: 110, cobrado: 100);
      expect(x, y);
      expect(x.hashCode, y.hashCode);
      expect(x.diferencia, 10);
      expect(x.errorPct, 10);
      expect(
        x,
        isNot(const ResultadoCaso(nombre: 'a', calculado: 90, cobrado: 100)),
      );
      expect(
        Calibracion(valor: 1, casos: [x], errorMedioPct: 10),
        Calibracion(valor: 1, casos: [y], errorMedioPct: 10),
      );
      expect(
        Calibracion(valor: 1, casos: [x], errorMedioPct: 10),
        isNot(Calibracion(valor: 2, casos: [x], errorMedioPct: 10)),
      );
    });

    test('la lista de casos es inmodificable', () {
      final c = Calibracion(
        valor: 1,
        casos: [const ResultadoCaso(nombre: 'a', calculado: 1, cobrado: 1)],
        errorMedioPct: 0,
      );
      expect(
        () => c.casos.add(
          const ResultadoCaso(nombre: 'b', calculado: 1, cobrado: 1),
        ),
        throwsUnsupportedError,
      );
    });
  });
}
