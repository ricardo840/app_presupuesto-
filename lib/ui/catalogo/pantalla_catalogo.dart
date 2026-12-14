import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';

final _materialesProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(catalogoProvider).observar(),
);

class PantallaCatalogo extends ConsumerWidget {
  const PantallaCatalogo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO(F4-T2): lista, búsqueda y edición de materiales y precios.
    final materiales = ref.watch(_materialesProvider);
    return Pantalla(
      titulo: Textos.tituloCatalogo,
      hijos: [
        VistaDeAsync(
          valor: materiales,
          alReintentar: () => ref.invalidate(_materialesProvider),
          estaVacio: (l) => l.isEmpty,
          vacio: const VistaVacia(
            icono: CupertinoIcons.square_stack_3d_up,
            texto: Textos.catalogoVacioTexto,
            detalle: Textos.catalogoVacioDetalle,
          ),
          construir: (_, l) => Tarjeta(
            child: Text(
              Textos.materiales(l.length),
              style: Estilo.negrita(context),
            ),
          ),
        ),
      ],
    );
  }
}
