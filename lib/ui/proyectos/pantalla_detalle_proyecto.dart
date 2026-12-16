import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../datos/estados.dart';
import '../../datos/modelos/proyecto.dart';
import '../componentes/guardado.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../presupuesto/rutas_presupuesto.dart';
import '../textos.dart';
import 'controlador_proyectos.dart';
import 'hoja_cliente.dart';
import 'logica_proyectos.dart';
import 'piezas_proyectos.dart';
import 'rutas_proyectos.dart';
import 'textos_proyectos.dart';

/// Un proyecto: sus datos, su cliente, el estado y sus opciones.
class PantallaDetalleProyecto extends ConsumerStatefulWidget {
  const PantallaDetalleProyecto({super.key, required this.id});

  final int id;

  @override
  ConsumerState<PantallaDetalleProyecto> createState() =>
      _PantallaDetalleProyectoState();
}

class _PantallaDetalleProyectoState
    extends ConsumerState<PantallaDetalleProyecto>
    with WidgetsBindingObserver, GuardadoAlSalir {
  // Lo escrito vive aquí; se guarda solo, tras una pausa, al salir y al pasar
  // la app al fondo.
  String? _titulo;
  String? _direccion;
  String? _notas;
  String? _errorTitulo;

  /// Lo último que se leyó del proyecto, para guardar sin esperar al build.
  Proyecto? _ultimo;
  bool _ocupado = false;

  late final AccionesProyectos _acciones;

  @override
  void initState() {
    super.initState();
    _acciones = ref.read(accionesProyectosProvider);
  }

  /// Corre [accion]; un error se explica con su mensaje.
  Future<bool> _correr(Future<void> Function() accion) async {
    setState(() => _ocupado = true);
    try {
      await accion();
      return true;
    } catch (e) {
      if (mounted) await avisar(context, mensajeDeError(e));
      return false;
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  /// Programa el guardado de lo escrito. Un nombre vacío se avisa junto al
  /// campo y no se guarda; lo demás sí.
  void _cambiaronDatos() {
    final y = _ultimo;
    if (y == null) return;
    final vacio = (_titulo ?? y.titulo).trim().isEmpty;
    setState(() => _errorTitulo = vacio ? TextosProyectos.tituloVacio : null);
    guardador.programar('datos', () {
      final base = _ultimo ?? y;
      final titulo = (_titulo ?? base.titulo).trim();
      return _acciones.editarDatos(
        y.id,
        titulo: titulo.isEmpty ? base.titulo : titulo,
        direccionObra: _direccion ?? base.direccionObra ?? '',
        notas: _notas ?? base.notas ?? '',
      );
    });
  }

  Future<void> _elegirCliente(Proyecto y) async {
    final id = await elegirClienteEnHoja(context);
    if (id == null || !mounted) return;
    await _correr(() => _acciones.ponerCliente(y.id, id));
  }

  Future<void> _paso(Proyecto y, List<Opcion> opciones, PasoEstado paso) async {
    switch (paso) {
      case PasoEstado.enviar:
        if (!await confirmar(
          context,
          TextosProyectos.enviarTitulo,
          TextosProyectos.enviarMensaje,
          TextosProyectos.enviar,
        )) {
          return;
        }
        await _correr(() => _acciones.cambiarEstado(y.id, paso.destino!));
      case PasoEstado.reenviar:
        if (!await confirmar(
          context,
          TextosProyectos.reenviarTitulo,
          TextosProyectos.reenviarMensaje,
          TextosProyectos.enviar,
        )) {
          return;
        }
        await _correr(() => _acciones.reenviar(y.id));
      case PasoEstado.aprobar:
        final int id;
        switch (decidirAprobacion(y, opciones)) {
          case AprobarConElegida():
            id = y.opcionElegidaId!;
          case AprobarEligiendo(:final opcionId):
            id = opcionId;
          case AprobarPreguntando():
            final r = await _preguntarOpcion(opciones);
            if (r == null) return;
            id = r;
        }
        await _correr(() => _acciones.aprobar(y, id));
      case PasoEstado.rechazar:
        if (!await confirmar(
          context,
          TextosProyectos.rechazarTitulo,
          TextosProyectos.rechazarMensaje,
          TextosProyectos.confirmarRechazo,
          destructiva: true,
        )) {
          return;
        }
        await _correr(() => _acciones.cambiarEstado(y.id, paso.destino!));
      case PasoEstado.terminar:
        if (!await confirmar(
          context,
          TextosProyectos.terminarTitulo,
          TextosProyectos.terminarMensaje,
          TextosProyectos.confirmarTermino,
        )) {
          return;
        }
        await _correr(() => _acciones.cambiarEstado(y.id, paso.destino!));
      case PasoEstado.empezar:
        await _correr(() => _acciones.cambiarEstado(y.id, paso.destino!));
    }
  }

  Future<int?> _preguntarOpcion(List<Opcion> opciones) =>
      showCupertinoModalPopup<int>(
        context: context,
        builder: (c) => CupertinoActionSheet(
          title: const Text(TextosProyectos.elegirOpcionTitulo),
          actions: [
            for (final o in opciones)
              CupertinoActionSheetAction(
                onPressed: () => Navigator.of(c).pop(o.id),
                child: Text(o.datos.nombre),
              ),
          ],
          cancelButton: CupertinoActionSheetAction(
            onPressed: () => Navigator.of(c).pop(),
            child: const Text(Textos.cancelar),
          ),
        ),
      );

  Future<void> _borrarOpcion(Opcion o) async {
    if (!await confirmar(
      context,
      TextosProyectos.borrarOpcionTitulo,
      TextosProyectos.borrarOpcionMensaje(o.datos.nombre),
      Textos.borrar,
      destructiva: true,
    )) {
      return;
    }
    await _correr(() => _acciones.borrarOpcion(o.id));
  }

  Future<void> _usarComoBase(Proyecto y) async {
    final tipo = await showCupertinoModalPopup<TipoRegistro>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        title: const Text(TextosProyectos.usarComoTitulo),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(c).pop(TipoRegistro.trabajo),
            child: const Text(TextosProyectos.comoTrabajo),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(c).pop(TipoRegistro.modelo),
            child: const Text(TextosProyectos.comoModelo),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(c).pop(),
          child: const Text(Textos.cancelar),
        ),
      ),
    );
    if (tipo == null || !mounted) return;
    Proyecto? nuevo;
    await _correr(() async => nuevo = await _acciones.usarComoBase(y.id, tipo));
    if (nuevo != null && mounted) {
      context.pushReplacement(RutasProyectos.detalle(nuevo!.id));
    }
  }

  Future<void> _guardarComoModelo(Proyecto y) async {
    final ok = await _correr(
      () => _acciones.usarComoBase(y.id, TipoRegistro.modelo),
    );
    if (ok && mounted) await avisar(context, TextosProyectos.modeloGuardado);
  }

  Future<void> _borrarProyecto(Proyecto y) async {
    if (!await confirmar(
      context,
      TextosProyectos.borrarProyectoTitulo,
      TextosProyectos.borrarProyectoMensaje,
      Textos.borrar,
      destructiva: true,
    )) {
      return;
    }
    final ok = await _correr(() => _acciones.borrarProyecto(y.id));
    if (ok && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final proyecto = ref.watch(proyectoProvider(widget.id));
    final opciones = ref.watch(opcionesProyectoProvider(widget.id));

    if (proyecto.hasError || opciones.hasError) {
      return PantallaInterna(
        titulo: TextosProyectos.tituloDetalle,
        hijos: [
          VistaError(
            mensaje: mensajeDeError((proyecto.error ?? opciones.error)!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () {
              ref.invalidate(proyectoProvider(widget.id));
              ref.invalidate(opcionesProyectoProvider(widget.id));
            },
          ),
        ],
      );
    }
    if (!proyecto.hasValue || !opciones.hasValue) {
      return const PantallaInterna(
        titulo: TextosProyectos.tituloDetalle,
        hijos: [VistaCargando()],
      );
    }
    final y = proyecto.requireValue;
    if (y == null) {
      return const PantallaInterna(
        titulo: TextosProyectos.tituloDetalle,
        hijos: [
          VistaVacia(
            icono: CupertinoIcons.folder,
            texto: TextosProyectos.noExiste,
            detalle: TextosProyectos.noExisteDetalle,
          ),
        ],
      );
    }
    final ops = opciones.requireValue;
    final pasos = pasosPosibles(
      y.estado,
      hayOpcionesSinCongelar: ops.any((o) => !o.congelada),
    );
    _ultimo = y;

    return PantallaInterna(
      titulo: y.titulo,
      accion: IndicadorGuardado(guardador: guardador),
      hijos: [
        _Cabecera(proyecto: y),
        if (y.tipo == TipoRegistro.trabajo)
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    TextosProyectos.seccionEstado,
                    style: Estilo.negrita(context),
                  ),
                ),
                const SizedBox(height: Espacio.s),
                Text(
                  '${TextosProyectos.estadoActual}:',
                  style: Estilo.base(context),
                ),
                TextoEstado(estado: y.estado),
                for (final paso in pasos) ...[
                  const SizedBox(height: Espacio.m),
                  paso == PasoEstado.rechazar || paso == PasoEstado.reenviar
                      ? BotonSecundario(
                          texto: paso.texto,
                          alTocar: _ocupado ? null : () => _paso(y, ops, paso),
                        )
                      : BotonPrincipal(
                          texto: paso.texto,
                          alTocar: _ocupado ? null : () => _paso(y, ops, paso),
                        ),
                ],
              ],
            ),
          ),
        Semantics(
          header: true,
          child: Text(
            TextosProyectos.seccionOpciones,
            style: Estilo.titulo(context),
          ),
        ),
        for (final o in ops)
          _TarjetaOpcion(
            proyecto: y,
            opcion: o,
            puedeElegir: puedeElegirOpcion(y.estado),
            puedeDuplicar: puedeDuplicarOpcion(y),
            puedeBorrar: puedeBorrarOpcion(y, o, ops.length),
            ocupado: _ocupado,
            alElegir: () => _correr(() => _acciones.elegirOpcion(y.id, o.id)),
            alDuplicar: () => _correr(() => _acciones.duplicarOpcion(o.id)),
            alBorrar: () => _borrarOpcion(o),
          ),
        if (ops.any((o) => o.datos.totalCentavos != null))
          BotonSecundario(
            texto: TextosProyectos.ensenarAlCliente,
            alTocar: () => context.push(RutasPresupuesto.cliente(y.id)),
          ),
        if (puedeAgregarOpcion(y.estado))
          BotonSecundario(
            texto: TextosProyectos.agregarOpcion,
            alTocar: _ocupado
                ? null
                : () => _correr(() => _acciones.agregarOpcion(y, ops)),
          ),
        if (y.tipo == TipoRegistro.trabajo)
          _SeccionCliente(
            proyecto: y,
            alElegir: () => _elegirCliente(y),
            alQuitar: () => _correr(() => _acciones.quitarCliente(y.id)),
          ),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  TextosProyectos.seccionDatos,
                  style: Estilo.negrita(context),
                ),
              ),
              const SizedBox(height: Espacio.m),
              CampoTexto(
                etiqueta: TextosProyectos.campoTitulo,
                valor: _titulo ?? y.titulo,
                error: _errorTitulo,
                alCambiar: (v) {
                  _titulo = v;
                  _cambiaronDatos();
                },
              ),
              const SizedBox(height: Espacio.m),
              CampoTexto(
                etiqueta: TextosProyectos.campoDireccionObra,
                valor: _direccion ?? y.direccionObra ?? '',
                lineas: 2,
                alCambiar: (v) {
                  _direccion = v;
                  _cambiaronDatos();
                },
              ),
              const SizedBox(height: Espacio.m),
              CampoTexto(
                etiqueta: TextosProyectos.campoNotas,
                valor: _notas ?? y.notas ?? '',
                lineas: 4,
                alCambiar: (v) {
                  _notas = v;
                  _cambiaronDatos();
                },
              ),
              AvisoGuardado(guardador: guardador),
            ],
          ),
        ),
        if (ofreceUsarComoBase(y))
          BotonSecundario(
            texto: TextosProyectos.usarComoBase,
            alTocar: _ocupado ? null : () => _usarComoBase(y),
          )
        else
          BotonSecundario(
            texto: TextosProyectos.guardarComoModelo,
            alTocar: _ocupado ? null : () => _guardarComoModelo(y),
          ),
        BotonSecundario(
          texto: TextosProyectos.borrarProyecto,
          alTocar: _ocupado ? null : () => _borrarProyecto(y),
        ),
      ],
    );
  }
}

