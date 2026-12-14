import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import '../../app/proveedores.dart';
import '../../app/version.dart';
import '../../datos/repositorios/ajustes.dart';
import '../componentes/componentes.dart';
import '../textos.dart';

class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO(F4-T10): datos del negocio, condiciones, unidades, respaldo.
    final modo = ref.watch(temaProvider).value ?? ModoTema.sistema;
    return Pantalla(
      titulo: Textos.tituloAjustes,
      hijos: [
        Seccion(
          titulo: Textos.seccionApariencia,
          filas: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: CampoOpciones<ModoTema>(
                etiqueta: Textos.tema,
                ayuda: Textos.temaAyuda,
                valor: modo,
                opciones: const [
                  OpcionCampo(ModoTema.sistema, Textos.temaSistema),
                  OpcionCampo(ModoTema.claro, Textos.temaClaro),
                  OpcionCampo(ModoTema.oscuro, Textos.temaOscuro),
                ],
                alCambiar: (m) =>
                    ref.read(ajustesProvider).guardar(ClaveAjuste.tema, m.name),
              ),
            ),
          ],
        ),
        const Seccion(
          titulo: Textos.seccionAcercaDe,
          filas: [FilaLista(titulo: Textos.version, valor: versionApp)],
        ),
      ],
    );
  }
}
