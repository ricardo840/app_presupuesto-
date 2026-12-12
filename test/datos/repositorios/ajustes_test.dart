import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/motor/catalogo/calibres.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';

import '../soporte_base.dart';

Matcher _errorDatos(String codigo, {String? detalle}) => throwsA(
  isA<ErrorDatos>()
      .having((e) => e.codigo, 'codigo', codigo)
      .having((e) => e.detalle, 'detalle', detalle ?? anything),
);

void main() {
  late BaseDatos db;
  late RepositorioAjustes repo;

  setUp(() {
    db = abrirEnMemoria();
    repo = RepositorioAjustes(db);
  });
  tearDown(() => db.close());

  group('valores sueltos', () {
    test('guardar, leer, reemplazar y quitar', () async {
      expect(await repo.leer('tema'), isNull);
      await repo.guardar('tema', 'oscuro');
      expect(await repo.leer('tema'), 'oscuro');
      await repo.guardar('tema', {
        'modo': 'claro',
        'tamanos': [1, 2.5],
      });
      expect(await repo.leer('tema'), {
        'modo': 'claro',
        'tamanos': [1, 2.5],
      });
      await repo.quitar('tema');
      expect(await repo.leer('tema'), isNull);
      await repo.quitar('tema');
    });

    test('observar emite al cambiar', () async {
      final eventos = <Object?>[];
      final sub = repo.observar('tema').listen(eventos.add);
      await pumpEventQueue();
      await repo.guardar('tema', 'oscuro');
      await pumpEventQueue();
      await repo.quitar('tema');
      await pumpEventQueue();
      await sub.cancel();
      expect(eventos, [null, 'oscuro', null]);
    });

    test('las claves de ajuste son las de la especificación', () {
      expect(
        {
          ClaveAjuste.constantes,
          ClaveAjuste.calibres,
          ClaveAjuste.negocio,
          ClaveAjuste.condiciones,
          ClaveAjuste.unidades,
          ClaveAjuste.tema,
          ClaveAjuste.modelosIa,
          ClaveAjuste.folios,
        },
        {
          'constantes',
          'calibres',
          'negocio',
          'condiciones',
          'unidades',
          'tema',
          'modelos_ia',
          'folios',
        },
      );
    });
  });

  group('constantes', () {
    test('sin nada guardado son las de fábrica', () async {
      expect(await repo.constantes(), const Constantes());
    });

    test('ida y vuelta', () async {
      const c = Constantes(
        densidadKgM3: 7900,
        kerfMm: 2.5,
        desperdicioLamina: 0.2,
      );
      await repo.guardarConstantes(c);
      expect(await repo.constantes(), c);
      expect(
        await repo.leer(ClaveAjuste.constantes),
        isA<Map<String, Object?>>(),
      );
    });

    test('una constante fuera de rango da constante_invalida', () async {
      for (final (c, clave) in [
        (const Constantes(densidadKgM3: 500), 'densidad_kg_m3'),
        (const Constantes(kerfMm: -1), 'kerf_mm'),
        (const Constantes(kerfMm: 51), 'kerf_mm'),
        (const Constantes(desperdicioLamina: 1.5), 'desperdicio_lamina'),
        (const Constantes(desperdicioLamina: double.nan), 'desperdicio_lamina'),
      ]) {
        await expectLater(
          repo.guardarConstantes(c),
          _errorDatos('constante_invalida', detalle: clave),
        );
      }
      expect(await repo.leer(ClaveAjuste.constantes), isNull);
    });

    test('los límites sí se aceptan', () async {
      await repo.guardarConstantes(
        const Constantes(densidadKgM3: 1000, kerfMm: 0, desperdicioLamina: 1),
      );
      expect((await repo.constantes()).kerfMm, 0);
    });

    test('lo dañado en la base da error con código', () async {
      await repo.guardar(ClaveAjuste.constantes, 'texto');
      await expectLater(repo.constantes(), _errorDatos('documento_invalido'));
      await repo.guardar(ClaveAjuste.constantes, {'kerf_mm': 'mucho'});
      await expectLater(repo.constantes(), _errorDatos('documento_invalido'));
      await repo.guardar(ClaveAjuste.constantes, {'kerf_mm': 900});
      await expectLater(
        repo.constantes(),
        _errorDatos('constante_invalida', detalle: 'kerf_mm'),
      );
    });
  });

  group('calibres', () {
    test('por defecto, la tabla del motor', () async {
      expect(await repo.calibres(), calibresMm);
    });

    test('ida y vuelta con claves enteras', () async {
      await repo.guardarCalibres({14: 1.9, 16: 1.5, 8: 4});
      expect(await repo.calibres(), {14: 1.9, 16: 1.5, 8: 4.0});
    });

    test('espesores inválidos o tabla vacía se rechazan', () async {
      await expectLater(
        repo.guardarCalibres({14: 0}),
        _errorDatos('valor_invalido', detalle: '14'),
      );
      await expectLater(
        repo.guardarCalibres({16: -1}),
        _errorDatos('valor_invalido', detalle: '16'),
      );
      await expectLater(
        repo.guardarCalibres({18: double.nan}),
        _errorDatos('valor_invalido'),
      );
      await expectLater(
        repo.guardarCalibres({}),
        _errorDatos('valor_invalido'),
      );
      expect(await repo.leer(ClaveAjuste.calibres), isNull);
    });

    test('lo dañado en la base da error con código', () async {
      for (final malo in <Object?>[
        'x',
        [1],
        {'catorce': 1.9},
        {'14': 'ancho'},
        {'14': -2},
        <String, Object?>{},
      ]) {
        await repo.guardar(ClaveAjuste.calibres, malo);
        await expectLater(repo.calibres(), _errorDatos('documento_invalido'));
      }
    });
  });
}
