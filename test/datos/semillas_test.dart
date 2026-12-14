import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/presupuestos.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/datos/semillas.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/plantillas/plantilla.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';
import 'package:linforge/motor/presupuesto.dart';
import 'package:linforge/motor/recetas/receta.dart';

import 'soporte_base.dart';

const _archivos = [
  'catalogo',
  'calibres',
  'parametros',
  'recetas',
  'iniciales',
];

String _ruta(String n) => 'assets/semillas/$n.json';

Future<String> _lectorReal(String ruta) => File(ruta).readAsString();

Map<String, Object?> _json(String n) =>
    (jsonDecode(File(_ruta(n)).readAsStringSync()) as Map)
        .cast<String, Object?>();

/// Lector que cambia lo que devuelve un archivo; `null` = no existe.
LectorDeRecursos _lectorCon(String nombre, String? contenido) => (ruta) async {
  if (ruta == _ruta(nombre)) {
    if (contenido == null) throw StateError('falta $ruta');
    return contenido;
  }
  return _lectorReal(ruta);
};

final int _nArticulos = (_json('catalogo')['articulos']! as List).length;
final int _nTarifas = (_json('parametros')['parametros']! as Map).length;
final int _nCampos = (_json('parametros')['campos_trabajo']! as Map).length;
final int _nRecetas = (_json('recetas')['recetas']! as List).length;
final int _nAsignadas = (_json('recetas')['por_plantilla']! as Map).length;

