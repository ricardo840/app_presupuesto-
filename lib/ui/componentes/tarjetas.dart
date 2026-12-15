import 'package:cupertino_ui/cupertino_ui.dart';

import '../estilo.dart';
import '../formato.dart';
import 'vistas.dart' show EtiquetaEjemplo;

/// Superficie con borde para agrupar contenido.
class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Espacio.l),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.superficie,
        border: Border.all(color: p.borde),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Grupo de filas con un título encima, dentro de una tarjeta.
class Seccion extends StatelessWidget {
  const Seccion({super.key, this.titulo, required this.filas});

  final String? titulo;
  final List<Widget> filas;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titulo != null)
          Padding(
            padding: const EdgeInsets.only(left: Espacio.xs, bottom: Espacio.s),
            child: Semantics(
              header: true,
              child: Text(titulo!, style: Estilo.negrita(context)),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: p.superficie,
            border: Border.all(color: p.borde),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < filas.length; i++) ...[
                if (i > 0) Container(height: 1, color: p.borde),
                filas[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Fila de lista: título, subtítulo, valor pegado a la derecha y flecha si se
/// toca. [ejemplo] le pone la etiqueta EJEMPLO.
class FilaLista extends StatelessWidget {
  const FilaLista({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.valor,
    this.ejemplo = false,
    this.alTocar,
  });

  final String titulo;
  final String? subtitulo;
  final String? valor;
  final bool ejemplo;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final contenido = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Espacio.toque),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Espacio.l,
          vertical: Espacio.m,
        ),
        child: LayoutBuilder(
          builder: (context, medidas) => Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sinPartirMedidas(titulo), style: Estilo.base(context)),
                    if (subtitulo != null)
                      Text(subtitulo!, style: Estilo.chica(context)),
                    if (ejemplo)
                      const Padding(
                        padding: EdgeInsets.only(top: Espacio.xs),
                        child: EtiquetaEjemplo(),
                      ),
                  ],
                ),
              ),
              if (valor != null)
                Padding(
                  padding: const EdgeInsets.only(left: Espacio.m),
                  // Ocupa lo que mide, hasta la mitad de la fila.
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: medidas.maxWidth / 2),
                    child: Text(
                      valor!,
                      textAlign: TextAlign.end,
                      style: Estilo.suave(context),
                    ),
                  ),
                ),
              if (alTocar != null)
                Padding(
                  padding: const EdgeInsets.only(left: Espacio.s),
                  child: Icon(
                    CupertinoIcons.chevron_forward,
                    size: 20,
                    color: p.textoSuave,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (alTocar == null) return contenido;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: contenido,
      ),
    );
  }
}
