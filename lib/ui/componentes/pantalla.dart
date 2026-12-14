import 'package:cupertino_ui/cupertino_ui.dart';

import '../estilo.dart';

/// Pantalla de una sección: título grande y contenido que se desplaza.
class Pantalla extends StatelessWidget {
  const Pantalla({super.key, required this.titulo, required this.hijos});

  final String titulo;
  final List<Widget> hijos;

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
                child: Semantics(
                  header: true,
                  child: Text(titulo, style: Estilo.titulo(context)),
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
