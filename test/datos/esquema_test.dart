import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';

import 'soporte_base.dart';

/// Tablas y columnas de docs/MODELO_DE_DATOS.md §2, tal cual.
const _esperado = <String, Set<String>>{
  'articulos': {
    'id', 'clave', 'nombre', 'tipo', 'familia', 'geometria_json',
    'unidad_compra', 'largo_tramo_mm', 'hoja_ancho_mm', 'hoja_largo_mm',
    'peso_kg_m_manual', 'precio_centavos', 'precio_actualizado_en',
    'proveedor', 'notas', 'es_ejemplo', 'activo', //
  },
  'historial_precios': {'id', 'articulo_id', 'precio_centavos', 'fecha'},
  'parametros': {
    'id', 'clave', 'nombre', 'tipo', 'valor_json', 'unidad', 'descripcion',
    'es_ejemplo', //
  },
  'campos_trabajo': {
    'id',
    'clave',
    'nombre',
    'tipo',
    'opciones_json',
    'defecto_json',
    'orden', //
  },
  'recetas': {
    'id', 'clave', 'version', 'nombre', 'documento_json', 'es_ejemplo',
    'archivada', 'creada_en', //
  },
  'receta_por_plantilla': {'plantilla', 'receta_clave'},
  'clientes': {'id', 'nombre', 'telefono', 'direccion', 'notas'},
  'proyectos': {
    'id', 'folio', 'titulo', 'tipo_registro', 'cliente_id', 'estado',
    'direccion_obra', 'notas', 'opcion_elegida_id', 'creado_en',
    'actualizado_en', 'enviado_en', 'aprobado_en', 'terminado_en', //
  },
  'opciones': {
    'id', 'proyecto_id', 'nombre', 'orden', 'plantilla', 'parametros_json',
    'datos_trabajo_json', 'ajustes_json', 'receta_clave', 'receta_version',
    'presentacion', 'acabado', 'congelada', 'instantanea_json',
    'total_centavos', 'actualizado_en', //
  },
  'fotos': {
    'id', 'proyecto_id', 'opcion_id', 'tipo', 'ruta', 'datos_json',
    'creada_en', //
  },
  'registros_horas': {
    'id',
    'proyecto_id',
    'fecha',
    'horas',
    'personas',
    'nota',
  },
  'casos_calibracion': {
    'id', 'nombre', 'plantilla', 'parametros_json', 'datos_trabajo_json',
    'precio_cobrado_centavos', 'fecha', 'notas', //
  },
  'ajustes_app': {'clave', 'valor_json'},
};

void main() {
  late BaseDatos db;
  setUp(() => db = abrirEnMemoria());
  tearDown(() => db.close());

  test('la base vacía se crea con la versión 1', () async {
    expect(db.schemaVersion, 1);
    final r = await db.customSelect('SELECT 1 AS uno').getSingle();
    expect(r.read<int>('uno'), 1);
  });

  test('trae las 13 tablas del documento, ni más ni menos', () async {
    final filas = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final nombres = filas.map((f) => f.read<String>('name')).toSet();
    expect(nombres, _esperado.keys.toSet());
    expect(nombres, hasLength(13));
  });

  for (final e in _esperado.entries) {
    test(
      'la tabla ${e.key} tiene exactamente las columnas del documento',
      () async {
        final filas = await db
            .customSelect('PRAGMA table_info(${e.key})')
            .get();
        expect(filas.map((f) => f.read<String>('name')).toSet(), e.value);
      },
    );
  }

  test('las columnas de dinero son INTEGER', () async {
    const dinero = {
      'articulos': 'precio_centavos',
      'historial_precios': 'precio_centavos',
      'opciones': 'total_centavos',
      'casos_calibracion': 'precio_cobrado_centavos',
    };
    for (final e in dinero.entries) {
      final filas = await db.customSelect('PRAGMA table_info(${e.key})').get();
      final col = filas.singleWhere((f) => f.read<String>('name') == e.value);
      expect(
        col.read<String>('type'),
        'INTEGER',
        reason: '${e.key}.${e.value}',
      );
    }
  });

  test('las fechas y los documentos son texto', () async {
    final filas = await db.customSelect('PRAGMA table_info(proyectos)').get();
    for (final f in filas) {
      if (f.read<String>('name').endsWith('_en')) {
        expect(f.read<String>('type'), 'TEXT');
      }
    }
  });

  test('la apertura activa las llaves foráneas', () async {
    final r = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(r.read<int>('foreign_keys'), 1);
  });

  test('crea los índices pedidos, con sus columnas en orden', () async {
    const esperados = {
      'historial_precios': ['articulo_id', 'fecha'],
      'opciones': ['proyecto_id', 'orden'],
      'fotos': ['proyecto_id'],
      'registros_horas': ['proyecto_id'],
      'proyectos': ['estado', 'actualizado_en'],
    };
    for (final e in esperados.entries) {
      final indices = await db
          .customSelect("PRAGMA index_list('${e.key}')")
          .get();
      final propios = indices.where((i) => i.read<String>('origin') == 'c');
      final listas = <List<String>>[];
      for (final i in propios) {
        final info = await db
            .customSelect("PRAGMA index_info('${i.read<String>('name')}')")
            .get();
        listas.add(info.map((c) => c.read<String>('name')).toList());
      }
      expect(listas, anyElement(equals(e.value)), reason: 'índice de ${e.key}');
    }
  });
}
