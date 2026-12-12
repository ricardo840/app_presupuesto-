/// Lectura segura de JSON para los `fromJson` del resultado de un presupuesto:
/// cualquier dato mal formado da `resultado_invalido` con su ruta en `detalle`
/// y nunca un `TypeError`.
library;

import 'error_motor.dart';

/// Falla con `resultado_invalido`; [ruta] dice dónde, por ejemplo
/// `medicion.cortes.ptr-2x2-c14.barras[0]`.
Never jsonInvalido(String ruta) =>
    throw ErrorMotor('resultado_invalido', detalle: ruta);

/// Ruta de [campo] dentro de [base] (que puede estar vacía).
String rutaJson(String base, String campo) =>
    base.isEmpty ? campo : '$base.$campo';

/// Mapa con claves de texto, copiado.
Map<String, Object?> mapaJson(Object? v, String ruta) {
  if (v is! Map) jsonInvalido(ruta);
  final salida = <String, Object?>{};
  for (final e in v.entries) {
    final k = e.key;
    if (k is! String) jsonInvalido(ruta);
    salida[k] = e.value;
  }
  return salida;
}

/// Lista de [v].
List<Object?> listaJson(Object? v, String ruta) {
  if (v is! List) jsonInvalido(ruta);
  return v;
}

/// Texto de [v].
String textoValor(Object? v, String ruta) {
  if (v is! String) jsonInvalido(ruta);
  return v;
}

/// Entero exacto: acepta `3` y `3.0`, no `3.5` ni un valor que ya no cabe exacto.
int enteroValor(Object? v, String ruta) {
  if (v is! num || !v.isFinite || v.abs() >= 9007199254740992) {
    jsonInvalido(ruta);
  }
  final n = v.toInt();
  if (n != v) jsonInvalido(ruta);
  return n;
}

/// Decimal de un `num` finito.
double realValor(Object? v, String ruta) {
  if (v is! num || !v.isFinite) jsonInvalido(ruta);
  return v.toDouble();
}

/// Valor de JSON sin nulos: número, texto, booleano, lista o mapa de esos.
Object valorJson(Object? v, String ruta) {
  if (v is num || v is String || v is bool) return v!;
  if (v is List) {
    return [for (var i = 0; i < v.length; i++) valorJson(v[i], '$ruta[$i]')];
  }
  if (v is Map) {
    return {
      for (final e in mapaJson(v, ruta).entries)
        e.key: valorJson(e.value, rutaJson(ruta, e.key)),
    };
  }
  jsonInvalido(ruta);
}

/// Campo [k] de [json] como texto.
String textoJson(Map<String, Object?> json, String k, String base) =>
    textoValor(json[k], rutaJson(base, k));

/// Campo [k] como texto; ausente o `null` da `null`.
String? textoJsonOpc(Map<String, Object?> json, String k, String base) =>
    json[k] == null ? null : textoValor(json[k], rutaJson(base, k));

/// Campo [k] como entero.
int enteroJson(Map<String, Object?> json, String k, String base) =>
    enteroValor(json[k], rutaJson(base, k));

/// Campo [k] como entero; ausente o `null` da `null`.
int? enteroJsonOpc(Map<String, Object?> json, String k, String base) =>
    json[k] == null ? null : enteroValor(json[k], rutaJson(base, k));

/// Campo [k] como decimal.
double realJson(Map<String, Object?> json, String k, String base) =>
    realValor(json[k], rutaJson(base, k));

/// Campo [k] como mapa.
Map<String, Object?> mapaCampo(
  Map<String, Object?> json,
  String k,
  String base,
) => mapaJson(json[k], rutaJson(base, k));

/// Campo [k] como valor de [valores] por su nombre.
T enumJson<T extends Enum>(
  List<T> valores,
  Map<String, Object?> json,
  String k,
  String base,
) {
  final nombre = textoJson(json, k, base);
  for (final e in valores) {
    if (e.name == nombre) return e;
  }
  jsonInvalido(rutaJson(base, k));
}

/// Elementos de la lista del campo [k], cada uno leído con [f] como mapa.
List<T> listaDeMapas<T>(
  Map<String, Object?> json,
  String k,
  String base,
  T Function(Map<String, Object?> json, String ruta) f,
) {
  final ruta = rutaJson(base, k);
  final l = listaJson(json[k], ruta);
  return [
    for (var i = 0; i < l.length; i++)
      f(mapaJson(l[i], '$ruta[$i]'), '$ruta[$i]'),
  ];
}

/// Mapa texto → entero del campo [k].
Map<String, int> conteosJson(Map<String, Object?> json, String k, String base) {
  final ruta = rutaJson(base, k);
  return {
    for (final e in mapaJson(json[k], ruta).entries)
      e.key: enteroValor(e.value, rutaJson(ruta, e.key)),
  };
}
