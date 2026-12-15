import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'estado_edicion.dart';
import 'proveedores_presupuesto.dart';
import 'textos_presupuesto.dart';

/// Resultado mínimo: el total y los renglones que ve el cliente.
// TODO(F4-T5): pantalla de resultado completa (desglose, plano, cortes).
class PantallaResultado extends ConsumerWidget {
  const PantallaResultado({super.key, required this.args});

  final ArgsEdicion args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(controladorEdicionProvider(args));
    if (e.errorCarga != null) {
      return PantallaInterna(
        titulo: TextosPresupuesto.tituloResultado,
        hijos: [VistaError(mensaje: mensajeDeError(e.errorCarga!))],
      );
    }
    if (e.cargando) {
      return const PantallaInterna(
        titulo: TextosPresupuesto.tituloResultado,
        hijos: [VistaCargando()],
      );
    }
    final total = e.totalCentavos;
    final items = e.presupuesto?.presentacion?.items ?? const [];
    return PantallaInterna(
      titulo: e.titulo.trim().isEmpty ? e.nombrePlantilla : e.titulo.trim(),
      hijos: [
        if (total == null)
          const AvisoLinea(
            texto: TextosPresupuesto.resultadoSinTotal,
            esError: true,
          )
        else
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TextosPresupuesto.resultadoTotal,
                  style: Estilo.chica(context),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(dinero(total), style: Estilo.numero(context)),
                ),
              ],
            ),
          ),
        if (total != null)
          items.isEmpty
              ? Text(
                  TextosPresupuesto.resultadoSinLineas,
                  style: Estilo.suave(context),
                )
              : Seccion(
                  filas: [
                    for (final i in items)
                      FilaLista(titulo: i.nombre, valor: dinero(i.centavos)),
                  ],
                ),
      ],
    );
  }
}
