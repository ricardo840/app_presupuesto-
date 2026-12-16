/// Montaje sobre la foto: se toma o elige la foto del lugar, se arrastran
/// cuatro puntos a las esquinas del vano y el dibujo del trabajo cae en
/// perspectiva (`docs/VISUAL.md` §4). La pantalla solo muestra y pide: la
/// matriz sale de `calcularHomografia` y la imagen de `componerMontaje`.
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/capacidades/selector_de_fotos.dart';
import '../../app/proveedores.dart';
import '../../datos/modelos/proyecto.dart';
import '../../visual/error_visual.dart';
import '../../visual/montaje/componer_montaje.dart';
import '../../visual/montaje/homografia.dart';
import '../../visual/plano/pintor_plano.dart' show EstiloPlano;
import '../../visual/plano/plano.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../presupuesto/estado_edicion.dart';
import '../presupuesto/logica_plano.dart';
import '../presupuesto/proveedores_presupuesto.dart';
import '../textos.dart';
import 'logica_montaje.dart';
import 'textos_montaje.dart';

class PantallaMontaje extends ConsumerStatefulWidget {
  const PantallaMontaje({
    super.key,
    required this.proyecto,
    required this.opcion,
  });

  final int proyecto;
  final int opcion;

  @override
  ConsumerState<PantallaMontaje> createState() => _EstadoMontaje();
}

class _EstadoMontaje extends ConsumerState<PantallaMontaje> {
  Uint8List? _bytes;
  ui.Image? _imagen;
  List<Offset> _puntos = const [];
  bool _eligiendo = true;
  bool _guardando = false;
  double _opacidad = 0.85;
  Acabado _acabado = Acabado.negro;
  int? _arrastrando;
  Size? _tamanoDibujo;

  ArgsEdicion get _args =>
      (plantilla: null, proyecto: widget.proyecto, opcion: widget.opcion);

  Size? get _tamanoFoto => _imagen == null
      ? null
      : Size(_imagen!.width.toDouble(), _imagen!.height.toDouble());

  @override
  void dispose() {
    _imagen?.dispose();
    super.dispose();
  }

  Future<void> _pedir(OrigenFoto origen) async {
    final Uint8List? bytes;
    try {
      bytes = await ref.read(selectorDeFotosProvider).elegir(origen);
    } on Exception {
      if (mounted) await avisar(context, TextosMontaje.fotoInvalida);
      return;
    }
    if (bytes == null || !mounted) return;
    final ui.Image imagen;
    try {
      imagen = await decodeImageFromList(bytes);
    } on Exception {
      if (mounted) await avisar(context, TextosMontaje.fotoInvalida);
      return;
    }
    if (!mounted) {
      imagen.dispose();
      return;
    }
    final foto = Size(imagen.width.toDouble(), imagen.height.toDouble());
    setState(() {
      _imagen?.dispose();
      _imagen = imagen;
      _bytes = bytes;
      _eligiendo = false;
      final dibujo = _tamanoDibujo;
      _puntos = dibujo == null ? const [] : puntosIniciales(foto, dibujo);
    });
  }

  void _mover(int i, Offset delta, Rect rectFoto) {
    final foto = _tamanoFoto!;
    final nuevo = pantallaAFoto(
      fotoAPantalla(_puntos[i], rectFoto, foto) + delta,
      rectFoto,
      foto,
    );
    setState(() => _puntos = [..._puntos]..[i] = nuevo);
  }

