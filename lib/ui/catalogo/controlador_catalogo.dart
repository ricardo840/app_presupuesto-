/// Controladores del catálogo: lo que leen las pantallas y lo que piden al
/// repositorio. Los widgets no calculan ni tocan la base.
library;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/error_datos.dart';
import '../../datos/modelos/configuracion.dart';
import '../../datos/repositorios/catalogo.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/catalogo/derivados.dart';
import 'logica_catalogo.dart';

/// Todos los materiales, también los desactivados (para poder activarlos).
final materialesProvider = StreamProvider.autoDispose<List<ArticuloGuardado>>(
  (ref) => ref.watch(catalogoProvider).observar(incluirInactivos: true),
);

class BusquedaNotifier extends Notifier<String> {
  @override
  String build() => '';

  void poner(String texto) => state = texto;
}

final busquedaProvider = NotifierProvider.autoDispose<BusquedaNotifier, String>(
  BusquedaNotifier.new,
);

class FiltroNotifier extends Notifier<FiltroTipo> {
  @override
  FiltroTipo build() => FiltroTipo.todos;

  void elegir(FiltroTipo filtro) => state = filtro;
}

final filtroProvider = NotifierProvider.autoDispose<FiltroNotifier, FiltroTipo>(
  FiltroNotifier.new,
);

/// Un material por su clave; `null` si ya no existe.
final articuloProvider = Provider.autoDispose
    .family<AsyncValue<ArticuloGuardado?>, String>(
      (ref, clave) => ref
          .watch(materialesProvider)
          .whenData(
            (l) => l.firstWhereOrNull((g) => g.articulo.clave == clave),
          ),
    );

final calibresProvider = FutureProvider.autoDispose<Map<int, double>>(
  (ref) => ref.watch(ajustesProvider).calibres(),
);

final constantesProvider = FutureProvider.autoDispose<Constantes>(
  (ref) => ref.watch(ajustesProvider).constantes(),
);

/// Precios anteriores, del más nuevo al más viejo; se vuelve a leer cuando
/// cambia el catálogo.
final historialProvider = FutureProvider.autoDispose
    .family<List<PrecioHistorico>, int>((ref, id) {
      ref.watch(materialesProvider);
      return ref.watch(catalogoProvider).historial(id);
    });

/// Lo que cambia el catálogo.
class AccionesCatalogo {
  AccionesCatalogo(this._repo);

  final RepositorioCatalogo _repo;

  Future<void> cambiarPrecio(int id, int centavos) =>
      _repo.cambiarPrecio(id, centavos);

  Future<void> activar(int id, {required bool activo}) =>
      _repo.activar(id, activo: activo);

  /// `true`: se borró. `false`: está en uso y solo se desactivó.
  Future<bool> borrar(int id) => _repo.borrar(id);
}

final accionesCatalogoProvider = Provider<AccionesCatalogo>(
  (ref) => AccionesCatalogo(ref.watch(catalogoProvider)),
);

// ------------------------------------------------------------- formulario

/// Lo que el formulario necesita saber antes de abrirse.
class DatosFormulario {
  const DatosFormulario({
    required this.original,
    required this.calibres,
    required this.constantes,
    required this.clavesOcupadas,
    required this.nombresOcupados,
  });

  /// `null` al crear.
  final ArticuloGuardado? original;
  final Map<int, double> calibres;
  final Constantes constantes;
  final Set<String> clavesOcupadas;

  /// Sin el del propio material al editar.
  final Set<String> nombresOcupados;
}

/// [clave] `null` es un material nuevo. Se lee una sola vez al abrir.
final datosFormularioProvider = FutureProvider.autoDispose
    .family<DatosFormulario, String?>((ref, clave) async {
      final repo = ref.watch(catalogoProvider);
      final ajustes = ref.watch(ajustesProvider);
      final todos = await repo.listar(incluirInactivos: true);
      final original = clave == null
          ? null
          : todos.firstWhereOrNull((g) => g.articulo.clave == clave);
      if (clave != null && original == null) {
        throw ErrorDatos('no_encontrado', detalle: clave);
      }
      return DatosFormulario(
        original: original,
        calibres: await ajustes.calibres(),
        constantes: await ajustes.constantes(),
        clavesOcupadas: {for (final g in todos) g.articulo.clave},
        nombresOcupados: {
          for (final g in todos)
            if (g.articulo.clave != clave) g.articulo.nombre,
        },
      );
    });