void main() {
  late BaseDatos db;
  setUp(() => db = abrirEnMemoria());
  tearDown(() => db.close());

  CargadorSemillas cargador([LectorDeRecursos? leer]) => CargadorSemillas(
    db,
    leer: leer ?? _lectorReal,
    ahora: () => instanteBase,
  );

  Future<List<int>> conteos() async => [
    (await db.select(db.articulos).get()).length,
    (await db.select(db.historialPrecios).get()).length,
    (await db.select(db.parametros).get()).length,
    (await db.select(db.camposTrabajo).get()).length,
    (await db.select(db.recetas).get()).length,
    (await db.select(db.recetaPorPlantilla).get()).length,
  ];

  Future<void> debeFallarVacia(LectorDeRecursos lector, String archivo) async {
    await expectLater(
      cargador(lector).cargarSiHaceFalta(),
      throwsA(
        isA<ErrorDatos>()
            .having((e) => e.codigo, 'codigo', 'semilla_invalida')
            .having((e) => e.detalle, 'detalle', contains(archivo)),
      ),
    );
    expect(await conteos(), [0, 0, 0, 0, 0, 0]);
    expect(await RepositorioAjustes(db).leer(ClaveAjuste.semillas), isNull);
    expect(await RepositorioAjustes(db).leer(ClaveAjuste.calibres), isNull);
  }

  test('base vacía carga todo una sola vez, con es_ejemplo', () async {
    expect(await cargador().cargarSiHaceFalta(), true);
    final art = (_json('catalogo')['articulos']! as List).length;
    expect(await conteos(), [
      art,
      art,
      _nTarifas,
      _nCampos,
      _nRecetas,
      _nAsignadas,
    ]);
    expect(
      (await db.select(db.recetas).get()).every((r) => r.version == 1),
      true,
    );
    expect(
      (await db.select(db.articulos).get()).every((a) => a.esEjemplo),
      true,
    );
    expect(
      (await db.select(db.parametros).get()).every((a) => a.esEjemplo),
      true,
    );
    expect((await db.select(db.recetas).get()).every((a) => a.esEjemplo), true);
    expect(
      (await RepositorioAjustes(db).calibres()).length,
      (_json('calibres')['calibres']! as Map).length,
    );
    final marca =
        (await RepositorioAjustes(db).leer(ClaveAjuste.semillas))!
            as Map<Object?, Object?>;
    expect(marca['version'], CargadorSemillas.version);
    expect(marca['fecha'], instanteBase.toIso8601String());

    final antes = await conteos();
    expect(await cargador().cargarSiHaceFalta(), false);
    expect(await conteos(), antes);
  });

  test(
    'cada tipo de trabajo calcula con solo sus materiales iniciales',
    () async {
      await cargador().cargarSiHaceFalta();
      final guardados =
          (await RepositorioAjustes(db).leer(ClaveAjuste.ultimosMateriales))!
              as Map<Object?, Object?>;
      expect(guardados, _json('iniciales')['materiales']);

      final contexto = await ServicioPresupuestos(db).observarContexto().first;
      for (final p in plantillasEstandar.todas) {
        if (p.id == 'libre') continue; // se captura pieza por pieza
        final iniciales = (guardados[p.id]! as Map).cast<String, Object?>();
        // Todo material que la plantilla puede pedir tiene con qué empezar.
        expect(iniciales.keys.toSet(), {
          for (final d in p.esquema)
            if (d.tipo == TipoParametro.articulo) d.clave,
        }, reason: p.id);
        final r = contexto.calcular(
          DatosOpcion(
            nombre: 'Opción 1',
            plantilla: p.id,
            parametros: iniciales,
            datosTrabajo: const {},
            ajustes: const Ajustes(),
            recetaClave: 'despiece',
            recetaVersion: 1,
          ),
        );
        expect(r.resultado.problemas.where((x) => x.esError), isEmpty);
        expect(r.resultado.evaluacion!.total, greaterThan(0), reason: p.id);
      }
    },
  );

  test(
    'un material inicial que no está en el catálogo: semilla_invalida',
    () async {
      final j = _json('iniciales');
      ((j['materiales']! as Map)['reja_ventana'] as Map)['marco'] = 'no-existe';
      await debeFallarVacia(
        _lectorCon('iniciales', jsonEncode(j)),
        'iniciales',
      );
    },
  );

  test('lo leído por los repositorios es igual a los archivos', () async {
    await cargador().cargarSiHaceFalta();
    final catalogo = RepositorioCatalogo(db);
    for (final a in (_json('catalogo')['articulos']! as List)) {
      final esperado = Articulo.fromJson((a as Map).cast<String, Object?>());
      final g = (await catalogo.porClave(esperado.clave))!;
      expect(g.articulo, esperado);
      expect(g.articulo.geometria, esperado.geometria);
      expect(g.articulo.precio, esperado.precio);
      expect(g.esEjemplo, true);
    }
    final calibres = (_json('calibres')['calibres']! as Map);
    expect(await RepositorioAjustes(db).calibres(), {
      for (final e in calibres.entries)
        int.parse(e.key as String): (e.value as num).toDouble(),
    });
    expect(
      (await RepositorioAjustes(db).constantes()).toJson(),
      (_json('catalogo')['constantes']! as Map),
    );

    final p = _json('parametros');
    final tarifas = await RepositorioTarifas(db).listar();
    final esperadas = (p['parametros']! as Map).entries.toList();
    expect(
      [for (final t in tarifas) t.clave],
      [for (final e in esperadas) e.key],
    );
    for (var i = 0; i < tarifas.length; i++) {
      final e = (esperadas[i].value as Map);
      expect(tarifas[i].valor, e['valor']);
      expect(tarifas[i].nombre, e['nombre']);
      expect(tarifas[i].unidad, e['unidad']);
      expect(tarifas[i].esEjemplo, true);
    }
    final campos = await RepositorioCampos(db).listar();
    final ec = (p['campos_trabajo']! as Map).entries.toList();
    expect([for (final c in campos) c.clave], [for (final e in ec) e.key]);
    for (var i = 0; i < campos.length; i++) {
      expect(campos[i].defecto, (ec[i].value as Map)['defecto']);
    }

    final r = _json('recetas');
    final recetas = RepositorioRecetas(db);
    for (final x in (r['recetas']! as List)) {
      final m = (x as Map).cast<String, Object?>();
      final g = (await recetas.vigente(m['clave']! as String))!;
      expect(g.receta.version, 1);
      expect(g.receta.conceptos.length, (m['conceptos']! as List).length);
      expect(g.receta.nombre, m['nombre']);
      expect(g.esEjemplo, true);
    }
    expect(await recetas.asignaciones(), r['por_plantilla']);
  });

  test('borrar o editar un ejemplo y volver a llamar: no regresa', () async {
    await cargador().cargarSiHaceFalta();
    final catalogo = RepositorioCatalogo(db);
    final tarifas = RepositorioTarifas(db);
    final a = (await catalogo.porClave('lamina-c18'))!;
    await catalogo.editar(a.id, a.articulo);
    expect((await catalogo.porClave('lamina-c18'))!.esEjemplo, false);
    final t = (await tarifas.listar()).firstWhere((t) => t.clave == 'merma');
    await tarifas.editar(t.id, valor: 0.07);
    expect(
      (await tarifas.listar()).firstWhere((t) => t.clave == 'merma').esEjemplo,
      false,
    );
    final j = (await catalogo.porClave('jaladera'))!;
    await catalogo.borrar(j.id);
    final antes = await conteos();
    expect(await cargador().cargarSiHaceFalta(), false);
    expect(await conteos(), antes);
    expect(await catalogo.porClave('jaladera'), isNull);
  });

  test('base con datos y sin marca: no carga y pone la marca', () async {
    await insertarArticulo(db);
    expect(await cargador().cargarSiHaceFalta(), false);
    expect((await db.select(db.articulos).get()).length, 1);
    expect(await RepositorioAjustes(db).leer(ClaveAjuste.semillas), isNotNull);
    expect((await db.select(db.recetas).get()), isEmpty);
  });

  for (final n in _archivos) {
    for (final caso in ['dañado', 'faltante']) {
      test('archivo $n $caso: semilla_invalida y nada escrito', () async {
        final lector = _lectorCon(n, caso == 'dañado' ? '{no es json' : null);
        await expectLater(
          cargador(lector).cargarSiHaceFalta(),
          throwsA(
            isA<ErrorDatos>()
                .having((e) => e.codigo, 'codigo', 'semilla_invalida')
                .having((e) => e.detalle, 'detalle', contains(n)),
          ),
        );
        expect(await conteos(), [0, 0, 0, 0, 0, 0]);
        expect(await RepositorioAjustes(db).leer(ClaveAjuste.semillas), isNull);
        expect(await RepositorioAjustes(db).leer(ClaveAjuste.calibres), isNull);
        expect(await cargador().cargarSiHaceFalta(), true);
        expect((await conteos())[0], _nArticulos);
      });
    }
  }

  test(
    'archivo bien formado pero con un artículo inválido: nada escrito',
    () async {
      final c = _json('catalogo');
      (c['articulos']! as List).last = {'clave': 'x'};
      await expectLater(
        cargador(_lectorCon('catalogo', jsonEncode(c))).cargarSiHaceFalta(),
        throwsA(
          isA<ErrorDatos>().having(
            (e) => e.codigo,
            'codigo',
            'semilla_invalida',
          ),
        ),
      );
      expect(await conteos(), [0, 0, 0, 0, 0, 0]);
    },
  );

  test('dos llamadas simultáneas cargan una sola vez', () async {
    final r = await Future.wait([
      cargador().cargarSiHaceFalta(),
      cargador().cargarSiHaceFalta(),
    ]);
    expect(r.where((x) => x).length, 1);
    expect((await conteos())[0], _nArticulos);
  });

  test('una carga tarda menos de 2 s', () async {
    final sw = Stopwatch()..start();
    await cargador().cargarSiHaceFalta();
    sw.stop();
    stderr.writeln('carga de semillas: ${sw.elapsedMilliseconds} ms');
    expect(sw.elapsedMilliseconds, lessThan(2000));
  });

  test('una lectura que no termina no bloquea otras consultas', () async {
    final espera = Completer<void>();
    final c = cargador((ruta) async {
      await espera.future;
      return _lectorReal(ruta);
    });
    final carga = c.cargarSiHaceFalta();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final filas = await db
        .select(db.articulos)
        .get()
        .timeout(const Duration(seconds: 2));
    expect(filas, isEmpty);
    espera.complete();
    expect(await carga, true);
  });

  test('una falla a mitad de la escritura deja todo en cero', () async {
    final c = _json('catalogo');
    final lista = c['articulos']! as List;
    lista.add(lista.first);
    await debeFallarVacia(_lectorCon('catalogo', jsonEncode(c)), 'catalogo');

    final r = _json('recetas');
    final ultima = (r['recetas']! as List).last as Map;
    ((ultima['conceptos']! as List).last as Map)['formula'] =
        'variable_que_no_existe * 2';
    await debeFallarVacia(_lectorCon('recetas', jsonEncode(r)), 'recetas');
  });

  test(
    'un error de la base (SQLite) no se disfraza de semilla_invalida',
    () async {
      // Sin la tabla del historial, la escritura falla con un error de SQLite.
      await db.customStatement('DROP TABLE historial_precios');
      await expectLater(
        cargador().cargarSiHaceFalta(),
        throwsA(
          isNot(
            isA<ErrorDatos>().having(
              (e) => e.codigo,
              'codigo',
              'semilla_invalida',
            ),
          ),
        ),
      );
    },
  );

  group('datos mal tipados', () {
    Map<String, Object?> parametros(void Function(Map<String, Object?>) f) {
      final p = _json('parametros');
      f(p);
      return p;
    }

    final casos = <String, Map<String, Object?>>{
      'nombre numérico en una tarifa': parametros(
        (p) => ((p['parametros']! as Map).values.first as Map)['nombre'] = 5,
      ),
      'valor de texto en una tarifa numérica': parametros(
        (p) => ((p['parametros']! as Map)['merma'] as Map)['valor'] = 'x',
      ),
      'opciones numéricas en un campo': parametros(
        (p) => ((p['campos_trabajo']! as Map).values.first as Map)['opciones'] =
            [1],
      ),
    };
    for (final e in casos.entries) {
      test(e.key, () async {
        await debeFallarVacia(
          _lectorCon('parametros', jsonEncode(e.value)),
          'parametros',
        );
      });
    }
  });

  group('calcularPresupuesto con las semillas', () {
    const reja = {
      'ancho': 1200,
      'alto': 1000,
      'marco': 'angulo-1x1-8',
      'barrote': 'cuadrado-1-2',
      'separacion_max': 120,
      'travesanos': 1,
      'travesano': 'solera-1x1-8',
      'anclas': 4,
      'ancla': 'solera-1x1-8',
      'largo_ancla': 100,
    };
    const porton = {
      'ancho': 3000,
      'alto': 2200,
      'hojas': 2,
      'holgura_lateral': 10,
      'holgura_central': 10,
      'holgura_piso': 50,
      'bastidor': 'ptr-2x2-c14',
      'relleno': 'mixto',
      'barrote': 'tubular-1x1-c18',
      'separacion_max': 110,
      'lamina': 'lamina-c18',
      'alto_zoclo': 900,
      'travesano': 'ptr-2x2-c14',
      'paso_punteo': 150,
      'bisagra': 'bisagra-tejuelo',
      'pasador': 'pasador-portacandado',
      'picaporte': 'picaporte-piso',
    };
    const libre = {
      'ancho': 7500,
      'alto': 900,
      'piezas': [
        {
          'grupo': 'pasamanos',
          'articulo': 'ptr-2x2-c14',
          'largo': 7500,
          'cantidad': 2,
          'corte': 'recto',
        },
        {
          'grupo': 'postes',
          'articulo': 'ptr-2x2-c14',
          'largo': 900,
          'cantidad': 6,
          'corte': 'recto',
        },
        {
          'grupo': 'barrotes',
          'articulo': 'tubular-1x1-c18',
          'largo': 798.4,
          'cantidad': 40,
          'corte': 'recto',
        },
      ],
      'paneles': <Object?>[],
      'herrajes': <Object?>[],
      'uniones': 92,
    };
    final casos = <String, (String, Map<String, Object?>, bool)>{
      'reja': ('reja_ventana', reja, false),
      'portón de dos hojas con motor': ('porton_abatible', porton, true),
      'trabajo libre': ('libre', libre, false),
    };

    for (final c in casos.entries) {
      test('${c.key}: total mayor que cero con las cuatro recetas', () async {
        await cargador().cargarSiHaceFalta();
        final recetas = RepositorioRecetas(db);
        final ajustes = RepositorioAjustes(db);
        final catalogo = await RepositorioCatalogo(db)
            .catalogoDelMotor(await ajustes.constantes());
        final (plantilla, params, motor) = c.value;
        final datos = {
          ...await RepositorioCampos(db).valoresIniciales(),
          if (motor) 'lleva_motor': true,
        };
        final asignada = (await recetas.paraPlantilla(plantilla))!;
        final todas = [
          asignada,
          for (final r in await recetas.listar())
            if (r.receta.clave != asignada.receta.clave) r,
        ];
        expect(todas.length, 4);
        for (final r in todas) {
          final res = calcularPresupuesto(
            EntradaPresupuesto(
              plantilla: plantilla,
              parametros: Map.of(params),
              datosTrabajo: datos,
              catalogo: catalogo,
              parametrosUsuario: await RepositorioTarifas(db).valores(),
              receta: r.receta,
              ajustes: const Ajustes(),
            ),
          );
          expect(
            res.hayErrores,
            false,
            reason: '${r.receta.clave} ${res.problemas}',
          );
          expect(res.evaluacion!.total, greaterThan(0), reason: r.receta.clave);
        }
      });
    }
  });
}
