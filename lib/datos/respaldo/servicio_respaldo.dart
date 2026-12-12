// El constructor recibe nombres públicos y guarda campos privados.
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';

import '../base.dart';
import '../error_datos.dart';

/// Lo que se le muestra al usuario antes de confirmar una importación.
class InfoRespaldo {
  const InfoRespaldo({
    required this.version,
    required this.creadoEn,
    required this.versionApp,
    required this.trabajos,
    required this.articulos,
    required this.fotos,
  });

  /// Versión del esquema con que se hizo el archivo.
  final int version;
  final DateTime creadoEn;
  final String versionApp;
  final int trabajos;
  final int articulos;
  final int fotos;
}

/// Migra el contenido de `respaldo.json` de una versión de esquema a la
/// siguiente. La llave del mapa es la versión de origen. Vacío en v1.
typedef MigracionRespaldo = Map<String, Object?> Function(
  Map<String, Object?> respaldo,
);

const Map<int, MigracionRespaldo> migracionesRespaldo = {};

/// Pasos de una importación, para que las pruebas puedan fallar o simular la
/// muerte del proceso justo ahí.
enum PasoImportacion {
  extraido,
  respaldado,
  tablasReemplazadas,
  fotosApartadas,
  fotosCambiadas,
  confirmado,
}

const _claveMarca = 'importacion_en_curso';
const _limiteJsonPorDefecto = 100 * 1024 * 1024;

/// Las filas de `ajustes_app` con estas palabras en la clave no se exportan.
bool _pareceSecreto(String clave) {
  final c = clave.toLowerCase();
  return c == _claveMarca ||
      c.contains('api_key') ||
      c.contains('apikey') ||
      c.contains('token') ||
      c.contains('secreto');
}

const _prefijoAutomatico = 'linforge-antes-de-importar-';
final _patronAutomatico = RegExp(
  r'^linforge-antes-de-importar-(\d{4}-\d{2}-\d{2}-\d{6})(?:-(\d+))?\.zip$',
);
final _patronUnidad = RegExp(r'^[A-Za-z]:');

ErrorDatos _invalido(String detalle) =>
    ErrorDatos('respaldo_invalido', detalle: detalle);

/// El valor de SQLite debe ser del tipo de la columna (un real acepta entero).
bool _tipoCoincide(Object tipo, Object v) => switch (tipo) {
  DriftSqlType.int || DriftSqlType.bigInt => v is int,
  DriftSqlType.double => v is num,
  DriftSqlType.string => v is String,
  DriftSqlType.bool => v == 0 || v == 1,
  _ => true,
};

