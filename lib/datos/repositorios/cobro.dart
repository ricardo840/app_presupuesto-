/// Repositorios de lo que alimenta el cobro: tarifas, campos del trabajo y
/// recetas con versiones (`docs/MODELO_DE_DATOS.md` §2 y §2.1).
library;

import 'package:drift/drift.dart';

import '../../motor/error_motor.dart';
import '../../motor/recetas/nombres.dart';
import '../../motor/recetas/receta.dart';
import '../../motor/recetas/sintaxis.dart';
import '../../motor/recetas/validacion_receta.dart';
import '../base.dart';
import '../error_datos.dart';
import '../modelos/configuracion.dart';
import '../reloj.dart';

// --- ayudas compartidas ----------------------------------------------------

ErrorDatos _noEncontrado(String que) =>
    ErrorDatos('no_encontrado', detalle: que);

ErrorDatos _fila(String que) => ErrorDatos('documento_invalido', detalle: que);

int _porTexto(String a, String b) {
  final c = a.toLowerCase().compareTo(b.toLowerCase());
  return c != 0 ? c : a.compareTo(b);
}

/// Receta de una fila: la clave, el nombre y la versión salen de la fila.
Receta _recetaDeFila(FilaReceta f) => Receta.fromJson({
  ...f.documentoJson,
  'clave': f.clave,
  'nombre': f.nombre,
  'version': f.version,
});

RecetaGuardada _guardada(FilaReceta f) => RecetaGuardada(
  id: f.id,
  receta: _recetaDeFila(f),
  esEjemplo: f.esEjemplo,
  archivada: f.archivada,
  creadaEn: f.creadaEn,
);

/// La fila de mayor versión de cada clave.
Map<String, FilaReceta> _ultimas(Iterable<FilaReceta> filas) {
  final salida = <String, FilaReceta>{};
  for (final f in filas) {
    final actual = salida[f.clave];
    if (actual == null || f.version > actual.version) salida[f.clave] = f;
  }
  return salida;
}

/// La versión vigente de cada receta no archivada (lee cada documento una
/// sola vez). Sirve a la revisión de nombres y de uso, también la del
/// catálogo.
Future<List<Receta>> recetasVigentesNoArchivadas(BaseDatos base) async {
  final filas = await base.select(base.recetas).get();
  return [
    for (final f in _ultimas(filas).values)
      if (!f.archivada) _recetaDeFila(f),
  ];
}

/// Cada fórmula y condición de [receta], ya analizadas.
Iterable<Nodo> _arboles(Receta receta) sync* {
  for (final c in receta.conceptos) {
    yield analizarFormula(c.formula);
    final cond = c.condicion;
    if (cond != null && cond.trim().isNotEmpty) yield analizarFormula(cond);
  }
}

/// Claves de recetas (ordenadas) cuyas fórmulas nombran [nombre].
List<String> _recetasQueUsan(List<Receta> recetas, String nombre) {
  final claves = <String>{};
  for (final r in recetas) {
    for (final arbol in _arboles(r)) {
      if (nombresDe(arbol).variables.containsKey(nombre)) {
        claves.add(r.clave);
        break;
      }
    }
  }
  return claves.toList()..sort();
}

/// Claves de artículo que las fórmulas consultan con `art_*("clave")`.
Set<String> clavesDeArticuloEnFormulas(List<Receta> recetas) {
  final claves = <String>{};
  void recorrer(Nodo n) {
    switch (n) {
      case NodoFuncion():
        if (n.nombre.startsWith('art_') &&
            n.argumentos.isNotEmpty &&
            n.argumentos.first is NodoCadena) {
          claves.add((n.argumentos.first as NodoCadena).valor);
        }
        n.argumentos.forEach(recorrer);
      case NodoUnario():
        recorrer(n.operando);
      case NodoBinario():
        recorrer(n.izquierdo);
        recorrer(n.derecho);
      case NodoNumero() || NodoCadena() || NodoBooleano() || NodoVariable():
        break;
    }
  }

  for (final r in recetas) {
    _arboles(r).forEach(recorrer);
  }
  return claves;
}

