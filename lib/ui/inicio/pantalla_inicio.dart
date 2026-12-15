import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import '../../app/proveedores.dart';
import '../../datos/estados.dart';
import '../../datos/modelos/proyecto.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../presupuesto/rutas_presupuesto.dart';
import '../textos.dart';
import 'proveedores_inicio.dart';
import 'textos_inicio.dart';

String _estado(EstadoTrabajo? e) => switch (e) {
  EstadoTrabajo.enviado => TextosInicio.estadoEnviado,
  EstadoTrabajo.aprobado => TextosInicio.estadoAprobado,
  EstadoTrabajo.enProceso => TextosInicio.estadoEnProceso,
  _ => TextosInicio.estadoBorrador,
};

class PantallaInicio extends ConsumerWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendientes = ref.watch(pendientesRecientesProvider);
    final porRevisar = ref.watch(preciosPorRevisarProvider).value ?? 0;
    // TODO(F7-T5): botón de micrófono para cotizar hablando.
    return Pantalla(
      titulo: Textos.tituloInicio,
      hijos: [
        _BotonNuevo(alTocar: () => context.push(RutasPresupuesto.nuevo)),
        if (porRevisar > 0)
          Seccion(
            filas: [
              FilaLista(
                titulo: TextosInicio.avisoPrecios(porRevisar),
                subtitulo: TextosInicio.avisoPreciosDetalle,
                alTocar: () => context.go(Rutas.catalogo),
              ),
            ],
          ),
        if (pendientes.hasError)
          VistaError(
            mensaje: mensajeDeError(pendientes.error!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () => ref.invalidate(pendientesRecientesProvider),
          )
        else if (!pendientes.hasValue)
          const VistaCargando()
        else if (pendientes.requireValue.isEmpty)
          const VistaVacia(
            icono: CupertinoIcons.hammer,
            texto: Textos.inicioVacioTexto,
            detalle: TextosInicio.vacioDetalle,
          )
        else
          Seccion(
            titulo: TextosInicio.pendientes,
            filas: [
              for (final r in pendientes.requireValue)
                FilaLista(
                  titulo: r.proyecto.titulo.isEmpty
                      ? TextosInicio.sinTitulo
                      : r.proyecto.titulo,
                  subtitulo: [
                    ?r.cliente,
                    _estado(r.proyecto.estado),
                  ].join(' · '),
                  valor: r.totalCentavos == null
                      ? TextosInicio.sinTotal
                      : dinero(r.totalCentavos!),
                  alTocar: () => _abrir(context, ref, r.proyecto),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _abrir(
    BuildContext context,
    WidgetRef ref,
    Proyecto proyecto,
  ) async {
    final opciones = await ref.read(proyectosProvider).opciones(proyecto.id);
    if (!context.mounted) return;
    if (opciones.isEmpty) {
      await avisar(context, TextosInicio.noSeAbrio);
      return;
    }
    final elegida = opciones
        .where((o) => o.id == proyecto.opcionElegidaId)
        .firstOrNull;
    final o = elegida ?? opciones.first;
    if (!context.mounted) return;
    await context.push<void>(RutasPresupuesto.opcion(proyecto.id, o.id));
  }
}

class _BotonNuevo extends StatelessWidget {
  const _BotonNuevo({required this.alTocar});

  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Semantics(
      button: true,
      label: TextosInicio.nuevoPresupuesto,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.acento,
            borderRadius: BorderRadius.circular(14),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 88),
            child: Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    CupertinoIcons.add_circled,
                    size: 32,
                    color: p.textoSobreAcento,
                  ),
                  const SizedBox(width: Espacio.m),
                  Flexible(
                    child: Text(
                      TextosInicio.nuevoPresupuesto,
                      textAlign: TextAlign.center,
                      style: Estilo.titulo(context)
                          .copyWith(color: p.textoSobreAcento),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