  Future<void> _guardar(Plano plano) async {
    final bytes = _bytes, foto = _tamanoFoto;
    if (bytes == null || foto == null || _guardando) return;
    setState(() => _guardando = true);
    final navegador = Navigator.of(context);
    final avisoCtx = navegador.overlay?.context ?? context;
    File? archivo;
    try {
      final carpetas = await ref.read(carpetasProvider.future);
      final png = await componerMontaje(
        foto: bytes,
        plano: plano,
        puntos: _puntos,
        opacidad: _opacidad,
        estilo: estiloDeAcabado(_acabado),
        leyenda: TextosMontaje.leyenda,
      );
      await carpetas.fotos.create(recursive: true);
      final sello = ref.read(relojProvider)().microsecondsSinceEpoch;
      var nombre = 'montaje_${widget.proyecto}_${widget.opcion}_$sello.png';
      var n = 1;
      while (File('${carpetas.fotos.path}/$nombre').existsSync()) {
        nombre =
            'montaje_${widget.proyecto}_${widget.opcion}_${sello}_${n++}.png';
      }
      archivo = File('${carpetas.fotos.path}/$nombre');
      await archivo.writeAsBytes(png, flush: true);
      await ref
          .read(proyectosProvider)
          .agregarFoto(
            widget.proyecto,
            tipo: TipoFoto.montaje,
            ruta: nombre,
            opcionId: widget.opcion,
            datos: datosDelMontaje(
              puntos: _puntos,
              foto: foto,
              opacidad: _opacidad,
              acabado: _acabado,
            ),
          );
    } on Object catch (e) {
      // Sin registro no se deja el archivo suelto.
      try {
        if (archivo != null && archivo.existsSync()) archivo.deleteSync();
      } on FileSystemException {
        // Un archivo que no se puede borrar no cambia el aviso.
      }
      if (!mounted) return;
      setState(() => _guardando = false);
      final mensaje = switch (e) {
        FormatException() => TextosMontaje.fotoInvalida,
        ErrorVisual() => mensajeDeError(e),
        _ => TextosMontaje.noSeGuardo,
      };
      await avisar(context, mensaje);
      return;
    }
    if (!mounted) return;
    navegador.pop();
    if (avisoCtx.mounted) await avisar(avisoCtx, TextosMontaje.guardado);
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final e = ref.watch(controladorEdicionProvider(_args));
    final unidad = ref.watch(unidadMedidaProvider).value ?? unidadPorDefecto;
    final dibujo = e.cargando
        ? null
        : planoDelTrabajo(
            presupuesto: e.presupuesto,
            hayErrores: e.hayErrores,
            catalogo: e.catalogo,
            unidad: unidad,
          );
    final plano = dibujo?.plano;
    if (plano != null) {
      final tam = tamanoDelDibujo(plano);
      if (_tamanoDibujo != tam) {
        _tamanoDibujo = tam;
        final foto = _tamanoFoto;
        if (foto != null) _puntos = puntosIniciales(foto, tam);
      }
    }

    final Widget cuerpo;
    if (e.cargando) {
      cuerpo = const VistaCargando();
    } else if (plano == null) {
      cuerpo = VistaError(
        mensaje: TextosMontaje.sinTrabajo,
        etiquetaAccion: Textos.atras,
        alAccion: () => Navigator.of(context).maybePop(),
      );
    } else if (_eligiendo || _imagen == null) {
      cuerpo = _Eleccion(alElegir: _pedir);
    } else {
      cuerpo = _Editor(
        plano: plano,
        imagen: _imagen!,
        puntos: _puntos,
        opacidad: _opacidad,
        acabado: _acabado,
        arrastrando: _arrastrando,
        guardando: _guardando,
        alMover: _mover,
        alArrastrar: (i) => setState(() => _arrastrando = i),
        alOpacidad: (v) => setState(() => _opacidad = v),
        alAcabado: (a) => setState(() => _acabado = a),
        alCambiarFoto: () => setState(() => _eligiendo = true),
        alGuardar: () => _guardar(plano),
      );
    }

    return CupertinoPageScaffold(
      backgroundColor: p.fondo,
      child: SafeArea(
        child: Column(
          children: [
            _Encabezado(titulo: TextosMontaje.titulo),
            Expanded(child: cuerpo),
          ],
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.titulo});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.superficie,
        border: Border(bottom: BorderSide(color: p.borde)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            Semantics(
              button: true,
              label: Textos.atras,
              excludeSemantics: true,
              child: CupertinoButton(
                key: const Key('atras'),
                minimumSize: const Size(Espacio.toque, Espacio.toque),
                padding: const EdgeInsets.symmetric(horizontal: Espacio.s),
                onPressed: () => Navigator.of(context).maybePop(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.chevron_back, color: p.acento),
                    Text(
                      Textos.atras,
                      style: Estilo.base(context, color: p.acento),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: Estilo.negrita(context),
                ),
              ),
            ),
            const SizedBox(width: 96),
          ],
        ),
      ),
    );
  }
}

/// La pregunta de dónde sale la foto.
class _Eleccion extends ConsumerWidget {
  const _Eleccion({required this.alElegir});

