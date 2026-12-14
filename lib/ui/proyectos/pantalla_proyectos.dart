import 'package:cupertino_ui/cupertino_ui.dart';

import '../componentes/componentes.dart';
import '../textos.dart';

class PantallaProyectos extends StatelessWidget {
  const PantallaProyectos({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(F4-T9): vistas Pendientes, Opciones y Anteriores.
    return const Pantalla(
      titulo: Textos.tituloProyectos,
      hijos: [
        VistaVacia(
          icono: CupertinoIcons.folder,
          texto: Textos.proyectosVacioTexto,
          detalle: Textos.proyectosVacioDetalle,
        ),
      ],
    );
  }
}
