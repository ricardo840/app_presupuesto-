import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/capacidades/compartidor.dart';
import '../../app/proveedores.dart';
import '../../datos/estados.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/error_motor.dart';
import '../../motor/plantillas/descripcion.dart';
import '../../motor/recetas/receta.dart';
import '../../visual/cortes/dibujo_cortes.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../proyectos/logica_proyectos.dart';
import '../proyectos/rutas_proyectos.dart';
import '../formato.dart';
import '../montaje/rutas_montaje.dart';
import '../textos.dart';
import 'envio.dart';
import 'estado_edicion.dart';
import 'logica_envio.dart';
import 'logica_formulario.dart';
import 'logica_plano.dart';
import 'logica_resultado.dart';
import 'pantalla_ajustar.dart';
import 'proveedores_presupuesto.dart';
import 'proveedores_resultado.dart';
import 'rutas_presupuesto.dart';
import 'textos_presupuesto.dart';
import 'vista_3d.dart';
import 'vista_armado.dart';
import 'vista_plano.dart';
import 'vistas_resultado.dart';

/// Resultado del presupuesto: total, forma de cobrar y, en pestañas, el
/// desglose con su origen, la lista de compra y los cortes. Usa el mismo
/// controlador que el formulario, así que ambos muestran lo mismo.
class PantallaResultado extends ConsumerStatefulWidget {
  const PantallaResultado({super.key, required this.args});

  final ArgsEdicion args;

  @override
  ConsumerState<PantallaResultado> createState() => _EstadoResultado();
}

class _EstadoResultado extends ConsumerState<PantallaResultado> {
  _Vista _vista = _Vista.desglose;
  bool _ocupado = false;

  @override
  Widget build(BuildContext context) {
    final e = ref.watch(controladorEdicionProvider(widget.args));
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
    final titulo = e.titulo.trim().isEmpty
        ? e.nombrePlantilla
        : e.titulo.trim();
    final total = e.totalCentavos;
    return PantallaInterna(
      titulo: titulo,
      hijos: [total == null ? _sinTotal(e) : _conTotal(e, total)],
    );
  }

  // ------------------------------------------------------------ sin total

