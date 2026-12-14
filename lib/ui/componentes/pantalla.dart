import 'package:cupertino_ui/cupertino_ui.dart';

import '../estilo.dart';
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
                        child: Text(titulo, style: Estilo.titulo(context)),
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

/// Pantalla interna: barra con botón de regreso, contenido que se desplaza y,
/// si hace falta, un [pie] fijo abajo (el total, "Guardar") que sube con el
/// teclado.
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

  /// A la derecha de la barra.
  final Widget? accion;
  final Widget? pie;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return CupertinoPageScaffold(
      backgroundColor: p.fondo,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: p.superficie,
        border: Border(bottom: BorderSide(color: p.borde)),
        previousPageTitle: Textos.atras,
        middle: Text(
          titulo,
          style: Estilo.negrita(context),
          overflow: TextOverflow.ellipsis,
        ),
        trailing: accion,
      ),
      child: SafeArea(
        child: Column(
          children: [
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
