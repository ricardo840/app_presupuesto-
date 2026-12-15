import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/proveedores.dart';
import '../../app/version.dart';
import '../../datos/repositorios/ajustes.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'proveedores_ajustes.dart';
import 'rutas_ajustes.dart';
import 'textos_ajustes.dart';

String _nombreUnidad(UnidadMedida u) => switch (u) {
  UnidadMedida.pulgadas => TextosAjustes.pulgadas,
  UnidadMedida.metros => TextosAjustes.metros,
  UnidadMedida.centimetros => TextosAjustes.centimetros,
  UnidadMedida.milimetros => TextosAjustes.milimetros,
};

class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(temaProvider).value ?? ModoTema.sistema;
    final negocio = ref.watch(negocioProvider);
    final condiciones = ref.watch(condicionesProvider);
    final unidad = ref.watch(unidadMedidaProvider).value;
    final error = negocio.error ?? condiciones.error;
    final router = GoRouter.of(context);
    final sinNombre = negocio.hasValue && negocio.requireValue.nombre.isEmpty;
    return Pantalla(
      titulo: Textos.tituloAjustes,
      // Todo en un solo bloque: la lista es corta y así se construye entera
      // (una prueba y el lector de pantalla la ven completa).
      hijos: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espacio.l,
          children: [
            if (error != null)
              AvisoLinea(esError: true, texto: mensajeDeError(error)),
            Seccion(
              titulo: TextosAjustes.seccionNegocio,
              filas: [
                FilaLista(
                  titulo: TextosAjustes.miTaller,
                  subtitulo: !negocio.hasValue
                      ? null
                      : sinNombre
                      ? TextosAjustes.faltaNombre
                      : negocio.requireValue.nombre,
                  alTocar: () => router.push(RutasAjustes.taller),
                ),
                FilaLista(
                  titulo: TextosAjustes.condiciones,
                  subtitulo: condiciones.hasValue
                      ? TextosAjustes.resumenCondiciones(
                          (condiciones.requireValue.anticipo * 100).round(),
                          condiciones.requireValue.vigenciaDias,
                        )
                      : null,
                  alTocar: () => router.push(RutasAjustes.condiciones),
                ),
                FilaLista(
                  titulo: TextosAjustes.medidasYCalculo,
                  subtitulo: unidad == null ? null : _nombreUnidad(unidad),
                  alTocar: () => router.push(RutasAjustes.medidas),
                ),
              ],
            ),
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
                    alCambiar: (m) => ref
                        .read(ajustesProvider)
                        .guardar(ClaveAjuste.tema, m.name),
                  ),
                ),
              ],
            ),
            Seccion(
              titulo: TextosAjustes.acercaDe,
              filas: [
                // TODO(F4-T11): abrir la pantalla de respaldo.
                const FilaLista(
                  titulo: TextosAjustes.respaldo,
                  valor: TextosAjustes.muyPronto,
                ),
                FilaLista(
                  titulo: Textos.version,
                  valor: versionApp,
                  alTocar: () => router.push(RutasAjustes.acercaDe),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
