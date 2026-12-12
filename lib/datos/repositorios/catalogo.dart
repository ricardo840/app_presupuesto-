/// Repositorio del catálogo: artículos con historial de precios
/// (`docs/MODELO_DE_DATOS.md` §2 y §2.1).
library;

import 'package:drift/drift.dart';

import '../../motor/catalogo/articulo.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/error_motor.dart';
import '../../motor/numeros.dart';
import '../base.dart';
import '../error_datos.dart';
import '../modelos/configuracion.dart';
import '../reloj.dart';
import 'cobro.dart';

/// Artículo de una fila, revisado con las reglas de `Articulo.fromJson`:
/// una fila dañada da `articulo_invalido`.
ArticuloGuardado _guardado(FilaArticulo f) {
  final hoja = f.hojaAnchoMm != null || f.hojaLargoMm != null;
  final articulo = Articulo.fromJson({
    'clave': f.clave,
    'nombre': f.nombre,
    'tipo': f.tipo,
    'familia': f.familia,
    'geometria': f.geometriaJson,
    'unidad_compra': f.unidadCompra,
    'largo_tramo_mm': f.largoTramoMm,
    if (hoja) 'hoja_mm': [f.hojaAnchoMm, f.hojaLargoMm],
    'peso_kg_m_manual': f.pesoKgMManual,
    'precio': f.precioCentavos / 100,
  });
  return ArticuloGuardado(
    id: f.id,
    articulo: articulo,
    precioActualizadoEn: f.precioActualizadoEn,
    proveedor: f.proveedor,
    notas: f.notas,
    esEjemplo: f.esEjemplo,
    activo: f.activo,
  );
}

/// Revisa [a] como lo hace la lectura y devuelve la copia validada.
Articulo _validar(Articulo a) {
  final numeros = [
    a.precio,
    ...a.geometria.values,
    ?a.largoTramoMm,
    ?a.hojaMm?.ancho,
    ?a.hojaMm?.largo,
    ?a.pesoKgMManual,
  ];
  if (numeros.any((x) => !x.isFinite)) {
    throw ErrorMotor('articulo_invalido', detalle: '${a.clave}: no finito');
  }
  return Articulo.fromJson(a.toJson());
}

int _porTipoYNombre(ArticuloGuardado a, ArticuloGuardado b) {
  final t = a.articulo.tipo.index.compareTo(b.articulo.tipo.index);
  if (t != 0) return t;
  final n = a.articulo.nombre.toLowerCase().compareTo(
    b.articulo.nombre.toLowerCase(),
  );
  return n != 0 ? n : a.articulo.clave.compareTo(b.articulo.clave);
}

class RepositorioCatalogo {
  RepositorioCatalogo(this._base, {Reloj ahora = relojDelSistema})
    : _ahora = ahora; // ignore: prefer_initializing_formals

  final BaseDatos _base;
  final Reloj _ahora;

  SimpleSelectStatement<$ArticulosTable, FilaArticulo> _consulta(
    bool incluirInactivos,
  ) {
    final q = _base.select(_base.articulos);
    if (!incluirInactivos) q.where((t) => t.activo.equals(true));
    return q;
  }

  List<ArticuloGuardado> _convertir(List<FilaArticulo> filas) =>
      [for (final f in filas) _guardado(f)]..sort(_porTipoYNombre);

  /// Por tipo (perfil, lámina, herraje, consumible) y nombre.
  Stream<List<ArticuloGuardado>> observar({bool incluirInactivos = false}) =>
      _consulta(incluirInactivos).watch().map(_convertir);

  Future<List<ArticuloGuardado>> listar({
    bool incluirInactivos = false,
  }) async => _convertir(await _consulta(incluirInactivos).get());

  Future<ArticuloGuardado?> porClave(String clave) async {
    final f = await (_base.select(
      _base.articulos,
    )..where((t) => t.clave.equals(clave))).getSingleOrNull();
    return f == null ? null : _guardado(f);
  }

  Future<FilaArticulo> _fila(int id) async =>
      await (_base.select(
        _base.articulos,
      )..where((t) => t.id.equals(id))).getSingleOrNull() ??
      (throw ErrorDatos('no_encontrado', detalle: 'articulo $id'));

  /// Escribe la primera fila del historial. Clave repetida: `clave_repetida`.
  Future<int> crear(
    Articulo a, {
    String? proveedor,
    String? notas,
    bool esEjemplo = false,
  }) => _base.transaction(() async {
    final v = _validar(a);
    if (await porClave(v.clave) != null) {
      throw ErrorDatos('clave_repetida', detalle: v.clave);
    }
    final ahora = _ahora();
    final cent = centavos(v.precio);
    final id = await _base
        .into(_base.articulos)
        .insert(
          ArticulosCompanion.insert(
            clave: v.clave,
            nombre: v.nombre,
            tipo: v.tipo.name,
            familia: Value(v.familia?.name),
            geometriaJson: v.geometria,
            unidadCompra: v.unidadCompra.name,
            largoTramoMm: Value(v.largoTramoMm),
            hojaAnchoMm: Value(v.hojaMm?.ancho),
            hojaLargoMm: Value(v.hojaMm?.largo),
            pesoKgMManual: Value(v.pesoKgMManual),
            precioCentavos: cent,
            precioActualizadoEn: ahora,
            proveedor: Value(proveedor),
            notas: Value(notas),
            esEjemplo: Value(esEjemplo),
          ),
        );
    await _anotarPrecio(id, cent, ahora);
    return id;
  });

