/// Piezas visuales compartidas por la lista y el detalle de proyectos.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../datos/estados.dart';
import '../estilo.dart';
import 'logica_proyectos.dart';

/// Color del estado; el texto siempre acompaña, el color solo ayuda.
Color colorDeEstado(Paleta p, EstadoTrabajo? e) => switch (e) {
  null => p.textoSuave,
  EstadoTrabajo.borrador => p.textoSuave,
  EstadoTrabajo.enviado => p.aviso,
  EstadoTrabajo.aprobado => p.acento,
  EstadoTrabajo.enProceso => p.acento,
  EstadoTrabajo.terminado => p.ok,
  EstadoTrabajo.rechazado => p.error,
};

/// El estado en palabras, con su color.
class TextoEstado extends StatelessWidget {
  const TextoEstado({super.key, required this.estado});

  final EstadoTrabajo? estado;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Text(
      textoEstado(estado),
      style: Estilo.negrita(context, color: colorDeEstado(p, estado)),
    );
  }
}
