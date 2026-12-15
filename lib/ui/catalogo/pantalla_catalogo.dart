import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'controlador_catalogo.dart';
import 'hoja_precio.dart';
import 'logica_catalogo.dart';
import 'piezas_catalogo.dart';
import 'rutas_catalogo.dart';
import 'textos_catalogo.dart';

/// Lista de materiales: busca, filtra por tipo y deja cambiar un precio sin
/// abrir el detalle.
class PantallaCatalogo extends ConsumerStatefulWidget {
  const PantallaCatalogo({super.key});

  @override
  ConsumerState<PantallaCatalogo> createState() => _PantallaCatalogoState();
}

class _PantallaCatalogoState extends ConsumerState<PantallaCatalogo> {
  // Vive aquí para que lo escrito no se pierda si el campo sale de pantalla.
  final TextEditingController _busqueda = TextEditingController();

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _verTodo() {
    _busqueda.clear();
    ref.read(busquedaProvider.notifier).poner('');
    ref.read(filtroProvider.notifier).elegir(FiltroTipo.todos);
  }

  @override
  Widget build(BuildContext context) {
    final materiales = ref.watch(materialesProvider);
    final consulta = ref.watch(busquedaProvider);
    final filtro = ref.watch(filtroProvider);
    final ahora = ref.watch(relojProvider)();

    final List<Widget> hijos;
    if (materiales.hasValue) {
      final todos = materiales.requireValue;
      if (todos.isEmpty) {
        hijos = [
          VistaVacia(
            icono: CupertinoIcons.square_stack_3d_up,
            texto: Textos.catalogoVacioTexto,
            detalle: Textos.catalogoVacioDetalle,
            etiquetaAccion: TextosCatalogo.catalogoVacioAccion,
            alAccion: () => context.push(RutasCatalogo.nuevo),
          ),
        ];
      } else {
        final visibles = filtrarMateriales(
          todos,
          consulta: consulta,
          filtro: filtro,
        );
        hijos = [
          if (todos.any((g) => g.esEjemplo))
            const Tarjeta(
              child: AvisoLinea(texto: TextosCatalogo.avisoEjemplo),
            ),
          Buscador(
            controlador: _busqueda,
            sugerencia: TextosCatalogo.buscarMaterial,
            alCambiar: ref.read(busquedaProvider.notifier).poner,
          ),
          CampoOpciones<FiltroTipo>(
            etiqueta: TextosCatalogo.filtroTipo,
            maximoVisibles: FiltroTipo.values.length,
            valor: filtro,
            opciones: [
              for (final f in FiltroTipo.values) OpcionCampo(f, f.texto),
            ],
            alCambiar: ref.read(filtroProvider.notifier).elegir,
          ),
          Text(
            Textos.materiales(visibles.length),
            style: Estilo.suave(context),
          ),
          if (visibles.isEmpty)
            VistaVacia(
              icono: CupertinoIcons.search,
              texto: TextosCatalogo.nadaCoincide,
              detalle: TextosCatalogo.nadaCoincideDetalle,
              etiquetaAccion: TextosCatalogo.mostrarTodo,
              alAccion: _verTodo,
            )
          else
            for (final grupo in agruparMateriales(visibles)) ...[
              Semantics(
                header: true,
                child: Text(grupo.titulo, style: Estilo.negrita(context)),
              ),
              for (final g in grupo.materiales)
                _FilaMaterial(material: g, ahora: ahora),
            ],
        ];
      }
    } else if (materiales.hasError) {
      hijos = [
        VistaError(
          mensaje: mensajeDeError(materiales.error!),
          etiquetaAccion: Textos.reintentar,
          alAccion: () => ref.invalidate(materialesProvider),
        ),
      ];
    } else {
      hijos = const [VistaCargando()];
    }

    return Pantalla(
      titulo: Textos.tituloCatalogo,
      accion: BotonIcono(
        icono: CupertinoIcons.add_circled,
        etiqueta: TextosCatalogo.agregarMaterial,
        alTocar: () => context.push(RutasCatalogo.nuevo),
      ),
      hijos: hijos,
    );
  }
}

/// Una fila: el nombre y el precio abren el detalle; el botón de la derecha
/// cambia el precio (también se puede mantener presionada la fila).
class _FilaMaterial extends ConsumerWidget {
  const _FilaMaterial({required this.material, required this.ahora});

  final ArticuloGuardado material;
  final DateTime ahora;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Paleta.de(context);
    final a = material.articulo;
    final viejo = precioViejo(material.precioActualizadoEn, ahora);
    final antiguedad = TextosCatalogo.actualizado(
      haceCuanto(material.precioActualizadoEn, ahora),
    );
    final precio = textoPrecio(a);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.superficie,
        border: Border.all(color: p.borde),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: '${a.nombre}, $precio, $antiguedad',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.push(RutasCatalogo.detalle(a.clave)),
                onLongPress: () => flujoCambiarPrecio(context, ref, material),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: Espacio.toque),
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: Espacio.l,
                      top: Espacio.m,
                      bottom: Espacio.m,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.nombre, style: Estilo.base(context)),
                        const SizedBox(height: Espacio.xs),
                        Text(precio, style: Estilo.negrita(context)),
                        const SizedBox(height: Espacio.xs),
                        TextoAntiguedad(texto: antiguedad, viejo: viejo),
                        if (material.esEjemplo || !material.activo)
                          Padding(
                            padding: const EdgeInsets.only(top: Espacio.xs),
                            child: Wrap(
                              spacing: Espacio.s,
                              runSpacing: Espacio.xs,
                              children: [
                                if (material.esEjemplo) const EtiquetaEjemplo(),
                                if (!material.activo)
                                  const EtiquetaDesactivado(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          BotonIcono(
            icono: CupertinoIcons.money_dollar_circle,
            etiqueta: TextosCatalogo.cambiarPrecioDe(a.nombre),
            alTocar: () => flujoCambiarPrecio(context, ref, material),
          ),
        ],
      ),
    );
  }
}