/// Nombres ya tomados: tarifas, campos y conceptos de las recetas vigentes no
/// archivadas (docs/MOTOR_RECETAS.md §4).
Future<Set<String>> _nombresOcupados(BaseDatos base) async {
  final ocupados = <String>{};
  for (final f in await base.select(base.parametros).get()) {
    ocupados.add(f.clave);
  }
  for (final f in await base.select(base.camposTrabajo).get()) {
    ocupados.add(f.clave);
  }
  for (final r in await recetasVigentesNoArchivadas(base)) {
    for (final c in r.conceptos) {
      ocupados.add(c.clave);
    }
  }
  return ocupados;
}

Future<void> _exigirLibre(BaseDatos base, String clave) async =>
    comprobarNombre(clave, await _nombresOcupados(base));

Future<void> _exigirSinUso(BaseDatos base, String clave) async {
  final usan = _recetasQueUsan(await recetasVigentesNoArchivadas(base), clave);
  if (usan.isNotEmpty) throw ErrorDatos('en_uso', detalle: usan.join(','));
}

// --- tarifas ---------------------------------------------------------------

/// Número finito (se guarda como `double`) o booleano, según [tipo].
Object _valorDeTarifa(TipoTarifa tipo, Object? v, String clave) {
  switch (tipo) {
    case TipoTarifa.numero:
      if (v is num && v.isFinite) return v.toDouble();
    case TipoTarifa.booleano:
      if (v is bool) return v;
  }
  throw ErrorDatos('valor_invalido', detalle: clave);
}

Tarifa _tarifa(FilaParametro f) {
  final tipo = TipoTarifa.values.asNameMap()[f.tipo];
  if (tipo == null) throw _fila('parametro ${f.clave}: tipo ${f.tipo}');
  final Object valor;
  try {
    valor = _valorDeTarifa(tipo, f.valorJson, f.clave);
  } on ErrorDatos {
    throw _fila('parametro ${f.clave}: valor no es ${tipo.name}');
  }
  return Tarifa(
    id: f.id,
    clave: f.clave,
    nombre: f.nombre,
    tipo: tipo,
    valor: valor,
    unidad: f.unidad,
    descripcion: f.descripcion,
    esEjemplo: f.esEjemplo,
  );
}

class RepositorioTarifas {
  RepositorioTarifas(this._base);

  final BaseDatos _base;

