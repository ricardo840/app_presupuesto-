import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/proyecto.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../presupuesto/rutas_presupuesto.dart';
import '../textos.dart';
import 'controlador_proyectos.dart';
import 'logica_proyectos.dart';
import 'piezas_proyectos.dart';
import 'rutas_proyectos.dart';
import 'textos_proyectos.dart';

/// Los proyectos en tres vistas: Pendientes, Opciones y Anteriores.
class PantallaProyectos extends ConsumerStatefulWidget {
  const PantallaProyectos({super.key});

  @override
  ConsumerState<PantallaProyectos> createState() => _PantallaProyectosState();
}

class _PantallaProyectosState extends ConsumerState<PantallaProyectos> {
  final TextEditingController _busqueda = TextEditingController();

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _nuevo() => context.push(RutasPresupuesto.nuevo);

  @override
  Widget build(BuildContext context) {
    final vista = ref.watch(vistaProvider);
    final consulta = ref.watch(busquedaProyectosProvider);
    final lista = ref.watch(listaProyectosProvider);
    final ahora = ref.watch(relojProvider)();

    final List<Widget> contenido;
    if (lista.hasValue) {
      final filas = clasificar(lista.requireValue, vista);
      if (filas.isEmpty) {
        contenido = [
          consulta.trim().isNotEmpty
              ? VistaVacia(
                  icono: CupertinoIcons.search,
                  texto: TextosProyectos.nadaCoincide,
                  detalle: TextosProyectos.nadaCoincideDetalle,
                  etiquetaAccion: Textos.limpiarBusqueda,
                  alAccion: () {
                    _busqueda.clear();
                    ref.read(busquedaProyectosProvider.notifier).poner('');
                  },
                )
              : _vacioDe(vista),
        ];
      } else {
        contenido = [
          for (final r in filas) _FilaProyecto(resumen: r, ahora: ahora),
        ];
      }
    } else if (lista.hasError) {
      contenido = [
        VistaError(
          mensaje: mensajeDeError(lista.error!),
          etiquetaAccion: Textos.reintentar,
          alAccion: () => ref.invalidate(listaProyectosProvider),
        ),
      ];
    } else {
      contenido = const [VistaCargando()];
    }

    return Pantalla(
      titulo: Textos.tituloProyectos,
      accion: BotonIcono(
        icono: CupertinoIcons.add_circled,
        etiqueta: TextosProyectos.nuevoPresupuesto,
        alTocar: _nuevo,
      ),
      hijos: [
        CampoOpciones<VistaProyectos>(
          etiqueta: TextosProyectos.vistas,
          maximoVisibles: VistaProyectos.values.length,
          valor: vista,
          opciones: [
            for (final v in VistaProyectos.values) OpcionCampo(v, v.texto),
          ],
          alCambiar: ref.read(vistaProvider.notifier).elegir,
        ),
        Buscador(
          controlador: _busqueda,
          sugerencia: TextosProyectos.buscarProyecto,
          alCambiar: ref.read(busquedaProyectosProvider.notifier).poner,
        ),
        ...contenido,
      ],
    );
  }

  Widget _vacioDe(VistaProyectos v) => switch (v) {
    VistaProyectos.pendientes => VistaVacia(
      icono: CupertinoIcons.folder,
      texto: TextosProyectos.vacioPendientesTexto,
      detalle: TextosProyectos.vacioPendientesDetalle,
      etiquetaAccion: TextosProyectos.nuevoPresupuesto,
      alAccion: _nuevo,
    ),
    VistaProyectos.opciones => VistaVacia(
      icono: CupertinoIcons.square_on_square,
      texto: TextosProyectos.vacioOpcionesTexto,
      detalle: TextosProyectos.vacioOpcionesDetalle,
      etiquetaAccion: TextosProyectos.nuevoPresupuesto,
      alAccion: _nuevo,
    ),
    VistaProyectos.anteriores => VistaVacia(
      icono: CupertinoIcons.archivebox,
      texto: TextosProyectos.vacioAnterioresTexto,
      detalle: TextosProyectos.vacioAnterioresDetalle,
      etiquetaAccion: TextosProyectos.nuevoPresupuesto,
      alAccion: _nuevo,
    ),
  };
}

class _FilaProyecto extends StatelessWidget {
  const _FilaProyecto({required this.resumen, required this.ahora});

  final ResumenProyecto resumen;
  final DateTime ahora;

  @override
  Widget build(BuildContext context) {
    final y = resumen.proyecto;
    final total = resumen.totalCentavos == null
        ? TextosProyectos.sinTotal
        : dinero(resumen.totalCentavos!);
    final cliente = resumen.cliente ?? TextosProyectos.sinCliente;
    final movido = TextosProyectos.movido(haceCuanto(y.actualizadoEn, ahora));
    return Semantics(
      button: true,
      label:
          '${y.titulo}, $cliente, ${TextosProyectos.folio(y.folio)}, $total, '
          '${textoEstado(y.estado)}, $movido',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push(RutasProyectos.detalle(y.id)),
        child: Tarjeta(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Espacio.toque),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sinPartirMedidas(y.titulo),
                        style: Estilo.negrita(context),
                      ),
                      Text(cliente, style: Estilo.base(context)),
                      Text(
                        '${TextosProyectos.folio(y.folio)} · '
                        '${TextosProyectos.opciones(resumen.opciones)}',
                        style: Estilo.chica(context),
                      ),
                      const SizedBox(height: Espacio.xs),
                      TextoEstado(estado: y.estado),
                      Text(movido, style: Estilo.chica(context)),
                    ],
                  ),
                ),
                const SizedBox(width: Espacio.m),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.35,
                  ),
                  child: Text(
                    total,
                    textAlign: TextAlign.end,
                    style: Estilo.negrita(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