class EstadoFormulario {
  const EstadoFormulario({
    required this.borrador,
    required this.inicial,
    required this.unidad,
    this.intento = false,
    this.guardando = false,
    this.error,
  });

  final BorradorMaterial borrador;

  /// Con lo que se abrió; sirve para saber si hay cambios sin guardar.
  final BorradorMaterial inicial;
  final UnidadMedidas unidad;

  /// Ya se pulsó Guardar: ahora sí se muestran los campos que faltan.
  final bool intento;
  final bool guardando;

  /// Lo que falló al guardar (un `ErrorDatos`, por ejemplo).
  final Object? error;

  bool get hayCambios => borrador != inicial;

  EstadoFormulario copyWith({
    BorradorMaterial? borrador,
    BorradorMaterial? inicial,
    UnidadMedidas? unidad,
    bool? intento,
    bool? guardando,
    Object? error,
    bool quitarError = false,
  }) => EstadoFormulario(
    borrador: borrador ?? this.borrador,
    inicial: inicial ?? this.inicial,
    unidad: unidad ?? this.unidad,
    intento: intento ?? this.intento,
    guardando: guardando ?? this.guardando,
    error: quitarError ? null : (error ?? this.error),
  );
}

class ControladorFormulario extends Notifier<EstadoFormulario> {
  ControladorFormulario(this.clave);

  final String? clave;

  DatosFormulario get _datos =>
      ref.read(datosFormularioProvider(clave)).requireValue;

  @override
  EstadoFormulario build() {
    final d = ref.watch(datosFormularioProvider(clave)).requireValue;
    final original = d.original;
    if (original == null) {
      return const EstadoFormulario(
        borrador: BorradorMaterial(),
        inicial: BorradorMaterial(),
        unidad: UnidadMedidas.pulgadas,
      );
    }
    var b = borradorDe(original, d.calibres);
    // Si el nombre es el que la app propondría, sigue al cambiar medidas.
    if (original.articulo.nombre == nombrePropuesto(b, d.calibres)) {
      b = b.copyWith(nombreManual: null);
    } else {
      b = b.copyWith(nombreManual: original.articulo.nombre);
    }
    return EstadoFormulario(borrador: b, inicial: b, unidad: unidadInicial(b));
  }

  void cambiar(BorradorMaterial Function(BorradorMaterial) f) {
    state = state.copyWith(borrador: f(state.borrador), quitarError: true);
  }

  void cambiarUnidad(UnidadMedidas u) => state = state.copyWith(unidad: u);

  /// El nombre propuesto con lo que hay escrito.
  String get propuesto => nombrePropuesto(
    state.borrador,
    _datos.calibres,
    ocupados: _datos.nombresOcupados,
  );

  String get nombre => state.borrador.nombreManual ?? propuesto;

  Map<String, String> get errores =>
      validarBorrador(state.borrador, _datos.calibres, nombre: nombre);

  Derivados? get derivados => derivadosDelBorrador(
    state.borrador,
    _datos.calibres,
    _datos.constantes.densidadKgM3,
  );

  /// Guarda. `true` si quedó guardado; si no, el estado trae los errores.
  Future<bool> guardar() async {
    state = state.copyWith(intento: true, quitarError: true);
    if (errores.isNotEmpty) return false;
    state = state.copyWith(guardando: true);
    final d = _datos;
    final b = state.borrador;
    final repo = ref.read(catalogoProvider);
    String? vacioANulo(String t) => t.trim().isEmpty ? null : t.trim();
    try {
      if (d.original == null) {
        final k = claveSugerida(b, nombre, d.calibres, d.clavesOcupadas);
        await repo.crear(
          construirArticulo(b, clave: k, nombre: nombre, calibres: d.calibres),
          proveedor: vacioANulo(b.proveedor),
          notas: vacioANulo(b.notas),
        );
      } else {
        await repo.editar(
          d.original!.id,
          construirArticulo(
            b,
            clave: d.original!.articulo.clave,
            nombre: nombre,
            calibres: d.calibres,
          ),
          proveedor: vacioANulo(b.proveedor),
          notas: vacioANulo(b.notas),
        );
      }
    } catch (e) {
      state = state.copyWith(guardando: false, error: e);
      return false;
    }
    state = state.copyWith(guardando: false, inicial: b);
    return true;
  }
}

final controladorFormularioProvider = NotifierProvider.autoDispose
    .family<ControladorFormulario, EstadoFormulario, String?>(
      ControladorFormulario.new,
    );
