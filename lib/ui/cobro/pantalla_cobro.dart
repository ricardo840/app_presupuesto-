import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';

final _formasProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(recetasProvider).observar(),
);

class PantallaCobro extends ConsumerWidget {
  const PantallaCobro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO(F4-T7): formas de cobrar, tarifas y campos del trabajo.
    final formas = ref.watch(_formasProvider);
    return Pantalla(
      titulo: Textos.tituloCobro,
      hijos: [
        VistaDeAsync(
          valor: formas,
          alReintentar: () => ref.invalidate(_formasProvider),
          estaVacio: (l) => l.isEmpty,
          vacio: const VistaVacia(
            icono: CupertinoIcons.money_dollar_circle,
            texto: Textos.cobroVacioTexto,
            detalle: Textos.cobroVacioDetalle,
          ),
          construir: (_, l) => Tarjeta(
            child: Text(
              Textos.formasDeCobrar(l.length),
              style: Estilo.negrita(context),
            ),
          ),
        ),
      ],
    );
  }
}
