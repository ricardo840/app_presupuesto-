import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';

import 'soporte_base.dart';

/// Una violación de regla de SQLite, con el texto de la regla rota.
Matcher _rechaza(String regla) => throwsA(
  isA<SqliteException>().having((e) => e.message, 'message', contains(regla)),
);

void main() {
  late BaseDatos db;
  setUp(() => db = abrirEnMemoria());
  tearDown(() => db.close());

  group('únicos', () {
    test('articulos.clave', () async {
      await insertarArticulo(db);
      await expectLater(insertarArticulo(db), _rechaza('UNIQUE'));
    });

    test('parametros.clave', () async {
      Future<int> poner() => db
          .into(db.parametros)
          .insert(
            ParametrosCompanion.insert(
              clave: 'k',
              nombre: 'n',
              tipo: 'numero',
              valorJson: 1,
              unidad: '',
              descripcion: '',
            ),
          );
      await poner();
      await expectLater(poner(), _rechaza('UNIQUE'));
    });

    test('campos_trabajo.clave', () async {
      Future<int> poner() => db
          .into(db.camposTrabajo)
          .insert(
            CamposTrabajoCompanion.insert(
              clave: 'k',
              nombre: 'n',
              tipo: 'numero',
            ),
          );
      await poner();
      await expectLater(poner(), _rechaza('UNIQUE'));
    });

    test('recetas (clave, version): otra versión sí, la misma no', () async {
      Future<int> poner(int version) => db
          .into(db.recetas)
          .insert(
            RecetasCompanion.insert(
              clave: 'por_kilo',
              version: version,
              nombre: 'n',
              documentoJson: const <String, Object?>{},
              creadaEn: instanteBase,
            ),
          );
      await poner(1);
      await poner(2);
      await expectLater(poner(2), _rechaza('UNIQUE'));
    });

    test('proyectos.folio', () async {
      await insertarProyecto(db);
      await expectLater(insertarProyecto(db), _rechaza('UNIQUE'));
    });

    test(
      'receta_por_plantilla.plantilla y ajustes_app.clave son llaves',
      () async {
        Future<int> asignar() => db
            .into(db.recetaPorPlantilla)
            .insert(
              RecetaPorPlantillaCompanion.insert(
                plantilla: 'p',
                recetaClave: 'r',
              ),
            );
        await asignar();
        await expectLater(asignar(), _rechaza('UNIQUE'));
        Future<int> ajustar() => db
            .into(db.ajustesApp)
            .insert(AjustesAppCompanion.insert(clave: 'tema', valorJson: 'x'));
        await ajustar();
        await expectLater(ajustar(), _rechaza('UNIQUE'));
      },
    );
  });

  group('CHECK', () {
    test('precio de artículo negativo', () async {
      await expectLater(
        db
            .into(db.articulos)
            .insert(
              ArticulosCompanion.insert(
                clave: 'x',
                nombre: 'x',
                tipo: 'perfil',
                geometriaJson: null,
                unidadCompra: 'm',
                precioCentavos: -1,
                precioActualizadoEn: instanteBase,
              ),
            ),
        _rechaza('CHECK'),
      );
    });

    test('precio cero sí se permite', () async {
      await db
          .into(db.articulos)
          .insert(
            ArticulosCompanion.insert(
              clave: 'x',
              nombre: 'x',
              tipo: 'perfil',
              geometriaJson: null,
              unidadCompra: 'm',
              precioCentavos: 0,
              precioActualizadoEn: instanteBase,
            ),
          );
    });

    test('precio negativo en el historial', () async {
      final a = await insertarArticulo(db);
      await expectLater(
        db
            .into(db.historialPrecios)
            .insert(
              HistorialPreciosCompanion.insert(
                articuloId: a,
                precioCentavos: -5,
                fecha: instanteBase,
              ),
            ),
        _rechaza('CHECK'),
      );
    });

    test('el total de una opción sí puede ser negativo', () async {
      // Un descuento mayor que el precio no debe impedir guardar el borrador.
      final p = await insertarProyecto(db);
      final o = await insertarOpcion(db, p);
      await (db.update(db.opciones)..where((t) => t.id.equals(o))).write(
        const OpcionesCompanion(totalCentavos: Value(-1)),
      );
      expect((await db.select(db.opciones).getSingle()).totalCentavos, -1);
    });

    test('precio cobrado negativo en un caso de calibración', () async {
      await expectLater(
        db
            .into(db.casosCalibracion)
            .insert(
              CasosCalibracionCompanion.insert(
                nombre: 'x',
                plantilla: 'p',
                parametrosJson: const <String, Object?>{},
                datosTrabajoJson: const <String, Object?>{},
                precioCobradoCentavos: -1,
                fecha: instanteBase,
              ),
            ),
        _rechaza('CHECK'),
      );
    });

    test('horas y personas deben ser mayores que 0', () async {
      final p = await insertarProyecto(db);
      Future<int> poner(double horas, int personas) => db
          .into(db.registrosHoras)
          .insert(
            RegistrosHorasCompanion.insert(
              proyectoId: p,
              fecha: instanteBase,
              horas: horas,
              personas: personas,
            ),
          );
      await expectLater(poner(0, 1), _rechaza('CHECK'));
      await expectLater(poner(-2, 1), _rechaza('CHECK'));
      await expectLater(poner(1, 0), _rechaza('CHECK'));
      await expectLater(poner(1, -1), _rechaza('CHECK'));
      await poner(0.5, 1);
    });

    test('un trabajo exige estado y un modelo no puede tenerlo', () async {
      await expectLater(
        insertarProyecto(db, tipoRegistro: 'trabajo', estado: null),
        _rechaza('CHECK'),
      );
      await expectLater(
        insertarProyecto(
          db,
          folio: '2',
          tipoRegistro: 'modelo',
          estado: 'borrador',
        ),
        _rechaza('CHECK'),
      );
      await insertarProyecto(
        db,
        folio: '3',
        tipoRegistro: 'modelo',
        estado: null,
      );
      await insertarProyecto(db, folio: '4');
    });
  });

  group('relaciones', () {
    test('no se puede apuntar a un padre que no existe', () async {
      await expectLater(insertarOpcion(db, 999), _rechaza('FOREIGN KEY'));
      await expectLater(
        db
            .into(db.historialPrecios)
            .insert(
              HistorialPreciosCompanion.insert(
                articuloId: 999,
                precioCentavos: 1,
                fecha: instanteBase,
              ),
            ),
        _rechaza('FOREIGN KEY'),
      );
      await expectLater(
        insertarProyecto(db, clienteId: 999),
        _rechaza('FOREIGN KEY'),
      );
    });

    test('borrar un proyecto borra sus opciones, fotos y horas', () async {
      final p = await insertarProyecto(db);
      final otro = await insertarProyecto(db, folio: '2026-0002');
      final o = await insertarOpcion(db, p);
      await insertarOpcion(db, otro);
      await db
          .into(db.fotos)
          .insert(
            FotosCompanion.insert(
              proyectoId: p,
              opcionId: Value(o),
              tipo: 'lugar',
              ruta: 'a.jpg',
              creadaEn: instanteBase,
            ),
          );
      await db
          .into(db.registrosHoras)
          .insert(
            RegistrosHorasCompanion.insert(
              proyectoId: p,
              fecha: instanteBase,
              horas: 1,
              personas: 1,
            ),
          );
      await (db.delete(db.proyectos)..where((t) => t.id.equals(p))).go();
      expect(await db.select(db.opciones).get(), hasLength(1));
      expect(await db.select(db.fotos).get(), isEmpty);
      expect(await db.select(db.registrosHoras).get(), isEmpty);
    });

    test('borrar un artículo borra su historial de precios', () async {
      final a = await insertarArticulo(db);
      await db
          .into(db.historialPrecios)
          .insert(
            HistorialPreciosCompanion.insert(
              articuloId: a,
              precioCentavos: 1,
              fecha: instanteBase,
            ),
          );
      await (db.delete(db.articulos)..where((t) => t.id.equals(a))).go();
      expect(await db.select(db.historialPrecios).get(), isEmpty);
    });

    test('borrar un cliente deja el proyecto sin cliente', () async {
      final c = await db
          .into(db.clientes)
          .insert(ClientesCompanion.insert(nombre: 'Ana'));
      await insertarProyecto(db, clienteId: c);
      await (db.delete(db.clientes)..where((t) => t.id.equals(c))).go();
      final p = await db.select(db.proyectos).getSingle();
      expect(p.clienteId, isNull);
    });

    test('borrar la opción elegida deja el proyecto sin elección', () async {
      final p = await insertarProyecto(db);
      final o = await insertarOpcion(db, p);
      await (db.update(db.proyectos)..where((t) => t.id.equals(p))).write(
        ProyectosCompanion(opcionElegidaId: Value(o)),
      );
      await (db.delete(db.opciones)..where((t) => t.id.equals(o))).go();
      final fila = await db.select(db.proyectos).getSingle();
      expect(fila.opcionElegidaId, isNull);
    });

    test('borrar una opción deja sus fotos sin opción', () async {
      final p = await insertarProyecto(db);
      final o = await insertarOpcion(db, p);
      await db
          .into(db.fotos)
          .insert(
            FotosCompanion.insert(
              proyectoId: p,
              opcionId: Value(o),
              tipo: 'render',
              ruta: 'r.png',
              creadaEn: instanteBase,
            ),
          );
      await (db.delete(db.opciones)..where((t) => t.id.equals(o))).go();
      final f = await db.select(db.fotos).getSingle();
      expect(f.opcionId, isNull);
    });

    test('las recetas no se relacionan por llave foránea', () async {
      await db
          .into(db.recetaPorPlantilla)
          .insert(
            RecetaPorPlantillaCompanion.insert(
              plantilla: 'p',
              recetaClave: 'no_existe',
            ),
          );
      await insertarProyecto(db).then((p) => insertarOpcion(db, p));
    });
  });
}
