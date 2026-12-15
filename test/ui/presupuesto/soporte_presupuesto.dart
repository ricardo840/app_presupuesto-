/// Base con el catálogo, las tarifas, los campos y las recetas de los
/// dorados, para probar el formulario contra números conocidos.
library;

import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../../soporte/fixtures.dart';
import '../soporte_ui.dart';

List<Map<String, Object?>> _lista(Object? v) =>
    (v! as List<Object?>).cast<Map<String, Object?>>();

/// Materiales iniciales de cada tipo: los de los dorados.
const Map<String, Map<String, String>> materialesDorados = {
  'reja_ventana': {
    'marco': 'angulo-1x1-8',
    'barrote': 'cuadrado-1-2',
    'travesano': 'solera-1x1-8',
    'ancla': 'solera-1x1-8',
  },
  'porton_abatible': {
    'bastidor': 'ptr-2x2-c14',
    'barrote': 'tubular-1x1-c18',
    'lamina': 'lamina-c18',
    'travesano': 'ptr-2x2-c14',
    'bisagra': 'bisagra-tejuelo',
    'pasador': 'pasador-portacandado',
    'picaporte': 'picaporte-piso',
  },
};

/// Llena [db] con las entradas de `test/fixtures/entradas`; `despiece` es la
/// forma de cobrar de la reja y del portón.
Future<BaseDatos> llenarConDorados(
  BaseDatos db, {
  Map<String, Map<String, String>>? materiales = materialesDorados,
}) async {
  final catalogoRepo = RepositorioCatalogo(db, ahora: () => ahoraDePrueba);
  final tarifas = RepositorioTarifas(db);
  final campos = RepositorioCampos(db);
  final recetas = RepositorioRecetas(db, ahora: () => ahoraDePrueba);
  final ajustes = RepositorioAjustes(db);

  final catalogoJson = cargarEntrada('catalogo');
  await ajustes.guardarConstantes(
    Constantes.fromJson(
      (catalogoJson['constantes']! as Map).cast<String, Object?>(),
    ),
  );
  for (final a in _lista(catalogoJson['articulos'])) {
    await catalogoRepo.crear(Articulo.fromJson(a), esEjemplo: true);
  }
  final params = cargarEntrada('parametros');
  for (final e in (params['parametros']! as Map<String, Object?>).entries) {
    final p = e.value! as Map<String, Object?>;
    await tarifas.crear(
      clave: e.key,
      nombre: e.key,
      tipo: TipoTarifa.values.byName(p['tipo']! as String),
      valor: p['valor']!,
      unidad: p['unidad']! as String,
      descripcion: p['descripcion']! as String,
    );
  }
  for (final e in (params['campos_trabajo']! as Map<String, Object?>).entries) {
    final c = e.value! as Map<String, Object?>;
    await campos.crear(
      clave: e.key,
      nombre: c['nombre']! as String,
      tipo: TipoCampo.values.byName(c['tipo']! as String),
      defecto: c['defecto'],
    );
  }
  for (final r in _lista(cargarEntrada('recetas')['recetas'])) {
    await recetas.guardar(Receta.fromJson(r), esEjemplo: true);
  }
  await recetas.asignar('reja_ventana', 'despiece');
  await recetas.asignar('porton_abatible', 'despiece');
  if (materiales != null) {
    await ajustes.guardar(ClaveAjuste.ultimosMateriales, materiales);
  }
  return db;
}

/// Base en memoria ya llena con los dorados.
Future<BaseDatos> baseConDorados({
  Map<String, Map<String, String>>? materiales = materialesDorados,
}) => llenarConDorados(baseEnMemoria(), materiales: materiales);

/// Dinero de dorado de la reja con la receta `despiece`.
const String totalRejaDorada = r'$2,800.00';