  Future<void> _anotarPrecio(int id, int cent, DateTime fecha) => _base
      .into(_base.historialPrecios)
      .insert(
        HistorialPreciosCompanion.insert(
          articuloId: id,
          precioCentavos: cent,
          fecha: fecha,
        ),
      );

  /// Reemplaza todo menos la clave (`clave_inmutable`); [proveedor] y
  /// [notas] se guardan tal cual, también si son `null`. Si el precio cambia
  /// se anota en el historial; si no, la fecha del precio no se toca. Quita
  /// `es_ejemplo`.
  Future<void> editar(int id, Articulo a, {String? proveedor, String? notas}) =>
      _base.transaction(() async {
        final fila = await _fila(id);
        if (a.clave != fila.clave) {
          throw ErrorDatos('clave_inmutable', detalle: fila.clave);
        }
        final v = _validar(a);
        final ahora = _ahora();
        final cent = centavos(v.precio);
        final cambio = cent != fila.precioCentavos;
        await (_base.update(
          _base.articulos,
        )..where((t) => t.id.equals(id))).write(
          ArticulosCompanion(
            nombre: Value(v.nombre),
            tipo: Value(v.tipo.name),
            familia: Value(v.familia?.name),
            geometriaJson: Value(v.geometria),
            unidadCompra: Value(v.unidadCompra.name),
            largoTramoMm: Value(v.largoTramoMm),
            hojaAnchoMm: Value(v.hojaMm?.ancho),
            hojaLargoMm: Value(v.hojaMm?.largo),
            pesoKgMManual: Value(v.pesoKgMManual),
            precioCentavos: Value(cent),
            precioActualizadoEn: cambio ? Value(ahora) : const Value.absent(),
            proveedor: Value(proveedor),
            notas: Value(notas),
            esEjemplo: const Value(false),
          ),
        );
        if (cambio) await _anotarPrecio(id, cent, ahora);
      });

  /// Un precio distinto agrega una fila al historial; el mismo solo renueva
  /// la fecha (el usuario lo confirmó).
  Future<void> cambiarPrecio(int id, int precioCentavos) =>
      _base.transaction(() async {
        final fila = await _fila(id);
        if (precioCentavos < 0) {
          throw ErrorMotor(
            'articulo_invalido',
            detalle: '${fila.clave}: precio negativo',
          );
        }
        final ahora = _ahora();
        await (_base.update(
          _base.articulos,
        )..where((t) => t.id.equals(id))).write(
          ArticulosCompanion(
            precioCentavos: Value(precioCentavos),
            precioActualizadoEn: Value(ahora),
            esEjemplo: const Value(false),
          ),
        );
        if (precioCentavos != fila.precioCentavos) {
          await _anotarPrecio(id, precioCentavos, ahora);
        }
      });

  /// Del más nuevo al más viejo.
  Future<List<PrecioHistorico>> historial(int id) async {
    await _fila(id);
    final filas =
        await (_base.select(_base.historialPrecios)
              ..where((t) => t.articuloId.equals(id))
              ..orderBy([
                (t) => OrderingTerm.desc(t.fecha),
                (t) => OrderingTerm.desc(t.id),
              ]))
            .get();
    return [
      for (final f in filas)
        PrecioHistorico(precioCentavos: f.precioCentavos, fecha: f.fecha),
    ];
  }

  /// Claves que algo usa: opciones, casos de calibración y fórmulas de las
  /// recetas vigentes no archivadas. Cada documento se lee una vez.
  Future<Set<String>> _clavesEnUso() async {
    final usadas = <String>{};
    void recorrer(Object? v) {
      if (v is String) {
        usadas.add(v);
      } else if (v is Map) {
        v.values.forEach(recorrer);
      } else if (v is Iterable) {
        v.forEach(recorrer);
      }
    }

    final o = _base.selectOnly(_base.opciones)
      ..addColumns([_base.opciones.parametrosJson]);
    for (final fila in await o.get()) {
      recorrer(fila.readWithConverter(_base.opciones.parametrosJson));
    }
    final c = _base.selectOnly(_base.casosCalibracion)
      ..addColumns([_base.casosCalibracion.parametrosJson]);
    for (final fila in await c.get()) {
      recorrer(fila.readWithConverter(_base.casosCalibracion.parametrosJson));
    }
    usadas.addAll(
      clavesDeArticuloEnFormulas(await recetasVigentesNoArchivadas(_base)),
    );
    return usadas;
  }

  /// `true`: se borró. `false`: está en uso y solo se desactivó.
  Future<bool> borrar(int id) => _base.transaction(() async {
    final fila = await _fila(id);
    if ((await _clavesEnUso()).contains(fila.clave)) {
      await (_base.update(_base.articulos)..where((t) => t.id.equals(id)))
          .write(const ArticulosCompanion(activo: Value(false)));
      return false;
    }
    await (_base.delete(_base.articulos)..where((t) => t.id.equals(id))).go();
    return true;
  });

  Future<void> activar(int id, {required bool activo}) async {
    await _fila(id);
    await (_base.update(_base.articulos)..where((t) => t.id.equals(id))).write(
      ArticulosCompanion(activo: Value(activo)),
    );
  }

  /// Todos los artículos, también los desactivados: los borradores que los
  /// usan siguen calculando.
  Future<Catalogo> catalogoDelMotor(Constantes constantes) async => Catalogo([
    for (final g in await listar(incluirInactivos: true)) g.articulo,
  ], constantes: constantes);
}
