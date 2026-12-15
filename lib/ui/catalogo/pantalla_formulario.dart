import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../motor/catalogo/articulo.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'campos_catalogo.dart';
import 'controlador_catalogo.dart';
import 'logica_catalogo.dart';
import 'textos_catalogo.dart';

/// Alta y edición de un material. [clave] `null` es un material nuevo.
class PantallaFormularioMaterial extends ConsumerWidget {
  const PantallaFormularioMaterial({super.key, this.clave});

  final String? clave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titulo = clave == null
        ? TextosCatalogo.tituloNuevo
        : TextosCatalogo.tituloEditar;
    final datos = ref.watch(datosFormularioProvider(clave));
    if (datos.hasValue) return _Formulario(clave: clave, titulo: titulo);
    return PantallaInterna(
      titulo: titulo,
      hijos: [
        if (datos.hasError)
          VistaError(
            mensaje: mensajeDeError(datos.error!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () => ref.invalidate(datosFormularioProvider(clave)),
          )
        else
          const VistaCargando(),
      ],
    );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({required this.clave, required this.titulo});

  final String? clave;
  final String titulo;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  bool _libre = false;

  Future<void> _alIntentarSalir(bool salio) async {
    if (salio) return;
    final salir = await confirmar(
      context,
      TextosCatalogo.salirTitulo,
      TextosCatalogo.salirMensaje,
      TextosCatalogo.salir,
      destructiva: true,
    );
    if (salir && mounted) _cerrar();
  }

  /// Quita el bloqueo y, ya reconstruido, regresa.
  void _cerrar() {
    setState(() => _libre = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  Future<void> _guardar() async {
    final ctl = ref.read(controladorFormularioProvider(widget.clave).notifier);
    if (await ctl.guardar() && mounted) _cerrar();
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(controladorFormularioProvider(widget.clave));
    final ctl = ref.read(controladorFormularioProvider(widget.clave).notifier);
    final datos = ref.watch(datosFormularioProvider(widget.clave)).requireValue;
    final b = estado.borrador;
    final errores = estado.intento ? ctl.errores : const <String, String>{};
    final unidad = estado.unidad;
    void cambiar(BorradorMaterial Function(BorradorMaterial) f) =>
        ctl.cambiar(f);

    final peso = textoPeso(ctl.derivados);

    final hijos = <Widget>[
      CampoOpciones<TipoArticulo>(
        etiqueta: TextosCatalogo.tipoMaterial,
        valor: b.tipo,
        opciones: [
          for (final t in TipoArticulo.values)
            OpcionCampo(t, TextosCatalogo.tipo(t)),
        ],
        alCambiar: (t) => cambiar((x) => x.conTipo(t)),
      ),
      if (b.tipo == TipoArticulo.perfil)
        CampoOpciones<Familia>(
          etiqueta: TextosCatalogo.familia,
          valor: b.familia,
          maximoVisibles: familiasDePerfil.length,
          error: errores['familia'],
          opciones: [
            for (final f in familiasDePerfil)
              OpcionCampo(f, TextosCatalogo.familiaDe(f)),
          ],
          alCambiar: (f) => cambiar((x) => x.conFamilia(f)),
        ),
      if (b.familia != null) ...[
        if (clavesMedida(b.familia).isNotEmpty)
          CampoOpciones<UnidadMedidas>(
            etiqueta: TextosCatalogo.unidadMedidas,
            valor: unidad,
            opciones: const [
              OpcionCampo(UnidadMedidas.pulgadas, TextosCatalogo.pulgadas),
              OpcionCampo(UnidadMedidas.mm, TextosCatalogo.milimetros),
            ],
            alCambiar: ctl.cambiarUnidad,
          ),
        for (final k in clavesMedida(b.familia))
          CampoMedidaTaller(
            key: ValueKey('medida-$k-${unidad.name}'),
            etiqueta: etiquetaMedida(b.familia!, k),
            mm: b.medidas[k],
            unidad: unidad,
            error: errores[k],
            alCambiar: (v) => cambiar((x) => x.conMedida(k, v)),
          ),
        if (llevaEspesor(b.familia)) ...[
          CampoOpciones<ModoEspesor>(
            etiqueta: TextosCatalogo.modoEspesor,
            valor: b.modoEspesor,
            opciones: const [
              OpcionCampo(ModoEspesor.calibre, TextosCatalogo.modoCalibre),
              OpcionCampo(ModoEspesor.pulgadas, TextosCatalogo.pulgadas),
              OpcionCampo(ModoEspesor.mm, TextosCatalogo.milimetros),
            ],
            alCambiar: (m) => cambiar(
              (x) => x.copyWith(
                modoEspesor: m,
                espesorMm:
                    x.espesorMm ??
                    (m == ModoEspesor.calibre
                        ? null
                        : espesorDe(x, datos.calibres)),
              ),
            ),
          ),
          if (b.modoEspesor == ModoEspesor.calibre)
            CampoOpciones<int>(
              etiqueta: TextosCatalogo.calibre,
              valor: b.calibre,
              error: errores['espesor'],
              opciones: [
                for (final e
                    in (datos.calibres.entries.toList()
                      ..sort((a, c) => a.key.compareTo(c.key))))
                  OpcionCampo(
                    e.key,
                    TextosCatalogo.calibreDe(
                      e.key,
                      '${numero(e.value, decimales: 3)} mm',
                    ),
                  ),
              ],
              alCambiar: (n) => cambiar((x) => x.copyWith(calibre: n)),
            )
          else
            CampoMedidaTaller(
              key: ValueKey('espesor-${b.modoEspesor.name}'),
              etiqueta: TextosCatalogo.espesor,
              mm: b.espesorMm,
              unidad: b.modoEspesor == ModoEspesor.pulgadas
                  ? UnidadMedidas.pulgadas
                  : UnidadMedidas.mm,
              error: errores['espesor'],
              alCambiar: (v) => cambiar((x) => x.copyWith(espesorMm: v)),
            ),
        ],
      ] else if (b.tipo == TipoArticulo.perfil)
        Text(TextosCatalogo.elegirClase, style: Estilo.suave(context)),
      if (peso != null)
        Tarjeta(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  TextosCatalogo.pesoCalculado,
                  style: Estilo.base(context),
                ),
              ),
              Text(peso, style: Estilo.negrita(context)),
            ],
          ),
        ),
      CampoTexto(
        etiqueta: TextosCatalogo.nombre,
        valor: ctl.nombre,
        ayuda: TextosCatalogo.ayudaNombre,
        error: errores['nombre'],
        alCambiar: (t) => cambiar((x) => x.copyWith(nombreManual: t)),
      ),
      if (b.nombreManual != null && ctl.propuesto.isNotEmpty)
        BotonSecundario(
          texto: TextosCatalogo.usarNombreSugerido,
          alTocar: () => cambiar((x) => x.copyWith(nombreManual: null)),
        ),
      CampoOpciones<UnidadCompra>(
        etiqueta: TextosCatalogo.unidadCompra,
        valor: b.unidadCompra,
        opciones: [
          for (final u in unidadesValidas(b.tipo))
            OpcionCampo(u, TextosCatalogo.unidadTitulo(u)),
        ],
        alCambiar: (u) => cambiar((x) => x.copyWith(unidadCompra: u)),
      ),
      if (b.tipo == TipoArticulo.perfil) ...[
        CampoMedida(
          etiqueta: TextosCatalogo.largoTramoCampo,
          mm: b.largoTramoMm,
          error: errores['largo'],
          alCambiar: (v) => cambiar((x) => x.copyWith(largoTramoMm: v)),
        ),
        CampoNumero(
          etiqueta: b.familia == Familia.otro
              ? TextosCatalogo.pesoManual
              : TextosCatalogo.pesoManualOpcional,
          valor: b.pesoManualKgM,
          unidad: 'kg/m',
          error: errores['peso'],
          alCambiar: (v) => cambiar(
            (x) => x.copyWith(pesoManualKgM: (v != null && v > 0) ? v : null),
          ),
        ),
      ],
      if (b.tipo == TipoArticulo.lamina) ...[
        CampoMedida(
          etiqueta: TextosCatalogo.hojaAncho,
          mm: b.hojaAnchoMm,
          error: errores['hojaAncho'],
          alCambiar: (v) => cambiar((x) => x.copyWith(hojaAnchoMm: v)),
        ),
        CampoMedida(
          etiqueta: TextosCatalogo.hojaLargo,
          mm: b.hojaLargoMm,
          error: errores['hojaLargo'],
          alCambiar: (v) => cambiar((x) => x.copyWith(hojaLargoMm: v)),
        ),
      ],
      CampoDinero(
        etiqueta: TextosCatalogo.precio,
        centavos: b.precioCentavos,
        ayuda: TextosCatalogo.ayudaPrecio,
        error: errores['precio'],
        alCambiar: (v) => cambiar((x) => x.copyWith(precioCentavos: v)),
      ),
      CampoTexto(
        etiqueta: TextosCatalogo.proveedorCampo,
        valor: b.proveedor,
        alCambiar: (t) => cambiar((x) => x.copyWith(proveedor: t)),
      ),
      CampoTexto(
        etiqueta: TextosCatalogo.notasCampo,
        valor: b.notas,
        alCambiar: (t) => cambiar((x) => x.copyWith(notas: t)),
      ),
    ];
    return PopScope(
      canPop: !estado.hayCambios || _libre,
      onPopInvokedWithResult: (salio, _) => _alIntentarSalir(salio),
      child: PantallaInterna(
        titulo: widget.titulo,
        hijos: hijos,
        pie: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (estado.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Espacio.s),
                child: AvisoLinea(
                  texto: mensajeDeError(estado.error!),
                  esError: true,
                ),
              ),
            BotonPrincipal(
              texto: Textos.guardar,
              ocupado: estado.guardando,
              alTocar: _guardar,
            ),
          ],
        ),
      ),
    );
  }
}
