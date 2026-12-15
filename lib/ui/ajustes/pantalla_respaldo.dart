import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/capacidades/compartidor.dart';
import '../../app/capacidades/selector_de_archivos.dart';
import '../../app/proveedores.dart';
import '../../datos/error_datos.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'proveedores_respaldo.dart';
import 'textos_ajustes.dart';

/// Guardar una copia de todo y mandarla a otra parte, o recuperarla.
class PantallaRespaldo extends ConsumerStatefulWidget {
  const PantallaRespaldo({super.key});

  @override
  ConsumerState<PantallaRespaldo> createState() => _EstadoPantallaRespaldo();
}

class _EstadoPantallaRespaldo extends ConsumerState<PantallaRespaldo> {
  bool _ocupado = false;
  bool _guardando = false;

  /// Mensaje de un error al recuperar: los del respaldo tienen el suyo.
  String _mensajeRecuperar(Object e) =>
      e is ErrorDatos &&
          (e.codigo == 'respaldo_invalido' || e.codigo == 'respaldo_mas_nuevo')
      ? mensajeDeError(e)
      : TextosAjustes.respaldoNoRecuperado;

  Future<void> _guardar() async {
    final compartidor = ref.read(compartidorProvider);
    setState(() => _ocupado = _guardando = true);
    String? problema;
    try {
      final servicio = await ref.read(respaldoProvider.future);
      final archivo = await servicio.exportar();
      ref.invalidate(ultimoRespaldoProvider);
      try {
        await compartidor.compartirArchivo(
          archivo,
          titulo: TextosAjustes.respaldoTituloCompartir,
        );
      } catch (_) {
        problema = TextosAjustes.respaldoNoSeCompartio;
      }
    } catch (_) {
      problema = TextosAjustes.respaldoNoSeCreo;
    }
    if (!mounted) return;
    setState(() => _ocupado = _guardando = false);
    if (problema != null) await avisar(context, problema);
  }

  Future<void> _recuperar() async {
    final selector = ref.read(selectorDeArchivosProvider);
    setState(() => _ocupado = true);
    try {
      final archivo = await selector.elegirZip();
      if (archivo == null || !mounted) return;
      final servicio = await ref.read(respaldoProvider.future);
      // Se revisa antes de preguntar: un archivo malo no llega a la pregunta.
      final info = await servicio.revisar(archivo);
      if (!mounted) return;
      final seguro = await confirmar(
        context,
        TextosAjustes.confirmarTitulo,
        TextosAjustes.confirmarMensaje(
          fecha(info.creadoEn),
          TextosAjustes.trabajos(info.trabajos),
          Textos.materiales(info.articulos),
          TextosAjustes.fotos(info.fotos),
        ),
        TextosAjustes.recuperar,
        destructiva: true,
      );
      if (!seguro || !mounted) return;
      await servicio.importar(archivo);
      // Las listas viven de la base y ya se refrescaron solas; aquí solo se
      // vuelve a leer lo que esta pantalla muestra.
      ref.invalidate(ultimoRespaldoProvider);
      if (!mounted) return;
      await avisar(context, TextosAjustes.respaldoRecuperado);
    } catch (e) {
      if (mounted) await avisar(context, _mensajeRecuperar(e));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compartidor = ref.watch(compartidorProvider);
    final selector = ref.watch(selectorDeArchivosProvider);
    final ultimo = ref.watch(ultimoRespaldoProvider);
    return PantallaInterna(
      titulo: TextosAjustes.respaldo,
      hijos: [
        Text(TextosAjustes.respaldoAyuda, style: Estilo.base(context)),
        if (ultimo.hasValue)
          Text(
            ultimo.requireValue == null
                ? TextosAjustes.nuncaRespaldo
                : TextosAjustes.ultimoRespaldo(fecha(ultimo.requireValue!)),
            style: Estilo.negrita(context),
          ),
        BotonPrincipal(
          texto: TextosAjustes.guardarRespaldo,
          ocupado: _guardando,
          alTocar: compartidor.disponible && !_ocupado ? _guardar : null,
        ),
        if (!compartidor.disponible)
          const AvisoLinea(texto: TextosAjustes.sinCompartir),
        Text(TextosAjustes.guardarRespaldoAyuda, style: Estilo.suave(context)),
        BotonSecundario(
          texto: TextosAjustes.recuperarRespaldo,
          alTocar: selector.disponible && !_ocupado ? _recuperar : null,
        ),
        if (!selector.disponible)
          const AvisoLinea(texto: TextosAjustes.sinSelector),
        Text(
          TextosAjustes.recuperarRespaldoAyuda,
          style: Estilo.suave(context),
        ),
      ],
    );
  }
}
