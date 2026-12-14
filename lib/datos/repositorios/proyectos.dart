import 'package:drift/drift.dart';

import '../../motor/error_motor.dart';
import '../../motor/recetas/presentacion.dart';
import '../../motor/recetas/receta.dart';
import '../base.dart';
import '../error_datos.dart';
import '../estados.dart';
import '../modelos/proyecto.dart';
import '../presupuestos.dart';
import '../reloj.dart';
import 'clientes.dart' show normalizarBusqueda;

/// Clave de `ajustes_app` con el contador de folios por año: `{"2026": 12}`.
const _claveFolios = 'folios';

Never _filaInvalida(String tabla, String columna) =>
    throw ErrorDatos('fila_invalida', detalle: '$tabla.$columna');

String _titulo(String valor, String campo) {
  final t = valor.trim();
  if (t.isEmpty) throw ErrorDatos('valor_invalido', detalle: campo);
  return t;
}

String? _opcional(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

/// Ruta relativa a la carpeta de la app: sin vacío, raíz, unidad, `\\` ni `..`.
void _rutaValida(String ruta) {
  final mala =
      ruta.trim().isEmpty ||
      ruta.startsWith('/') ||
      ruta.contains(r'\') ||
      RegExp(r'^[A-Za-z]:').hasMatch(ruta) ||
      ruta.split('/').contains('..');
  if (mala) throw const ErrorDatos('valor_invalido', detalle: 'ruta');
}

Proyecto _aProyecto(FilaProyecto f) {
  final tipo = TipoRegistro.porClave(f.tipoRegistro);
  if (tipo == null) _filaInvalida('proyectos', 'tipo_registro');
  final EstadoTrabajo? estado;
  if (f.estado == null) {
    estado = null;
  } else {
    estado = EstadoTrabajo.porClave(f.estado);
    if (estado == null) _filaInvalida('proyectos', 'estado');
  }
  // Un trabajo sin estado o un modelo con estado no debería existir.
  if ((tipo == TipoRegistro.trabajo) != (estado != null)) {
    _filaInvalida('proyectos', 'estado');
  }
  return Proyecto(
    id: f.id,
    folio: f.folio,
    titulo: f.titulo,
    tipo: tipo,
    estado: estado,
    clienteId: f.clienteId,
    direccionObra: f.direccionObra,
    notas: f.notas,
    opcionElegidaId: f.opcionElegidaId,
    creadoEn: f.creadoEn,
    actualizadoEn: f.actualizadoEn,
    enviadoEn: f.enviadoEn,
    aprobadoEn: f.aprobadoEn,
    terminadoEn: f.terminadoEn,
  );
}

Opcion _aOpcion(FilaOpcion f) {
  final presentacion = ModoPresentacion.values
      .where((m) => m.name == f.presentacion)
      .firstOrNull;
  if (presentacion == null) _filaInvalida('opciones', 'presentacion');
  final Ajustes ajustes;
  try {
    ajustes = Ajustes.fromJson(f.ajustesJson);
  } on ErrorMotor {
    _filaInvalida('opciones', 'ajustes_json');
  }
  return Opcion(
    id: f.id,
    proyectoId: f.proyectoId,
    orden: f.orden,
    congelada: f.congelada,
    instantanea: f.instantaneaJson,
    actualizadoEn: f.actualizadoEn,
    datos: DatosOpcion(
      nombre: f.nombre,
      plantilla: f.plantilla,
      parametros: f.parametrosJson,
      datosTrabajo: f.datosTrabajoJson,
      ajustes: ajustes,
      recetaClave: f.recetaClave,
      recetaVersion: f.recetaVersion,
      presentacion: presentacion,
      acabado: f.acabado,
      totalCentavos: f.totalCentavos,
    ),
  );
}

Foto _aFoto(FilaFoto f) {
  final tipo = TipoFoto.porClave(f.tipo);
  if (tipo == null) _filaInvalida('fotos', 'tipo');
  return Foto(
    id: f.id,
    proyectoId: f.proyectoId,
    opcionId: f.opcionId,
    tipo: tipo,
    ruta: f.ruta,
    datos: f.datosJson,
    creadaEn: f.creadaEn,
  );
}

RegistroHoras _aHoras(FilaRegistroHoras f) => RegistroHoras(
  id: f.id,
  proyectoId: f.proyectoId,
  fecha: f.fecha,
  horas: f.horas,
  personas: f.personas,
  nota: f.nota,
);

/// Clientes aparte, proyectos, opciones, fotos y horas
/// (docs/MODELO_DE_DATOS.md §2, §2.1 y §3).
class RepositorioProyectos {
  RepositorioProyectos(this._base, {Reloj ahora = relojDelSistema})
    : _ahora = ahora; // ignore: prefer_initializing_formals

  final BaseDatos _base;
  final Reloj _ahora;

  // ---------------------------------------------------------------- lectura

  Future<FilaProyecto> _fila(int id) async {
    final f = await (_base.select(
      _base.proyectos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (f == null) throw ErrorDatos('no_encontrado', detalle: 'proyecto $id');
    return f;
  }

  Future<FilaOpcion> _filaOpcion(int id) async {
    final f = await (_base.select(
      _base.opciones,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (f == null) throw ErrorDatos('no_encontrado', detalle: 'opcion $id');
    return f;
  }

  Future<Proyecto?> porId(int id) async {
    final f = await (_base.select(
      _base.proyectos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return f == null ? null : _aProyecto(f);
  }

  Stream<Proyecto?> observar(int id) =>
      (_base.select(_base.proyectos)..where((t) => t.id.equals(id)))
          .watchSingleOrNull()
          .map((f) => f == null ? null : _aProyecto(f));

  /// Más reciente primero. `estados` nulo no filtra; vacío no deja pasar nada.
  /// `texto` busca en folio, título y cliente, sin acentos ni mayúsculas.
  /// Una sola consulta: el conteo y el total salen de subconsultas.
  Stream<List<ResumenProyecto>> observarLista({
    TipoRegistro? tipo,
    Set<EstadoTrabajo>? estados,
    String? texto,
  }) {
    final condiciones = <String>[];
    final variables = <Variable>[];
    if (tipo != null) {
      condiciones.add('p.tipo_registro = ?');
      variables.add(Variable.withString(tipo.clave));
    }
    if (estados != null) {
      if (estados.isEmpty) {
        condiciones.add('0');
      } else {
        condiciones.add(
          'p.estado IN (${List.filled(estados.length, '?').join(',')})',
        );
        variables.addAll(estados.map((e) => Variable.withString(e.clave)));
      }
    }
    final donde = condiciones.isEmpty
        ? ''
        : 'WHERE ${condiciones.join(' AND ')}';
    final q = normalizarBusqueda((texto ?? '').trim());
    return _base
        .customSelect(
          'SELECT p.*, c.nombre AS cliente_nombre, '
          '(SELECT COUNT(*) FROM opciones o WHERE o.proyecto_id = p.id) '
          'AS n_opciones, '
          '(SELECT o.total_centavos FROM opciones o '
          'WHERE o.proyecto_id = p.id '
          'ORDER BY (o.id = p.opcion_elegida_id) DESC, o.orden, o.id LIMIT 1) '
          'AS total '
          'FROM proyectos p LEFT JOIN clientes c ON c.id = p.cliente_id '
          '$donde ORDER BY p.actualizado_en DESC, p.id DESC',
          variables: variables,
          readsFrom: {_base.proyectos, _base.opciones, _base.clientes},
        )
        .watch()
        .map((filas) {
          final lista = <ResumenProyecto>[];
          for (final r in filas) {
            final p = _aProyecto(_base.proyectos.map(r.data));
            final cliente = r.read<String?>('cliente_nombre');
            if (q.isNotEmpty) {
              final pajar = normalizarBusqueda(
                '${p.folio}\n${p.titulo}\n${cliente ?? ''}',
              );
              if (!pajar.contains(q)) continue;
            }
            lista.add(
              ResumenProyecto(
                proyecto: p,
                cliente: cliente,
                opciones: r.read<int>('n_opciones'),
                totalCentavos: r.read<int?>('total'),
              ),
            );
          }
          return lista;
        });
  }

  // ------------------------------------------------------------- escritura

  /// Renueva `actualizado_en` con el mismo instante que usó la operación.
  Future<void> _tocar(int id, DateTime ahora) =>
      (_base.update(_base.proyectos)..where((t) => t.id.equals(id))).write(
        ProyectosCompanion(actualizadoEn: Value(ahora)),
      );

  /// Estado del proyecto (null en un modelo); falla si no existe.
  Future<Proyecto> _proyecto(int id) async => _aProyecto(await _fila(id));

  Future<void> _existeCliente(int id) async {
    final f = await (_base.select(
      _base.clientes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (f == null) throw ErrorDatos('no_encontrado', detalle: 'cliente $id');
  }

  /// Siguiente folio `AAAA-NNNN` del año local; se llama dentro de una
  /// transacción. Si el contador falta o quedó atrás (un respaldo), manda el
  /// mayor folio existente del año.
  Future<String> _siguienteFolio(DateTime ahora) async {
    final anio = ahora.toLocal().year;
    final fila = await (_base.select(
      _base.ajustesApp,
    )..where((t) => t.clave.equals(_claveFolios))).getSingleOrNull();
    final contadores = <String, Object?>{};
    final guardado = fila?.valorJson;
    if (guardado is Map) {
      for (final e in guardado.entries) {
        contadores['${e.key}'] = e.value;
      }
    }
    final c = contadores['$anio'];
    var mayor = c is num ? c.toInt() : 0;
    final existentes = await (_base.select(
      _base.proyectos,
    )..where((t) => t.folio.like('$anio-%'))).get();
    for (final p in existentes) {
      final n = int.tryParse(p.folio.substring('$anio-'.length));
      if (n != null && n > mayor) mayor = n;
    }
    final siguiente = mayor + 1;
    contadores['$anio'] = siguiente;
    await _base
        .into(_base.ajustesApp)
        .insertOnConflictUpdate(
          AjustesAppCompanion.insert(
            clave: _claveFolios,
            valorJson: contadores,
          ),
        );
    return '$anio-${siguiente.toString().padLeft(4, '0')}';
  }

  OpcionesCompanion _companionOpcion(
    DatosOpcion d, {
    int? proyectoId,
    int? orden,
    required DateTime ahora,
  }) => OpcionesCompanion(
    proyectoId: proyectoId == null ? const Value.absent() : Value(proyectoId),
    orden: orden == null ? const Value.absent() : Value(orden),
    nombre: Value(_titulo(d.nombre, 'nombre')),
    plantilla: Value(d.plantilla),
    parametrosJson: Value(d.parametros),
    datosTrabajoJson: Value(d.datosTrabajo),
    ajustesJson: Value(d.ajustes.toJson()),
    recetaClave: Value(d.recetaClave),
    recetaVersion: Value(d.recetaVersion),
    presentacion: Value(d.presentacion.name),
    acabado: Value(d.acabado),
    totalCentavos: Value(d.totalCentavos),
    actualizadoEn: Value(ahora),
  );

  /// Crea el proyecto junto con su primera opción, o ninguno de los dos.
  Future<Proyecto> crear({
    required String titulo,
    required TipoRegistro tipo,
    required DatosOpcion opcion,
    int? clienteId,
    String? direccionObra,
    String? notas,
  }) async {
    final t = _titulo(titulo, 'titulo');
    _titulo(opcion.nombre, 'nombre');
    return _base.transaction(() async {
      if (clienteId != null) await _existeCliente(clienteId);
      final ahora = _ahora();
      final folio = await _siguienteFolio(ahora);
      final id = await _base
          .into(_base.proyectos)
          .insert(
            ProyectosCompanion.insert(
              folio: folio,
              titulo: t,
              tipoRegistro: tipo.clave,
              estado: Value(
                tipo == TipoRegistro.trabajo
                    ? EstadoTrabajo.borrador.clave
                    : null,
              ),
              clienteId: Value(clienteId),
              direccionObra: Value(_opcional(direccionObra)),
              notas: Value(_opcional(notas)),
              creadoEn: ahora,
              actualizadoEn: ahora,
            ),
          );
      await _base
          .into(_base.opciones)
          .insert(
            _companionOpcion(opcion, proyectoId: id, orden: 0, ahora: ahora),
          );
      return _aProyecto(await _fila(id));
    });
  }

  /// Un parámetro en `null` no cambia nada. Para dejar en blanco la dirección
  /// o las notas, pasa texto vacío; el cliente se quita con
  /// `quitarCliente: true` (y se cambia con `clienteId`).
  Future<void> editar(
    int id, {
    String? titulo,
    int? clienteId,
    bool quitarCliente = false,
    String? direccionObra,
    String? notas,
  }) => _base.transaction(() async {
    await _fila(id);
    if (clienteId != null) await _existeCliente(clienteId);
    await (_base.update(_base.proyectos)..where((t) => t.id.equals(id))).write(
      ProyectosCompanion(
        titulo: titulo == null
            ? const Value.absent()
            : Value(_titulo(titulo, 'titulo')),
        clienteId: quitarCliente
            ? const Value(null)
            : (clienteId == null ? const Value.absent() : Value(clienteId)),
        direccionObra: direccionObra == null
            ? const Value.absent()
            : Value(_opcional(direccionObra)),
        notas: notas == null ? const Value.absent() : Value(_opcional(notas)),
        actualizadoEn: Value(_ahora()),
      ),
    );
  });

  /// Devuelve las rutas de fotos que ya nadie usa, para borrarlas del disco.
  Future<List<String>> borrar(int id) => _base.transaction(() async {
    await _fila(id);
    final fotos = await (_base.select(
      _base.fotos,
    )..where((t) => t.proyectoId.equals(id))).get();
    final rutas = {for (final f in fotos) f.ruta};
    await (_base.delete(_base.proyectos)..where((t) => t.id.equals(id))).go();
    if (rutas.isEmpty) return <String>[];
    final aun = await (_base.select(
      _base.fotos,
    )..where((t) => t.ruta.isIn(rutas))).get();
    final libres = rutas.difference({for (final f in aun) f.ruta});
    return libres.toList()..sort();
  });

  Future<void> cambiarEstado(int id, EstadoTrabajo nuevo) =>
      _base.transaction(() async {
        final f = await _fila(id);
        final actual = _aProyecto(f).estado;
        if (actual == null) {
          // Un modelo no tiene estado.
          throw ErrorDatos(
            'transicion_invalida',
            detalle: 'modelo → ${nuevo.clave}',
          );
        }
        comprobarTransicion(actual, nuevo);
        if (nuevo == EstadoTrabajo.aprobado && f.opcionElegidaId == null) {
          throw ErrorDatos('falta_elegir_opcion', detalle: 'proyecto $id');
        }
        // Congelar vive aquí, en la misma transacción: no hay forma de
        // enviar sin congelar (docs/MODELO_DE_DATOS.md §4).
        final ahora = _ahora();
        final calculador = CalculadorOpciones(_base);
        final porCongelar = <(int, Congelacion)>[];
        if (nuevo == EstadoTrabajo.enviado) {
          final todas = await opciones(id);
          var validas = 0;
          for (final o in todas) {
            if (o.congelada) {
              if (o.datos.totalCentavos != null) validas++;
              continue;
            }
            final c = await calculador.preparar(o, ahora);
            if (!c.hayErrores) validas++;
            porCongelar.add((o.id, c));
          }
          if (validas == 0) {
            throw ErrorDatos('sin_opciones_validas', detalle: 'proyecto $id');
          }
        } else if (nuevo == EstadoTrabajo.aprobado) {
          final e = (await opcion(f.opcionElegidaId!))!;
          if (e.congelada) {
            if (e.datos.totalCentavos == null) {
              throw ErrorDatos('opcion_con_errores', detalle: 'opcion ${e.id}');
            }
          } else {
            final c = await calculador.preparar(e, ahora);
            if (c.hayErrores) {
              throw ErrorDatos('opcion_con_errores', detalle: 'opcion ${e.id}');
            }
            porCongelar.add((e.id, c));
          }
        }
        for (final (opcionId, c) in porCongelar) {
          await calculador.escribir(opcionId, c);
        }
        await (_base.update(
          _base.proyectos,
        )..where((t) => t.id.equals(id))).write(
          ProyectosCompanion(
            estado: Value(nuevo.clave),
            actualizadoEn: Value(ahora),
            enviadoEn: nuevo == EstadoTrabajo.enviado
                ? Value(ahora)
                : const Value.absent(),
            aprobadoEn: nuevo == EstadoTrabajo.aprobado
                ? Value(ahora)
                : const Value.absent(),
            terminadoEn: nuevo == EstadoTrabajo.terminado
                ? Value(ahora)
                : const Value.absent(),
          ),
        );
      });

  /// Para un trabajo ya enviado con opciones nuevas: congela solo esas y
  /// renueva `enviado_en`. Sin opciones nuevas no hace nada.
  Future<void> reenviar(int id) => _base.transaction(() async {
    final p = _aProyecto(await _fila(id));
    if (p.estado != EstadoTrabajo.enviado) {
      throw ErrorDatos(
        'transicion_invalida',
        detalle: '${p.estado?.clave ?? 'modelo'} → enviado',
      );
    }
    final nuevas = [
      for (final o in await opciones(id))
        if (!o.congelada) o,
    ];
    if (nuevas.isEmpty) return;
    final ahora = _ahora();
    final calculador = CalculadorOpciones(_base);
    final listas = <(int, Congelacion)>[
      for (final o in nuevas) (o.id, await calculador.preparar(o, ahora)),
    ];
    for (final (opcionId, c) in listas) {
      await calculador.escribir(opcionId, c);
    }
    await (_base.update(_base.proyectos)..where((t) => t.id.equals(id))).write(
      ProyectosCompanion(enviadoEn: Value(ahora), actualizadoEn: Value(ahora)),
    );
  });

  /// Solo en borrador (como preferencia) o enviado; un modelo siempre puede.
  Future<void> elegirOpcion(int id, int? opcionId) =>
      _base.transaction(() async {
        final p = _aProyecto(await _fila(id));
        final e = p.estado;
        if (e != null &&
            e != EstadoTrabajo.borrador &&
            e != EstadoTrabajo.enviado) {
          throw ErrorDatos('proyecto_cerrado', detalle: e.clave);
        }
        if (opcionId != null) {
          final o = await _filaOpcion(opcionId);
          if (o.proyectoId != id) {
            throw ErrorDatos('opcion_ajena', detalle: 'opcion $opcionId');
          }
          if (o.congelada && o.totalCentavos == null) {
            throw ErrorDatos('opcion_con_errores', detalle: 'opcion $opcionId');
          }
        }
        await (_base.update(
          _base.proyectos,
        )..where((t) => t.id.equals(id))).write(
          ProyectosCompanion(
            opcionElegidaId: Value(opcionId),
            actualizadoEn: Value(_ahora()),
          ),
        );
      });

  // --------------------------------------------------------------- opciones

  Future<List<Opcion>> opciones(int proyectoId) async =>
      (await _consultaOpciones(proyectoId).get()).map(_aOpcion).toList();

  Stream<List<Opcion>> observarOpciones(int proyectoId) =>
      _consultaOpciones(proyectoId)
          .watch()
          .map((l) => l.map(_aOpcion).toList());

  SimpleSelectStatement<$OpcionesTable, FilaOpcion> _consultaOpciones(
    int proyectoId,
  ) => _base.select(_base.opciones)
    ..where((t) => t.proyectoId.equals(proyectoId))
    ..orderBy([
      (t) => OrderingTerm.asc(t.orden),
      (t) => OrderingTerm.asc(t.id),
    ]);

  Future<Opcion?> opcion(int id) async {
    final f = await (_base.select(
      _base.opciones,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return f == null ? null : _aOpcion(f);
  }

  /// Se puede agregar a un trabajo ya enviado ("Duplicar para modificar"),
  /// pero no a uno terminado o rechazado.
  Future<int> agregarOpcion(int proyectoId, DatosOpcion d) async {
    _titulo(d.nombre, 'nombre');
    return _base.transaction(() async {
      final p = _aProyecto(await _fila(proyectoId));
      if (p.estado?.esFinal ?? false) {
        throw ErrorDatos('proyecto_cerrado', detalle: p.estado!.clave);
      }
      final ultimo =
          await (_base.selectOnly(_base.opciones)
                ..addColumns([_base.opciones.orden.max()])
                ..where(_base.opciones.proyectoId.equals(proyectoId)))
              .map((r) => r.read(_base.opciones.orden.max()))
              .getSingle();
      final ahora = _ahora();
      final id = await _base
          .into(_base.opciones)
          .insert(
            _companionOpcion(
              d,
              proyectoId: proyectoId,
              orden: (ultimo ?? -1) + 1,
              ahora: ahora,
            ),
          );
      await _tocar(proyectoId, ahora);
      return id;
    });
  }

  Future<void> guardarOpcion(int id, DatosOpcion d) async {
    _titulo(d.nombre, 'nombre');
    return _base.transaction(() async {
      final o = await _filaOpcion(id);
      final p = await _proyecto(o.proyectoId);
      if (p.estado?.esFinal ?? false) {
        throw ErrorDatos('proyecto_cerrado', detalle: p.estado!.clave);
      }
      if (o.congelada) {
        throw ErrorDatos('opcion_congelada', detalle: 'opcion $id');
      }
      final ahora = _ahora();
      await (_base.update(_base.opciones)..where((t) => t.id.equals(id))).write(
        _companionOpcion(d, ahora: ahora),
      );
      await _tocar(o.proyectoId, ahora);
    });
  }

  Future<void> borrarOpcion(int id) => _base.transaction(() async {
    final o = await _filaOpcion(id);
    final p = await _proyecto(o.proyectoId);
    final e = p.estado;
    // Desde `aprobado` la opción elegida tampoco se borra.
    final eligeCerrada =
        e != null &&
        e != EstadoTrabajo.borrador &&
        e != EstadoTrabajo.enviado &&
        p.opcionElegidaId == id;
    if ((e?.esFinal ?? false) || eligeCerrada) {
      throw ErrorDatos('proyecto_cerrado', detalle: e!.clave);
    }
    if (o.congelada) {
      throw ErrorDatos('opcion_congelada', detalle: 'opcion $id');
    }
    final cuantas =
        await (_base.selectOnly(_base.opciones)
              ..addColumns([_base.opciones.id.count()])
              ..where(_base.opciones.proyectoId.equals(o.proyectoId)))
            .map((r) => r.read(_base.opciones.id.count()) ?? 0)
            .getSingle();
    if (cuantas <= 1) {
      throw ErrorDatos(
        'proyecto_sin_opciones',
        detalle: 'proyecto ${o.proyectoId}',
      );
    }
    // La base deja sin elegida al proyecto y sin opción a sus fotos.
    await (_base.delete(_base.opciones)..where((t) => t.id.equals(id))).go();
    await _tocar(o.proyectoId, _ahora());
  });

  /// `ids` debe traer exactamente las opciones del proyecto, en el orden nuevo.
  Future<void> reordenarOpciones(int proyectoId, List<int> ids) =>
      _base.transaction(() async {
        final p = await _proyecto(proyectoId);
        if (p.estado?.esFinal ?? false) {
          throw ErrorDatos('proyecto_cerrado', detalle: p.estado!.clave);
        }
        final actuales = await (_base.select(
          _base.opciones,
        )..where((t) => t.proyectoId.equals(proyectoId))).get();
        final a = {for (final o in actuales) o.id};
        if (ids.length != a.length ||
            ids.toSet().length != ids.length ||
            !a.containsAll(ids)) {
          throw const ErrorDatos('valor_invalido', detalle: 'ids');
        }
        for (var i = 0; i < ids.length; i++) {
          await (_base.update(_base.opciones)
                ..where((t) => t.id.equals(ids[i])))
              .write(OpcionesCompanion(orden: Value(i)));
        }
        await _tocar(proyectoId, _ahora());
      });

  // ------------------------------------------------------------------ fotos

  Future<int> agregarFoto(
    int proyectoId, {
    required TipoFoto tipo,
    required String ruta,
    int? opcionId,
    Map<String, Object?>? datos,
  }) async {
    _rutaValida(ruta);
    return _agregarFoto(proyectoId, tipo, ruta, opcionId, datos);
  }

  Future<int> _agregarFoto(
    int proyectoId,
    TipoFoto tipo,
    String ruta,
    int? opcionId,
    Map<String, Object?>? datos,
  ) => _base.transaction(() async {
    await _fila(proyectoId);
    if (opcionId != null) {
      final o = await _filaOpcion(opcionId);
      if (o.proyectoId != proyectoId) {
        throw ErrorDatos('opcion_ajena', detalle: 'opcion $opcionId');
      }
    }
    final ahora = _ahora();
    final id = await _base
        .into(_base.fotos)
        .insert(
          FotosCompanion.insert(
            proyectoId: proyectoId,
            opcionId: Value(opcionId),
            tipo: tipo.clave,
            ruta: ruta,
            datosJson: Value(datos),
            creadaEn: ahora,
          ),
        );
    await _tocar(proyectoId, ahora);
    return id;
  });

  Future<List<Foto>> fotos(int proyectoId) async {
    final filas =
        await (_base.select(_base.fotos)
              ..where((t) => t.proyectoId.equals(proyectoId))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return filas.map(_aFoto).toList();
  }

  /// Devuelve la ruta si ninguna otra foto la usa, para borrar el archivo.
  Future<String?> borrarFoto(int id) => _base.transaction(() async {
    final f = await (_base.select(
      _base.fotos,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (f == null) throw ErrorDatos('no_encontrado', detalle: 'foto $id');
    await (_base.delete(_base.fotos)..where((t) => t.id.equals(id))).go();
    await _tocar(f.proyectoId, _ahora());
    final otras = await (_base.select(
      _base.fotos,
    )..where((t) => t.ruta.equals(f.ruta))).get();
    return otras.isEmpty ? f.ruta : null;
  });

  // ------------------------------------------------------------------ horas

  /// Solo en `en_proceso` y `terminado`.
  Future<int> registrarHoras(
    int proyectoId, {
    required DateTime fecha,
    required double horas,
    int personas = 1,
    String? nota,
  }) => _base.transaction(() async {
    final p = _aProyecto(await _fila(proyectoId));
    if (p.estado != EstadoTrabajo.enProceso &&
        p.estado != EstadoTrabajo.terminado) {
      throw ErrorDatos(
        'horas_no_permitidas',
        detalle: p.estado?.clave ?? 'modelo',
      );
    }
    if (!horas.isFinite || horas <= 0) {
      throw const ErrorDatos('valor_invalido', detalle: 'horas');
    }
    if (personas < 1) {
      throw const ErrorDatos('valor_invalido', detalle: 'personas');
    }
    final id = await _base
        .into(_base.registrosHoras)
        .insert(
          RegistrosHorasCompanion.insert(
            proyectoId: proyectoId,
            fecha: fecha,
            horas: horas,
            personas: personas,
            nota: Value(_opcional(nota)),
          ),
        );
    await _tocar(proyectoId, _ahora());
    return id;
  });

  Future<List<RegistroHoras>> horas(int proyectoId) async {
    final filas =
        await (_base.select(_base.registrosHoras)
              ..where((t) => t.proyectoId.equals(proyectoId))
              ..orderBy([
                (t) => OrderingTerm.asc(t.fecha),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    return filas.map(_aHoras).toList();
  }

  Future<void> borrarHoras(int id) => _base.transaction(() async {
    final f = await (_base.select(
      _base.registrosHoras,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (f == null) throw ErrorDatos('no_encontrado', detalle: 'horas $id');
    await (_base.delete(
      _base.registrosHoras,
    )..where((t) => t.id.equals(id))).go();
    await _tocar(f.proyectoId, _ahora());
  });
}