  Widget _sinTotal(EstadoEdicion e) {
    final registro = ref.watch(registroPlantillasProvider);
    final unidad = ref.watch(unidadMedidaProvider).value ?? unidadPorDefecto;
    final errores = resumirErrores(
      esquema: registro.porId(e.plantilla).esquema,
      problemas: e.problemas,
      vacios: e.vacios,
      datosVacios: e.datosVacios,
      unidadPreferida: unidad,
    );
    final mensajes = [...errores.porCampo.values, ...errores.generales];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(TextosPresupuesto.faltaParaTotal, style: Estilo.negrita(context)),
        const SizedBox(height: Espacio.m),
        if (mensajes.isEmpty)
          const AvisoLinea(
            texto: TextosPresupuesto.resultadoSinTotal,
            esError: true,
          ),
        for (final m in mensajes) ...[
          AvisoLinea(texto: m, esError: true),
          const SizedBox(height: Espacio.s),
        ],
        const SizedBox(height: Espacio.l),
        BotonPrincipal(
          texto: TextosPresupuesto.volverMedidas,
          alTocar: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ con total

  Widget _conTotal(EstadoEdicion e, int total) {
    final presupuesto = e.presupuesto!;
    final entrada = presupuesto.entrada!;
    final resultado = presupuesto.resultado;
    final ev = resultado.evaluacion!;
    final registro = ref.watch(registroPlantillasProvider);
    final unidad = ref.watch(unidadMedidaProvider).value ?? unidadPorDefecto;
    final tarifas = ref.watch(tarifasDelResultadoProvider).value ?? const [];
    final campos =
        ref.watch(camposDelTrabajoProvider).value ?? const <CampoTrabajo>[];
    final formas =
        ref.watch(formasDeCobrarDisponiblesProvider).value ??
        const <RecetaGuardada>[];
    final plantilla = registro.porId(e.plantilla);
    final nombres = NombresDeCalculo(
      tarifas: tarifas,
      campos: campos,
      receta: entrada.receta,
      catalogo: entrada.catalogo,
      plantillas: {for (final p in registro.todas) p.id: p.nombre},
    );
    final errores = resumirErrores(
      esquema: plantilla.esquema,
      problemas: e.problemas,
      vacios: e.vacios,
      datosVacios: e.datosVacios,
      unidadPreferida: unidad,
    );

    String? descripcion;
    final modelo = resultado.modelo;
    if (modelo != null) {
      try {
        descripcion = describirTrabajo(
          modelo,
          completar(plantilla.esquema, entrada.parametros),
          entrada.catalogo,
          datosTrabajo: entrada.datosTrabajo,
          escribirMedidas: (a, b) => anchoPorAlto(a, b, unidad: unidad),
        );
      } on ErrorMotor {
        descripcion = null;
      }
    }

    final dibujo = planoDelTrabajo(
      presupuesto: presupuesto,
      hayErrores: e.hayErrores,
      catalogo: e.catalogo,
      unidad: unidad,
    );
    // El plano, el 3D y el armado van primero y solo si hay dibujo (no en el trabajo
    // libre).
    final vistas = [
      if (dibujo != null) ...[_Vista.plano, _Vista.vista3d, _Vista.armado],
      ..._Vista.sinPlano,
    ];
    final vista = vistas.contains(_vista) ? _vista : _Vista.desglose;

    final medicion = resultado.medicion;
    final Widget cuerpo = switch (vista) {
      _Vista.plano => PlanoGrande(dibujo: dibujo!),
      _Vista.vista3d =>
        modelo == null
            ? const SizedBox.shrink()
            : vista3dDelTrabajo(modelo: modelo, catalogo: entrada.catalogo),
      _Vista.armado => VistaArmado(
        dibujo:
            planoDelTrabajo(
              presupuesto: presupuesto,
              hayErrores: e.hayErrores,
              catalogo: e.catalogo,
              unidad: unidad,
              armado: true,
            ) ??
            dibujo!,
      ),
      _Vista.materiales =>
        medicion == null
            ? const SizedBox.shrink()
            : VistaMateriales(
                lista: armarListaDeCompra(medicion, entrada.catalogo),
              ),
      _Vista.cortes =>
        medicion == null
            ? const SizedBox.shrink()
            : VistaCortes(
                perfiles: armarCortes(medicion, entrada.catalogo, unidad),
                // Los dibujos de los tramos y las esquinas (D-047); el trabajo
                // libre, sin posiciones, solo trae los tramos.
                tramos: modelo == null
                    ? const []
                    : dibujarTramos(modelo, medicion, entrada.catalogo),
                esquinas: modelo == null
                    ? const []
                    : esquinasInglete(modelo, entrada.catalogo),
                escribirMedida: (mm) => medida(mm, unidad: unidad),
              ),
      _Vista.desglose => VistaDesglose(
        desglose: armarDesglose(ev),
        alTocarLinea: (l) => mostrarOrigen(context, origenDeLinea(l, nombres)),
        alTocarSubtotal: (f) =>
            mostrarOrigen(context, origenDeSubtotal(f, nombres)),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                TextosPresupuesto.resultadoTotal,
                style: Estilo.chica(context),
              ),
              Semantics(
                label: '${TextosPresupuesto.resultadoTotal}: ${dinero(total)}',
                excludeSemantics: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(dinero(total), style: Estilo.numero(context)),
                ),
              ),
              if (descripcion != null) ...[
                const SizedBox(height: Espacio.s),
                Text(descripcion, style: Estilo.suave(context)),
              ],
            ],
          ),
        ),
        const SizedBox(height: Espacio.m),
        _FormaDeCobrar(
          nombre: entrada.receta.nombre,
          alCambiar: e.soloLectura || formas.length < 2
              ? null
              : () => _cambiarForma(
                  e.recetaClave,
                  [for (final f in formas) f.receta],
                  totalesPorForma(entrada, [for (final f in formas) f.receta]),
                ),
        ),
        for (final a in errores.avisos) ...[
          const SizedBox(height: Espacio.m),
          AvisoLinea(texto: a),
        ],
        const SizedBox(height: Espacio.l),
        SelectorPestanas(
          etiquetas: [for (final v in vistas) v.etiqueta],
          elegida: vistas.indexOf(vista),
          alElegir: (i) => setState(() => _vista = vistas[i]),
        ),
        const SizedBox(height: Espacio.l),
        cuerpo,
        const SizedBox(height: Espacio.xl),
        if (e.proyectoId != null && e.opcionId != null) ...[
          if (!e.hayErrores) ...[
            BotonSecundario(
              texto: TextosPresupuesto.enviarAlCliente,
              alTocar: _ocupado ? null : () => _enviar(e),
            ),
            const SizedBox(height: Espacio.s),
          ],
          BotonSecundario(
            texto: TextosPresupuesto.ensenarAlCliente,
            alTocar: _ocupado
                ? null
                : () => _abrirGuardado(
                    RutasPresupuesto.cliente(e.proyectoId!, opcion: e.opcionId),
                  ),
          ),
          const SizedBox(height: Espacio.s),
          // El trabajo libre no tiene dibujo que montar.
          if (e.plantilla != 'libre') ...[
            BotonSecundario(
              texto: TextosPresupuesto.montarEnFoto,
              alTocar: _ocupado
                  ? null
                  : () => _abrirGuardado(
                      RutasMontaje.montaje(e.proyectoId!, e.opcionId!),
                    ),
            ),
            const SizedBox(height: Espacio.s),
          ],
        ],
        BotonPrincipal(
          texto: e.soloLectura
              ? TextosPresupuesto.verElTrabajo
              : TextosPresupuesto.guardarCotizacion,
          ocupado: _ocupado,
          alTocar: () => _guardar(e),
        ),
        if (!e.soloLectura) ...[
          const SizedBox(height: Espacio.s),
          BotonSecundario(
            texto: TextosPresupuesto.ajustar,
            alTocar: _ocupado ? null : () => _ajustar(),
          ),
        ],
        if (_sePuedeAgregar(e)) ...[
          const SizedBox(height: Espacio.s),
          BotonSecundario(
            texto: TextosPresupuesto.agregarOtraOpcion,
            alTocar: _ocupado ? null : () => _agregarOpcion(e),
          ),
        ],
      ],
    );
  }

  /// Escribe lo pendiente para que el modo cliente lea lo mismo que se ve.
  /// Guarda lo pendiente y abre [ruta]: el modo cliente y el montaje leen
  /// la opción guardada.
  Future<void> _abrirGuardado(String ruta) async {
    final ctrl = ref.read(controladorEdicionProvider(widget.args).notifier);
    setState(() => _ocupado = true);
    await ctrl.forzarGuardado();
    if (!mounted) return;
    setState(() => _ocupado = false);
    unawaited(context.push(ruta));
  }

  /// Elige qué mandar, lo arma y abre la hoja de compartir. Si era para el
  /// cliente, ofrece marcar el trabajo como enviado.
  Future<void> _enviar(EstadoEdicion e) async {
    if (_ocupado) return;
    if (!ref.read(compartidorProvider).disponible) {
      await avisar(context, TextosPresupuesto.envioNoDisponible);
      return;
    }
    final tipo = await elegirTipoDeEnvio(context);
    if (tipo == null || !mounted) return;
    setState(() => _ocupado = true);
    String? problema;
    try {
      await ref
          .read(controladorEdicionProvider(widget.args).notifier)
          .forzarGuardado();
      await compartirPresupuesto(ref, tipo, e);
    } on Object {
      problema = TextosPresupuesto.envioNoSePudo;
    }
    if (!mounted) return;
    setState(() => _ocupado = false);
    if (problema != null) {
      await avisar(context, problema);
      return;
    }
    if (tipo != TipoDeEnvio.pdfTaller) await _ofrecerMarcarEnviado(e);
  }

  Future<void> _ofrecerMarcarEnviado(EstadoEdicion e) async {
    final repo = ref.read(proyectosProvider);
    final proyecto = await repo.porId(e.proyectoId!);
    final opcion = await repo.opcion(e.opcionId!);
    if (proyecto == null || opcion == null || !mounted) return;
    final accion = accionTrasEnviar(proyecto.estado, opcion.congelada);
    if (accion == AccionTrasEnviar.ninguna) return;
    if (!await preguntarSiMarcaEnviado(context) || !mounted) return;
    try {
      if (accion == AccionTrasEnviar.marcarEnviado) {
        await repo.cambiarEstado(proyecto.id, EstadoTrabajo.enviado);
      } else {
        await repo.reenviar(proyecto.id);
      }
    } on Object {
      if (mounted) await avisar(context, TextosPresupuesto.envioNoSeMarco);
      return;
    }
    // Ya está congelada: el resultado y el formulario de abajo, que comparten
    // el controlador, pasan a solo lectura.
    ref.invalidate(proyectoDelResultadoProvider(proyecto.id));
    ref.invalidate(opcionesParaClienteProvider(proyecto.id));
    ref
        .read(controladorEdicionProvider(widget.args).notifier)
        .pasarASoloLectura();
  }

  Future<void> _ajustar() => Navigator.of(context).push<void>(
    CupertinoPageRoute<void>(
      builder: (_) => PantallaAjustar(args: widget.args),
    ),
  );

  bool _sePuedeAgregar(EstadoEdicion e) {
    final id = e.proyectoId;
    if (id == null) return false;
    final proyecto = ref.watch(proyectoDelResultadoProvider(id)).value;
    return proyecto != null && puedeAgregarOpcion(proyecto.estado);
  }

  /// Escribe lo pendiente y lleva al trabajo; si no se pudo guardar, avisa y
  /// se queda aquí.
  Future<void> _guardar(EstadoEdicion e) async {
    if (_ocupado) return;
    final ctrl = ref.read(controladorEdicionProvider(widget.args).notifier);
    if (e.soloLectura && e.proyectoId != null) {
      context.go(RutasProyectos.detalle(e.proyectoId!));
      return;
    }
    setState(() => _ocupado = true);
    final r = await ctrl.asegurarGuardado();
    if (!mounted) return;
    final fallo =
        r == null ||
        ref.read(controladorEdicionProvider(widget.args)).guardado ==
            EstadoGuardado.error;
    setState(() => _ocupado = false);
    if (fallo) {
      await avisar(context, TextosPresupuesto.noSeGuardo);
      return;
    }
    context.go(RutasProyectos.detalle(r.proyecto));
  }

  Future<void> _agregarOpcion(EstadoEdicion e) async {
    final proyecto = e.proyectoId;
    final opcion = e.opcionId;
    if (proyecto == null || opcion == null) return;
    setState(() => _ocupado = true);
    try {
      final ctrl = ref.read(controladorEdicionProvider(widget.args).notifier);
      await ctrl.forzarGuardado();
      final nueva = await ref.read(presupuestosProvider).duplicarOpcion(opcion);
      if (!mounted) return;
      setState(() => _ocupado = false);
      context.pushReplacement(RutasPresupuesto.opcion(proyecto, nueva));
    } on Object {
      if (!mounted) return;
      setState(() => _ocupado = false);
      await avisar(context, TextosPresupuesto.duplicarFallo);
    }
  }

  Future<void> _cambiarForma(
    String actual,
    List<Receta> formas,
    Map<String, int?> totales,
  ) async {
    final ctrl = ref.read(controladorEdicionProvider(widget.args).notifier);
    final elegida = await showCupertinoModalPopup<String>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        title: const Text(TextosPresupuesto.cambiarFormaTitulo),
        actions: [
          for (final f in formas)
            CupertinoActionSheetAction(
              isDefaultAction: f.clave == actual,
              onPressed: () => Navigator.of(c).pop(f.clave),
              child: Text(
                '${f.nombre} · ${totales[f.clave] == null ? TextosPresupuesto.formaSinTotal : dinero(totales[f.clave]!)}',
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(c).pop(),
          child: const Text(Textos.cancelar),
        ),
      ),
    );
    if (elegida != null && elegida != actual) ctrl.cambiarReceta(elegida);
  }
}

/// Pestañas del resultado, en el orden en que se muestran.
enum _Vista {
  plano(TextosPresupuesto.pestanaPlano),
  vista3d(TextosPresupuesto.pestana3d),
  armado(TextosPresupuesto.pestanaArmado),
  desglose(TextosPresupuesto.pestanaDesglose),
  materiales(TextosPresupuesto.pestanaMateriales),
  cortes(TextosPresupuesto.pestanaCortes);

  const _Vista(this.etiqueta);

  final String etiqueta;

  static const List<_Vista> sinPlano = [desglose, materiales, cortes];
}

class _FormaDeCobrar extends StatelessWidget {
  const _FormaDeCobrar({required this.nombre, required this.alCambiar});

  final String nombre;
  final VoidCallback? alCambiar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Espacio.m,
      children: [
        Text(
          '${TextosPresupuesto.formaDeCobrar}: $nombre',
          style: Estilo.base(context),
        ),
        if (alCambiar != null)
          BotonSecundario(
            texto: TextosPresupuesto.cambiar,
            alTocar: alCambiar,
            anchoCompleto: false,
          ),
      ],
    );
  }
}