class _Cabecera extends ConsumerWidget {
  const _Cabecera({required this.proyecto});

  final Proyecto proyecto;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(TextosProyectos.folio(proyecto.folio), style: Estilo.suave(context)),
      if (proyecto.tipo == TipoRegistro.modelo)
        TextoEstado(estado: proyecto.estado),
    ],
  );
}

class _SeccionCliente extends ConsumerWidget {
  const _SeccionCliente({
    required this.proyecto,
    required this.alElegir,
    required this.alQuitar,
  });

  final Proyecto proyecto;
  final VoidCallback alElegir;
  final VoidCallback alQuitar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = proyecto.clienteId;
    final cliente = id == null ? null : ref.watch(clienteDeProvider(id)).value;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              TextosProyectos.seccionCliente,
              style: Estilo.negrita(context),
            ),
          ),
          const SizedBox(height: Espacio.s),
          if (cliente == null)
            Text(
              TextosProyectos.sinClienteElegido,
              style: Estilo.suave(context),
            )
          else ...[
            Text(cliente.nombre, style: Estilo.base(context)),
            if (cliente.telefono != null)
              Text(cliente.telefono!, style: Estilo.suave(context)),
            if (cliente.direccion != null)
              Text(cliente.direccion!, style: Estilo.suave(context)),
          ],
          const SizedBox(height: Espacio.m),
          BotonSecundario(
            texto: cliente == null
                ? TextosProyectos.elegirCliente
                : TextosProyectos.cambiarCliente,
            alTocar: alElegir,
          ),
          if (cliente != null) ...[
            const SizedBox(height: Espacio.s),
            BotonSecundario(
              texto: TextosProyectos.quitarCliente,
              alTocar: alQuitar,
            ),
          ],
        ],
      ),
    );
  }
}

