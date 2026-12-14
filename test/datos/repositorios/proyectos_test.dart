import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/clientes.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/motor/recetas/presentacion.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../soporte_base.dart';

Matcher _error(String codigo, {String? detalle}) => throwsA(
  isA<ErrorDatos>()
      .having((e) => e.codigo, 'codigo', codigo)
      .having(
        (e) => e.detalle,
        'detalle',
        detalle == null ? anything : equals(detalle),
      ),
);

DatosOpcion _datos({
  String nombre = 'Económica',
  int? total = 100000,
  Map<String, Object?> parametros = const {'ancho': 3000.0},
}) => DatosOpcion(
  nombre: nombre,
  plantilla: 'porton_abatible',
  parametros: parametros,
  datosTrabajo: const {},
  ajustes: const Ajustes(),
  recetaClave: 'por_kilo',
  recetaVersion: 1,
  totalCentavos: total,
);

void main() {
  late BaseDatos db;
  late RepositorioProyectos repo;
  late RepositorioClientes clientes;
  late DateTime ahora;
  setUp(() {
    db = abrirEnMemoria();
    ahora = DateTime.utc(2026, 11, 13, 18);
    repo = RepositorioProyectos(db, ahora: () => ahora);
    clientes = RepositorioClientes(db);
  });
  tearDown(() => db.close());

  Future<Proyecto> nuevo({
    String titulo = 'Portón',
    TipoRegistro tipo = TipoRegistro.trabajo,
    int? clienteId,
    DatosOpcion? opcion,
  }) => repo.crear(
    titulo: titulo,
    tipo: tipo,
    opcion: opcion ?? _datos(),
    clienteId: clienteId,
  );

  Future<void> ponerEstado(
    int id,
    EstadoTrabajo e, {
    bool conElegida = true,
  }) async {
    final op = (await repo.opciones(id)).first.id;
    await (db.update(db.proyectos)..where((t) => t.id.equals(id))).write(
      ProyectosCompanion(
        estado: Value(e.clave),
        opcionElegidaId: Value(conElegida ? op : null),
      ),
    );
  }

  Future<void> congelar(int opcionId) =>
      (db.update(db.opciones)..where((t) => t.id.equals(opcionId))).write(
        const OpcionesCompanion(congelada: Value(true)),
      );

  group('transiciones de estado', () {
    const validas = {
      (EstadoTrabajo.borrador, EstadoTrabajo.enviado),
      (EstadoTrabajo.enviado, EstadoTrabajo.aprobado),
      (EstadoTrabajo.enviado, EstadoTrabajo.rechazado),
      (EstadoTrabajo.aprobado, EstadoTrabajo.enProceso),
      (EstadoTrabajo.aprobado, EstadoTrabajo.rechazado),
      (EstadoTrabajo.enProceso, EstadoTrabajo.terminado),
    };

    test('las 36 combinaciones: 6 funcionan y 30 no cambian nada', () async {
      final p = await nuevo();
      for (final de in EstadoTrabajo.values) {
        for (final a in EstadoTrabajo.values) {
          await ponerEstado(p.id, de);
          // Congelada, para que enviar o aprobar no recalcule con la receta
          // de mentira de este archivo.
          await congelar((await repo.opciones(p.id)).first.id);
          final antes = (await repo.porId(p.id))!;
          ahora = ahora.add(const Duration(hours: 1));
          if (validas.contains((de, a))) {
            await repo.cambiarEstado(p.id, a);
            final d = (await repo.porId(p.id))!;
            expect(d.estado, a, reason: '$de → $a');
            expect(d.actualizadoEn, ahora);
            expect(
              d.enviadoEn,
              a == EstadoTrabajo.enviado ? ahora : antes.enviadoEn,
            );
            expect(
              d.aprobadoEn,
              a == EstadoTrabajo.aprobado ? ahora : antes.aprobadoEn,
            );
            expect(
              d.terminadoEn,
              a == EstadoTrabajo.terminado ? ahora : antes.terminadoEn,
            );
          } else {
            await expectLater(
              repo.cambiarEstado(p.id, a),
              _error(
                'transicion_invalida',
                detalle: '${de.clave} → ${a.clave}',
              ),
            );
            expect(await repo.porId(p.id), antes, reason: '$de → $a');
          }
        }
      }
    });

    test('aprobar exige opción elegida', () async {
      final p = await nuevo();
      await ponerEstado(p.id, EstadoTrabajo.enviado, conElegida: false);
      await congelar((await repo.opciones(p.id)).first.id);
      await expectLater(
        repo.cambiarEstado(p.id, EstadoTrabajo.aprobado),
        _error('falta_elegir_opcion'),
      );
      expect((await repo.porId(p.id))!.estado, EstadoTrabajo.enviado);
      await repo.elegirOpcion(p.id, (await repo.opciones(p.id)).first.id);
      await repo.cambiarEstado(p.id, EstadoTrabajo.aprobado);
      expect((await repo.porId(p.id))!.aprobadoEn, ahora);
    });

    test('un modelo no tiene estado: transicion_invalida', () async {
      final m = await nuevo(tipo: TipoRegistro.modelo);
      expect(m.estado, isNull);
      await expectLater(
        repo.cambiarEstado(m.id, EstadoTrabajo.enviado),
        _error('transicion_invalida'),
      );
    });

    test('un proyecto que no existe da no_encontrado', () async {
      await expectLater(
        repo.cambiarEstado(99, EstadoTrabajo.enviado),
        _error('no_encontrado'),
      );
    });
  });

  group('un proyecto siempre tiene al menos una opción', () {
    test('al crear queda con una opción en orden 0', () async {
      final p = await nuevo();
      final o = await repo.opciones(p.id);
      expect(o.length, 1);
      expect(o.first.orden, 0);
      expect(o.first.congelada, isFalse);
      expect(p.estado, EstadoTrabajo.borrador);
    });

    test('si crear falla a la mitad no queda nada, ni el folio', () async {
      await expectLater(
        nuevo(opcion: _datos(parametros: {'x': Object()})),
        throwsA(anything),
      );
      expect(await db.select(db.proyectos).get(), isEmpty);
      expect(await db.select(db.opciones).get(), isEmpty);
      expect(await db.select(db.ajustesApp).get(), isEmpty);
      expect((await nuevo()).folio, '2026-0001');
    });

    test('no se borra la última opción', () async {
      final p = await nuevo();
      final unica = (await repo.opciones(p.id)).single.id;
      await expectLater(
        repo.borrarOpcion(unica),
        _error('proyecto_sin_opciones'),
      );
      final b = await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      await repo.borrarOpcion(unica);
      expect((await repo.opciones(p.id)).single.id, b);
      await expectLater(repo.borrarOpcion(b), _error('proyecto_sin_opciones'));
    });
  });

  group('reglas de §2.1 (Trabajos)', () {
    test('opción congelada no se edita ni se borra', () async {
      final p = await nuevo();
      final a = (await repo.opciones(p.id)).single.id;
      final b = await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      await repo.guardarOpcion(b, _datos(nombre: 'B2'));
      await congelar(a);
      await expectLater(
        repo.guardarOpcion(a, _datos(nombre: 'X')),
        _error('opcion_congelada'),
      );
      await expectLater(repo.borrarOpcion(a), _error('opcion_congelada'));
      expect((await repo.opcion(a))!.datos.nombre, 'Económica');
      expect((await repo.opcion(b))!.datos.nombre, 'B2');
    });

    test('la opción elegida debe ser del mismo proyecto', () async {
      final p = await nuevo();
      final q = await nuevo(titulo: 'Otro');
      final ajena = (await repo.opciones(q.id)).single.id;
      await expectLater(repo.elegirOpcion(p.id, ajena), _error('opcion_ajena'));
      final propia = (await repo.opciones(p.id)).single.id;
      await repo.elegirOpcion(p.id, propia);
      expect((await repo.porId(p.id))!.opcionElegidaId, propia);
      await repo.elegirOpcion(p.id, null);
      expect((await repo.porId(p.id))!.opcionElegidaId, isNull);
      await expectLater(repo.elegirOpcion(p.id, 999), _error('no_encontrado'));
    });

    test('una foto solo apunta a una opción del mismo proyecto', () async {
      final p = await nuevo();
      final q = await nuevo(titulo: 'Otro');
      final ajena = (await repo.opciones(q.id)).single.id;
      await expectLater(
        repo.agregarFoto(
          p.id,
          tipo: TipoFoto.lugar,
          ruta: 'a.jpg',
          opcionId: ajena,
        ),
        _error('opcion_ajena'),
      );
    });

    test('borrar la opción elegida deja el proyecto sin elección', () async {
      final p = await nuevo();
      final b = await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      await repo.elegirOpcion(p.id, b);
      await repo.borrarOpcion(b);
      expect((await repo.porId(p.id))!.opcionElegidaId, isNull);
    });

    test('las horas solo en en_proceso y terminado', () async {
      final p = await nuevo();
      for (final e in EstadoTrabajo.values) {
        await ponerEstado(p.id, e);
        final f = DateTime.utc(2026, 11, 14);
        if (e == EstadoTrabajo.enProceso || e == EstadoTrabajo.terminado) {
          final id = await repo.registrarHoras(
            p.id,
            fecha: f,
            horas: 3.5,
            personas: 2,
            nota: ' soldar ',
          );
          final h = (await repo.horas(p.id)).single;
          expect(
            h,
            RegistroHoras(
              id: id,
              proyectoId: p.id,
              fecha: f,
              horas: 3.5,
              personas: 2,
              nota: 'soldar',
            ),
          );
          await repo.borrarHoras(id);
          expect(await repo.horas(p.id), isEmpty);
        } else {
          await expectLater(
            repo.registrarHoras(p.id, fecha: f, horas: 1),
            _error('horas_no_permitidas'),
          );
        }
      }
      final m = await nuevo(tipo: TipoRegistro.modelo);
      await expectLater(
        repo.registrarHoras(m.id, fecha: ahora, horas: 1),
        _error('horas_no_permitidas'),
      );
      await ponerEstado(p.id, EstadoTrabajo.enProceso);
      await expectLater(
        repo.registrarHoras(p.id, fecha: ahora, horas: 0),
        _error('valor_invalido', detalle: 'horas'),
      );
      await expectLater(
        repo.registrarHoras(p.id, fecha: ahora, horas: 1, personas: 0),
        _error('valor_invalido', detalle: 'personas'),
      );
    });

    test(
      'estado final: sin opciones nuevas ni elegir; sí notas y fotos',
      () async {
        final c = await clientes.crear(nombre: 'Ana');
        for (final e in [EstadoTrabajo.terminado, EstadoTrabajo.rechazado]) {
          final p = await nuevo();
          await ponerEstado(p.id, e);
          await expectLater(
            repo.agregarOpcion(p.id, _datos(nombre: 'B')),
            _error('proyecto_cerrado'),
          );
          await expectLater(
            repo.elegirOpcion(p.id, null),
            _error('proyecto_cerrado'),
          );
          await repo.editar(p.id, notas: 'nota', clienteId: c.id);
          await repo.agregarFoto(p.id, tipo: TipoFoto.terminado, ruta: 'f.jpg');
          final d = (await repo.porId(p.id))!;
          expect(d.notas, 'nota');
          expect(d.clienteId, c.id);
          expect(await repo.fotos(p.id), hasLength(1));
        }
      },
    );

    test(
      'elegir: sí en borrador y enviado, no en aprobado o después',
      () async {
        final p = await nuevo();
        final o = (await repo.opciones(p.id)).single.id;
        for (final e in EstadoTrabajo.values) {
          await ponerEstado(p.id, e, conElegida: false);
          if (e == EstadoTrabajo.borrador || e == EstadoTrabajo.enviado) {
            await repo.elegirOpcion(p.id, o);
          } else {
            await expectLater(
              repo.elegirOpcion(p.id, o),
              _error('proyecto_cerrado'),
            );
          }
        }
        final m = await nuevo(tipo: TipoRegistro.modelo);
        await repo.elegirOpcion(m.id, (await repo.opciones(m.id)).single.id);
      },
    );

    test('a un trabajo enviado o aprobado sí se le agregan opciones', () async {
      final p = await nuevo();
      await ponerEstado(p.id, EstadoTrabajo.enviado);
      final b = await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      await ponerEstado(p.id, EstadoTrabajo.aprobado);
      final c = await repo.agregarOpcion(p.id, _datos(nombre: 'C'));
      final ids = (await repo.opciones(p.id)).map((o) => o.id).toList();
      expect(ids.sublist(1), [b, c]);
      expect((await repo.opcion(c))!.orden, 2);
    });

    test('un cambio en opción, foto u hora renueva actualizado_en', () async {
      final p = await nuevo();
      await ponerEstado(p.id, EstadoTrabajo.enProceso);
      Future<DateTime> act() async => (await repo.porId(p.id))!.actualizadoEn;
      Future<void> paso(Future<void> Function() f) async {
        final antes = await act();
        ahora = ahora.add(const Duration(minutes: 5));
        await f();
        expect(await act(), ahora);
        expect(ahora.isAfter(antes), isTrue);
      }

      late int b, foto, horas;
      await paso(
        () async => b = await repo.agregarOpcion(p.id, _datos(nombre: 'B')),
      );
      await paso(() => repo.guardarOpcion(b, _datos(nombre: 'B2')));
      final a = (await repo.opciones(p.id)).first.id;
      await paso(() => repo.reordenarOpciones(p.id, [b, a]));
      await paso(
        () async => foto = await repo.agregarFoto(
          p.id,
          tipo: TipoFoto.lugar,
          ruta: 'x',
        ),
      );
      await paso(() => repo.borrarFoto(foto));
      await paso(
        () async =>
            horas = await repo.registrarHoras(p.id, fecha: ahora, horas: 1),
      );
      await paso(() => repo.borrarHoras(horas));
      await paso(() => repo.borrarOpcion(b));
      await paso(() => repo.editar(p.id, titulo: 'Nuevo'));
    });

    test('título y nombre de opción no pueden quedar vacíos', () async {
      await expectLater(
        nuevo(titulo: '   '),
        _error('valor_invalido', detalle: 'titulo'),
      );
      await expectLater(
        nuevo(opcion: _datos(nombre: ' ')),
        _error('valor_invalido', detalle: 'nombre'),
      );
      final p = await nuevo();
      await expectLater(
        repo.editar(p.id, titulo: ' '),
        _error('valor_invalido', detalle: 'titulo'),
      );
      final o = (await repo.opciones(p.id)).single.id;
      await expectLater(
        repo.guardarOpcion(o, _datos(nombre: '')),
        _error('valor_invalido', detalle: 'nombre'),
      );
      await expectLater(
        repo.agregarOpcion(p.id, _datos(nombre: ' ')),
        _error('valor_invalido', detalle: 'nombre'),
      );
      expect((await repo.porId(p.id))!.titulo, 'Portón');
      expect(await db.select(db.proyectos).get(), hasLength(1));
    });

    test(
      'editar: null no cambia, vacío deja en blanco, quitarCliente',
      () async {
        final c = await clientes.crear(nombre: 'Ana');
        final p = await repo.crear(
          titulo: 'T',
          tipo: TipoRegistro.trabajo,
          opcion: _datos(),
          clienteId: c.id,
          direccionObra: 'Calle 1',
          notas: 'n',
        );
        await repo.editar(p.id, titulo: ' Nuevo ');
        var d = (await repo.porId(p.id))!;
        expect(
          [d.titulo, d.clienteId, d.direccionObra, d.notas],
          ['Nuevo', c.id, 'Calle 1', 'n'],
        );
        await repo.editar(
          p.id,
          direccionObra: ' ',
          notas: '',
          quitarCliente: true,
        );
        d = (await repo.porId(p.id))!;
        expect([d.clienteId, d.direccionObra, d.notas], [null, null, null]);
        await expectLater(
          repo.editar(p.id, clienteId: 99),
          _error('no_encontrado'),
        );
        await expectLater(
          repo.editar(99, titulo: 'x'),
          _error('no_encontrado'),
        );
      },
    );

    test('borrar proyecto borra todo y devuelve rutas sin uso', () async {
      final p = await nuevo();
      final q = await nuevo(titulo: 'Q');
      await repo.agregarFoto(p.id, tipo: TipoFoto.lugar, ruta: 'solo.jpg');
      await repo.agregarFoto(p.id, tipo: TipoFoto.lugar, ruta: 'comun.jpg');
      await repo.agregarFoto(q.id, tipo: TipoFoto.lugar, ruta: 'comun.jpg');
      await ponerEstado(p.id, EstadoTrabajo.enProceso);
      await repo.registrarHoras(p.id, fecha: ahora, horas: 1);
      expect(await repo.borrar(p.id), ['solo.jpg']);
      expect(await repo.porId(p.id), isNull);
      expect(await db.select(db.opciones).get(), hasLength(1));
      expect(await db.select(db.registrosHoras).get(), isEmpty);
      expect(await db.select(db.fotos).get(), hasLength(1));
      await expectLater(repo.borrar(p.id), _error('no_encontrado'));
    });

    test('borrar foto devuelve la ruta solo si nadie más la usa', () async {
      final p = await nuevo();
      final a = await repo.agregarFoto(
        p.id,
        tipo: TipoFoto.lugar,
        ruta: 'r.jpg',
      );
      final b = await repo.agregarFoto(
        p.id,
        tipo: TipoFoto.montaje,
        ruta: 'r.jpg',
      );
      expect(await repo.borrarFoto(a), isNull);
      expect(await repo.borrarFoto(b), 'r.jpg');
      await expectLater(repo.borrarFoto(b), _error('no_encontrado'));
    });

    test('reordenar exige exactamente las opciones del proyecto', () async {
      final p = await nuevo();
      final a = (await repo.opciones(p.id)).single.id;
      final b = await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      final c = await repo.agregarOpcion(p.id, _datos(nombre: 'C'));
      await repo.reordenarOpciones(p.id, [c, a, b]);
      expect((await repo.opciones(p.id)).map((o) => o.id), [c, a, b]);
      for (final malo in [
        [a, b],
        [a, b, c, c],
        [a, b, 999],
      ]) {
        await expectLater(
          repo.reordenarOpciones(p.id, malo),
          _error('valor_invalido'),
        );
      }
      expect((await repo.opciones(p.id)).map((o) => o.id), [c, a, b]);
    });

    test('borrar la opción de una foto deja la foto sin opción', () async {
      final p = await nuevo();
      final b = await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      await repo.agregarFoto(
        p.id,
        tipo: TipoFoto.render,
        ruta: 'r',
        opcionId: b,
      );
      await repo.borrarOpcion(b);
      expect((await repo.fotos(p.id)).single.opcionId, isNull);
    });
  });

  group('folios', () {
    Future<void> poner(Object valor) => db
        .into(db.ajustesApp)
        .insert(AjustesAppCompanion.insert(clave: 'folios', valorJson: valor));

    test('formato AAAA-NNNN, consecutivo; los modelos también', () async {
      expect((await nuevo()).folio, '2026-0001');
      expect((await nuevo(tipo: TipoRegistro.modelo)).folio, '2026-0002');
      final fila = await (db.select(
        db.ajustesApp,
      )..where((t) => t.clave.equals('folios'))).getSingle();
      expect(fila.valorJson, {'2026': 2});
    });

    test('cambio de año con fecha local: 31 de diciembre 23:30', () async {
      ahora = DateTime(2026, 12, 31, 23, 30);
      expect((await nuevo()).folio, '2026-0001');
      ahora = DateTime(2027, 1, 1, 0, 5);
      expect((await nuevo()).folio, '2027-0001');
      expect((await nuevo()).folio, '2027-0002');
    });

    test('un proyecto borrado no libera su folio', () async {
      await nuevo();
      final b = await nuevo();
      await repo.borrar(b.id);
      expect((await nuevo()).folio, '2026-0003');
    });

    test('contador atrasado o ausente: manda el mayor folio', () async {
      await insertarProyecto(db, folio: '2026-0007');
      await poner({'2026': 3});
      expect((await nuevo()).folio, '2026-0008');
      await db.delete(db.ajustesApp).go();
      expect((await nuevo()).folio, '2026-0009');
    });

    test('contador ilegible se trata como ausente', () async {
      await poner('basura');
      expect((await nuevo()).folio, '2026-0001');
    });

    test('20 creaciones simultáneas no repiten folio', () async {
      final l = await Future.wait([
        for (var i = 0; i < 20; i++) nuevo(titulo: 'P$i'),
      ]);
      final folios = l.map((p) => p.folio).toSet();
      expect(folios, hasLength(20));
      expect(folios.contains('2026-0020'), isTrue);
    });

    test('de 9999 a 10000 crece sin recortarse', () async {
      await poner({'2026': 9999});
      expect((await nuevo()).folio, '2026-10000');
      expect((await nuevo()).folio, '2026-10001');
    });
  });

  group('ida y vuelta', () {
    test('opción con ajustes completos, listas y todos los campos', () async {
      final d = DatosOpcion(
        nombre: 'Reforzada',
        plantilla: 'trabajo_libre',
        parametros: const {
          'piezas': [
            {'largo': 1200.0, 'cantidad': 2},
            {'largo': 800.5, 'cantidad': 4},
          ],
          'nombre': 'x',
        },
        datosTrabajo: const {'altura_piso': 2, 'cerca_mar': true},
        ajustes: const Ajustes(
          parametros: {'margen': 0.25, 'viaticos': true},
          lineasFijas: {'pintura': 350.5},
          lineasExtra: [
            LineaExtra(
              clave: 'flete',
              nombre: 'Flete',
              categoria: 'otros',
              valor: 120,
            ),
          ],
        ),
        recetaClave: 'por_kilo',
        recetaVersion: 3,
        presentacion: ModoPresentacion.conceptos,
        acabado: 'galvanizado',
        totalCentavos: -500,
      );
      final p = await nuevo(opcion: d);
      final o = (await repo.opciones(p.id)).single;
      expect(o.datos, d);
      expect(o.datos.hashCode, d.hashCode);
      expect(o.datos.ajustes.lineasExtra.single.nombre, 'Flete');
      expect((await repo.opcion(o.id))!, o);
      await repo.guardarOpcion(
        o.id,
        d.copyWith(nombre: 'Otra', sinTotal: true),
      );
      final g = (await repo.opcion(o.id))!;
      expect(g.datos.nombre, 'Otra');
      expect(g.datos.totalCentavos, isNull);
      expect(g.datos.parametros, d.parametros);
    });

    test('proyecto con todos los campos y fecha en UTC', () async {
      final c = await clientes.crear(nombre: 'Ana');
      final p = await repo.crear(
        titulo: 'T',
        tipo: TipoRegistro.trabajo,
        opcion: _datos(),
        clienteId: c.id,
        direccionObra: 'Calle',
        notas: 'n',
      );
      expect(p.creadoEn, ahora);
      expect(p.creadoEn.isUtc, isTrue);
      expect(await repo.porId(p.id), p);
      expect((await repo.porId(p.id))!.hashCode, p.hashCode);
      expect(p.copyWith(titulo: 'X').titulo, 'X');
      expect(await repo.porId(99), isNull);
    });

    test('fotos con datos (esquinas del montaje)', () async {
      final p = await nuevo();
      final datos = {
        'esquinas': [
          [0.1, 0.2],
          [0.9, 0.2],
        ],
        'ancho': 3,
      };
      final id = await repo.agregarFoto(
        p.id,
        tipo: TipoFoto.montaje,
        ruta: 'fotos/a.jpg',
        datos: datos,
      );
      final sin = await repo.agregarFoto(
        p.id,
        tipo: TipoFoto.lugar,
        ruta: 'fotos/b.jpg',
      );
      final fotos = await repo.fotos(p.id);
      expect(fotos.map((f) => f.id), [id, sin]);
      expect(fotos.first.datos, datos);
      expect(fotos.first.tipo, TipoFoto.montaje);
      expect(fotos.first.creadaEn, ahora);
      expect(fotos.last.datos, isNull);
      expect(fotos.first, isNot(fotos.last));
    });
  });

  group('listas y flujos', () {
    test('más reciente primero, con cliente, opciones y total', () async {
      final c = await clientes.crear(nombre: 'Ana');
      final a = await nuevo(titulo: 'A', clienteId: c.id);
      ahora = ahora.add(const Duration(hours: 1));
      final b = await nuevo(titulo: 'B');
      final l = await repo.observarLista().first;
      expect(l.map((r) => r.proyecto.id), [b.id, a.id]);
      expect(l.last.cliente, 'Ana');
      expect(l.first.cliente, isNull);
      expect(l.last.opciones, 1);
      expect(l.last.totalCentavos, 100000);
    });

    test('total: el de la elegida; sin elegida, el de la primera', () async {
      final p = await nuevo();
      final a = (await repo.opciones(p.id)).single.id;
      final b = await repo.agregarOpcion(
        p.id,
        _datos(nombre: 'B', total: 250000),
      );
      Future<ResumenProyecto> r() async =>
          (await repo.observarLista().first).single;
      expect((await r()).totalCentavos, 100000);
      expect((await r()).opciones, 2);
      await repo.elegirOpcion(p.id, b);
      expect((await r()).totalCentavos, 250000);
      await repo.elegirOpcion(p.id, null);
      await repo.reordenarOpciones(p.id, [b, a]);
      expect((await r()).totalCentavos, 250000);
      await repo.guardarOpcion(b, _datos(nombre: 'B', total: null));
      expect((await r()).totalCentavos, isNull);
    });

    test('filtra por tipo y por estados', () async {
      final t = await nuevo(titulo: 'T');
      final e = await nuevo(titulo: 'E');
      final m = await nuevo(titulo: 'M', tipo: TipoRegistro.modelo);
      await ponerEstado(e.id, EstadoTrabajo.enviado);
      Future<List<int>> ids({
        TipoRegistro? tipo,
        Set<EstadoTrabajo>? estados,
      }) async => [
        for (final r
            in await repo.observarLista(tipo: tipo, estados: estados).first)
          r.proyecto.id,
      ]..sort();
      expect(await ids(), [t.id, e.id, m.id]);
      expect(await ids(tipo: TipoRegistro.modelo), [m.id]);
      expect(await ids(tipo: TipoRegistro.trabajo), [t.id, e.id]);
      expect(await ids(estados: {EstadoTrabajo.enviado}), [e.id]);
      expect(
        await ids(estados: {EstadoTrabajo.enviado, EstadoTrabajo.borrador}),
        [t.id, e.id],
      );
      expect(await ids(estados: {}), isEmpty);
    });

    test('busca en folio, título y cliente sin acentos', () async {
      final c = await clientes.crear(nombre: 'María Núñez');
      final a = await nuevo(titulo: 'Portón de la entrada');
      final b = await nuevo(titulo: 'Barandal', clienteId: c.id);
      Future<List<int>> busca(String t) async => [
        for (final r in await repo.observarLista(texto: t).first) r.proyecto.id,
      ];
      expect(await busca('porton'), [a.id]);
      expect(await busca('PORTÓN'), [a.id]);
      expect(await busca('maria nunez'), [b.id]);
      expect(await busca('2026-0002'), [b.id]);
      expect(await busca('  '), [b.id, a.id]);
      expect(await busca('nada'), isEmpty);
    });

    test('la lista emite al cambiar proyectos, opciones y clientes', () async {
      final p = await nuevo();
      final emisiones = <ResumenProyecto>[];
      final sub = repo.observarLista().listen(emisiones.addAll);
      await pumpEventQueue();
      emisiones.clear();
      await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      await pumpEventQueue();
      expect(emisiones.single.opciones, 2);
      emisiones.clear();
      final c = await clientes.crear(nombre: 'Ana');
      await repo.editar(p.id, clienteId: c.id);
      await pumpEventQueue();
      expect(emisiones.last.cliente, 'Ana');
      await clientes.editar(c.copyWith(nombre: 'Ana María'));
      await pumpEventQueue();
      expect(emisiones.last.cliente, 'Ana María');
      await sub.cancel();
    });

    test('observar y observarOpciones emiten al cambiar', () async {
      final p = await nuevo();
      final proyectos = <Proyecto?>[];
      final opciones = <List<Opcion>>[];
      final s1 = repo.observar(p.id).listen(proyectos.add);
      final s2 = repo.observarOpciones(p.id).listen(opciones.add);
      await pumpEventQueue();
      await repo.editar(p.id, titulo: 'Nuevo');
      await repo.agregarOpcion(p.id, _datos(nombre: 'B'));
      await pumpEventQueue();
      expect(proyectos.last!.titulo, 'Nuevo');
      expect(opciones.last.map((o) => o.datos.nombre), ['Económica', 'B']);
      await repo.borrar(p.id);
      await pumpEventQueue();
      expect(proyectos.last, isNull);
      await s1.cancel();
      await s2.cancel();
    });
  });

  group('filas dañadas', () {
    test('estado desconocido da fila_invalida con tabla y columna', () async {
      final id = await insertarProyecto(db, estado: 'raro');
      await insertarOpcion(db, id);
      await expectLater(
        repo.porId(id),
        _error('fila_invalida', detalle: 'proyectos.estado'),
      );
      await expectLater(
        repo.observarLista().first,
        _error('fila_invalida', detalle: 'proyectos.estado'),
      );
      await expectLater(
        repo.cambiarEstado(id, EstadoTrabajo.enviado),
        _error('fila_invalida'),
      );
    });

    test('tipo desconocido', () async {
      await db.customStatement('PRAGMA ignore_check_constraints = ON');
      final id = await insertarProyecto(db, tipoRegistro: 'raro');
      await expectLater(
        repo.porId(id),
        _error('fila_invalida', detalle: 'proyectos.tipo_registro'),
      );
    });

    test('presentación desconocida y ajustes ilegibles', () async {
      final id = await insertarProyecto(db);
      final o = await insertarOpcion(db, id);
      await (db.update(db.opciones)..where((t) => t.id.equals(o))).write(
        const OpcionesCompanion(presentacion: Value('raro')),
      );
      await expectLater(
        repo.opciones(id),
        _error('fila_invalida', detalle: 'opciones.presentacion'),
      );
      await (db.update(db.opciones)..where((t) => t.id.equals(o))).write(
        const OpcionesCompanion(
          presentacion: Value('total'),
          ajustesJson: Value({'lineas_fijas': 'no'}),
        ),
      );
      await expectLater(
        repo.opcion(o),
        _error('fila_invalida', detalle: 'opciones.ajustes_json'),
      );
    });

    test('tipo de foto desconocido', () async {
      final id = await insertarProyecto(db);
      await insertarOpcion(db, id);
      await db
          .into(db.fotos)
          .insert(
            FotosCompanion.insert(
              proyectoId: id,
              tipo: 'raro',
              ruta: 'x',
              creadaEn: ahora,
            ),
          );
      await expectLater(
        repo.fotos(id),
        _error('fila_invalida', detalle: 'fotos.tipo'),
      );
    });
  });
}
