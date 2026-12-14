import 'package:cupertino_ui/cupertino_ui.dart';

import '../componentes/componentes.dart';
import '../textos.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(F4-T4): botón "Nuevo presupuesto", pendientes recientes y aviso de
    // precios viejos.
    return const Pantalla(
      titulo: Textos.tituloInicio,
      hijos: [
        VistaVacia(
          icono: CupertinoIcons.hammer,
          texto: Textos.inicioVacioTexto,
          detalle: Textos.inicioVacioDetalle,
        ),
      ],
    );
  }
}