class _TarjetaOpcion extends ConsumerWidget {
  const _TarjetaOpcion({
    required this.proyecto,
    required this.opcion,
    required this.puedeElegir,
    required this.puedeDuplicar,
    required this.puedeBorrar,
    required this.ocupado,
    required this.alElegir,
    required this.alDuplicar,
    required this.alBorrar,
  });

  final Proyecto proyecto;
  final Opcion opcion;
  final bool puedeElegir;
  final bool puedeDuplicar;
  final bool puedeBorrar;
  final bool ocupado;
  final VoidCallback alElegir;
  final VoidCallback alDuplicar;
  final VoidCallback alBorrar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Paleta.de(context);
    final total = ref.watch(totalOpcionProvider(opcion));
    final elegida = proyecto.opcionElegidaId == opcion.id;
    final textoTotal = total.when(
      data: (t) => t == null ? TextosProyectos.conErrores : dinero(t),
      loading: () => Textos.cargando,
      error: (e, _) => mensajeDeError(e),
    );
    return Tarjeta(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label:
                '${TextosProyectos.abrirOpcion(opcion.datos.nombre)}, '
                '$textoTotal',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  context.push(RutasPresupuesto.opcion(proyecto.id, opcion.id)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Espacio.toque),
                child: Padding(
                  padding: const EdgeInsets.all(Espacio.l),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opcion.datos.nombre,
                              style: Estilo.negrita(context),
                            ),
                            Text(textoTotal, style: Estilo.base(context)),
                            if (opcion.congelada)
                              Text(
                                TextosProyectos.enviadaNoCambia,
                                style: Estilo.chica(context, color: p.aviso),
                              ),
                            if (elegida)
                              Text(
                                TextosProyectos.elegida,
                                style: Estilo.chica(
                                  context,
                                  color: p.ok,
                                ).copyWith(fontWeight: FontWeight.w700),
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        CupertinoIcons.chevron_forward,
                        size: 20,
                        color: p.textoSuave,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Espacio.s,
              0,
              Espacio.s,
              Espacio.s,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (puedeElegir && !elegida)
                  BotonSecundario(
                    texto: TextosProyectos.elegirEstaOpcion,
                    alTocar: ocupado ? null : alElegir,
                  ),
                if (puedeDuplicar)
                  BotonSecundario(
                    texto: TextosProyectos.duplicarOpcion,
                    alTocar: ocupado ? null : alDuplicar,
                  ),
                if (puedeBorrar)
                  BotonSecundario(
                    texto: TextosProyectos.borrarOpcion,
                    alTocar: ocupado ? null : alBorrar,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
