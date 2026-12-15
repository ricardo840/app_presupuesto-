/// Lo que leen y piden las pantallas de proyectos. Los widgets no calculan:
/// el total de una opción sale de `ServicioPresupuestos`.
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/estados.dart';
import '../../datos/modelos/proyecto.dart';
import '../../datos/presupuestos.dart';
import 'logica_proyectos.dart';

class VistaNotifier extends Notifier<VistaProyectos> {
  @override
  VistaProyectos build() => VistaProyectos.pendientes;

  void elegir(VistaProyectos v) => state = v;
}

final vistaProvider = NotifierProvider<VistaNotifier, VistaProyectos>(
  VistaNotifier.new,
);

class BusquedaProyectosNotifier extends Notifier<String> {
  @override
  String build() => '';

  void poner(String t) => state = t;
}

final busquedaProyectosProvider =
    NotifierProvider<BusquedaProyectosNotifier, String>(
      BusquedaProyectosNotifier.new,
    );

/// Todos los registros que coinciden con la búsqueda; la vista los reparte.
final listaProyectosProvider =
    StreamProvider.autoDispose<List<ResumenProyecto>>(
      (ref) => ref
          .watch(proyectosProvider)
          .observarLista(texto: ref.watch(busquedaProyectosProvider)),
    );

final proyectoProvider = StreamProvider.autoDispose.family<Proyecto?, int>(
  (ref, id) => ref.watch(proyectosProvider).observar(id),
);

final opcionesProyectoProvider = StreamProvider.autoDispose
    .family<List<Opcion>, int>(
      (ref, id) => ref.watch(proyectosProvider).observarOpciones(id),
    );

final clientesListaProvider = StreamProvider.autoDispose<List<Cliente>>(
  (ref) => ref.watch(clientesProvider).observar(),
);

final clienteDeProvider = FutureProvider.autoDispose.family<Cliente?, int>((
  ref,
  id,
) {
  ref.watch(clientesListaProvider);
  return ref.watch(clientesProvider).porId(id);
});

final _contextoProvider = StreamProvider.autoDispose<ContextoCalculo>(
  (ref) => ref.watch(presupuestosProvider).observarContexto(),
);

/// Total de una opción: congelada, el de su instantánea; en borrador, el de
/// hoy (se vuelve a calcular cuando cambian precios o tarifas).
final totalOpcionProvider = FutureProvider.autoDispose.family<int?, Opcion>((
  ref,
  opcion,
) async {
  if (!opcion.congelada) await ref.watch(_contextoProvider.future);
  final p = await ref.watch(presupuestosProvider).deOpcion(opcion);
  return p.resultado.hayErrores ? null : p.resultado.evaluacion?.total;
});

/// Lo que cambia proyectos y opciones.
class AccionesProyectos {
  AccionesProyectos(this._ref);

  final Ref _ref;

  Future<void> editarDatos(
    int id, {
    required String titulo,
    required String direccionObra,
    required String notas,
  }) => _ref
      .read(proyectosProvider)
      .editar(id, titulo: titulo, direccionObra: direccionObra, notas: notas);

  Future<void> ponerCliente(int id, int clienteId) =>
      _ref.read(proyectosProvider).editar(id, clienteId: clienteId);

  Future<void> quitarCliente(int id) =>
      _ref.read(proyectosProvider).editar(id, quitarCliente: true);

  Future<Cliente> crearCliente({
    required String nombre,
    String? telefono,
    String? direccion,
  }) => _ref
      .read(clientesProvider)
      .crear(nombre: nombre, telefono: telefono, direccion: direccion);

  Future<void> elegirOpcion(int id, int opcionId) =>
      _ref.read(proyectosProvider).elegirOpcion(id, opcionId);

  Future<int> duplicarOpcion(int opcionId) =>
      _ref.read(presupuestosProvider).duplicarOpcion(opcionId);

  Future<void> borrarOpcion(int opcionId) =>
      _ref.read(proyectosProvider).borrarOpcion(opcionId);

  /// Una opción nueva con los datos de la elegida o, si no hay, de la
  /// primera, sin su instantánea.
  Future<int> agregarOpcion(Proyecto p, List<Opcion> opciones) {
    final base = opciones.firstWhere(
      (o) => o.id == p.opcionElegidaId,
      orElse: () => opciones.first,
    );
    return _ref.read(presupuestosProvider).duplicarOpcion(base.id);
  }

  Future<void> cambiarEstado(int id, EstadoTrabajo nuevo) =>
      _ref.read(proyectosProvider).cambiarEstado(id, nuevo);

  /// Aprueba con [opcionId]. Si el cambio de estado falla, la elegida vuelve
  /// a ser la de antes.
  Future<void> aprobar(Proyecto p, int opcionId) async {
    final repo = _ref.read(proyectosProvider);
    final previa = p.opcionElegidaId;
    final cambia = opcionId != previa;
    if (cambia) await repo.elegirOpcion(p.id, opcionId);
    try {
      await repo.cambiarEstado(p.id, EstadoTrabajo.aprobado);
    } catch (_) {
      if (cambia) {
        try {
          await repo.elegirOpcion(p.id, previa);
        } catch (_) {
          // El error que importa es el del cambio de estado.
        }
      }
      rethrow;
    }
  }

  Future<void> reenviar(int id) => _ref.read(proyectosProvider).reenviar(id);

  Future<Proyecto> usarComoBase(int id, TipoRegistro tipo) =>
      _ref.read(presupuestosProvider).usarComoBase(id, tipo: tipo);

  /// Borra el proyecto y los archivos de fotos que ya nadie usa.
  Future<void> borrarProyecto(int id) async {
    final rutas = await _ref.read(proyectosProvider).borrar(id);
    if (rutas.isEmpty) return;
    final carpetas = await _ref.read(carpetasProvider.future);
    for (final r in rutas) {
      final f = File('${carpetas.fotos.path}/$r');
      try {
        if (f.existsSync()) f.deleteSync();
      } on FileSystemException {
        // Un archivo que no se puede borrar no deshace el borrado.
      }
    }
  }
}

final accionesProyectosProvider = Provider<AccionesProyectos>(
  AccionesProyectos.new,
);
