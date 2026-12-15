/// Datos de la pantalla de inicio.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/estados.dart';
import '../../datos/modelos/proyecto.dart';

/// Cuántos pendientes se muestran.
const int maximoPendientes = 5;

/// Días a partir de los cuales un precio se considera viejo.
const int diasPrecioViejo = 60;

/// Los trabajos reales sin cerrar, el más reciente primero.
final pendientesRecientesProvider = StreamProvider<List<ResumenProyecto>>(
  (ref) => ref
      .watch(proyectosProvider)
      .observarLista(
        tipo: TipoRegistro.trabajo,
        estados: {
          EstadoTrabajo.borrador,
          EstadoTrabajo.enviado,
          EstadoTrabajo.aprobado,
          EstadoTrabajo.enProceso,
        },
      )
      .map((l) => l.take(maximoPendientes).toList()),
);

/// Cuántos materiales activos tienen precio de ejemplo o de más de 60 días.
final preciosPorRevisarProvider = StreamProvider<int>((ref) {
  final ahora = ref.watch(relojProvider);
  return ref.watch(catalogoProvider).observar().map((l) {
    final limite = ahora().subtract(const Duration(days: diasPrecioViejo));
    return l
        .where((a) => a.esEjemplo || a.precioActualizadoEn.isBefore(limite))
        .length;
  });
});
