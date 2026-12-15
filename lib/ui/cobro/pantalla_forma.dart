import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import '../../app/proveedores.dart';
import '../../datos/error_datos.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/recetas/receta.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'descripcion_cobro.dart';
import 'edicion_cobro.dart';
import 'muestras_cobro.dart';
import 'proveedores_cobro.dart';
import 'rutas_cobro.dart';
import 'textos_cobro.dart';
import 'vista_previa_cobro.dart';
import 'vistas_cobro.dart';

/// Detalle de una forma de cobrar: nombre, redondeo, renglones, vista previa,
/// versiones y archivar.
class PantallaForma extends ConsumerStatefulWidget {
  const PantallaForma({super.key, required this.clave});

  final String clave;

  @override
  ConsumerState<PantallaForma> createState() => _PantallaFormaState();
}

class _PantallaFormaState extends ConsumerState<PantallaForma> {
  bool _iniciado = false;
  bool _guardando = false;
  bool _intento = false;

  String get _ruta =>
      '${Rutas.cobro}/${RutasCobro.formas}/${widget.clave}/${RutasCobro.renglon}';

  void _poner(Receta r) =>
      ref.read(borradoresCobroProvider.notifier).poner(widget.clave, r);

  Future<void> _guardar(
    Receta borrador,
    List<RecetaGuardada> todas,
    VoidCallback salir,
  ) async {
    if (borrador.nombre.trim().isEmpty || _nombreRepetido(borrador, todas)) {
      setState(() => _intento = true);
      return;
    }
    setState(() => _guardando = true);
    try {
      final g = await ref.read(recetasProvider).guardar(borrador);
      _poner(g.receta);
      salir();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      await avisar(context, mensajeDeErrorDeForma(e, borrador));
    }
  }

  bool _nombreRepetido(Receta r, List<RecetaGuardada> todas) => todas.any(
    (f) =>
        f.receta.clave != r.clave &&
        f.receta.nombre.trim().toLowerCase() == r.nombre.trim().toLowerCase(),
  );