/// Una ruta es segura si es relativa, con `/` y sin salirse de su carpeta.
bool _rutaSegura(String ruta) {
  if (ruta.isEmpty || ruta.startsWith('/') || ruta.contains(r'\')) {
    return false;
  }
  if (_patronUnidad.hasMatch(ruta)) return false;
  return !ruta.split('/').any((s) => s.isEmpty || s == '.' || s == '..');
}

/// Respaldo abierto y revisado; quien lo pide debe llamar a [cerrar].
class _Leido {
  _Leido(this.entrada, this.archivo, this.contenido, this.info, this.faltantes);

  final InputFileStream entrada;
  final Archive archivo;
  final Map<String, Object?> contenido;
  final InfoRespaldo info;
  final Set<String> faltantes;

  Future<void> cerrar() async {
    try {
      await entrada.close();
    } catch (_) {}
  }
}

/// Exporta e importa toda la base y las fotos (docs/MODELO_DE_DATOS.md §6).
class ServicioRespaldo {
  ServicioRespaldo({
    required BaseDatos base,
    required Directory carpetaFotos,
    required Directory carpetaRespaldos,
    required String versionApp,
    DateTime Function()? ahora,
    Map<int, MigracionRespaldo> migraciones = migracionesRespaldo,
    this.alLlegar,
    int limiteJson = _limiteJsonPorDefecto,
  }) : _base = base,
       _carpetaFotos = carpetaFotos,
       _carpetaRespaldos = carpetaRespaldos,
       _versionApp = versionApp,
       _ahora = ahora ?? DateTime.now,
       _migraciones = migraciones,
       _limiteJson = limiteJson;

  /// SOLO PARA PRUEBAS: se llama al terminar cada paso de [importar]. Si
  /// lanza, la importación falla ahí; la app real nunca lo fija.
  final Future<void> Function(PasoImportacion paso)? alLlegar;

  final BaseDatos _base;
  final Directory _carpetaFotos;
  final Directory _carpetaRespaldos;
  final String _versionApp;
  final DateTime Function() _ahora;
  final Map<int, MigracionRespaldo> _migraciones;
  final int _limiteJson;

  Directory get _nuevas => Directory('${_carpetaFotos.path}.nuevas');
  Directory get _anteriores => Directory('${_carpetaFotos.path}.anteriores');

  List<TableInfo<Table, Object?>> get _tablas =>
      _base.allTables.toList(growable: false);

  /// Crea `linforge-AAAA-MM-DD-HHMMSS.zip` y lo devuelve.
  Future<File> exportar() => _escribirRespaldo('linforge-');

  /// Valida el archivo sin tocar nada.
  Future<InfoRespaldo> revisar(File archivo) async {
    final leido = await _leer(archivo);
    await leido.cerrar();
    return leido.info;
  }

  /// Reemplaza todo con el contenido del archivo. Devuelve el respaldo
  /// automático de lo que había.
  ///
  /// Si el teléfono mata la app a la mitad, [recuperar] decide al abrir: la
  /// marca `importacion_en_curso` se escribe en la misma transacción que
  /// reemplaza las tablas, así que existe si y solo si se confirmó.
  Future<File> importar(File archivo) async {
    await recuperar();
    final leido = await _leer(archivo);
    var apartadas = false;
    var cambiadas = false;
    final File automatico;
    try {
      await _extraer(leido);
      await _paso(PasoImportacion.extraido);
      automatico = await _escribirRespaldo(_prefijoAutomatico);
      await _paso(PasoImportacion.respaldado);
      await _base.transaction(() async {
        await _reemplazarTablas(leido.contenido);
        await _base.customStatement(
          'INSERT INTO ajustes_app (clave, valor_json) VALUES (?, ?)',
          [_claveMarca, 'true'],
        );
        await _paso(PasoImportacion.tablasReemplazadas);
        // Siempre hay algo que apartar, así `.anteriores` existe desde aquí.
        if (!_carpetaFotos.existsSync()) {
          await _carpetaFotos.create(recursive: true);
        }
        await _carpetaFotos.rename(_anteriores.path);
        apartadas = true;
        await _paso(PasoImportacion.fotosApartadas);
        await _nuevas.rename(_carpetaFotos.path);
        cambiadas = true;
        await _paso(PasoImportacion.fotosCambiadas);
      });
    } catch (_) {
      // Antes de confirmar todo se deshace: la base ya hizo rollback.
      try {
        if (cambiadas) await _carpetaFotos.rename(_nuevas.path);
        if (apartadas) await _anteriores.rename(_carpetaFotos.path);
      } catch (_) {}
      await _borrarSilencioso(_nuevas);
      rethrow;
    } finally {
      await leido.cerrar();
    }

    // Desde aquí la importación ya es un hecho: nada de esto la revierte.
    await _paso(PasoImportacion.confirmado);
    try {
      await _borrarSilencioso(_anteriores);
      // La marca se quita al final: si algo muere antes, recuperar() termina.
      if (!_anteriores.existsSync()) {
        await _base.customStatement('DELETE FROM ajustes_app WHERE clave = ?', [
          _claveMarca,
        ]);
      }
    } catch (_) {}
    _base.notifyUpdates({
      for (final t in _tablas) TableUpdate(t.actualTableName),
    });
    return automatico;
  }

  /// Para llamar al abrir la app. Termina o deshace una importación que se
  /// interrumpió. Devuelve true si había algo que recuperar. Se puede repetir:
  /// cada paso deja un estado desde el que volver a llamarla sigue el trabajo.
  Future<bool> recuperar() async {
    var hubo = false;
    final marca =
        (await _base
                .customSelect(
                  'SELECT 1 FROM ajustes_app WHERE clave = ?',
                  variables: [Variable<String>(_claveMarca)],
                )
                .get())
            .isNotEmpty;
    if (marca) {
      // Se confirmó: solo falta limpiar. La marca se quita al final y solo si
      // ya no hay `.anteriores`: sin marca, esa carpeta significaría "no se
      // confirmó" y la próxima vez volverían las fotos viejas.
      hubo = true;
      await _borrarSilencioso(_anteriores);
      await _borrarSilencioso(_nuevas);
      if (!_anteriores.existsSync()) {
        await _base.customStatement('DELETE FROM ajustes_app WHERE clave = ?', [
          _claveMarca,
        ]);
      }
    } else {
      if (_anteriores.existsSync()) {
        // No se confirmó: las fotos viejas vuelven. Si se muere entre borrar y
        // renombrar, `.anteriores` sigue ahí y la siguiente llamada termina.
        hubo = true;
        if (_carpetaFotos.existsSync()) {
          await _carpetaFotos.delete(recursive: true);
        }
        await _anteriores.rename(_carpetaFotos.path);
      }
      await _borrarSilencioso(_nuevas);
    }
    if (_carpetaRespaldos.existsSync()) {
      await for (final e in _carpetaRespaldos.list()) {
        if (e is File && e.path.endsWith('.zip.parcial')) {
          try {
            await e.delete();
          } catch (_) {}
        }
      }
    }
    return hubo;
  }

  Future<void> _paso(PasoImportacion paso) async => alLlegar?.call(paso);

  /// Borra los respaldos automáticos más viejos y deja [conservar]. Nunca
  /// toca los que hizo el usuario. Devuelve cuántos borró.
  Future<int> depurarAutomaticos({int conservar = 5}) async {
    if (!_carpetaRespaldos.existsSync()) return 0;
    final autos = <(String, int, File)>[];
    await for (final e in _carpetaRespaldos.list()) {
      if (e is! File) continue;
      final nombre = e.uri.pathSegments.last;
      final m = _patronAutomatico.firstMatch(nombre);
      if (m == null) continue;
      autos.add((m.group(1)!, int.parse(m.group(2) ?? '1'), e));
    }
    autos.sort((a, b) {
      final c = b.$1.compareTo(a.$1);
      return c != 0 ? c : b.$2.compareTo(a.$2);
    });
    var borrados = 0;
    for (final a in autos.skip(conservar < 0 ? 0 : conservar)) {
      await a.$3.delete();
      borrados++;
    }
    return borrados;
  }

  // ---------------------------------------------------------------- exportar

  Future<File> _escribirRespaldo(String prefijo) async {
    await _carpetaRespaldos.create(recursive: true);
    final l = _ahora().toLocal();
    String d(int n, [int w = 2]) => n.toString().padLeft(w, '0');
    final sello =
        '${d(l.year, 4)}-${d(l.month)}-${d(l.day)}-'
        '${d(l.hour)}${d(l.minute)}${d(l.second)}';
    final destino = File(
      await _libre('${_carpetaRespaldos.path}/$prefijo$sello', '.zip'),
    );
    final parcial = File('${destino.path}.parcial');

    final tablas = <String, Object?>{};
    final secuencias = <String, Object?>{};
    var rutas = <String>[];
    await _base.transaction(() async {
      for (final t in _tablas) {
        final orden = t.$primaryKey.isEmpty
            ? 'rowid'
            : t.$primaryKey.map((c) => '"${c.name}"').join(', ');
        final filas = await _base
            .customSelect(
              'SELECT * FROM "${t.actualTableName}" ORDER BY $orden',
            )
            .get();
        tablas[t.actualTableName] = [for (final f in filas) f.data];
      }
      final seq = await _base
          .customSelect('SELECT name, seq FROM sqlite_sequence ORDER BY name')
          .get();
      for (final s in seq) {
        secuencias[s.read<String>('name')] = s.read<int>('seq');
      }
    });
    tablas['ajustes_app'] = [
      for (final f in tablas['ajustes_app']! as List)
        if (!_pareceSecreto((f as Map)['clave'] as String)) f,
    ];
    rutas = [
      for (final f in (tablas['fotos'] as List? ?? const []))
        if ((f as Map)['ruta'] is String) f['ruta'] as String,
    ];

    // Lo que hay en disco; lo que la tabla menciona y no está, se anota.
    final enDisco = await _listarFotos();
    final faltantes = {
      for (final r in rutas)
        if (!_rutaSegura(r) || !enDisco.containsKey(r)) r,
    }.toList()..sort();

    final json = jsonEncode({
      'version': _base.schemaVersion,
      'creado_en': _ahora().toUtc().toIso8601String(),
      'version_app': _versionApp,
      'tablas': tablas,
      'secuencias': secuencias,
      'fotos_faltantes': faltantes,
    });

    final zip = ZipFileEncoder();
    try {
      zip.create(parcial.path);
      zip.addArchiveFile(ArchiveFile.string('respaldo.json', json));
      for (final e in enDisco.entries) {
        await zip.addFile(e.value, 'fotos/${e.key}');
      }
      await zip.close();
      await parcial.rename(destino.path);
    } catch (_) {
      try {
        await zip.close();
      } catch (_) {}
      if (parcial.existsSync()) await parcial.delete();
      rethrow;
    }
    return destino;
  }

  /// Ruta relativa con `/` → archivo, para todo lo que hay en la carpeta.
  Future<Map<String, File>> _listarFotos() async {
    final res = <String, File>{};
    if (!_carpetaFotos.existsSync()) return res;
    final raiz = _carpetaFotos.absolute.path.replaceAll(r'\', '/');
    await for (final e in _carpetaFotos.list(recursive: true)) {
      if (e is! File) continue;
      var r = e.absolute.path.replaceAll(r'\', '/');
      r = r.substring(raiz.length).replaceFirst(RegExp(r'^/+'), '');
      if (_rutaSegura(r)) res[r] = e;
    }
    return res;
  }

  // ----------------------------------------------------------------- revisar

  Future<_Leido> _leer(File archivo) async {
    InputFileStream? entrada;
    try {
      if (!archivo.existsSync()) throw _invalido('el archivo no existe');
      entrada = InputFileStream(archivo.path);
      final Archive zip;
      final List<String> nombres;
      try {
        final decodificador = ZipDecoder();
        zip = decodificador.decodeStream(entrada);
        // Archive junta los nombres repetidos; el directorio del zip no.
        nombres = [
          for (final h in decodificador.directory.fileHeaders) h.filename,
        ];
      } catch (e) {
        throw _invalido('no es un .zip legible: $e');
      }
      final leido = _revisar(entrada, zip, nombres);
      return leido;
    } catch (_) {
      try {
        await entrada?.close();
      } catch (_) {}
      rethrow;
    }
  }

  _Leido _revisar(InputFileStream entrada, Archive zip, List<String> nombres) {
    // Dos entradas que chocan al extraer (también en sistemas que no
    // distinguen mayúsculas) no son un respaldo confiable.
    final vistos = <String>{};
    for (final n in nombres) {
      final k = (n.endsWith('/') ? n.substring(0, n.length - 1) : n)
          .toLowerCase();
      if (!vistos.add(k)) throw _invalido('entrada repetida: $n');
    }
    ArchiveFile? jsonEntrada;
    final fotosZip = <String>{};
    for (final f in zip.files) {
      final nombre = f.name.endsWith('/')
          ? f.name.substring(0, f.name.length - 1)
          : f.name;
      if (!_rutaSegura(nombre)) {
        throw _invalido('entrada con ruta insegura: ${f.name}');
      }
      if (f.isSymbolicLink || f.isHardLink) {
        throw _invalido('entrada con enlace: ${f.name}');
      }
      if (nombre == 'respaldo.json' && f.isFile) jsonEntrada = f;
      if (nombre.startsWith('fotos/') && f.isFile) {
        fotosZip.add(nombre.substring(6));
      }
    }
    if (jsonEntrada == null) throw _invalido('falta respaldo.json');

    if (jsonEntrada.size > _limiteJson) {
      throw _invalido('respaldo.json declara ${jsonEntrada.size} bytes');
    }
    Object? crudo;
    try {
      final bytes = jsonEntrada.readBytes()!;
      if (bytes.length > _limiteJson) {
        throw _invalido('respaldo.json pasa del límite');
      }
      crudo = jsonDecode(utf8.decode(bytes));
    } on ErrorDatos {
      rethrow;
    } catch (e) {
      throw _invalido('respaldo.json no se puede leer: $e');
    }
    if (crudo is! Map<String, Object?>) {
      throw _invalido('respaldo.json no es un objeto');
    }
    var contenido = crudo;
    final version = contenido['version'];
    final creado = contenido['creado_en'];
    final versionApp = contenido['version_app'];
    if (version is! int || version < 1) throw _invalido('version inválida');
    if (creado is! String || DateTime.tryParse(creado) == null) {
      throw _invalido('creado_en inválido');
    }
    if (versionApp is! String) throw _invalido('version_app inválida');
    if (contenido['tablas'] is! Map) throw _invalido('falta tablas');
    final actual = _base.schemaVersion;
    if (version > actual) {
      throw ErrorDatos(
        'respaldo_mas_nuevo',
        detalle: 'respaldo v$version, la app entiende hasta v$actual',
      );
    }
    for (var v = version; v < actual; v++) {
      final migrar = _migraciones[v];
      if (migrar == null) {
        throw _invalido('falta la migración de v$v a v${v + 1}');
      }
      contenido = migrar(contenido);
    }

    final tablas = _validarTablas(contenido['tablas']);
    final faltantes = <String>{};
    final lista = contenido['fotos_faltantes'];
    if (lista != null) {
      if (lista is! List) throw _invalido('fotos_faltantes inválido');
      for (final r in lista) {
        if (r is! String) throw _invalido('fotos_faltantes inválido');
        faltantes.add(r);
      }
    }
    final seq = contenido['secuencias'];
    if (seq != null) {
      final nombres = {for (final t in _tablas) t.actualTableName};
      if (seq is! Map) throw _invalido('secuencias inválido');
      for (final e in seq.entries) {
        if (!nombres.contains(e.key) || e.value is! int) {
          throw _invalido('secuencias inválido: ${e.key}');
        }
      }
    }
    if (tablas['ajustes_app']!.any((f) => f['clave'] == _claveMarca)) {
      throw _invalido('el respaldo trae la marca de importación en curso');
    }
    final filasFotos = tablas['fotos']!;
    for (final f in filasFotos) {
      final ruta = f['ruta'];
      if (ruta is! String || !_rutaSegura(ruta)) {
        throw _invalido('ruta de foto insegura: $ruta');
      }
      if (!fotosZip.contains(ruta) && !faltantes.contains(ruta)) {
        throw _invalido('falta la foto $ruta');
      }
    }

    final info = InfoRespaldo(
      version: version,
      creadoEn: DateTime.parse(creado).toUtc(),
      versionApp: versionApp,
      trabajos: tablas['proyectos']!
          .where((p) => p['tipo_registro'] == 'trabajo')
          .length,
      articulos: tablas['articulos']!.length,
      fotos: filasFotos.length,
    );
    return _Leido(entrada, zip, contenido, info, faltantes);
  }

  /// Comprueba tablas y columnas contra el esquema actual.
  Map<String, List<Map<String, Object?>>> _validarTablas(Object? crudo) {
    if (crudo is! Map) throw _invalido('tablas no es un objeto');
    final conocidas = {for (final t in _tablas) t.actualTableName: t};
    for (final nombre in crudo.keys) {
      if (!conocidas.containsKey(nombre)) {
        throw _invalido('tabla desconocida: $nombre');
      }
    }
    final res = <String, List<Map<String, Object?>>>{};
    for (final e in conocidas.entries) {
      final filas = crudo[e.key];
      if (filas == null) throw _invalido('falta la tabla ${e.key}');
      if (filas is! List) throw _invalido('tabla ${e.key} no es una lista');
      final columnas = {for (final c in e.value.$columns) c.name: c};
      final obligatorias = [
        for (final c in e.value.$columns)
          if (c.requiredDuringInsert || e.value.$primaryKey.contains(c)) c.name,
      ];
      final salida = <Map<String, Object?>>[];
      for (final fila in filas) {
        if (fila is! Map<String, Object?>) {
          throw _invalido('fila inválida en ${e.key}');
        }
        for (final o in obligatorias) {
          if (!fila.containsKey(o)) {
            throw _invalido('falta la columna $o en ${e.key}');
          }
        }
        for (final c in fila.entries) {
          final col = columnas[c.key];
          if (col == null) {
            throw _invalido('columna desconocida ${c.key} en ${e.key}');
          }
          final v = c.value;
          if (v is! int && v is! double && v is! String && v != null) {
            throw _invalido('valor inválido en ${e.key}.${c.key}');
          }
          if (v != null && !_tipoCoincide(col.type, v)) {
            throw _invalido('tipo inválido en ${e.key}.${c.key}');
          }
          if (v == null && !col.$nullable) {
            throw _invalido('${e.key}.${c.key} no admite nulo');
          }
        }
        salida.add(fila);
      }
      res[e.key] = salida;
    }
    return res;
  }

  // ---------------------------------------------------------------- importar

  /// Extrae las fotos a una carpeta junto a la de fotos; si falla, la borra.
  Future<Directory> _extraer(_Leido leido) async {
    await _carpetaFotos.parent.create(recursive: true);
    final carpeta = _nuevas;
    await _borrarSilencioso(carpeta);
    await carpeta.create();
    try {
      for (final f in leido.archivo.files) {
        if (!f.isFile || !f.name.startsWith('fotos/')) continue;
        final destino = File('${carpeta.path}/${f.name.substring(6)}');
        await destino.parent.create(recursive: true);
        final salida = OutputFileStream(destino.path);
        try {
          f.writeContent(salida);
        } finally {
          await salida.close();
        }
      }
    } catch (_) {
      await _borrarSilencioso(carpeta);
      rethrow;
    }
    return carpeta;
  }

  Future<void> _reemplazarTablas(Map<String, Object?> contenido) async {
    final tablas = contenido['tablas']! as Map;
    // Las relaciones se comprueban al final, no fila por fila.
    await _base.customStatement('PRAGMA defer_foreign_keys = ON');
    for (final t in _tablas) {
      await _base.customStatement('DELETE FROM "${t.actualTableName}"');
    }
    for (final t in _tablas) {
      for (final fila in tablas[t.actualTableName]! as List) {
        final f = fila as Map<String, Object?>;
        final cols = f.keys.map((c) => '"$c"').join(', ');
        final marcas = List.filled(f.length, '?').join(', ');
        await _base.customStatement(
          'INSERT INTO "${t.actualTableName}" ($cols) VALUES ($marcas)',
          f.values.toList(),
        );
      }
    }
    await _base.customStatement('DELETE FROM sqlite_sequence');
    final seq = contenido['secuencias'];
    if (seq is Map) {
      for (final e in seq.entries) {
        await _base.customStatement(
          'INSERT INTO sqlite_sequence (name, seq) VALUES (?, ?)',
          [e.key, e.value],
        );
      }
    }
    final rotas = await _base.customSelect('PRAGMA foreign_key_check').get();
    if (rotas.isNotEmpty) {
      throw _invalido(
        'relaciones rotas: ${rotas.length} (primera en '
        '${rotas.first.data['table']})',
      );
    }
  }

  // ----------------------------------------------------------------- ayudas

  /// Primera ruta `<base><sufijo>` que no existe; si existe, `<base>-2…`.
  Future<String> _libre(String base, String sufijo) async {
    var candidata = '$base$sufijo';
    var n = 1;
    while (FileSystemEntity.typeSync(candidata) !=
            FileSystemEntityType.notFound ||
        FileSystemEntity.typeSync('$candidata.parcial') !=
            FileSystemEntityType.notFound) {
      n++;
      candidata = '$base-$n$sufijo';
    }
    return candidata;
  }

  Future<void> _borrarSilencioso(Directory? d) async {
    if (d == null) return;
    try {
      if (d.existsSync()) await d.delete(recursive: true);
    } catch (_) {}
  }
}
