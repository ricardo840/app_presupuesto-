import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/error_motor.dart';

import '../soporte_base.dart';
import 'soporte_configuracion.dart';

Matcher _errorMotor(String codigo) =>
    throwsA(isA<ErrorMotor>().having((e) => e.codigo, 'codigo', codigo));

Matcher _errorDatos(String codigo, {String? detalle}) => throwsA(
  isA<ErrorDatos>()
      .having((e) => e.codigo, 'codigo', codigo)
      .having((e) => e.detalle, 'detalle', detalle ?? anything),
);

void main() {
  late BaseDatos db;
  late RelojFijo reloj;
  late RepositorioCatalogo repo;

  setUp(() {
    db = abrirEnMemoria();
    reloj = RelojFijo();
    repo = RepositorioCatalogo(db, ahora: reloj.reloj);
  });
  tearDown(() => db.close());

  Future<void> insertarOpcionCon(
    Map<String, Object?> parametros, {
    required int proyectoId,
  }) => db
      .into(db.opciones)
      .insert(
        OpcionesCompanion.insert(
          proyectoId: proyectoId,
          nombre: 'Económica',
          plantilla: 'reja_ventana',
          parametrosJson: parametros,
          datosTrabajoJson: const <String, Object?>{},
          ajustesJson: const <String, Object?>{},
          recetaClave: 'por_kilo',
          recetaVersion: 1,
          actualizadoEn: instanteBase,
        ),
      );

  group('crear y leer', () {
    test('crear escribe la primera fila del historial', () async {
      final id = await repo.crear(perfilTubular);
      final h = await repo.historial(id);
      expect(h, [
        PrecioHistorico(precioCentavos: 45000, fecha: reloj.instante),
      ]);
    });

    test('una clave repetida da clave_repetida', () async {
      await repo.crear(perfilTubular);
      await expectLater(
        repo.crear(perfilTubular),
        _errorDatos('clave_repetida', detalle: 'ptr-2x2-c14'),
      );
      expect(await repo.listar(), hasLength(1));
    });

    test('la fecha del precio sale del reloj', () async {
      reloj.adelantar(const Duration(days: 3));
      await repo.crear(perfilTubular, proveedor: 'Aceros', notas: 'n');
      final g = (await repo.porClave('ptr-2x2-c14'))!;
      expect(g.precioActualizadoEn, reloj.instante);
      expect(g.proveedor, 'Aceros');
      expect(g.notas, 'n');
      expect(g.esEjemplo, false);
      expect(g.activo, true);
    });

    test('ida y vuelta de cada tipo y familia', () async {
      for (final a in articulosDeTodasLasFamilias) {
        final id = await repo.crear(a, esEjemplo: true);
        final g = (await repo.porClave(a.clave))!;
        expect(g.id, id, reason: a.clave);
        expect(g.articulo, a, reason: a.clave);
        expect(g.esEjemplo, true);
      }
      expect(
        await repo.listar(),
        hasLength(articulosDeTodasLasFamilias.length),
      );
    });

    test('0.1 + 0.2 pesos no pierden centavos', () async {
      const a = Articulo(
        clave: 'tornillo',
        nombre: 'Tornillo',
        tipo: TipoArticulo.herraje,
        unidadCompra: UnidadCompra.pieza,
        precio: 0.1 + 0.2,
      );
      final id = await repo.crear(a);
      final fila = await (db.select(
        db.articulos,
      )..where((t) => t.id.equals(id))).getSingle();
      expect(fila.precioCentavos, 30);
      expect((await repo.porClave('tornillo'))!.articulo.precio, 0.3);
    });

    test('un artículo mal formado no se guarda', () async {
      Articulo con({double precio = 1, Map<String, double>? geometria}) =>
          Articulo(
            clave: 'raro',
            nombre: 'Raro',
            tipo: TipoArticulo.perfil,
            familia: Familia.cuadrado,
            geometria: geometria ?? const {'a': 10},
            unidadCompra: UnidadCompra.tramo,
            precio: precio,
          );
      await expectLater(
        repo.crear(con(precio: -1)),
        _errorMotor('articulo_invalido'),
      );
      await expectLater(
        repo.crear(con(precio: double.nan)),
        _errorMotor('articulo_invalido'),
      );
      await expectLater(
        repo.crear(con(precio: double.infinity)),
        _errorMotor('articulo_invalido'),
      );
      await expectLater(
        repo.crear(con(geometria: const {})),
        _errorMotor('articulo_invalido'),
      );
      expect(await repo.listar(), isEmpty);
    });

    test('lo que no existe da no_encontrado', () async {
      await expectLater(repo.historial(9), _errorDatos('no_encontrado'));
      await expectLater(repo.cambiarPrecio(9, 1), _errorDatos('no_encontrado'));
      await expectLater(repo.borrar(9), _errorDatos('no_encontrado'));
      await expectLater(
        repo.activar(9, activo: false),
        _errorDatos('no_encontrado'),
      );
      await expectLater(
        repo.editar(9, perfilTubular),
        _errorDatos('no_encontrado'),
      );
      expect(await repo.porClave('no-existe'), isNull);
    });
  });

  group('precio e historial', () {
    test('cambiar el precio agrega una fila y renueva la fecha', () async {
      final id = await repo.crear(perfilTubular);
      reloj.adelantar();
      await repo.cambiarPrecio(id, 48000);
      final h = await repo.historial(id);
      expect(h.map((p) => p.precioCentavos), [48000, 45000]);
      expect(h.first.fecha, reloj.instante);
      final g = (await repo.porClave('ptr-2x2-c14'))!;
      expect(g.articulo.precio, 480);
      expect(g.precioActualizadoEn, reloj.instante);
    });

    test('el mismo precio no agrega fila pero sí renueva la fecha', () async {
      final id = await repo.crear(perfilTubular);
      reloj.adelantar();
      await repo.cambiarPrecio(id, 45000);
      expect(await repo.historial(id), hasLength(1));
      expect(
        (await repo.porClave('ptr-2x2-c14'))!.precioActualizadoEn,
        reloj.instante,
      );
    });

    test('el historial va del más nuevo al más viejo', () async {
      final id = await repo.crear(perfilTubular);
      for (final c in [46000, 47000, 48000]) {
        reloj.adelantar();
        await repo.cambiarPrecio(id, c);
      }
      expect((await repo.historial(id)).map((p) => p.precioCentavos), [
        48000,
        47000,
        46000,
        45000,
      ]);
    });

    test('un precio negativo se rechaza y no escribe nada', () async {
      final id = await repo.crear(perfilTubular);
      await expectLater(
        repo.cambiarPrecio(id, -1),
        _errorMotor('articulo_invalido'),
      );
      expect(await repo.historial(id), hasLength(1));
    });
  });

  group('editar', () {
    test(
      'cambia los datos, quita es_ejemplo y anota el precio nuevo',
      () async {
        final id = await repo.crear(perfilTubular, esEjemplo: true);
        reloj.adelantar();
        const nuevo = Articulo(
          clave: 'ptr-2x2-c14',
          nombre: 'PTR dos por dos',
          tipo: TipoArticulo.perfil,
          familia: Familia.tubular,
          geometria: {'a': 50.8, 'b': 50.8, 'e': 1.905},
          unidadCompra: UnidadCompra.tramo,
          largoTramoMm: 6100,
          precio: 470,
        );
        await repo.editar(id, nuevo, proveedor: 'Otro', notas: 'x');
        final g = (await repo.porClave('ptr-2x2-c14'))!;
        expect(g.articulo, nuevo);
        expect(g.proveedor, 'Otro');
        expect(g.esEjemplo, false);
        expect(g.precioActualizadoEn, reloj.instante);
        expect((await repo.historial(id)).map((p) => p.precioCentavos), [
          47000,
          45000,
        ]);
      },
    );

    test('con el mismo precio no toca el historial ni la fecha', () async {
      final id = await repo.crear(perfilTubular, esEjemplo: true);
      final antes = reloj.instante;
      reloj.adelantar();
      await repo.editar(id, perfilTubular, notas: 'solo una nota');
      expect(await repo.historial(id), hasLength(1));
      final g = (await repo.porClave('ptr-2x2-c14'))!;
      expect(g.precioActualizadoEn, antes);
      expect(g.notas, 'solo una nota');
      expect(g.esEjemplo, false);
    });

    test('cambiar la clave da clave_inmutable', () async {
      final id = await repo.crear(perfilTubular);
      final otra = Articulo.fromJson({
        ...perfilTubular.toJson(),
        'clave': 'otra-clave',
      });
      await expectLater(repo.editar(id, otra), _errorDatos('clave_inmutable'));
      expect(await repo.porClave('otra-clave'), isNull);
    });

    test('cambiar el precio también quita es_ejemplo', () async {
      final id = await repo.crear(perfilTubular, esEjemplo: true);
      await repo.cambiarPrecio(id, 1);
      expect((await repo.porClave('ptr-2x2-c14'))!.esEjemplo, false);
    });
  });

  group('borrar y desactivar', () {
    test('un artículo sin uso se borra con su historial', () async {
      final id = await repo.crear(perfilTubular);
      await repo.cambiarPrecio(id, 50000);
      expect(await repo.borrar(id), true);
      expect(await repo.porClave('ptr-2x2-c14'), isNull);
      expect(await db.select(db.historialPrecios).get(), isEmpty);
    });

    test(
      'usado en una opción solo se desactiva (en cualquier nivel)',
      () async {
        final id = await repo.crear(perfilTubular);
        final p = await insertarProyecto(db);
        await insertarOpcionCon({
          'anchos': [
            1,
            {'marco': 'ptr-2x2-c14'},
          ],
        }, proyectoId: p);
        expect(await repo.borrar(id), false);
        final g = (await repo.porClave('ptr-2x2-c14'))!;
        expect(g.activo, false);
      },
    );

    test('un texto que solo contiene la clave no cuenta como uso', () async {
      final id = await repo.crear(perfilTubular);
      final p = await insertarProyecto(db);
      await insertarOpcionCon({
        'nota': 'usar ptr-2x2-c14 después',
        'ptr-2x2-c14': 3,
      }, proyectoId: p);
      expect(await repo.borrar(id), true);
    });

    test('usado en un caso de calibración solo se desactiva', () async {
      final id = await repo.crear(perfilTubular);
      await db
          .into(db.casosCalibracion)
          .insert(
            CasosCalibracionCompanion.insert(
              nombre: 'Reja de la tía',
              plantilla: 'reja_ventana',
              parametrosJson: const {'marco': 'ptr-2x2-c14'},
              datosTrabajoJson: const <String, Object?>{},
              precioCobradoCentavos: 100000,
              fecha: instanteBase,
            ),
          );
      expect(await repo.borrar(id), false);
      expect((await repo.porClave('ptr-2x2-c14'))!.activo, false);
    });

    group('en fórmulas', () {
      late RepositorioRecetas recetas;
      setUp(() => recetas = RepositorioRecetas(db, ahora: reloj.reloj));

      test('art_kg("clave") en la receta vigente lo desactiva', () async {
        final id = await repo.crear(perfilTubular);
        await recetas.guardar(
          receta(
            'r',
            conceptos: [concepto('material', '2 * art_kg("ptr-2x2-c14") + 1')],
          ),
        );
        expect(await repo.borrar(id), false);
      });

      test('también la condición y las llamadas anidadas', () async {
        final id = await repo.crear(perfilTubular);
        await recetas.guardar(
          receta(
            'r',
            conceptos: [
              concepto(
                'material',
                '100',
                condicion:
                    'si(art_precio("ptr-2x2-c14") > 0, verdadero, falso)',
              ),
            ],
          ),
        );
        expect(await repo.borrar(id), false);
      });

      test('una receta archivada no cuenta', () async {
        final id = await repo.crear(perfilTubular);
        await recetas.guardar(
          receta(
            'r',
            conceptos: [concepto('material', 'art_kg("ptr-2x2-c14")')],
          ),
        );
        await recetas.archivar('r', archivada: true);
        expect(await repo.borrar(id), true);
      });

      test('solo cuenta la versión vigente, no las viejas', () async {
        final id = await repo.crear(perfilTubular);
        await recetas.guardar(
          receta(
            'r',
            conceptos: [concepto('material', 'art_kg("ptr-2x2-c14")')],
          ),
        );
        await recetas.guardar(
          receta('r', conceptos: [concepto('material', '5')]),
        );
        expect(await repo.borrar(id), true);
      });

      test('el nombre de un artículo igual a una variable no cuenta', () async {
        const a = Articulo(
          clave: 'cortes',
          nombre: 'Algo',
          tipo: TipoArticulo.herraje,
          unidadCompra: UnidadCompra.pieza,
          precio: 1,
        );
        final id = await repo.crear(a);
        await recetas.guardar(
          receta('r', conceptos: [concepto('material', 'cortes * 2')]),
        );
        expect(await repo.borrar(id), true);
      });
    });

    test('activar y desactivar a mano', () async {
      final id = await repo.crear(perfilTubular);
      await repo.activar(id, activo: false);
      expect(await repo.listar(), isEmpty);
      expect(await repo.listar(incluirInactivos: true), hasLength(1));
      await repo.activar(id, activo: true);
      expect(await repo.listar(), hasLength(1));
    });
  });

  group('listas y catálogo del motor', () {
    test('van por tipo y luego por nombre', () async {
      for (final a in [
        consumiblePintura,
        herrajeBisagra,
        laminaLisa,
        perfilTubular,
        articulosDeTodasLasFamilias[4], // cuadrado, nombre "Cuadrado 1/2"
      ]) {
        await repo.crear(a);
      }
      expect((await repo.listar()).map((g) => g.articulo.clave), [
        'cuadrado-1-2',
        'ptr-2x2-c14',
        'lamina-c14',
        'bisagra-3',
        'pintura-negra',
      ]);
    });

    test('el catálogo del motor incluye los desactivados', () async {
      final id = await repo.crear(perfilTubular);
      await repo.crear(herrajeBisagra);
      await repo.activar(id, activo: false);
      const constantes = Constantes(kerfMm: 2);
      final c = await repo.catalogoDelMotor(constantes);
      expect(c.contiene('ptr-2x2-c14'), true);
      expect(c.contiene('bisagra-3'), true);
      expect(c.constantes, constantes);
      expect(await repo.listar(), hasLength(1));
    });

    test('observar emite al cambiar y entrega modelos del dominio', () async {
      final eventos = <List<ArticuloGuardado>>[];
      final sub = repo.observar().listen(eventos.add);
      await pumpEventQueue();
      expect(eventos.map((e) => e.length), [0]);
      final id = await repo.crear(perfilTubular);
      await pumpEventQueue();
      await repo.activar(id, activo: false);
      await pumpEventQueue();
      await sub.cancel();
      expect(eventos.map((e) => e.length), [0, 1, 0]);
      expect(eventos[1].single.articulo, perfilTubular);
    });

    test('observar con inactivos los incluye', () async {
      final id = await repo.crear(perfilTubular);
      await repo.activar(id, activo: false);
      final lista = await repo.observar(incluirInactivos: true).first;
      expect(lista.single.activo, false);
    });
  });

  group('filas dañadas escritas directo', () {
    Future<void> insertar({
      String clave = 'malo',
      String tipo = 'perfil',
      String? familia = 'cuadrado',
      Object? geometria = const {'a': 10},
      String unidad = 'tramo',
      double? ancho,
      double? largo,
      int precio = 100,
    }) => db
        .into(db.articulos)
        .insert(
          ArticulosCompanion.insert(
            clave: clave,
            nombre: 'Malo',
            tipo: tipo,
            familia: Value(familia),
            geometriaJson: geometria,
            unidadCompra: unidad,
            hojaAnchoMm: Value(ancho),
            hojaLargoMm: Value(largo),
            precioCentavos: precio,
            precioActualizadoEn: instanteBase,
          ),
        );

    test('tipo desconocido', () async {
      await insertar(tipo: 'mueble');
      await expectLater(repo.listar(), _errorMotor('articulo_invalido'));
    });

    test('unidad que no va con el tipo', () async {
      await insertar(unidad: 'litro');
      await expectLater(
        repo.porClave('malo'),
        _errorMotor('articulo_invalido'),
      );
    });

    test('familia que no corresponde al tipo', () async {
      await insertar(tipo: 'herraje', unidad: 'pieza');
      await expectLater(repo.listar(), _errorMotor('articulo_invalido'));
    });

    test('geometría que no es un objeto', () async {
      await insertar(geometria: 'abc');
      await expectLater(repo.listar(), _errorMotor('articulo_invalido'));
    });

    test('geometría con una medida que no es número', () async {
      await insertar(geometria: {'a': 'ancho'});
      await expectLater(repo.listar(), _errorMotor('articulo_invalido'));
    });

    test('lámina sin hoja', () async {
      await insertar(
        tipo: 'lamina',
        familia: 'lamina',
        geometria: {'e': 2},
        unidad: 'hoja',
      );
      await expectLater(repo.listar(), _errorMotor('articulo_invalido'));
    });

    test('lámina con la hoja a medias', () async {
      await insertar(
        tipo: 'lamina',
        familia: 'lamina',
        geometria: {'e': 2},
        unidad: 'hoja',
        ancho: 1000,
      );
      await expectLater(repo.listar(), _errorMotor('articulo_invalido'));
    });

    test('el catálogo del motor también falla con código', () async {
      await insertar(tipo: 'mueble');
      await expectLater(
        repo.catalogoDelMotor(const Constantes()),
        _errorMotor('articulo_invalido'),
      );
    });

    test('la misma fila bien formada sí se lee', () async {
      await insertar();
      expect((await repo.listar()).single.articulo.clave, 'malo');
    });
  });
}