  Future<void> _archivar(
    RecetaGuardada actual,
    VoidCallback salir, {
    required bool hayCambios,
  }) async {
    final archivar = !actual.archivada;
    if (archivar && hayCambios) {
      final seguro = await confirmar(
        context,
        TextosCobro.cambiosSinGuardar,
        TextosCobro.archivarSinGuardar,
        TextosCobro.archivarDeTodos,
        destructiva: true,
      );
      if (!seguro || !mounted) return;
    }
    try {
      await ref
          .read(recetasProvider)
          .archivar(widget.clave, archivada: archivar);
      if (archivar) salir();
    } on ErrorDatos catch (e) {
      if (!mounted) return;
      if (e.codigo == 'en_uso') {
        final tipos = ref.read(tiposDeTrabajoProvider);
        final nombres = [
          for (final id in (e.detalle ?? '').split(',')) tipos[id] ?? id,
        ];
        await avisar(
          context,
          TextosCobro.noSePuedeArchivar(actual.receta.nombre, nombres),
        );
      } else {
        await avisar(context, mensajeDeError(e));
      }
    } on Object catch (e) {
      if (mounted) await avisar(context, mensajeDeError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final versiones = ref.watch(formaPorClaveProvider(widget.clave));
    final refs = ref.watch(nombresCobroProvider);
    final todasAv = ref.watch(formasConArchivadasProvider);
    final asignadasAv = ref.watch(asignacionesProvider);
    final error = [
      versiones,
      refs,
      todasAv,
      asignadasAv,
    ].where((v) => v.hasError).firstOrNull;
    if (error != null) {
      return PantallaInterna(
        titulo: TextosCobro.formaDeCobrar,
        hijos: [
          VistaError(
            mensaje: mensajeDeError(error.error!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () {
              ref.invalidate(formaPorClaveProvider(widget.clave));
              ref.invalidate(nombresCobroProvider);
              ref.invalidate(formasConArchivadasProvider);
              ref.invalidate(asignacionesProvider);
            },
          ),
        ],
      );
    }
    if (!versiones.hasValue ||
        !refs.hasValue ||
        !todasAv.hasValue ||
        !asignadasAv.hasValue) {
      return const PantallaInterna(
        titulo: TextosCobro.formaDeCobrar,
        hijos: [VistaCargando()],
      );
    }
    final lista = versiones.requireValue;
    final todas = todasAv.requireValue;
    final asignadas = asignadasAv.requireValue;
    if (lista.isEmpty) {
      return const PantallaNoExiste(
        titulo: TextosCobro.formaDeCobrar,
        texto: TextosCobro.formaNoExiste,
      );
    }
    final actual = lista.first;
    final borrador = ref.watch(borradoresCobroProvider)[widget.clave];
    if (!_iniciado || borrador == null) {
      if (!_iniciado) {
        _iniciado = true;
        Future.microtask(() {
          if (mounted) _poner(actual.receta);
        });
      }
      return const PantallaInterna(
        titulo: TextosCobro.formaDeCobrar,
        hijos: [VistaCargando()],
      );
    }
    final r = refs.requireValue;
    final tipos = ref.watch(tiposDeTrabajoProvider);
    final usos = [
      for (final e in asignadas.entries)
        if (e.value == widget.clave && tipos[e.key] != null) tipos[e.key]!,
    ]..sort();
    final hayCambios = !mismaReceta(borrador, actual.receta);
    final nombreMal = _intento && borrador.nombre.trim().isEmpty
        ? TextosCobro.faltaNombreForma
        : (_intento && _nombreRepetido(borrador, todas)
              ? TextosCobro.nombreFormaRepetido
              : null);

    return SalidaProtegida(
      hayCambios: hayCambios,
      construir: (context, salir) => PantallaInterna(
        titulo: borrador.nombre.trim().isEmpty
            ? TextosCobro.formaDeCobrar
            : borrador.nombre,
        pie: BotonPrincipal(
          texto: Textos.guardar,
          ocupado: _guardando,
          alTocar: () => _guardar(borrador, todas, salir),
        ),
        hijos: [
          if (actual.esEjemplo)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EtiquetaEjemplo(),
                const SizedBox(width: Espacio.m),
                Expanded(
                  child: Text(
                    TextosCobro.formaEsEjemplo,
                    style: Estilo.chica(context),
                  ),
                ),
              ],
            ),
          if (actual.archivada) AvisoLinea(texto: TextosCobro.formaArchivada),
          CampoTexto(
            key: const Key('campo_nombre'),
            etiqueta: TextosCobro.nombre,
            valor: borrador.nombre,
            error: nombreMal,
            alCambiar: (v) => _poner(copiarReceta(borrador, nombre: v)),
          ),
          CampoTexto(
            key: const Key('campo_descripcion'),
            etiqueta: TextosCobro.descripcionOpcional,
            valor: borrador.descripcion,
            alCambiar: (v) => _poner(copiarReceta(borrador, descripcion: v)),
          ),
          _Redondeo(
            redondeo: borrador.redondeoTotal,
            alCambiar: (x) => _poner(copiarReceta(borrador, redondeo: x)),
          ),
          Seccion(
            titulo: TextosCobro.renglones,
            filas: [
              if (borrador.conceptos.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Espacio.l),
                  child: Text(
                    TextosCobro.sinRenglones,
                    style: Estilo.suave(context),
                  ),
                ),
              for (var i = 0; i < borrador.conceptos.length; i++)
                _FilaRenglon(
                  concepto: borrador.conceptos[i],
                  descripcion: describirConcepto(
                    borrador.conceptos[i],
                    r.ref,
                    r.nombres,
                  ),
                  esPrimero: i == 0,
                  esUltimo: i == borrador.conceptos.length - 1,
                  alEditar: () => context.push('$_ruta/$i'),
                  alMover: (p) => _poner(moverRenglon(borrador, i, p)),
                  alQuitar: () => _poner(quitarRenglon(borrador, i)),
                ),
            ],
          ),
          BotonSecundario(
            texto: TextosCobro.agregarRenglon,
            alTocar: () => context.push('$_ruta/${RutasCobro.nuevo}'),
          ),
          VistaPreviaCobro(receta: borrador),
          if (usos.isEmpty)
            Text(TextosCobro.sinTipoDeTrabajo, style: Estilo.suave(context))
          else
            Text(TextosCobro.seUsaEn(usos), style: Estilo.suave(context)),
          Seccion(
            titulo: TextosCobro.versiones,
            filas: [
              for (final v in lista)
                FilaLista(
                  titulo: TextosCobro.version(v.receta.version),
                  subtitulo: fecha(v.creadaEn),
                  valor: v == actual ? TextosCobro.laActual : null,
                ),
            ],
          ),
          BotonSecundario(
            texto: actual.archivada
                ? TextosCobro.desarchivar
                : TextosCobro.archivar,
            alTocar: () => _archivar(actual, salir, hayCambios: hayCambios),
          ),
        ],
      ),
    );
  }
}

