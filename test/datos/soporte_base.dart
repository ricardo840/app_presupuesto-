import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:linforge/datos/base.dart';

/// Base vacía en memoria; quien la pide la cierra en `tearDown`.
BaseDatos abrirEnMemoria() => BaseDatos(NativeDatabase.memory());

/// Instante fijo para las pruebas (sin reloj real).
final DateTime instanteBase = DateTime.utc(2026, 11, 13, 18);

Future<int> insertarArticulo(BaseDatos db, {String clave = 'ptr-2x2-c14'}) => db
    .into(db.articulos)
    .insert(
      ArticulosCompanion.insert(
        clave: clave,
        nombre: 'PTR 2x2 cal 14',
        tipo: 'perfil',
        geometriaJson: const <String, Object?>{'a': 50.8},
        unidadCompra: 'tramo',
        precioCentavos: 45000,
        precioActualizadoEn: instanteBase,
      ),
    );

Future<int> insertarProyecto(
  BaseDatos db, {
  String folio = '2026-0001',
  String tipoRegistro = 'trabajo',
  String? estado = 'borrador',
  int? clienteId,
}) => db
    .into(db.proyectos)
    .insert(
      ProyectosCompanion.insert(
        folio: folio,
        titulo: 'Portón',
        tipoRegistro: tipoRegistro,
        estado: Value(estado),
        clienteId: Value(clienteId),
        creadoEn: instanteBase,
        actualizadoEn: instanteBase,
      ),
    );

Future<int> insertarOpcion(BaseDatos db, int proyectoId, {int orden = 0}) => db
    .into(db.opciones)
    .insert(
      OpcionesCompanion.insert(
        proyectoId: proyectoId,
        nombre: 'Económica',
        orden: Value(orden),
        plantilla: 'porton_abatible',
        parametrosJson: const <String, Object?>{},
        datosTrabajoJson: const <String, Object?>{},
        ajustesJson: const <String, Object?>{},
        recetaClave: 'por_kilo',
        recetaVersion: 1,
        actualizadoEn: instanteBase,
      ),
    );
