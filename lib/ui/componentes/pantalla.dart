import 'package:cupertino_ui/cupertino_ui.dart';

import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';

/// Pantalla de una sección: título grande y contenido que se desplaza.
/// [accion] va a la derecha del título (un `BotonIcono`).
class Pantalla extends StatelessWidget {
  const Pantalla({
    super.key,
    required this.titulo,
    required this.hijos,
    this.accion,
  });

  final String titulo;
  final List<Widget> hijos;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return CupertinoPageScaffold(
      backgroundColor: p.fondo,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Espacio.l,
                Espacio.l,
                Espacio.l,
                Espacio.s,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          sinPartirMedidas(titulo),
                          style: Estilo.titulo(context),
                        ),
                      ),
                    ),
                    ?accion,
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(Espacio.l),
              sliver: SliverList.separated(
                itemCount: hijos.length,
                itemBuilder: (_, i) => hijos[i],
                separatorBuilder: (_, _) => const SizedBox(height: Espacio.l),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla interna: encabezado con "Atrás" (48 px, con nombre para el lector
/// de pantalla) y un título que puede ocupar dos renglones con letra grande;
/// contenido que se desplaza y, si hace falta, un [pie] fijo abajo (el total,
/// "Guardar") que sube con el teclado. [accion] va a la derecha.
class PantallaInterna extends StatelessWidget {
  const PantallaInterna({
    super.key,
    required this.titulo,
    required this.hijos,
    this.accion,
    this.pie,
  });

  final String titulo;
  final List<Widget> hijos;
  final Widget? accion;
  final Widget? pie;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return CupertinoPageScaffold(
      backgroundColor: p.fondo,
      child: SafeArea(
        child: Column(
          children: [
            DecoratedBox(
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: Espacio.s,
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.chevron_back,
                              color: p.acento,
                              size: 24,
                            ),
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
                          sinPartirMedidas(titulo),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Estilo.negrita(context),
                        ),
                      ),
                    ),
                    accion ?? const SizedBox(width: Espacio.s),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(Espacio.l),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: hijos.length,
                itemBuilder: (_, i) => hijos[i],
                separatorBuilder: (_, _) => const SizedBox(height: Espacio.l),
              ),
            ),
            if (pie != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: p.superficie,
                  border: Border(top: BorderSide(color: p.borde)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Espacio.l),
                  child: pie,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