  /// Por orden de creación.
  Stream<List<Tarifa>> observar() => (_base.select(
    _base.parametros,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).watch().map(_convertir);

  Future<List<Tarifa>> listar() async => _convertir(
    await (_base.select(
      _base.parametros,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get(),
  );

  List<Tarifa> _convertir(List<FilaParametro> filas) => [
    for (final f in filas) _tarifa(f),
  ];

  /// Errores de nombre: `ErrorMotor` (`clave_invalida`, `nombre_reservado`,
  /// `nombre_duplicado`). Valor que no es de su tipo: `valor_invalido`.
  Future<int> crear({
    required String clave,
    required String nombre,
    required TipoTarifa tipo,
    required Object valor,
    String unidad = '',
    String descripcion = '',
    bool esEjemplo = false,
  }) => _base.transaction(() async {
    await _exigirLibre(_base, clave);
    final v = _valorDeTarifa(tipo, valor, clave);
    return _base
        .into(_base.parametros)
        .insert(
          ParametrosCompanion.insert(
            clave: clave,
            nombre: nombre,
            tipo: tipo.name,
            valorJson: v,
            unidad: unidad,
            descripcion: descripcion,
            esEjemplo: Value(esEjemplo),
          ),
        );
  });

  /// Lo que se omite no cambia. Editar una tarifa sembrada le quita
  /// `es_ejemplo`.
  Future<void> editar(
    int id, {
    String? nombre,
    Object? valor,
    String? unidad,
    String? descripcion,
  }) => _base.transaction(() async {
    final fila = await (_base.select(
      _base.parametros,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (fila == null) throw _noEncontrado('tarifa $id');
    final tarifa = _tarifa(fila);
    final nuevo = valor == null
        ? null
        : _valorDeTarifa(tarifa.tipo, valor, fila.clave);
    await (_base.update(_base.parametros)..where((t) => t.id.equals(id))).write(
      ParametrosCompanion(
        nombre: Value.absentIfNull(nombre),
        valorJson: Value.absentIfNull(nuevo),
        unidad: Value.absentIfNull(unidad),
        descripcion: Value.absentIfNull(descripcion),
        esEjemplo: const Value(false),
      ),
    );
  });

  /// `en_uso` (con las claves de las recetas en el detalle) si la nombra la
  /// versión vigente de alguna receta no archivada.
  Future<void> borrar(int id) => _base.transaction(() async {
    final fila = await (_base.select(
      _base.parametros,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (fila == null) throw _noEncontrado('tarifa $id');
    await _exigirSinUso(_base, fila.clave);
    await (_base.delete(_base.parametros)..where((t) => t.id.equals(id))).go();
  });

  /// Clave → valor, como lo piden las fórmulas.
  Future<Map<String, Object>> valores() async => {
    for (final t in await listar()) t.clave: t.valor,
  };
}

// --- campos del trabajo ----------------------------------------------------

/// Revisa el defecto contra el tipo y las opciones; devuelve el defecto
/// normalizado (números como `double`).
Object? _defectoDeCampo(
  TipoCampo tipo,
  List<String> opciones,
  Object? defecto,
  String clave,
) {
  Never falla() => throw ErrorDatos('valor_invalido', detalle: clave);
  if (tipo == TipoCampo.opcion) {
    if (opciones.isEmpty ||
        opciones.toSet().length != opciones.length ||
        opciones.any((o) => o.trim().isEmpty)) {
      falla();
    }
  }
  if (defecto == null) return null;
  switch (tipo) {
    case TipoCampo.numero:
      if (defecto is num && defecto.isFinite) return defecto.toDouble();
    case TipoCampo.booleano:
      if (defecto is bool) return defecto;
    case TipoCampo.opcion:
      if (defecto is String && opciones.contains(defecto)) return defecto;
  }
  falla();
}

CampoTrabajo _campo(FilaCampoTrabajo f) {
  final tipo = TipoCampo.values.asNameMap()[f.tipo];
  if (tipo == null) throw _fila('campo ${f.clave}: tipo ${f.tipo}');
  final crudas = f.opcionesJson;
  if (crudas != null && (crudas is! List || crudas.any((o) => o is! String))) {
    throw _fila('campo ${f.clave}: opciones');
  }
  final opciones = crudas == null
      ? <String>[]
      : (crudas as List).cast<String>();
  try {
    return CampoTrabajo(
      id: f.id,
      clave: f.clave,
      nombre: f.nombre,
      tipo: tipo,
      opciones: opciones,
      defecto: _defectoDeCampo(tipo, opciones, f.defectoJson, f.clave),
      orden: f.orden,
    );
  } on ErrorDatos {
    throw _fila('campo ${f.clave}: defecto u opciones no corresponden');
  }
}

class RepositorioCampos {
  RepositorioCampos(this._base);

  final BaseDatos _base;

  Stream<List<CampoTrabajo>> observar() => (_base.select(
    _base.camposTrabajo,
  )..orderBy(_porOrden)).watch().map(_convertir);

  Future<List<CampoTrabajo>> listar() async => _convertir(
    await (_base.select(_base.camposTrabajo)..orderBy(_porOrden)).get(),
  );

  static final List<OrderingTerm Function($CamposTrabajoTable)> _porOrden = [
    (t) => OrderingTerm.asc(t.orden),
    (t) => OrderingTerm.asc(t.id),
  ];

  List<CampoTrabajo> _convertir(List<FilaCampoTrabajo> filas) => [
    for (final f in filas) _campo(f),
  ];

  /// Queda al final del orden. Errores de nombre: `ErrorMotor`; defecto u
  /// opciones que no corresponden al tipo: `valor_invalido`.
  Future<int> crear({
    required String clave,
    required String nombre,
    required TipoCampo tipo,
    List<String> opciones = const [],
    Object? defecto,
  }) => _base.transaction(() async {
    await _exigirLibre(_base, clave);
    final lista = tipo == TipoCampo.opcion ? opciones : const <String>[];
    final d = _defectoDeCampo(tipo, lista, defecto, clave);
    final ultimo = await (_base.select(
      _base.camposTrabajo,
    )..orderBy([(t) => OrderingTerm.desc(t.orden)])).get();
    return _base
        .into(_base.camposTrabajo)
        .insert(
          CamposTrabajoCompanion.insert(
            clave: clave,
            nombre: nombre,
            tipo: tipo.name,
            opcionesJson: Value(tipo == TipoCampo.opcion ? lista : null),
            defectoJson: Value(d),
            orden: Value(ultimo.isEmpty ? 0 : ultimo.first.orden + 1),
          ),
        );
  });

  /// Lo que se omite no cambia; [sinDefecto] quita el defecto. El tipo y la
  /// clave no cambian.
  Future<void> editar(
    int id, {
    String? nombre,
    List<String>? opciones,
    Object? defecto,
    bool sinDefecto = false,
  }) => _base.transaction(() async {
    final fila = await (_base.select(
      _base.camposTrabajo,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (fila == null) throw _noEncontrado('campo $id');
    final actual = _campo(fila);
    final lista = actual.tipo == TipoCampo.opcion
        ? (opciones ?? actual.opciones)
        : const <String>[];
    final d = _defectoDeCampo(
      actual.tipo,
      lista,
      sinDefecto ? null : (defecto ?? actual.defecto),
      fila.clave,
    );
    await (_base.update(
      _base.camposTrabajo,
    )..where((t) => t.id.equals(id))).write(
      CamposTrabajoCompanion(
        nombre: Value.absentIfNull(nombre),
        opcionesJson: Value(actual.tipo == TipoCampo.opcion ? lista : null),
        defectoJson: Value(d),
      ),
    );
  });

  Future<void> borrar(int id) => _base.transaction(() async {
    final fila = await (_base.select(
      _base.camposTrabajo,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (fila == null) throw _noEncontrado('campo $id');
    await _exigirSinUso(_base, fila.clave);
    await (_base.delete(
      _base.camposTrabajo,
    )..where((t) => t.id.equals(id))).go();
  });

  /// [ids] debe traer todos los campos, cada uno una vez.
  Future<void> reordenar(List<int> ids) => _base.transaction(() async {
    final existentes = {
      for (final f in await _base.select(_base.camposTrabajo).get()) f.id,
    };
    if (ids.toSet().length != existentes.length ||
        ids.length != existentes.length ||
        !existentes.containsAll(ids)) {
      throw const ErrorDatos('valor_invalido', detalle: 'ids');
    }
    for (var i = 0; i < ids.length; i++) {
      await (_base.update(_base.camposTrabajo)
            ..where((t) => t.id.equals(ids[i])))
          .write(CamposTrabajoCompanion(orden: Value(i)));
    }
  });

  /// Clave → valor con que arranca un trabajo nuevo.
  Future<Map<String, Object>> valoresIniciales() async => {
    for (final c in await listar()) c.clave: c.valorInicial,
  };
}

// --- recetas ---------------------------------------------------------------

Receta _conVersion(Receta r, int version) => Receta(
  clave: r.clave,
  nombre: r.nombre,
  version: version,
  descripcion: r.descripcion,
  redondeoTotal: r.redondeoTotal,
  conceptos: r.conceptos,
);

class RepositorioRecetas {
  RepositorioRecetas(this._base, {Reloj ahora = relojDelSistema})
    : _ahora = ahora; // ignore: prefer_initializing_formals

  final BaseDatos _base;
  final Reloj _ahora;

  /// Solo la última versión de cada clave, por nombre.
  Stream<List<RecetaGuardada>> observar({bool incluirArchivadas = false}) =>
      _base
          .select(_base.recetas)
          .watch()
          .map((filas) => _vigentes(filas, incluirArchivadas));

  Future<List<RecetaGuardada>> listar({bool incluirArchivadas = false}) async =>
      _vigentes(await _base.select(_base.recetas).get(), incluirArchivadas);

  List<RecetaGuardada> _vigentes(List<FilaReceta> filas, bool archivadas) {
    final lista = [
      for (final f in _ultimas(filas).values)
        if (archivadas || !f.archivada) _guardada(f),
    ];
    lista.sort((a, b) => _porTexto(a.receta.nombre, b.receta.nombre));
    return lista;
  }

  Future<FilaReceta?> _ultima(String clave) =>
      (_base.select(_base.recetas)
            ..where((t) => t.clave.equals(clave))
            ..orderBy([(t) => OrderingTerm.desc(t.version)])
            ..limit(1))
          .getSingleOrNull();

  /// La última versión, esté archivada o no.
  Future<RecetaGuardada?> vigente(String clave) async {
    final f = await _ultima(clave);
    return f == null ? null : _guardada(f);
  }

  Future<RecetaGuardada?> version(String clave, int version) async {
    final f =
        await (_base.select(_base.recetas)
              ..where((t) => t.clave.equals(clave) & t.version.equals(version)))
            .getSingleOrNull();
    return f == null ? null : _guardada(f);
  }

  /// De la más nueva a la más vieja.
  Future<List<RecetaGuardada>> versiones(String clave) async => [
    for (final f
        in await (_base.select(_base.recetas)
              ..where((t) => t.clave.equals(clave))
              ..orderBy([(t) => OrderingTerm.desc(t.version)]))
            .get())
      _guardada(f),
  ];

  /// Valida con las tarifas y campos vigentes y guarda la versión 1 o la
  /// siguiente; ignora `r.version`. Si es igual a la última, no crea otra y
  /// devuelve esa. Los errores de la receta salen como `ErrorMotor`.
  Future<RecetaGuardada> guardar(Receta r, {bool esEjemplo = false}) =>
      _base.transaction(() async {
        if (!esClaveValida(r.clave)) {
          throw ErrorMotor('clave_invalida', detalle: r.clave);
        }
        validarReceta(
          r,
          parametros: await RepositorioTarifas(_base).valores(),
          datosTrabajo: await RepositorioCampos(_base).valoresIniciales(),
        );
        final ultima = await _ultima(r.clave);
        if (ultima != null &&
            _recetaDeFila(ultima) == _conVersion(r, ultima.version)) {
          return _guardada(ultima);
        }
        final version = ultima == null ? 1 : ultima.version + 1;
        final id = await _base
            .into(_base.recetas)
            .insert(
              RecetasCompanion.insert(
                clave: r.clave,
                version: version,
                nombre: r.nombre,
                documentoJson: _conVersion(r, version).toJson(),
                esEjemplo: Value(esEjemplo),
                // Una receta archivada sigue archivada con su versión nueva.
                archivada: Value(ultima?.archivada ?? false),
                creadaEn: _ahora(),
              ),
            );
        final fila = await (_base.select(
          _base.recetas,
        )..where((t) => t.id.equals(id))).getSingle();
        return _guardada(fila);
      });

  /// Afecta a todas sus versiones. No se archiva una asignada a una
  /// plantilla: `en_uso`, con las plantillas en el detalle.
  Future<void> archivar(String clave, {required bool archivada}) =>
      _base.transaction(() async {
        if (await _ultima(clave) == null) throw _noEncontrado('receta $clave');
        if (archivada) {
          final plantillas = [
            for (final f in await (_base.select(
              _base.recetaPorPlantilla,
            )..where((t) => t.recetaClave.equals(clave))).get())
              f.plantilla,
          ]..sort();
          if (plantillas.isNotEmpty) {
            throw ErrorDatos('en_uso', detalle: plantillas.join(','));
          }
        }
        await (_base.update(_base.recetas)..where((t) => t.clave.equals(clave)))
            .write(RecetasCompanion(archivada: Value(archivada)));
      });

  /// La receta debe existir y no estar archivada (`no_encontrado` o
  /// `valor_invalido`).
  Future<void> asignar(String plantilla, String recetaClave) =>
      _base.transaction(() async {
        final ultima = await _ultima(recetaClave);
        if (ultima == null) throw _noEncontrado('receta $recetaClave');
        if (ultima.archivada) {
          throw ErrorDatos('valor_invalido', detalle: recetaClave);
        }
        await _base
            .into(_base.recetaPorPlantilla)
            .insertOnConflictUpdate(
              RecetaPorPlantillaCompanion.insert(
                plantilla: plantilla,
                recetaClave: recetaClave,
              ),
            );
      });

  Future<Map<String, String>> asignaciones() async => {
    for (final f in await _base.select(_base.recetaPorPlantilla).get())
      f.plantilla: f.recetaClave,
  };

  Future<RecetaGuardada?> paraPlantilla(String plantilla) async {
    final f = await (_base.select(
      _base.recetaPorPlantilla,
    )..where((t) => t.plantilla.equals(plantilla))).getSingleOrNull();
    return f == null ? null : vigente(f.recetaClave);
  }
}
