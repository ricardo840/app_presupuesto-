import 'dart:convert';

import 'package:drift/drift.dart';

import 'error_datos.dart';

/// Versión del sobre de documentos que esta app sabe leer.
const int versionSobre = 1;

/// Fecha como texto ISO 8601 en UTC con milisegundos
/// (`2026-11-13T18:00:00.000Z`). Ordenar el texto es ordenar en el tiempo.
class FechaUtc extends TypeConverter<DateTime, String> {
  const FechaUtc();

  @override
  String toSql(DateTime value) =>
      // Pasar por milisegundos trunca los microsegundos y garantiza los tres
      // decimales; `toIso8601String` con microsegundos escribiría seis.
      DateTime.fromMillisecondsSinceEpoch(
        value.millisecondsSinceEpoch,
        isUtc: true,
      ).toIso8601String();

  @override
  DateTime fromSql(String fromDb) =>
      DateTime.tryParse(fromDb)?.toUtc() ??
      (throw ErrorDatos('documento_invalido', detalle: 'fecha $fromDb'));
}

Object? _decodificar(String texto) {
  try {
    return jsonDecode(texto);
  } on FormatException catch (e) {
    throw ErrorDatos('documento_invalido', detalle: e.message);
  }
}

Map<String, Object?> _comoObjeto(Object? valor, String que) {
  if (valor is Map<String, dynamic>) return Map<String, Object?>.of(valor);
  throw ErrorDatos('documento_invalido', detalle: '$que no es un objeto');
}

/// Documento guardado como `{"version":1,"datos":{…}}`. Al leer devuelve solo
/// `datos`; el sobre evita chocar con la `version` propia de una receta.
class DocumentoJson extends TypeConverter<Map<String, Object?>, String> {
  const DocumentoJson();

  @override
  String toSql(Map<String, Object?> value) =>
      jsonEncode(<String, Object?>{'version': versionSobre, 'datos': value});

  @override
  Map<String, Object?> fromSql(String fromDb) {
    final sobre = _comoObjeto(_decodificar(fromDb), 'el documento');
    final version = sobre['version'];
    // Sin versión se lee como la 1: tolerancia con lo que falta.
    if (version is num && version > versionSobre) {
      throw ErrorDatos('documento_mas_nuevo', detalle: '$version');
    }
    return _comoObjeto(sobre['datos'], 'datos');
  }
}

/// Un valor JSON suelto, sin sobre: número, booleano, texto, lista, mapa o
/// `null`.
class ValorJson extends TypeConverter<Object?, String> {
  const ValorJson();

  @override
  String toSql(Object? value) => jsonEncode(value);

  @override
  Object? fromSql(String fromDb) => _decodificar(fromDb);
}

/// Valor JSON suelto para columnas que admiten NULL de SQL. Ahí NULL ya es
/// "sin valor", así que el valor guardado no puede ser JSON `null`; envuélvelo
/// con `NullAwareTypeConverter.wrap`.
class ValorJsonOpcional extends TypeConverter<Object, String> {
  const ValorJsonOpcional();

  @override
  String toSql(Object value) => jsonEncode(value);

  @override
  Object fromSql(String fromDb) =>
      _decodificar(fromDb) ??
      (throw const ErrorDatos(
        'documento_invalido',
        detalle: 'se esperaba un valor, no null',
      ));
}

/// Instantánea de una opción congelada: el mapa completo, que ya trae su
/// propia `version` (docs/MODELO_DE_DATOS.md §4).
class InstantaneaJson extends TypeConverter<Map<String, Object?>, String> {
  const InstantaneaJson();

  @override
  String toSql(Map<String, Object?> value) => jsonEncode(value);

  @override
  Map<String, Object?> fromSql(String fromDb) =>
      _comoObjeto(_decodificar(fromDb), 'la instantánea');
}
