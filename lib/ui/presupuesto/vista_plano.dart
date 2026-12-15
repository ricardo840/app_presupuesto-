/// El plano del trabajo en pantalla: una tira en el formulario, la vista
/// grande con zoom y el plano de la pestaña del resultado.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../visual/plano/pintor_plano.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import 'logica_plano.dart';
import 'textos_presupuesto.dart';

/// Alto de la tira del formulario.
const double altoPlanoCompacto = 200;

/// Alto del plano en la pestaña del resultado.
const double altoPlanoResultado = 360;

/// Colores del plano desde la paleta del tema, legibles en claro y oscuro.
/// El tamaño de las cotas no sigue a la letra del sistema: el dibujo no
/// puede crecer y apretarse.
EstiloPlano estiloDelPlano(BuildContext context) {
  final p = Paleta.de(context);
  return EstiloPlano(
    perfil: p.textoSuave,
    lamina: p.borde,
    contorno: p.texto,
    cota: p.acento,
    texto: p.texto,
    fondo: p.superficie,
    familiaLetra: Estilo.familia,
    tamanoTexto: 15,
  );
}

/// Lienzo del plano: llena su espacio y se pinta ajustado a él.
class _Lienzo extends StatelessWidget {
  const _Lienzo(this.dibujo);

  final PlanoDelTrabajo dibujo;

  @override
  Widget build(BuildContext context) => Semantics(
    label: dibujo.descripcion,
    image: true,
    excludeSemantics: true,
    // El margen evita que el dibujo toque el borde cuando el ancho es lo que
    // limita (el pintor ajusta sin margen propio hacia la derecha).
    child: Padding(
      padding: const EdgeInsets.all(Espacio.m),
      child: CustomPaint(
        painter: PintorPlano(
          plano: dibujo.plano,
          estilo: estiloDelPlano(context),
        ),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// Marco con el color de las tarjetas, para que el plano se lea igual en
/// claro y en oscuro.
class _Marco extends StatelessWidget {
  const _Marco({required this.alto, required this.child});

  final double alto;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.superficie,
        border: Border.all(color: p.borde),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(height: alto, width: double.infinity, child: child),
      ),
    );
  }
}

/// Tira del formulario. Con [dibujo] `null` deja un espacio del mismo alto con
/// un aviso, para que la pantalla no salte al escribir; con [reservar] en
/// falso (trabajo libre) no ocupa nada.
class PlanoCompacto extends StatelessWidget {
  const PlanoCompacto({
    super.key,
    required this.dibujo,
    required this.reservar,
  });

  final PlanoDelTrabajo? dibujo;
  final bool reservar;

  @override
  Widget build(BuildContext context) {
    final d = dibujo;
    if (d == null) {
      if (!reservar) return const SizedBox.shrink();
      return _Marco(
        alto: altoPlanoCompacto,
        child: Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: Center(
            child: Text(
              TextosPresupuesto.planoEspera,
              textAlign: TextAlign.center,
              style: Estilo.suave(context),
            ),
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      onTapHint: TextosPresupuesto.planoAbrir,
      child: GestureDetector(
        key: const Key('plano_compacto'),
        behavior: HitTestBehavior.opaque,
        onTap: () => abrirPlanoGrande(context, d),
        child: _Marco(alto: altoPlanoCompacto, child: _Lienzo(d)),
      ),
    );
  }
}

/// Abre el plano en pantalla completa.
Future<void> abrirPlanoGrande(BuildContext context, PlanoDelTrabajo d) =>
    Navigator.of(context).push<void>(
      CupertinoPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _PantallaPlano(dibujo: d),
      ),
    );

/// Plano con zoom (pellizco) y desplazamiento. Se acerca hasta 8 veces.
class PlanoConZoom extends StatefulWidget {
  const PlanoConZoom({super.key, required this.dibujo});

  final PlanoDelTrabajo dibujo;

  @override
  State<PlanoConZoom> createState() => _EstadoPlanoConZoom();
}

class _EstadoPlanoConZoom extends State<PlanoConZoom> {
  final _controlador = TransformationController();

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => InteractiveViewer(
      key: const Key('plano_zoom'),
      transformationController: _controlador,
      minScale: 1,
      maxScale: 8,
      child: SizedBox(
        width: c.maxWidth,
        height: c.maxHeight,
        child: _Lienzo(widget.dibujo),
      ),
    ),
  );
}

/// Plano grande de la pestaña del resultado.
class PlanoGrande extends StatelessWidget {
  const PlanoGrande({super.key, required this.dibujo});

  final PlanoDelTrabajo dibujo;

  @override
  Widget build(BuildContext context) => _Marco(
    alto: altoPlanoResultado,
    child: PlanoConZoom(dibujo: dibujo),
  );
}

class _PantallaPlano extends StatelessWidget {
  const _PantallaPlano({required this.dibujo});

  final PlanoDelTrabajo dibujo;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return ColoredBox(
      color: p.fondo,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(Espacio.s),
              child: Align(
                alignment: Alignment.centerRight,
                child: BotonSecundario(
                  texto: TextosPresupuesto.planoCerrar,
                  anchoCompleto: false,
                  alTocar: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: p.superficie,
                child: PlanoConZoom(dibujo: dibujo),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
