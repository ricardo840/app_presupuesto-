/// Formulario de un presupuesto: medidas y materiales generados desde el
/// esquema, datos del trabajo, forma de cobrar y el total en vivo.
library;

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/plantillas/plantilla.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'controlador_edicion.dart';
import 'estado_edicion.dart';
import 'formulario_generado.dart';
import 'logica_formulario.dart';
import 'logica_plano.dart';
import 'pie_total.dart';
import 'proveedores_presupuesto.dart';
import 'rutas_presupuesto.dart';
import 'textos_presupuesto.dart';
import 'vista_plano.dart';

class PantallaFormulario extends ConsumerStatefulWidget {
  const PantallaFormulario({super.key, required this.args});

  final ArgsEdicion args;

  @override
  ConsumerState<PantallaFormulario> createState() => _PantallaFormularioState();
}

class _PantallaFormularioState extends ConsumerState<PantallaFormulario> {
  final Map<String, GlobalKey> _llaves = {};
  final GlobalKey _llaveGenerales = GlobalKey();
  bool _ocupado = false;

  late final _proveedor = controladorEdicionProvider(widget.args);

  @override
  Widget build(BuildContext context) {
    final e = ref.watch(_proveedor);
    if (e.errorCarga != null) {
      return PantallaInterna(
        titulo: TextosPresupuesto.tituloNuevo,
        hijos: [
          VistaError(
            mensaje: mensajeDeError(e.errorCarga!),
            etiquetaAccion: Textos.atras,
            alAccion: () => context.pop(),
          ),
        ],
      );
    }
    if (e.cargando) {
      return const PantallaInterna(
        titulo: TextosPresupuesto.tituloNuevo,
        hijos: [VistaCargando()],
      );
    }
    final ctrl = ref.read(_proveedor.notifier);
    final plantilla = ref.watch(registroPlantillasProvider).porId(e.plantilla);
    final unidad = ref.watch(unidadMedidaProvider).value ?? unidadPorDefecto;
    final activos = ref.watch(materialesActivosProvider);
    final materiales = activos.value ?? const <ArticuloGuardado>[];
    // El marco de la pantalla común oculta el teclado a sus hijos: se mide
    // aquí, un nivel más arriba.
    final teclado = MediaQuery.viewInsetsOf(context).bottom > 0;
    final campos =
        ref.watch(camposDelTrabajoProvider).value ?? const <CampoTrabajo>[];
    final formas =
        ref.watch(formasDeCobrarDisponiblesProvider).value ??
        const <RecetaGuardada>[];
    final errores = resumirErrores(
      esquema: plantilla.esquema,
      problemas: e.problemas,
      vacios: e.vacios,
      datosVacios: e.datosVacios,
      unidadPreferida: unidad,
    );
    final aviso = errores.avisos.isEmpty
        ? null
        : TextosPresupuesto.masAvisos(
            errores.avisos.first,
            errores.avisos.length - 1,
          );
    final p = Paleta.de(context);
    final dibujo = planoDelTrabajo(
      presupuesto: e.presupuesto,
      hayErrores: e.hayErrores,
      catalogo: e.catalogo,
      unidad: unidad,
    );

    final cuerpo = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (e.soloLectura) ...[
          const AvisoLinea(texto: TextosPresupuesto.soloLectura),
          const SizedBox(height: Espacio.s),
          BotonSecundario(
            texto: TextosPresupuesto.duplicar,
            alTocar: () => _duplicar(e),
          ),
          const SizedBox(height: Espacio.l),
        ],
        if (errores.generales.isNotEmpty || e.guardado == EstadoGuardado.error)
          KeyedSubtree(
            key: _llaveGenerales,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final g in errores.generales) ...[
                  AvisoLinea(texto: g, esError: true),
                  const SizedBox(height: Espacio.s),
                ],
                if (e.trabajoPerdido) ...[
                  const AvisoLinea(
                    texto: TextosPresupuesto.trabajoPerdido,
                    esError: true,
                  ),
                  const SizedBox(height: Espacio.s),
                  BotonSecundario(
                    texto: TextosPresupuesto.guardarComoNuevo,
                    alTocar: ctrl.guardarComoNuevo,
                  ),
                  const SizedBox(height: Espacio.s),
                ] else if (e.guardado == EstadoGuardado.error) ...[
                  const AvisoLinea(texto: TextosPresupuesto.noSeGuardo),
                  const SizedBox(height: Espacio.s),
                ],
              ],
            ),
          ),
        // El trabajo libre no tiene dibujo automático: no reserva espacio.
        if (e.plantilla != 'libre') ...[
          PlanoCompacto(dibujo: dibujo, reservar: true),
          const SizedBox(height: Espacio.l),
        ],
        _Titulo(TextosPresupuesto.seccionMedidas),
        Tarjeta(
          child: FormularioGenerado(
            esquema: plantilla.esquema,
            valores: e.parametros,
            errores: errores.porCampo,
            unidad: unidad,
            materiales: materiales,
            materialesCargados: activos.hasValue,
            catalogo: e.catalogo,
            llaves: _llaves,
            alCambiar: ctrl.cambiarParametro,
          ),
        ),
        const SizedBox(height: Espacio.l),
        _Titulo(TextosPresupuesto.seccionDatos),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoTexto(
                etiqueta: TextosPresupuesto.campoTitulo,
                valor: e.tituloManual ? e.titulo : '',
                ayuda: e.tituloManual
                    ? null
                    : 'Si lo dejas vacío se usa «${e.titulo}».',
                alCambiar: ctrl.cambiarTitulo,
              ),
              for (final c in campos)
                if (e.datosTrabajo.containsKey(c.clave)) ...[
                  const SizedBox(height: Espacio.l),
                  KeyedSubtree(
                    key: _llaves.putIfAbsent('datos:${c.clave}', GlobalKey.new),
                    child: _campoDato(c, e, ctrl, errores),
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: Espacio.l),
        _Titulo(TextosPresupuesto.seccionCobro),
        Tarjeta(
          child: CampoOpciones<String>(
            etiqueta: TextosPresupuesto.formaDeCobrar,
            valor: e.recetaClave,
            opciones: [
              for (final f in formas)
                OpcionCampo(f.receta.clave, f.receta.nombre),
            ],
            alCambiar: ctrl.cambiarReceta,
          ),
        ),
        SizedBox(
          height: Espacio.xl,
          child: ColoredBox(color: p.fondo),
        ),
      ],
    );

    return PantallaInterna(
      titulo: e.nombrePlantilla,
      hijos: [cuerpo],
      pie: PieTotal(
        teclado: teclado,
        guardado: e.guardado,
        totalCentavos: e.totalCentavos,
        errores: errores,
        aviso: aviso,
        ocupado: _ocupado,
        alVerResultado: () => _verResultado(ctrl),
        alIrAlError: () => _irAlError(errores, plantilla.esquema),
      ),
    );
  }

  Widget _campoDato(
    CampoTrabajo c,
    EstadoEdicion e,
    ControladorEdicion ctrl,
    ErroresFormulario errores,
  ) {
    final v = e.datosTrabajo[c.clave];
    final error = errores.porCampo['datos:${c.clave}'];
    return switch (c.tipo) {
      TipoCampo.numero => CampoNumero(
        etiqueta: c.nombre,
        valor: v is num ? v.toDouble() : null,
        error: error,
        alCambiar: (n) => ctrl.cambiarDato(c.clave, n),
      ),
      TipoCampo.booleano => CampoInterruptor(
        etiqueta: c.nombre,
        valor: v == true,
        alCambiar: (b) => ctrl.cambiarDato(c.clave, b),
      ),
      TipoCampo.opcion => CampoOpciones<String>(
        etiqueta: c.nombre,
        valor: v is String ? v : null,
        opciones: [for (final o in c.opciones) OpcionCampo(o, o)],
        alCambiar: (o) => ctrl.cambiarDato(c.clave, o),
      ),
    };
  }

  void _irAlError(ErroresFormulario errores, List<ParametroDef> esquema) {
    GlobalKey? destino;
    if (errores.generales.isNotEmpty) destino = _llaveGenerales;
    if (destino == null) {
      for (final d in esquema) {
        if (errores.porCampo.keys.any(
          (k) => k == d.clave || k.startsWith('${d.clave}['),
        )) {
          destino = _llaves[d.clave];
          break;
        }
      }
    }
    destino ??= () {
      for (final k in errores.porCampo.keys) {
        if (k.startsWith('datos:')) return _llaves[k];
      }
      return null;
    }();
    final contexto = destino?.currentContext;
    if (contexto != null) {
      Scrollable.ensureVisible(
        contexto,
        alignment: 0.1,
        duration: const Duration(milliseconds: 250),
      );
    }
  }

  Future<void> _verResultado(ControladorEdicion ctrl) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final r = await ctrl.asegurarGuardado();
    if (!mounted) return;
    setState(() => _ocupado = false);
    if (r == null) {
      await avisar(context, TextosPresupuesto.noSeGuardo);
      return;
    }
    if (!mounted) return;
    unawaited(
      context.push<void>(RutasPresupuesto.resultado(r.proyecto, r.opcion)),
    );
  }

  Future<void> _duplicar(EstadoEdicion e) async {
    final opcion = e.opcionId;
    final proyecto = e.proyectoId;
    if (opcion == null || proyecto == null) return;
    try {
      final nueva = await ref.read(presupuestosProvider).duplicarOpcion(opcion);
      if (!mounted) return;
      context.pushReplacement(RutasPresupuesto.opcion(proyecto, nueva));
    } on Object {
      if (!mounted) return;
      await avisar(context, TextosPresupuesto.duplicarFallo);
    }
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Espacio.s, left: Espacio.xs),
    child: Semantics(
      header: true,
      child: Text(texto, style: Estilo.negrita(context)),
    ),
  );
}
