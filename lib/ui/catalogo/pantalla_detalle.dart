import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/proveedores.dart';
import '../../datos/error_datos.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/catalogo/calibres.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/catalogo/derivados.dart';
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

/// Un material: precio grande, datos, historial y acciones.
class PantallaDetalleMaterial extends ConsumerWidget {
  const PantallaDetalleMaterial({super.key, required this.clave});

  final String clave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valor = ref.watch(articuloProvider(clave));
    if (valor.hasValue) {
      final g = valor.requireValue;
      if (g == null) {
        return PantallaInterna(
          titulo: Textos.tituloCatalogo,
          hijos: [
            VistaError(
              mensaje: mensajeDeError(
                ErrorDatos('no_encontrado', detalle: clave),
              ),
              etiquetaAccion: Textos.atras,
              alAccion: () => context.pop(),
            ),
          ],
        );
      }
      return _Detalle(material: g);
    }
    if (valor.hasError) {
      return PantallaInterna(
        titulo: Textos.tituloCatalogo,
        hijos: [
          VistaError(
            mensaje: mensajeDeError(valor.error!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () => ref.invalidate(materialesProvider),
          ),
        ],
      );
    }
    return const PantallaInterna(
      titulo: Textos.tituloCatalogo,
      hijos: [VistaCargando()],
    );
  }
}

class _Detalle extends ConsumerWidget {
  const _Detalle({required this.material});

  final ArticuloGuardado material;

  Future<void> _alternarActivo(BuildContext context, WidgetRef ref) async {
    try {
      await ref
          .read(accionesCatalogoProvider)
          .activar(material.id, activo: !material.activo);
    } catch (e) {
      if (context.mounted) await avisar(context, mensajeDeError(e));
    }
  }

  Future<void> _borrar(BuildContext context, WidgetRef ref) async {
    final a = material.articulo;
    final ok = await confirmar(
      context,
      TextosCatalogo.confirmarBorrarTitulo,
      TextosCatalogo.confirmarBorrarMensaje(a.nombre),
      Textos.borrar,
      destructiva: true,
    );
    if (!ok || !context.mounted) return;
    try {
      final borrado = await ref
          .read(accionesCatalogoProvider)
          .borrar(material.id);
      if (!context.mounted) return;
      if (borrado) {
        context.pop();
      } else {
        await avisar(context, TextosCatalogo.desactivadoPorUso);
      }
    } catch (e) {
      if (context.mounted) await avisar(context, mensajeDeError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Paleta.de(context);
    final a = material.articulo;
    final ahora = ref.watch(relojProvider)();
    final calibres = ref.watch(calibresProvider).value ?? calibresMm;
    final constantes =
        ref.watch(constantesProvider).value ?? const Constantes();
    final historial = ref.watch(historialProvider(material.id));
    final viejo = precioViejo(material.precioActualizadoEn, ahora);
    final medidas = textoMedidasDe(a);
    final espesor = textoEspesorDe(a, calibres);
    final peso = textoPeso(calcularDerivados(a, constantes.densidadKgM3));
    final datos = <(String, String)>[
      if (medidas != null) (TextosCatalogo.medidas, medidas),
      if (espesor != null) (TextosCatalogo.espesor, espesor),
      if (peso != null) (TextosCatalogo.peso, peso),
      (TextosCatalogo.seCompraPor, TextosCatalogo.unidad(a.unidadCompra)),
      if (a.largoTramoMm != null)
        (TextosCatalogo.largoTramo, medida(a.largoTramoMm!)),
      if (a.hojaMm != null)
        (
          TextosCatalogo.hoja,
          '${medida(a.hojaMm!.ancho)} x ${medida(a.hojaMm!.largo)}',
        ),
      if ((material.proveedor ?? '').isNotEmpty)
        (TextosCatalogo.proveedor, material.proveedor!),
      if ((material.notas ?? '').isNotEmpty)
        (TextosCatalogo.notas, material.notas!),
    ];
    return PantallaInterna(
      titulo: a.nombre,
      hijos: [
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                dinero(centavosDePrecio(a.precio)),
                style: Estilo.numero(context),
              ),
              Text(
                TextosCatalogo.precioPorUnidad(
                  '',
                  TextosCatalogo.unidad(a.unidadCompra),
                ).trim(),
                style: Estilo.suave(context),
              ),
              const SizedBox(height: Espacio.s),
              TextoAntiguedad(
                texto: TextosCatalogo.actualizado(
                  haceCuanto(material.precioActualizadoEn, ahora),
                ),
                viejo: viejo,
                grande: true,
              ),
              if (material.esEjemplo || !material.activo)
                Padding(
                  padding: const EdgeInsets.only(top: Espacio.s),
                  child: Wrap(
                    spacing: Espacio.s,
                    runSpacing: Espacio.xs,
                    children: [
                      if (material.esEjemplo) const EtiquetaEjemplo(),
                      if (!material.activo) const EtiquetaDesactivado(),
                    ],
                  ),
                ),
              if (!material.activo)
                Padding(
                  padding: const EdgeInsets.only(top: Espacio.s),
                  child: Text(
                    TextosCatalogo.materialInactivoAviso,
                    style: Estilo.chica(context),
                  ),
                ),
              const SizedBox(height: Espacio.l),
              BotonPrincipal(
                texto: TextosCatalogo.cambiarPrecio,
                alTocar: () => flujoCambiarPrecio(context, ref, material),
              ),
            ],
          ),
        ),
        Seccion(
          titulo: TextosCatalogo.seccionDatos,
          filas: [for (final d in datos) FilaLista(titulo: d.$1, valor: d.$2)],
        ),
        historial.when(
          data: (h) => Seccion(
            titulo: TextosCatalogo.seccionHistorial,
            filas: h.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.all(Espacio.l),
                      child: Text(
                        TextosCatalogo.historialVacio,
                        style: Estilo.suave(context),
                      ),
                    ),
                  ]
                : [
                    for (final r in h)
                      FilaLista(
                        titulo: fecha(r.fecha),
                        valor: dinero(r.precioCentavos),
                      ),
                  ],
          ),
          loading: () => const VistaCargando(),
          error: (e, _) => VistaError(
            mensaje: mensajeDeError(e),
            etiquetaAccion: Textos.reintentar,
            alAccion: () => ref.invalidate(historialProvider(material.id)),
          ),
        ),
        BotonSecundario(
          texto: Textos.editar,
          alTocar: () => context.push(RutasCatalogo.editar(a.clave)),
        ),
        BotonSecundario(
          texto: material.activo
              ? TextosCatalogo.desactivar
              : TextosCatalogo.activar,
          alTocar: () => _alternarActivo(context, ref),
        ),
        Semantics(
          button: true,
          label: TextosCatalogo.borrarMaterial,
          excludeSemantics: true,
          child: CupertinoButton(
            minimumSize: const Size(Espacio.toque, Espacio.toque),
            onPressed: () => _borrar(context, ref),
            child: Text(
              TextosCatalogo.borrarMaterial,
              style: Estilo.negrita(context, color: p.error),
            ),
          ),
        ),
      ],
    );
  }
}
