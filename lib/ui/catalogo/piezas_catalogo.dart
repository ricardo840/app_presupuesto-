/// Piezas pequeñas que comparten la lista y el detalle.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../estilo.dart';
import 'textos_catalogo.dart';

/// Marca de material desactivado.
class EtiquetaDesactivado extends StatelessWidget {
  const EtiquetaDesactivado({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: p.textoSuave, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Espacio.s,
          vertical: Espacio.xs,
        ),
        child: Text(
          TextosCatalogo.desactivado,
          style: Estilo.chica(context).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// "Actualizado hace 3 meses"; con el color de aviso y un icono si el precio
/// ya es viejo (el color solo no basta).
class TextoAntiguedad extends StatelessWidget {
  const TextoAntiguedad({
    super.key,
    required this.texto,
    required this.viejo,
    this.grande = false,
  });

  final String texto;
  final bool viejo;
  final bool grande;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final estilo = grande
        ? Estilo.base(context, color: viejo ? p.aviso : p.textoSuave)
        : Estilo.chica(context, color: viejo ? p.aviso : p.textoSuave);
    if (!viejo) return Text(texto, style: estilo);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1, right: Espacio.xs),
          child: Icon(
            CupertinoIcons.exclamationmark_triangle_fill,
            size: grande ? 20 : 16,
            color: p.aviso,
          ),
        ),
        Flexible(child: Text(texto, style: estilo)),
      ],
    );
  }
}