  final Future<void> Function(OrigenFoto) alElegir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disponible = ref.watch(selectorDeFotosProvider).disponible;
    return Padding(
      padding: const EdgeInsets.all(Espacio.l),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            TextosMontaje.preguntaFoto,
            textAlign: TextAlign.center,
            style: Estilo.negrita(context),
          ),
          const SizedBox(height: Espacio.l),
          if (!disponible)
            const AvisoLinea(texto: TextosMontaje.sinSelector)
          else ...[
            BotonPrincipal(
              key: const Key('montaje_camara'),
              texto: TextosMontaje.tomarFoto,
              alTocar: () => alElegir(OrigenFoto.camara),
            ),
            const SizedBox(height: Espacio.m),
            BotonSecundario(
              key: const Key('montaje_galeria'),
              texto: TextosMontaje.elegirGaleria,
              alTocar: () => alElegir(OrigenFoto.galeria),
            ),
          ],
        ],
      ),
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({
    required this.plano,
    required this.imagen,
    required this.puntos,
    required this.opacidad,
    required this.acabado,
    required this.arrastrando,
    required this.guardando,
    required this.alMover,
    required this.alArrastrar,
    required this.alOpacidad,
    required this.alAcabado,
    required this.alCambiarFoto,
    required this.alGuardar,
  });

  final Plano plano;
  final ui.Image imagen;
  final List<Offset> puntos;
  final double opacidad;
  final Acabado acabado;
  final int? arrastrando;
  final bool guardando;
  final void Function(int, Offset, Rect) alMover;
  final void Function(int?) alArrastrar;
  final void Function(double) alOpacidad;
  final void Function(Acabado) alAcabado;
  final VoidCallback alCambiarFoto;
  final VoidCallback alGuardar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final foto = Size(imagen.width.toDouble(), imagen.height.toDouble());
    final tam = tamanoDelDibujo(plano);
    Matrix4? h;
    ErrorVisual? error;
    try {
      h = calcularHomografia(tam, puntos);
    } on ErrorVisual catch (e) {
      error = e;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final area = Size(c.maxWidth, c.maxHeight);
              final rect = rectDeLaFoto(foto, area);
              final enPantalla = [
                for (final q in puntos) fotoAPantalla(q, rect, foto),
              ];
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Semantics(
                      label: TextosMontaje.ayuda,
                      image: true,
                      child: CustomPaint(
                        painter: _PintorMontaje(
                          imagen: imagen,
                          foto: foto,
                          rect: rect,
                          plano: plano,
                          estilo: estiloDeAcabado(acabado),
                          homografia: h,
                          opacidad: opacidad,
                          puntosEnPantalla: enPantalla,
                          colorGuia: p.acento,
                        ),
                      ),
                    ),
                  ),
                  for (var i = 0; i < enPantalla.length; i++)
                    Positioned(
                      left: enPantalla[i].dx - Espacio.toque / 2,
                      top: enPantalla[i].dy - Espacio.toque / 2,
                      width: Espacio.toque,
                      height: Espacio.toque,
                      child: Semantics(
                        label: TextosMontaje.etiquetaPunto(i + 1),
                        child: GestureDetector(
                          key: Key('punto_$i'),
                          behavior: HitTestBehavior.opaque,
                          onPanStart: (_) => alArrastrar(i),
                          onPanUpdate: (d) => alMover(i, d.delta, rect),
                          onPanEnd: (_) => alArrastrar(null),
                          onPanCancel: () => alArrastrar(null),
                          child: Center(
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.acento.withValues(alpha: 0.35),
                                border: Border.all(color: p.acento, width: 3),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Encima de la foto y no en la columna: si cambiara el alto
                  // del área, la foto se reescalaría bajo el dedo.
                  if (error != null)
                    Positioned(
                      left: Espacio.s,
                      right: Espacio.s,
                      top: Espacio.s,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.superficie,
                            border: Border.all(color: p.error),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(Espacio.s),
                            child: AvisoLinea(
                              texto: mensajeDeError(error),
                              esError: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (arrastrando != null)
                    _Lupa(punto: enPantalla[arrastrando!], area: area),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(TextosMontaje.opacidad, style: Estilo.base(context)),
                  Expanded(
                    child: CupertinoSlider(
                      key: const Key('opacidad'),
                      value: opacidad,
                      min: 0.2,
                      max: 1,
                      onChanged: alOpacidad,
                    ),
                  ),
                ],
              ),
              Text(TextosMontaje.acabado, style: Estilo.base(context)),
              const SizedBox(height: Espacio.xs),
              Row(
                children: [
                  for (final a in Acabado.values)
                    Expanded(
                      child: _FichaAcabado(
                        acabado: a,
                        elegido: a == acabado,
                        alTocar: () => alAcabado(a),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Espacio.s),
              Text(
                TextosMontaje.leyenda,
                textAlign: TextAlign.center,
                style: Estilo.chica(context, color: p.textoSuave),
              ),
              const SizedBox(height: Espacio.s),
              BotonSecundario(
                key: const Key('montaje_cambiar'),
                texto: TextosMontaje.cambiarFoto,
                alTocar: guardando ? null : alCambiarFoto,
              ),
              const SizedBox(height: Espacio.s),
              BotonPrincipal(
                key: const Key('montaje_guardar'),
                texto: TextosMontaje.guardar,
                ocupado: guardando,
                alTocar: error == null ? alGuardar : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FichaAcabado extends StatelessWidget {
  const _FichaAcabado({
    required this.acabado,
    required this.elegido,
    required this.alTocar,
  });

  final Acabado acabado;
  final bool elegido;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final nombre = TextosMontaje.acabados[acabado.clave]!;
    return Semantics(
      button: true,
      selected: elegido,
      label: nombre,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('acabado_${acabado.clave}'),
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Espacio.toque),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: acabado.color,
                  border: Border.all(
                    color: elegido ? p.acento : p.borde,
                    width: elegido ? 3 : 1,
                  ),
                ),
              ),
              Text(nombre, style: Estilo.chica(context)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lupa que sigue al punto que se arrastra, arriba del dedo para que no lo
/// tape.
class _Lupa extends StatelessWidget {
  const _Lupa({required this.punto, required this.area});

  final Offset punto;
  final Size area;

  static const double _lado = 110;

  @override
  Widget build(BuildContext context) {
    var centro = punto + const Offset(0, -(_lado + 20));
    if (centro.dy < _lado / 2) centro = punto + const Offset(0, _lado + 20);
    centro = Offset(
      centro.dx.clamp(_lado / 2, area.width - _lado / 2),
      centro.dy.clamp(_lado / 2, area.height - _lado / 2),
    );
    return Positioned(
      left: centro.dx - _lado / 2,
      top: centro.dy - _lado / 2,
      child: IgnorePointer(
        child: RawMagnifier(
          size: const Size(_lado, _lado),
          focalPointOffset: punto - centro,
          magnificationScale: 2.5,
          decoration: const MagnifierDecoration(
            shape: CircleBorder(
              side: BorderSide(color: Color(0xFFFFFFFF), width: 3),
            ),
          ),
        ),
      ),
    );
  }
}

class _PintorMontaje extends CustomPainter {
  const _PintorMontaje({
    required this.imagen,
    required this.foto,
    required this.rect,
    required this.plano,
    required this.estilo,
    required this.homografia,
    required this.opacidad,
    required this.puntosEnPantalla,
    required this.colorGuia,
  });

  final ui.Image imagen;
  final Size foto;
  final Rect rect;
  final Plano plano;
  final EstiloPlano estilo;
  final Matrix4? homografia;
  final double opacidad;
  final List<Offset> puntosEnPantalla;
  final Color colorGuia;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      imagen,
      Offset.zero & foto,
      rect,
      Paint()..filterQuality = FilterQuality.medium,
    );
    final h = homografia;
    if (h != null) {
      canvas.save();
      canvas.clipRect(rect);
      canvas.translate(rect.left, rect.top);
      final k = rect.width / foto.width;
      canvas.scale(k, k);
      pintarDibujoDeformado(
        canvas,
        plano: plano,
        estilo: estilo,
        homografia: h,
        opacidad: opacidad,
        limite: Offset.zero & foto,
      );
      canvas.restore();
    }
    canvas.drawPath(
      Path()..addPolygon(puntosEnPantalla, true),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = colorGuia,
    );
  }

  @override
  bool shouldRepaint(_PintorMontaje o) =>
      o.imagen != imagen ||
      o.rect != rect ||
      o.plano != plano ||
      o.estilo != estilo ||
      o.homografia != homografia ||
      o.opacidad != opacidad ||
      o.puntosEnPantalla != puntosEnPantalla;
}
