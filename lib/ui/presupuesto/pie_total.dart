/// Pie fijo del formulario: el total en vivo y "Ver resultado"; con errores,
/// en su lugar, cuántos faltan y un toque que lleva al primero.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import 'estado_edicion.dart';
import 'logica_formulario.dart';
import 'textos_presupuesto.dart';

class PieTotal extends StatelessWidget {
  const PieTotal({
    super.key,
    required this.totalCentavos,
    required this.errores,
    required this.alVerResultado,
    required this.alIrAlError,
    this.aviso,
    this.ocupado = false,
    this.teclado = false,
    this.guardado = EstadoGuardado.sinCambios,
  });

  /// `null` si hay errores o falta algún dato.
  final int? totalCentavos;
  final ErroresFormulario errores;
  final VoidCallback alVerResultado;
  final VoidCallback alIrAlError;

  /// Una advertencia, en una línea; no quita el total.
  final String? aviso;
  final bool ocupado;

  /// El teclado ocupa media pantalla: el pie se encoge.
  final bool teclado;

  /// Cómo va el guardado automático; se dice discretamente sobre el total.
  final EstadoGuardado guardado;

  String? get _textoGuardado => switch (guardado) {
    EstadoGuardado.pendiente ||
    EstadoGuardado.guardando => TextosPresupuesto.guardando,
    EstadoGuardado.guardado => TextosPresupuesto.guardado,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final escala = MediaQuery.textScalerOf(context).scale(1);
    final grande = escala > 1.15;
    // Con letra muy grande y el teclado abierto no cabe nada más que el total.
    final soloTotal = teclado && escala > 1.5;
    final total = totalCentavos;
    final Widget contenido;
    if (total == null) {
      final n = errores.cantidad;
      contenido = BotonSecundario(
        texto: n == 0
            ? TextosPresupuesto.faltanDatosSolo
            : (errores.faltan
                  ? TextosPresupuesto.faltanDatos(n)
                  : TextosPresupuesto.revisaMedidas(n)),
        alTocar: alIrAlError,
      );
    } else {
      final cifra = Semantics(
        label: '${TextosPresupuesto.total}: ${dinero(total)}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!teclado)
              Text(TextosPresupuesto.total, style: Estilo.chica(context)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(dinero(total), style: Estilo.numero(context)),
            ),
          ],
        ),
      );
      final boton = BotonPrincipal(
        texto: TextosPresupuesto.verResultado,
        alTocar: alVerResultado,
        ocupado: ocupado,
      );
      contenido = soloTotal
          ? cifra
          : (grande && !teclado)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                cifra,
                const SizedBox(height: Espacio.s),
                boton,
              ],
            )
          : Row(
              children: [
                Expanded(child: cifra),
                const SizedBox(width: Espacio.m),
                SizedBox(width: 160, child: boton),
              ],
            );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (aviso != null) ...[
          AvisoLinea(texto: aviso!),
          const SizedBox(height: Espacio.s),
        ],
        contenido,
        if (!teclado && _textoGuardado != null)
          Padding(
            padding: const EdgeInsets.only(top: Espacio.xs),
            child: Text(_textoGuardado!, style: Estilo.chica(context)),
          ),
        if (total == null && errores.hayErrores)
          Padding(
            padding: const EdgeInsets.only(top: Espacio.xs),
            child: Text(
              errores.porCampo.values.firstOrNull ??
                  errores.generales.firstOrNull ??
                  '',
              style: Estilo.chica(context, color: p.error),
              maxLines: teclado ? 1 : 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}
