/// Ajustes de la app: valores sueltos por clave, más las constantes del
/// motor y los calibres (`docs/MODELO_DE_DATOS.md` §2).
library;

import 'package:drift/drift.dart';

import '../../motor/catalogo/calibres.dart';
import '../../motor/catalogo/catalogo.dart';
import '../base.dart';
import '../error_datos.dart';

/// Claves de `ajustes_app`.
abstract final class ClaveAjuste {
  static const String constantes = 'constantes';
  static const String calibres = 'calibres';
  static const String negocio = 'negocio';
  static const String condiciones = 'condiciones';
  static const String unidades = 'unidades';
  static const String tema = 'tema';
  static const String modelosIa = 'modelos_ia';
  static const String folios = 'folios';
  static const String semillas = 'semillas';

  /// Plantilla → parámetro → clave del último artículo usado.
  static const String ultimosMateriales = 'ultimos_materiales';
}

class RepositorioAjustes {
  RepositorioAjustes(this._base);

  final BaseDatos _base;

  SimpleSelectStatement<$AjustesAppTable, FilaAjuste> _de(String clave) =>
      _base.select(_base.ajustesApp)..where((t) => t.clave.equals(clave));

  /// `null` si no hay nada guardado.
  Future<Object?> leer(String clave) async =>
      (await _de(clave).getSingleOrNull())?.valorJson;

  Stream<Object?> observar(String clave) =>
      _de(clave).watchSingleOrNull().map((f) => f?.valorJson);

  Future<void> guardar(String clave, Object? valor) => _base
      .into(_base.ajustesApp)
      .insertOnConflictUpdate(
        AjustesAppCompanion.insert(clave: clave, valorJson: valor),
      );

  Future<void> quitar(String clave) => (_base.delete(
    _base.ajustesApp,
  )..where((t) => t.clave.equals(clave))).go();

  /// Las guardadas, o las de fábrica si no hay. Una constante fuera de rango
  /// o un documento dañado da error con código.
  Future<Constantes> constantes() async {
    final v = await leer(ClaveAjuste.constantes);
    if (v == null) return const Constantes();
    if (v is! Map) {
      throw const ErrorDatos('documento_invalido', detalle: 'constantes');
    }
    final Constantes c;
    try {
      c = Constantes.fromJson(v.cast<String, Object?>());
    } on TypeError {
      throw const ErrorDatos('documento_invalido', detalle: 'constantes');
    }
    final mala = c.fueraDeRango;
    if (mala != null) throw ErrorDatos('constante_invalida', detalle: mala);
    return c;
  }

  Future<void> guardarConstantes(Constantes c) async {
    final mala = c.fueraDeRango;
    if (mala != null) throw ErrorDatos('constante_invalida', detalle: mala);
    await guardar(ClaveAjuste.constantes, c.toJson());
  }

  /// Calibre → espesor en mm; por defecto, la tabla del motor.
  Future<Map<int, double>> calibres() async {
    final v = await leer(ClaveAjuste.calibres);
    if (v == null) return Map.of(calibresMm);
    ErrorDatos mal() =>
        const ErrorDatos('documento_invalido', detalle: 'calibres');
    if (v is! Map || v.isEmpty) throw mal();
    final salida = <int, double>{};
    for (final e in v.entries) {
      final k = int.tryParse('${e.key}');
      final x = e.value;
      if (k == null || x is! num || !x.isFinite || x <= 0) throw mal();
      salida[k] = x.toDouble();
    }
    return salida;
  }

  /// Espesores finitos y mayores que cero, al menos uno: si no,
  /// `valor_invalido` con el calibre en el detalle.
  Future<void> guardarCalibres(Map<int, double> c) async {
    if (c.isEmpty) {
      throw const ErrorDatos('valor_invalido', detalle: 'calibres');
    }
    for (final e in c.entries) {
      if (!e.value.isFinite || e.value <= 0) {
        throw ErrorDatos('valor_invalido', detalle: '${e.key}');
      }
    }
    await guardar(ClaveAjuste.calibres, {
      for (final e in c.entries) '${e.key}': e.value,
    });
  }
}
