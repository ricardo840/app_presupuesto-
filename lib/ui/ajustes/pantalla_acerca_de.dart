import 'package:cupertino_ui/cupertino_ui.dart';

import '../../app/version.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';
import 'textos_ajustes.dart';

class PantallaAcercaDe extends StatelessWidget {
  const PantallaAcercaDe({super.key});

  @override
  Widget build(BuildContext context) => PantallaInterna(
    titulo: TextosAjustes.acercaDe,
    hijos: [
      Text(Textos.nombreApp, style: Estilo.titulo(context)),
      const Seccion(
        filas: [FilaLista(titulo: Textos.version, valor: versionApp)],
      ),
      Text(TextosAjustes.acercaDeTexto, style: Estilo.suave(context)),
    ],
  );
}