class _Redondeo extends StatelessWidget {
  const _Redondeo({required this.redondeo, required this.alCambiar});

  final RedondeoTotal redondeo;
  final ValueChanged<RedondeoTotal> alCambiar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CampoOpciones<ModoRedondeo>(
        key: const Key('campo_redondeo'),
        etiqueta: TextosCobro.redondeoDelTotal,
        opciones: const [
          OpcionCampo(ModoRedondeo.ninguno, TextosCobro.sinRedondeo),
          OpcionCampo(ModoRedondeo.arriba, TextosCobro.redondeoArriba),
          OpcionCampo(ModoRedondeo.abajo, TextosCobro.redondeoAbajo),
          OpcionCampo(ModoRedondeo.cercano, TextosCobro.redondeoCercano),
        ],
        valor: redondeo.modo,
        ayuda: describirRedondeo(redondeo),
        alCambiar: (m) =>
            alCambiar(RedondeoTotal(modo: m, multiplo: redondeo.multiplo)),
      ),
      if (redondeo.modo != ModoRedondeo.ninguno) ...[
        const SizedBox(height: Espacio.m),
        CampoNumero(
          key: const Key('campo_multiplo'),
          etiqueta: TextosCobro.multiplo,
          valor: redondeo.multiplo,
          unidad: r'$',
          alCambiar: (v) {
            if (v != null && v > 0) {
              alCambiar(RedondeoTotal(modo: redondeo.modo, multiplo: v));
            }
          },
        ),
      ],
    ],
  );
}

class _FilaRenglon extends StatelessWidget {
  const _FilaRenglon({
    required this.concepto,
    required this.descripcion,
    required this.esPrimero,
    required this.esUltimo,
    required this.alEditar,
    required this.alMover,
    required this.alQuitar,
  });

  final Concepto concepto;
  final ({String texto, bool avanzado}) descripcion;
  final bool esPrimero;
  final bool esUltimo;
  final VoidCallback alEditar;
  final ValueChanged<int> alMover;
  final VoidCallback alQuitar;

  @override
  Widget build(BuildContext context) {
    final n = concepto.nombre;
    final marcas = [
      concepto.visibleCliente
          ? TextosCobro.clienteLoVe
          : TextosCobro.clienteNoLoVe,
      if (descripcion.avanzado) TextosCobro.avanzado,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: alEditar,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Espacio.l,
                vertical: Espacio.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n, style: Estilo.negrita(context)),
                  Text(descripcion.texto, style: Estilo.suave(context)),
                  Text(marcas.join(' · '), style: Estilo.chica(context)),
                ],
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              BotonIcono(
                icono: CupertinoIcons.arrow_up,
                etiqueta: TextosCobro.subir(n),
                alTocar: esPrimero ? null : () => alMover(-1),
              ),
              BotonIcono(
                icono: CupertinoIcons.arrow_down,
                etiqueta: TextosCobro.bajar(n),
                alTocar: esUltimo ? null : () => alMover(1),
              ),
              BotonIcono(
                icono: CupertinoIcons.pencil,
                etiqueta: TextosCobro.editarRenglon(n),
                alTocar: alEditar,
              ),
              BotonIcono(
                icono: CupertinoIcons.trash,
                etiqueta: TextosCobro.quitarRenglon(n),
                alTocar: alQuitar,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
