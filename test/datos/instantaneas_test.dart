import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/modelos/instantanea.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/presupuestos.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/presupuesto.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../soporte/fixtures.dart';
import 'repositorios/soporte_configuracion.dart';
import 'soporte_base.dart';

const _recetas = ['despiece', 'por_m2', 'por_kilo', 'material_por_factor'];

Matcher _error(String codigo) =>
    throwsA(isA<ErrorDatos>().having((e) => e.codigo, 'codigo', codigo));

List<Map<String, Object?>> _lista(Object? v) =>
    (v! as List<Object?>).cast<Map<String, Object?>>();

void main() {
  late BaseDatos db;
  late RelojFijo reloj;
  late RepositorioProyectos repo;
  late ServicioPresupuestos servicio;
  late RepositorioCatalogo catalogoRepo;
  late RepositorioTarifas tarifas;
  late RepositorioCampos campos;
  late RepositorioRecetas recetas;
  late RepositorioAjustes ajustes;

  setUp(() async {
    db = abrirEnMemoria();
    reloj = RelojFijo();
    repo = RepositorioProyectos(db, ahora: reloj.reloj);
    servicio = ServicioPresupuestos(db, ahora: reloj.reloj);
    catalogoRepo = RepositorioCatalogo(db, ahora: reloj.reloj);
    tarifas = RepositorioTarifas(db);
    campos = RepositorioCampos(db);
    recetas = RepositorioRecetas(db, ahora: reloj.reloj);
    ajustes = RepositorioAjustes(db);

    final catalogoJson = cargarEntrada('catalogo');
    await ajustes.guardarConstantes(
      Constantes.fromJson(
        (catalogoJson['constantes']! as Map).cast<String, Object?>(),
      ),
    );
    for (final a in _lista(catalogoJson['articulos'])) {
      await catalogoRepo.crear(Articulo.fromJson(a), esEjemplo: true);
    }
    final params = cargarEntrada('parametros');
    for (final e in (params['parametros']! as Map<String, Object?>).entries) {
      final p = e.value! as Map<String, Object?>;
      await tarifas.crear(
        clave: e.key,
        nombre: e.key,
        tipo: TipoTarifa.values.byName(p['tipo']! as String),
        valor: p['valor']!,
        unidad: p['unidad']! as String,
        descripcion: p['descripcion']! as String,
      );
    }
    for (final e
        in (params['campos_trabajo']! as Map<String, Object?>).entries) {
      final c = e.value! as Map<String, Object?>;
      await campos.crear(
        clave: e.key,
        nombre: c['nombre']! as String,
        tipo: TipoCampo.values.byName(c['tipo']! as String),
        defecto: c['defecto'],
      );
    }
    for (final r in _lista(cargarEntrada('recetas')['recetas'])) {
      await recetas.guardar(Receta.fromJson(r), esEjemplo: true);
    }
  });
  tearDown(() => db.close());

  DatosOpcion datosDeDorado(
    String dorado, {
    String receta = 'despiece',
    String? nombre,
  }) {
    final e = cargarDorado(dorado)['entrada']! as Map<String, Object?>;
    return DatosOpcion(
      nombre: nombre ?? 'Opción $receta',
      plantilla: e['plantilla']! as String,
      parametros: (e['parametros']! as Map).cast<String, Object?>(),
      datosTrabajo: (e['datos_trabajo']! as Map).cast<String, Object?>(),
      ajustes: const Ajustes(),
      recetaClave: receta,
      recetaVersion: 1,
    );
  }

  DatosOpcion malos({String nombre = 'Con errores'}) => DatosOpcion(
    nombre: nombre,
    plantilla: 'porton_abatible',
    parametros: const {'ancho': -5},
    datosTrabajo: const {},
    ajustes: const Ajustes(),
    recetaClave: 'por_kilo',
    recetaVersion: 1,
  );

  Future<Proyecto> nuevo(
    DatosOpcion d, {
    TipoRegistro tipo = TipoRegistro.trabajo,
  }) => repo.crear(titulo: 'Trabajo', tipo: tipo, opcion: d);

  /// Proyecto con opciones buenas, ya enviado.
  Future<(Proyecto, List<Opcion>)> enviado({
    List<String> recetasDeOpciones = const ['despiece', 'por_kilo'],
  }) async {
    final p = await nuevo(
      datosDeDorado('reja_1200x1000', receta: recetasDeOpciones.first),
    );
    for (final r in recetasDeOpciones.skip(1)) {
      await repo.agregarOpcion(
        p.id,
        datosDeDorado('porton_3000x2200', receta: r),
      );
    }
    await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
    return (p, await repo.opciones(p.id));
  }

  /// Cada fila de opciones como texto: la igualdad de Drift compara mapas por
  /// identidad.
  Future<List<String>> filasTexto() async => [
    for (final f in await (db.select(
      db.opciones,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get())
      jsonEncode(f.toJson()),
  ];

  String texto(PresupuestoDeOpcion p) => jsonEncode({
    'resultado': p.resultado.toJson(),
    'presentacion': p.presentacion?.toJson(),
    'congelado': p.congeladoEn?.toIso8601String(),
  });

  group('Instantanea', () {
    test('ida y vuelta por texto y forma de §4', () async {
      final (_, ops) = await enviado();
      final json = ops.first.instantanea!;
      expect(json.keys, [
        'version',
        'congelada_en',
        'entrada',
        'resultado',
        'presentacion',
      ]);
      expect(json['version'], 1);
      expect(
        (json['entrada']! as Map).keys,
        containsAll([
          'plantilla',
          'parametros',
          'datos_trabajo',
          'ajustes',
          'receta',
          'parametros_usuario',
          'catalogo',
        ]),
      );
      final i = Instantanea.fromJson(json);
      final otra = Instantanea.fromJson(
        jsonDecode(jsonEncode(i.toJson())) as Map<String, Object?>,
      );
      expect(otra, i);
      expect(otra.hashCode, i.hashCode);
      expect(i.congeladaEn, reloj.instante);
    });

    test('versión mayor: documento_mas_nuevo', () async {
      final (_, ops) = await enviado();
      final json = {...ops.first.instantanea!, 'version': 2};
      expect(() => Instantanea.fromJson(json), _error('documento_mas_nuevo'));
    });

    test('documentos dañados dan instantanea_invalida', () async {
      final (_, ops) = await enviado();
      final base =
          jsonDecode(jsonEncode(ops.first.instantanea)) as Map<String, Object?>;
      void falla(Map<String, Object?> cambios, [String? detalle]) {
        expect(
          () => Instantanea.fromJson({...base, ...cambios}),
          throwsA(
            isA<ErrorDatos>()
                .having((e) => e.codigo, 'codigo', 'instantanea_invalida')
                .having(
                  (e) => e.detalle,
                  'detalle',
                  detalle == null ? isNotNull : contains(detalle),
                ),
          ),
        );
      }

      falla({'entrada': null}, 'entrada');
      falla({'entrada': 'x'}, 'entrada');
      falla({'resultado': 7}, 'resultado');
      falla({'congelada_en': 'ayer'}, 'congelada_en');
      falla({'version': 'uno'}, 'version');
      falla({
        'presentacion': {'modo': 'raro'},
      }, 'presentacion_invalida');
      final entrada = (base['entrada']! as Map).cast<String, Object?>();
      falla({
        'entrada': {...entrada, 'plantilla': 3},
      }, 'plantilla');
      falla({
        'entrada': {
          ...entrada,
          'catalogo': {
            'constantes': <String, Object?>{},
            'articulos': [
              {'clave': 5},
            ],
          },
        },
      });
    });

    test('opción congelada con instantánea dañada: error con código', () async {
      final (_, ops) = await enviado();
      final mala = ops.first.copyWith(
        instantanea: {...ops.first.instantanea!, 'version': 9},
      );
      await expectLater(servicio.deOpcion(mala), _error('documento_mas_nuevo'));
      final rota = ops.first.copyWith(
        instantanea: {
          ...ops.first.instantanea!,
          'resultado': <String, Object?>{'problemas': 3},
        },
      );
      await expectLater(
        servicio.deOpcion(rota),
        _error('instantanea_invalida'),
      );
    });
  });

  group('(a) lo enviado no cambia', () {
    test('precios, constantes, tarifas, campos, recetas y artículos', () async {
      final (_, ops) = await enviado(
        recetasDeOpciones: ['despiece', 'por_m2', 'por_kilo'],
      );
      final antes = [for (final o in ops) texto(await servicio.deOpcion(o))];
      expect(antes.every((t) => t.contains('total_centavos')), isTrue);

      reloj.adelantar();
      for (final a in await catalogoRepo.listar(incluirInactivos: true)) {
        await catalogoRepo.cambiarPrecio(
          a.id,
          (a.articulo.precio * 100).round() * 2 + 100,
        );
      }
      await ajustes.guardarConstantes(
        const Constantes(densidadKgM3: 8000, kerfMm: 6, desperdicioLamina: 0.3),
      );
      for (final t in await tarifas.listar()) {
        if (t.tipo == TipoTarifa.numero) {
          await tarifas.editar(t.id, valor: (t.valor as double) * 3 + 1);
        }
      }
      final nuevoCampo = await campos.crear(
        clave: 'campo_nuevo',
        nombre: 'Nuevo',
        tipo: TipoCampo.numero,
        defecto: 5.0,
      );
      await campos.borrar(nuevoCampo);
      await campos.crear(
        clave: 'otro_campo',
        nombre: 'Otro',
        tipo: TipoCampo.numero,
        defecto: 9.0,
      );
      for (final clave in _recetas) {
        final json = (await recetas.vigente(clave))!.receta.toJson();
        final conceptos = _lista(json['conceptos']);
        conceptos.first['nombre'] = 'Cambiado';
        await recetas.guardar(
          Receta.fromJson({...json, 'conceptos': conceptos}),
        );
        expect((await recetas.vigente(clave))!.receta.version, 2);
        await recetas.archivar(clave, archivada: true);
      }
      for (final a in await catalogoRepo.listar()) {
        await catalogoRepo.activar(a.id, activo: false);
      }

      final despues = [
        for (final o in await repo.opciones(ops.first.proyectoId))
          texto(await servicio.deOpcion(o)),
      ];
      expect(despues, antes);
    });

    test('un borrador sí cambia su total al cambiar un precio', () async {
      final p = await nuevo(datosDeDorado('reja_1200x1000'));
      await servicio.refrescarTotales(p.id);
      final antes = (await repo.opciones(p.id)).single.datos.totalCentavos;
      expect(antes, isNotNull);
      final a = (await catalogoRepo.porClave('cuadrado-1-2'))!;
      await catalogoRepo.cambiarPrecio(a.id, 1000000);
      await servicio.refrescarTotales(p.id);
      final despues = (await repo.opciones(p.id)).single.datos.totalCentavos;
      expect(despues, greaterThan(antes!));
      final vivo = await servicio.deOpcion((await repo.opciones(p.id)).single);
      expect(vivo.congelado, isFalse);
      expect(vivo.presentacion!.total, despues);
    });

    test('una opción congelada no se edita ni se borra', () async {
      final (p, ops) = await enviado();
      await expectLater(
        repo.guardarOpcion(ops.first.id, ops.first.datos.copyWith(nombre: 'X')),
        _error('opcion_congelada'),
      );
      await expectLater(
        repo.borrarOpcion(ops.first.id),
        _error('opcion_congelada'),
      );
      await servicio.refrescarTotales(p.id);
      expect(await repo.opciones(p.id), ops);
    });
  });

  group('(b) la instantánea se reproduce', () {
    for (final dorado in nombresTrabajosDorados()) {
      for (final receta in _recetas) {
        test('$dorado con $receta', () async {
          final p = await nuevo(datosDeDorado(dorado, receta: receta));
          await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
          final o = (await repo.opciones(p.id)).single;
          expect(o.congelada, isTrue);
          final i = Instantanea.fromJson(o.instantanea!);
          final r = calcularPresupuesto(i.entrada);
          expect(r.hayErrores, isFalse, reason: '${r.problemas}');
          expect(r, i.resultado);
          expect(i.presentacion!.total, r.evaluacion!.total);
          expect(o.datos.totalCentavos, r.evaluacion!.total);
          // También después de pasar por texto.
          final leida = Instantanea.fromJson(
            jsonDecode(jsonEncode(o.instantanea)) as Map<String, Object?>,
          );
          expect(calcularPresupuesto(leida.entrada), leida.resultado);

          // Solo trae los artículos necesarios.
          final nombrados = <String>{};
          void textos(Object? v) {
            if (v is String) nombrados.add(v);
            if (v is Map) {
              for (final x in v.values) {
                textos(x);
              }
            }
            if (v is List) {
              for (final x in v) {
                textos(x);
              }
            }
          }

          textos(i.entrada.parametros);
          final recetaTexto = jsonEncode(i.entrada.receta.toJson());
          final cat = i.entrada.catalogo;
          for (final a in cat.articulos) {
            final sin = i.entrada.copyWith(
              catalogo: Catalogo([
                for (final x in cat.articulos)
                  if (x.clave != a.clave) x,
              ], constantes: cat.constantes),
            );
            final cambia = calcularPresupuesto(sin) != i.resultado;
            final nombrado =
                nombrados.contains(a.clave) ||
                recetaTexto.contains('\\"${a.clave}\\"');
            expect(
              cambia || nombrado,
              isTrue,
              reason: '${a.clave} sobra en la instantánea',
            );
          }
          final completo = await catalogoRepo.listar(incluirInactivos: true);
          expect(cat.articulos.length, lessThan(completo.length));
          // Orden del catálogo, sin repetir.
          final claves = [for (final a in cat.articulos) a.clave];
          expect(claves.toSet().length, claves.length);
          final ordenCompleto = [for (final g in completo) g.articulo.clave];
          expect(claves, ordenCompleto.where(claves.contains).toList());
        });
      }
    }

    test('guarda la versión de receta usada, el total y el instante', () async {
      final p = await nuevo(
        datosDeDorado('reja_1200x1000', receta: 'por_kilo'),
      );
      final v1 = (await recetas.vigente('por_kilo'))!.receta.toJson();
      final cs = _lista(v1['conceptos']);
      cs.first['formula'] = 'kg_acero * precio_kg_trabajado * 2';
      await recetas.guardar(Receta.fromJson({...v1, 'conceptos': cs}));
      reloj.adelantar();
      await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
      final o = (await repo.opciones(p.id)).single;
      expect(o.datos.recetaVersion, 2);
      final i = Instantanea.fromJson(o.instantanea!);
      expect(i.entrada.receta.version, 2);
      expect(i.congeladaEn, reloj.instante);
      expect(o.actualizadoEn, reloj.instante);
      expect((await repo.porId(p.id))!.enviadoEn, reloj.instante);
      expect(o.datos.totalCentavos, i.resultado.evaluacion!.total);
    });

    test(
      'datos del trabajo: defectos vigentes y encima los de la opción',
      () async {
        final d = datosDeDorado('reja_1200x1000').copyWith(
          datosTrabajo: {'distancia_km': 12.0, 'campo_que_ya_no_existe': 3.0},
        );
        final p = await nuevo(d);
        await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
        final i = Instantanea.fromJson(
          (await repo.opciones(p.id)).single.instantanea!,
        );
        expect(i.entrada.datosTrabajo, {
          'con_instalacion': true,
          'distancia_km': 12.0,
          'lleva_motor': false,
        });
      },
    );
  });

  test(
    'un dato del trabajo o un ajuste que nombra un artículo también va en la '
    'instantánea',
    () async {
      // "Tipo de herraje" como dato del trabajo: la fórmula consulta su precio.
      await campos.crear(
        clave: 'herraje_extra',
        nombre: 'Herraje extra',
        tipo: TipoCampo.opcion,
        opciones: ['bisagra-tejuelo', 'picaporte-piso'],
        defecto: 'picaporte-piso',
      );
      await recetas.guardar(
        Receta(
          clave: 'con_herraje',
          nombre: 'Con herraje',
          conceptos: const [
            Concepto(
              clave: 'material',
              nombre: 'Material',
              categoria: 'material',
              formula: 'costo_material_compra + art_precio(herraje_extra)',
            ),
          ],
        ),
      );
      final d = datosDeDorado('reja_1200x1000', receta: 'con_herraje');
      final p = await nuevo(
        d.copyWith(
          datosTrabajo: {...d.datosTrabajo, 'herraje_extra': 'bisagra-tejuelo'},
        ),
      );
      await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
      final o = (await repo.opciones(p.id)).single;
      final i = Instantanea.fromJson(o.instantanea!);
      expect(i.entrada.catalogo.contiene('bisagra-tejuelo'), isTrue);
      expect(i.entrada.catalogo.contiene('picaporte-piso'), isFalse);
      expect(calcularPresupuesto(i.entrada), i.resultado);
      expect(o.datos.totalCentavos, 91500 + 8500);
    },
  );

  group('contexto de cálculo', () {
    test('calcula en memoria lo mismo que desde la base', () async {
      final contexto = await servicio.observarContexto().first;
      for (final receta in _recetas) {
        final d = datosDeDorado('porton_3000x2200', receta: receta);
        final enMemoria = contexto.calcular(d);
        final desdeBase = await servicio.calcular(d);
        expect(enMemoria.resultado, desdeBase.resultado, reason: receta);
        expect(enMemoria.presentacion, desdeBase.presentacion, reason: receta);
        expect(enMemoria.entrada, desdeBase.entrada, reason: receta);
      }
    });

    test('se renueva al cambiar un precio, una tarifa o una receta', () async {
      final d = datosDeDorado('reja_1200x1000');
      final totales = <int?>[];
      final sub = servicio.observarContexto().listen(
        (c) => totales.add(c.calcular(d).resultado.evaluacion?.total),
      );
      await pumpEventQueue();
      expect(totales, [280000]);

      final a = (await catalogoRepo.porClave('cuadrado-1-2'))!;
      await catalogoRepo.cambiarPrecio(a.id, 100000);
      await pumpEventQueue();
      expect(totales.last, greaterThan(280000));

      final antes = totales.last!;
      final t = (await tarifas.listar()).firstWhere(
        (t) => t.clave == 'tarifa_hora',
      );
      await tarifas.editar(t.id, valor: 600);
      await pumpEventQueue();
      expect(totales.last, greaterThan(antes));

      await sub.cancel();
      final cuantos = totales.length;
      await tarifas.editar(t.id, valor: 10);
      await pumpEventQueue();
      expect(totales, hasLength(cuantos));
    });

    test('una forma de cobrar que no existe es un problema', () async {
      final contexto = await servicio.observarContexto().first;
      final p = contexto.calcular(
        datosDeDorado('reja_1200x1000').copyWith(recetaClave: 'no_existe'),
      );
      expect(p.resultado.problemas.single.codigo, 'receta_desconocida');
      expect(p.entrada, isNull);
    });
  });

  group('transiciones con congelado', () {
    test('enviar con una buena y otra con errores congela las dos', () async {
      final p = await nuevo(datosDeDorado('reja_1200x1000'));
      await repo.agregarOpcion(p.id, malos());
      reloj.adelantar();
      await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
      final ops = await repo.opciones(p.id);
      expect(ops.every((o) => o.congelada), isTrue);
      expect(ops[0].datos.totalCentavos, isNotNull);
      expect(ops[1].datos.totalCentavos, isNull);
      final mala = Instantanea.fromJson(ops[1].instantanea!);
      expect(mala.resultado.hayErrores, isTrue);
      expect(mala.presentacion, isNull);
      expect(mala.resultado.evaluacion, isNull);
      expect(mala.congeladaEn, reloj.instante);
      final pres = await servicio.deOpcion(ops[1]);
      expect(pres.congelado, isTrue);
      expect(pres.presentacion, isNull);
      await expectLater(
        repo.elegirOpcion(p.id, ops[1].id),
        _error('opcion_con_errores'),
      );
      await repo.elegirOpcion(p.id, ops[0].id);
    });

    test('enviar sin ninguna opción válida: nada cambia', () async {
      final p = await nuevo(malos());
      await repo.agregarOpcion(p.id, malos(nombre: 'Otra'));
      final filas = await filasTexto();
      final proyecto = await repo.porId(p.id);
      reloj.adelantar();
      await expectLater(
        repo.cambiarEstado(p.id, EstadoTrabajo.enviado),
        _error('sin_opciones_validas'),
      );
      expect(await filasTexto(), filas);
      expect(await repo.porId(p.id), proyecto);
    });

    test('reenviar congela solo las nuevas y renueva enviado_en', () async {
      final (p, ops) = await enviado();
      final filasViejas = await filasTexto();
      reloj.adelantar();
      final nueva = await servicio.duplicarOpcion(ops.first.id);
      await repo.reenviar(p.id);
      final despues = await filasTexto();
      expect(despues.sublist(0, filasViejas.length), filasViejas);
      final fila = (await repo.opcion(nueva))!;
      expect(fila.congelada, isTrue);
      expect(fila.actualizadoEn, reloj.instante);
      expect((await repo.porId(p.id))!.enviadoEn, reloj.instante);

      // Sin opciones nuevas no hace nada.
      final proyecto = await repo.porId(p.id);
      reloj.adelantar();
      await repo.reenviar(p.id);
      expect(await repo.porId(p.id), proyecto);
      expect(await filasTexto(), despues);
    });

    test('reenviar fuera de enviado: transicion_invalida', () async {
      final p = await nuevo(datosDeDorado('reja_1200x1000'));
      await expectLater(repo.reenviar(p.id), _error('transicion_invalida'));
      final m = await nuevo(
        datosDeDorado('reja_1200x1000'),
        tipo: TipoRegistro.modelo,
      );
      await expectLater(repo.reenviar(m.id), _error('transicion_invalida'));
    });

    test('aprobar congela la elegida si seguía editable', () async {
      final (p, ops) = await enviado();
      final nueva = await servicio.duplicarOpcion(ops.first.id);
      await repo.elegirOpcion(p.id, nueva);
      expect((await repo.opcion(nueva))!.congelada, isFalse);
      reloj.adelantar();
      await repo.cambiarEstado(p.id, EstadoTrabajo.aprobado);
      final o = (await repo.opcion(nueva))!;
      expect(o.congelada, isTrue);
      expect(Instantanea.fromJson(o.instantanea!).congeladaEn, reloj.instante);
      expect((await repo.porId(p.id))!.aprobadoEn, reloj.instante);
    });

    test('aprobar con la elegida con errores: opcion_con_errores', () async {
      final (p, _) = await enviado();
      final mala = await repo.agregarOpcion(p.id, malos());
      await repo.elegirOpcion(p.id, mala);
      final filas = await filasTexto();
      await expectLater(
        repo.cambiarEstado(p.id, EstadoTrabajo.aprobado),
        _error('opcion_con_errores'),
      );
      expect(await filasTexto(), filas);
      expect((await repo.porId(p.id))!.estado, EstadoTrabajo.enviado);
    });

    test('rechazar y terminar no tocan las opciones', () async {
      final (p, ops) = await enviado();
      await repo.elegirOpcion(p.id, ops.first.id);
      await repo.cambiarEstado(p.id, EstadoTrabajo.aprobado);
      reloj.adelantar();
      final filas = await filasTexto();
      await repo.cambiarEstado(p.id, EstadoTrabajo.enProceso);
      await repo.cambiarEstado(p.id, EstadoTrabajo.terminado);
      expect(await filasTexto(), filas);

      final (q, _) = await enviado();
      final antes = await filasTexto();
      await repo.cambiarEstado(q.id, EstadoTrabajo.rechazado);
      expect(await filasTexto(), antes);
    });
  });

  group('duplicar y usar como base', () {
    test('duplicar desde una congelada: editable e independiente', () async {
      final (p, ops) = await enviado();
      final original = ops.first;
      final a = await servicio.duplicarOpcion(original.id);
      final b = await servicio.duplicarOpcion(original.id);
      final c = await servicio.duplicarOpcion(original.id, nombre: 'Mía');
      final copiaA = (await repo.opcion(a))!;
      expect(copiaA.datos.nombre, '${original.datos.nombre} (copia)');
      expect(
        (await repo.opcion(b))!.datos.nombre,
        '${original.datos.nombre} (copia 2)',
      );
      expect((await repo.opcion(c))!.datos.nombre, 'Mía');
      expect(copiaA.congelada, isFalse);
      expect(copiaA.instantanea, isNull);
      expect(copiaA.proyectoId, p.id);
      expect(copiaA.orden, greaterThan(original.orden));
      expect(copiaA.datos.totalCentavos, original.datos.totalCentavos);

      await repo.guardarOpcion(
        a,
        copiaA.datos.copyWith(
          parametros: {...copiaA.datos.parametros, 'ancho': 2000},
        ),
      );
      expect((await repo.opcion(original.id))!, original);
      expect((await repo.opcion(a))!.datos.parametros['ancho'], 2000);
    });

    test('duplicar desde un borrador recalcula el total', () async {
      final p = await nuevo(datosDeDorado('reja_1200x1000'));
      await servicio.refrescarTotales(p.id);
      final o = (await repo.opciones(p.id)).single;
      final art = (await catalogoRepo.porClave('cuadrado-1-2'))!;
      await catalogoRepo.cambiarPrecio(art.id, 900000);
      final id = await servicio.duplicarOpcion(o.id);
      final copia = (await repo.opcion(id))!;
      final vivo = await servicio.calcular(o.datos);
      expect(copia.datos.totalCentavos, vivo.presentacion!.total);
      expect(copia.datos.totalCentavos, isNot(o.datos.totalCentavos));
    });

    test('duplicar en un trabajo cerrado: proyecto_cerrado', () async {
      final (p, ops) = await enviado();
      await repo.cambiarEstado(p.id, EstadoTrabajo.rechazado);
      await expectLater(
        servicio.duplicarOpcion(ops.first.id),
        _error('proyecto_cerrado'),
      );
    });

    test(
      'usar como base desde un trabajo, un modelo y hacia un modelo',
      () async {
        final (p, ops) = await enviado();
        final cliente = await db
            .into(db.clientes)
            .insert(ClientesCompanion.insert(nombre: 'Ana'));
        await repo.editar(
          p.id,
          clienteId: cliente,
          notas: 'notas',
          direccionObra: 'calle',
        );
        await repo.agregarFoto(p.id, tipo: TipoFoto.lugar, ruta: 'a/b.jpg');
        await repo.elegirOpcion(p.id, ops.last.id);
        await repo.cambiarEstado(p.id, EstadoTrabajo.aprobado);
        await repo.cambiarEstado(p.id, EstadoTrabajo.enProceso);
        await repo.registrarHoras(p.id, fecha: reloj.instante, horas: 2);

        final copia = await servicio.usarComoBase(
          p.id,
          tipo: TipoRegistro.trabajo,
        );
        expect(copia.id, isNot(p.id));
        expect(copia.titulo, 'Trabajo');
        expect(copia.estado, EstadoTrabajo.borrador);
        expect(copia.clienteId, isNull);
        expect(copia.notas, isNull);
        expect(copia.direccionObra, isNull);
        expect(copia.opcionElegidaId, isNull);
        expect(await repo.fotos(copia.id), isEmpty);
        expect(await repo.horas(copia.id), isEmpty);
        final nuevas = await repo.opciones(copia.id);
        expect(
          [for (final o in nuevas) o.datos.nombre],
          [for (final o in ops) o.datos.nombre],
        );
        expect(
          nuevas.every((o) => !o.congelada && o.instantanea == null),
          isTrue,
        );
        expect(
          [for (final o in nuevas) o.datos.totalCentavos],
          [for (final o in ops) o.datos.totalCentavos],
        );

        // Independientes: editar o borrar en la copia no toca el original.
        await repo.guardarOpcion(
          nuevas.first.id,
          nuevas.first.datos.copyWith(nombre: 'Otra'),
        );
        expect(
          (await repo.opciones(p.id)).first.datos.nombre,
          ops.first.datos.nombre,
        );
        await repo.borrarOpcion(nuevas.last.id);
        expect(await repo.opciones(p.id), hasLength(ops.length));

        final modelo = await servicio.usarComoBase(
          p.id,
          tipo: TipoRegistro.modelo,
          titulo: 'Plantilla',
        );
        expect(modelo.tipo, TipoRegistro.modelo);
        expect(modelo.estado, isNull);
        expect(modelo.titulo, 'Plantilla');
        final desdeModelo = await servicio.usarComoBase(
          modelo.id,
          tipo: TipoRegistro.trabajo,
          clienteId: cliente,
        );
        expect(desdeModelo.estado, EstadoTrabajo.borrador);
        expect(desdeModelo.clienteId, cliente);
        expect(desdeModelo.titulo, 'Plantilla');
        expect(await repo.opciones(desdeModelo.id), hasLength(ops.length));
        await expectLater(
          servicio.usarComoBase(9999, tipo: TipoRegistro.trabajo),
          _error('no_encontrado'),
        );
      },
    );
  });

  group('lo que no se puede calcular', () {
    test(
      'receta inexistente: problema con código y el borrador se guarda',
      () async {
        final d = datosDeDorado('reja_1200x1000', receta: 'no_existe');
        final p = await nuevo(d);
        final pres = await servicio.calcular(d);
        expect(pres.entrada, isNull);
        expect(pres.presentacion, isNull);
        expect(pres.congelado, isFalse);
        expect(pres.resultado.problemas.single.codigo, 'receta_desconocida');
        expect(
          (await repo.opciones(p.id)).single.datos.recetaClave,
          'no_existe',
        );
        await repo.agregarOpcion(p.id, datosDeDorado('reja_1200x1000'));
        await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
        final ops = await repo.opciones(p.id);
        expect(ops.first.congelada, isTrue);
        expect(ops.first.datos.totalCentavos, isNull);
        final pres2 = await servicio.deOpcion(ops.first);
        expect(pres2.congelado, isTrue);
        expect(pres2.resultado.problemas.single.codigo, 'receta_desconocida');
        await expectLater(
          repo.elegirOpcion(p.id, ops.first.id),
          _error('opcion_con_errores'),
        );
      },
    );

    test('artículo inexistente: problema con código, sin excepción', () async {
      final base = datosDeDorado('reja_1200x1000');
      final d = base.copyWith(
        parametros: {...base.parametros, 'barrote': 'no-existe'},
      );
      final pres = await servicio.calcular(d);
      expect(pres.resultado.hayErrores, isTrue);
      expect(pres.presentacion, isNull);
      final p = await nuevo(d);
      await servicio.refrescarTotales(p.id);
      expect((await repo.opciones(p.id)).single.datos.totalCentavos, isNull);
    });

    test('artículo desactivado: el borrador sigue calculando igual', () async {
      final d = datosDeDorado('reja_1200x1000');
      final antes = await servicio.calcular(d);
      for (final a in await catalogoRepo.listar()) {
        await catalogoRepo.activar(a.id, activo: false);
      }
      final despues = await servicio.calcular(d);
      expect(texto(despues), texto(antes));
    });

    test(
      'receta con una fórmula que falla: problemas, sin excepción',
      () async {
        final r = (await recetas.vigente('por_kilo'))!.receta.toJson();
        final cs = _lista(r['conceptos']);
        cs.first['formula'] = 'art_precio("fantasma")';
        await recetas.guardar(Receta.fromJson({...r, 'conceptos': cs}));
        final d = datosDeDorado('reja_1200x1000', receta: 'por_kilo');
        final pres = await servicio.calcular(d);
        expect(pres.resultado.hayErrores, isTrue);
        expect(pres.presentacion, isNull);
        expect(pres.entrada, isNotNull);
        final p = await nuevo(d);
        await repo.agregarOpcion(p.id, datosDeDorado('reja_1200x1000'));
        await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
        final o = (await repo.opciones(p.id)).first;
        expect(o.datos.totalCentavos, isNull);
        expect(
          Instantanea.fromJson(o.instantanea!).resultado.hayErrores,
          isTrue,
        );
      },
    );
  });
}
