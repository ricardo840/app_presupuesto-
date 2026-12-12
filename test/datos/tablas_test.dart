import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';

import 'soporte_base.dart';

void main() {
  late BaseDatos db;
  setUp(() => db = abrirEnMemoria());
  tearDown(() => db.close());

  final t1 = DateTime.utc(2026, 11, 13, 18, 0, 0, 123);
  final t2 = DateTime.utc(2026, 11, 14, 9, 30);

  group('articulos', () {
    test('guarda y lee todos sus campos', () async {
      await db
          .into(db.articulos)
          .insert(
            ArticulosCompanion.insert(
              clave: 'ptr-2x2-c14',
              nombre: 'PTR 2x2 cal 14',
              tipo: 'perfil',
              familia: const Value('tubo_cuadrado'),
              geometriaJson: const <String, Object?>{'a': 50.8, 'e': 1.9},
              unidadCompra: 'tramo',
              largoTramoMm: const Value(6100),
              hojaAnchoMm: const Value(1220),
              hojaLargoMm: const Value(2440),
              pesoKgMManual: const Value(2.5),
              precioCentavos: 45000,
              precioActualizadoEn: t1,
              proveedor: const Value('Aceros del Norte'),
              notas: const Value('con ñ y acentos: á é'),
              esEjemplo: const Value(true),
              activo: const Value(false),
            ),
          );
      final f = await db.select(db.articulos).getSingle();
      expect(f.id, 1);
      expect(f.clave, 'ptr-2x2-c14');
      expect(f.nombre, 'PTR 2x2 cal 14');
      expect(f.tipo, 'perfil');
      expect(f.familia, 'tubo_cuadrado');
      expect(f.geometriaJson, {'a': 50.8, 'e': 1.9});
      expect(f.unidadCompra, 'tramo');
      expect(f.largoTramoMm, 6100);
      expect(f.hojaAnchoMm, 1220);
      expect(f.hojaLargoMm, 2440);
      expect(f.pesoKgMManual, 2.5);
      expect(f.precioCentavos, 45000);
      expect(f.precioActualizadoEn, t1);
      expect(f.proveedor, 'Aceros del Norte');
      expect(f.notas, 'con ñ y acentos: á é');
      expect(f.esEjemplo, isTrue);
      expect(f.activo, isFalse);
    });

    test(
      'con lo mínimo, los opcionales son nulos y hay valores por defecto',
      () async {
        await insertarArticulo(db);
        final f = await db.select(db.articulos).getSingle();
        expect(f.familia, isNull);
        expect(f.largoTramoMm, isNull);
        expect(f.hojaAnchoMm, isNull);
        expect(f.hojaLargoMm, isNull);
        expect(f.pesoKgMManual, isNull);
        expect(f.proveedor, isNull);
        expect(f.notas, isNull);
        expect(f.esEjemplo, isFalse);
        expect(f.activo, isTrue);
      },
    );
  });

  group('historial_precios', () {
    test('guarda y lee todos sus campos', () async {
      final a = await insertarArticulo(db);
      await db
          .into(db.historialPrecios)
          .insert(
            HistorialPreciosCompanion.insert(
              articuloId: a,
              precioCentavos: 47000,
              fecha: t1,
            ),
          );
      final f = await db.select(db.historialPrecios).getSingle();
      expect(f.id, 1);
      expect(f.articuloId, a);
      expect(f.precioCentavos, 47000);
      expect(f.fecha, t1);
    });
  });

  group('parametros', () {
    test('guarda y lee todos sus campos', () async {
      await db
          .into(db.parametros)
          .insert(
            ParametrosCompanion.insert(
              clave: 'tarifa_hora',
              nombre: 'Tarifa por hora',
              tipo: 'numero',
              valorJson: 150.5,
              unidad: 'MXN/h',
              descripcion: 'Lo que cobra un oficial',
              esEjemplo: const Value(true),
            ),
          );
      final f = await db.select(db.parametros).getSingle();
      expect(f.clave, 'tarifa_hora');
      expect(f.nombre, 'Tarifa por hora');
      expect(f.tipo, 'numero');
      expect(f.valorJson, 150.5);
      expect(f.unidad, 'MXN/h');
      expect(f.descripcion, 'Lo que cobra un oficial');
      expect(f.esEjemplo, isTrue);
    });

    test('un valor booleano y es_ejemplo por defecto', () async {
      await db
          .into(db.parametros)
          .insert(
            ParametrosCompanion.insert(
              clave: 'con_iva',
              nombre: 'Con IVA',
              tipo: 'booleano',
              valorJson: true,
              unidad: '',
              descripcion: '',
            ),
          );
      final f = await db.select(db.parametros).getSingle();
      expect(f.valorJson, true);
      expect(f.esEjemplo, isFalse);
    });
  });

  group('campos_trabajo', () {
    test('guarda y lee todos sus campos', () async {
      await db
          .into(db.camposTrabajo)
          .insert(
            CamposTrabajoCompanion.insert(
              clave: 'altura_obra',
              nombre: 'Altura de la obra',
              tipo: 'opcion',
              opcionesJson: const Value(<Object?>['planta baja', 'piso 2']),
              defectoJson: const Value('planta baja'),
              orden: const Value(3),
            ),
          );
      final f = await db.select(db.camposTrabajo).getSingle();
      expect(f.clave, 'altura_obra');
      expect(f.tipo, 'opcion');
      expect(f.opcionesJson, ['planta baja', 'piso 2']);
      expect(f.defectoJson, 'planta baja');
      expect(f.orden, 3);
    });

    test('con lo mínimo: opciones y defecto nulos, orden 0', () async {
      await db
          .into(db.camposTrabajo)
          .insert(
            CamposTrabajoCompanion.insert(
              clave: 'soldadura',
              nombre: 'Soldadura',
              tipo: 'booleano',
            ),
          );
      final f = await db.select(db.camposTrabajo).getSingle();
      expect(f.opcionesJson, isNull);
      expect(f.defectoJson, isNull);
      expect(f.orden, 0);
    });
  });

  group('recetas', () {
    test('guarda y lee todos sus campos', () async {
      await db
          .into(db.recetas)
          .insert(
            RecetasCompanion.insert(
              clave: 'por_kilo',
              version: 2,
              nombre: 'Por kilo',
              documentoJson: const <String, Object?>{
                'version': 1,
                'conceptos': <Object?>[],
              },
              esEjemplo: const Value(true),
              archivada: const Value(true),
              creadaEn: t1,
            ),
          );
      final f = await db.select(db.recetas).getSingle();
      expect(f.clave, 'por_kilo');
      expect(f.version, 2);
      expect(f.nombre, 'Por kilo');
      expect(f.documentoJson, {'version': 1, 'conceptos': <Object?>[]});
      expect(f.esEjemplo, isTrue);
      expect(f.archivada, isTrue);
      expect(f.creadaEn, t1);
    });

    test('con lo mínimo: no es ejemplo ni está archivada', () async {
      await db
          .into(db.recetas)
          .insert(
            RecetasCompanion.insert(
              clave: 'por_m2',
              version: 1,
              nombre: 'Por m²',
              documentoJson: const <String, Object?>{},
              creadaEn: t1,
            ),
          );
      final f = await db.select(db.recetas).getSingle();
      expect(f.esEjemplo, isFalse);
      expect(f.archivada, isFalse);
    });
  });

  group('receta_por_plantilla', () {
    test('guarda y lee la asignación', () async {
      await db
          .into(db.recetaPorPlantilla)
          .insert(
            RecetaPorPlantillaCompanion.insert(
              plantilla: 'porton_abatible',
              recetaClave: 'por_kilo',
            ),
          );
      final f = await db.select(db.recetaPorPlantilla).getSingle();
      expect(f.plantilla, 'porton_abatible');
      expect(f.recetaClave, 'por_kilo');
    });
  });

  group('clientes', () {
    test('guarda y lee todos sus campos', () async {
      await db
          .into(db.clientes)
          .insert(
            ClientesCompanion.insert(
              nombre: 'José Ñandú',
              telefono: const Value('555 123 4567'),
              direccion: const Value('Calle 5 #10'),
              notas: const Value('Paga de contado'),
            ),
          );
      final f = await db.select(db.clientes).getSingle();
      expect(f.nombre, 'José Ñandú');
      expect(f.telefono, '555 123 4567');
      expect(f.direccion, 'Calle 5 #10');
      expect(f.notas, 'Paga de contado');
    });

    test('con lo mínimo, teléfono, dirección y notas son nulos', () async {
      await db
          .into(db.clientes)
          .insert(ClientesCompanion.insert(nombre: 'Ana'));
      final f = await db.select(db.clientes).getSingle();
      expect(f.telefono, isNull);
      expect(f.direccion, isNull);
      expect(f.notas, isNull);
    });
  });

  group('proyectos', () {
    test('guarda y lee todos sus campos', () async {
      final c = await db
          .into(db.clientes)
          .insert(ClientesCompanion.insert(nombre: 'Ana'));
      final p = await insertarProyecto(db);
      final o = await insertarOpcion(db, p);
      await db
          .into(db.proyectos)
          .insert(
            ProyectosCompanion.insert(
              folio: '2026-0002',
              titulo: 'Reja',
              tipoRegistro: 'trabajo',
              clienteId: Value(c),
              estado: const Value('enviado'),
              direccionObra: const Value('Av. Juárez 3'),
              notas: const Value('Urgente'),
              opcionElegidaId: Value(o),
              creadoEn: t1,
              actualizadoEn: t2,
              enviadoEn: Value(t1),
              aprobadoEn: Value(t2),
              terminadoEn: Value(t2),
            ),
          );
      final f = await (db.select(
        db.proyectos,
      )..where((t) => t.folio.equals('2026-0002'))).getSingle();
      expect(f.titulo, 'Reja');
      expect(f.tipoRegistro, 'trabajo');
      expect(f.clienteId, c);
      expect(f.estado, 'enviado');
      expect(f.direccionObra, 'Av. Juárez 3');
      expect(f.notas, 'Urgente');
      expect(f.opcionElegidaId, o);
      expect(f.creadoEn, t1);
      expect(f.actualizadoEn, t2);
      expect(f.enviadoEn, t1);
      expect(f.aprobadoEn, t2);
      expect(f.terminadoEn, t2);
    });

    test('con lo mínimo, los opcionales son nulos', () async {
      await insertarProyecto(db);
      final f = await db.select(db.proyectos).getSingle();
      expect(f.clienteId, isNull);
      expect(f.direccionObra, isNull);
      expect(f.notas, isNull);
      expect(f.opcionElegidaId, isNull);
      expect(f.enviadoEn, isNull);
      expect(f.aprobadoEn, isNull);
      expect(f.terminadoEn, isNull);
    });

    test('un modelo se guarda sin estado', () async {
      await insertarProyecto(db, tipoRegistro: 'modelo', estado: null);
      final f = await db.select(db.proyectos).getSingle();
      expect(f.estado, isNull);
    });
  });

  group('opciones', () {
    test('guarda y lee todos sus campos', () async {
      final p = await insertarProyecto(db);
      await db
          .into(db.opciones)
          .insert(
            OpcionesCompanion.insert(
              proyectoId: p,
              nombre: 'Reforzada',
              orden: const Value(2),
              plantilla: 'porton_abatible',
              parametrosJson: const <String, Object?>{'ancho': 3000},
              datosTrabajoJson: const <String, Object?>{'altura': 'piso 2'},
              ajustesJson: const <String, Object?>{'margen': 0.2},
              recetaClave: 'por_kilo',
              recetaVersion: 3,
              presentacion: const Value('conceptos'),
              acabado: const Value('galvanizado'),
              congelada: const Value(true),
              instantaneaJson: const Value(<String, Object?>{
                'version': 1,
                'resultado': <String, Object?>{},
              }),
              totalCentavos: const Value(1234500),
              actualizadoEn: t2,
            ),
          );
      final f = await db.select(db.opciones).getSingle();
      expect(f.proyectoId, p);
      expect(f.nombre, 'Reforzada');
      expect(f.orden, 2);
      expect(f.plantilla, 'porton_abatible');
      expect(f.parametrosJson, {'ancho': 3000});
      expect(f.datosTrabajoJson, {'altura': 'piso 2'});
      expect(f.ajustesJson, {'margen': 0.2});
      expect(f.recetaClave, 'por_kilo');
      expect(f.recetaVersion, 3);
      expect(f.presentacion, 'conceptos');
      expect(f.acabado, 'galvanizado');
      expect(f.congelada, isTrue);
      expect(f.instantaneaJson, {
        'version': 1,
        'resultado': <String, Object?>{},
      });
      expect(f.totalCentavos, 1234500);
      expect(f.actualizadoEn, t2);
    });

    test('con lo mínimo trae los valores por defecto', () async {
      final p = await insertarProyecto(db);
      await insertarOpcion(db, p);
      final f = await db.select(db.opciones).getSingle();
      expect(f.orden, 0);
      expect(f.presentacion, 'categorias');
      expect(f.acabado, 'negro_mate');
      expect(f.congelada, isFalse);
      expect(f.instantaneaJson, isNull);
      expect(f.totalCentavos, isNull);
    });
  });

  group('fotos', () {
    test('guarda y lee todos sus campos', () async {
      final p = await insertarProyecto(db);
      final o = await insertarOpcion(db, p);
      await db
          .into(db.fotos)
          .insert(
            FotosCompanion.insert(
              proyectoId: p,
              opcionId: Value(o),
              tipo: 'montaje',
              ruta: 'fotos/1/a.jpg',
              datosJson: const Value(<String, Object?>{
                'esquinas': <Object?>[1, 2, 3, 4],
              }),
              creadaEn: t1,
            ),
          );
      final f = await db.select(db.fotos).getSingle();
      expect(f.proyectoId, p);
      expect(f.opcionId, o);
      expect(f.tipo, 'montaje');
      expect(f.ruta, 'fotos/1/a.jpg');
      expect(f.datosJson, {
        'esquinas': <Object?>[1, 2, 3, 4],
      });
      expect(f.creadaEn, t1);
    });

    test('con lo mínimo, opción y datos son nulos', () async {
      final p = await insertarProyecto(db);
      await db
          .into(db.fotos)
          .insert(
            FotosCompanion.insert(
              proyectoId: p,
              tipo: 'lugar',
              ruta: 'fotos/1/b.jpg',
              creadaEn: t1,
            ),
          );
      final f = await db.select(db.fotos).getSingle();
      expect(f.opcionId, isNull);
      expect(f.datosJson, isNull);
    });
  });

  group('registros_horas', () {
    test('guarda y lee todos sus campos', () async {
      final p = await insertarProyecto(db);
      await db
          .into(db.registrosHoras)
          .insert(
            RegistrosHorasCompanion.insert(
              proyectoId: p,
              fecha: t1,
              horas: 7.5,
              personas: 2,
              nota: const Value('Soldadura del marco'),
            ),
          );
      final f = await db.select(db.registrosHoras).getSingle();
      expect(f.proyectoId, p);
      expect(f.fecha, t1);
      expect(f.horas, 7.5);
      expect(f.personas, 2);
      expect(f.nota, 'Soldadura del marco');
    });

    test('con lo mínimo, la nota es nula', () async {
      final p = await insertarProyecto(db);
      await db
          .into(db.registrosHoras)
          .insert(
            RegistrosHorasCompanion.insert(
              proyectoId: p,
              fecha: t1,
              horas: 1,
              personas: 1,
            ),
          );
      expect((await db.select(db.registrosHoras).getSingle()).nota, isNull);
    });
  });

  group('casos_calibracion', () {
    test('guarda y lee todos sus campos', () async {
      await db
          .into(db.casosCalibracion)
          .insert(
            CasosCalibracionCompanion.insert(
              nombre: 'Portón de la calle 5',
              plantilla: 'porton_abatible',
              parametrosJson: const <String, Object?>{'ancho': 3000},
              datosTrabajoJson: const <String, Object?>{},
              precioCobradoCentavos: 1850000,
              fecha: t1,
              notas: const Value('Cobrado con instalación'),
            ),
          );
      final f = await db.select(db.casosCalibracion).getSingle();
      expect(f.nombre, 'Portón de la calle 5');
      expect(f.plantilla, 'porton_abatible');
      expect(f.parametrosJson, {'ancho': 3000});
      expect(f.datosTrabajoJson, <String, Object?>{});
      expect(f.precioCobradoCentavos, 1850000);
      expect(f.fecha, t1);
      expect(f.notas, 'Cobrado con instalación');
    });

    test('con lo mínimo, las notas son nulas', () async {
      await db
          .into(db.casosCalibracion)
          .insert(
            CasosCalibracionCompanion.insert(
              nombre: 'x',
              plantilla: 'p',
              parametrosJson: const <String, Object?>{},
              datosTrabajoJson: const <String, Object?>{},
              precioCobradoCentavos: 0,
              fecha: t1,
            ),
          );
      expect((await db.select(db.casosCalibracion).getSingle()).notas, isNull);
    });
  });

  group('ajustes_app', () {
    test('guarda y lee valores de cualquier forma JSON', () async {
      final valores = <String, Object?>{
        'negocio': <String, Object?>{'nombre': 'Herrería Hugo', 'iva': 0.16},
        'tema': 'oscuro',
        'redondeo': 5,
        'con_iva': false,
        'listas': <Object?>[1, 'dos', null],
        'vacio': null,
      };
      for (final e in valores.entries) {
        await db
            .into(db.ajustesApp)
            .insert(
              AjustesAppCompanion.insert(clave: e.key, valorJson: e.value),
            );
      }
      for (final e in valores.entries) {
        final f = await (db.select(
          db.ajustesApp,
        )..where((t) => t.clave.equals(e.key))).getSingle();
        expect(f.valorJson, e.value, reason: e.key);
      }
    });
  });
}
