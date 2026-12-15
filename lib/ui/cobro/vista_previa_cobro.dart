import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/presupuestos.dart';
import '../../motor/problema.dart';
import '../../motor/recetas/receta.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'descripcion_cobro.dart';
import 'muestras_cobro.dart';
import 'textos_cobro.dart';

/// Elige un trabajo de muestra. Devuelve su `id` o la primera muestra.
class CampoMuestra extends StatelessWidget {
  const CampoMuestra({
    super.key,
    required this.muestras,
    required this.valor,
    required this.alCambiar,
  });

  final List<MuestraCobro> muestras;
  final String? valor;
  final ValueChanged<String> alCambiar;

  @override
  Widget build(BuildContext context) => CampoOpciones<String>(
    etiqueta: TextosCobro.trabajoDeMuestra,
    opciones: [for (final m in muestras) OpcionCampo(m.id, m.nombre)],
    valor: valor ?? muestras.first.id,
    alCambiar: alCambiar,
    maximoVisibles: 3,
  );
}

MuestraCobro muestraElegida(List<MuestraCobro> muestras, String? id) =>
    muestras.firstWhere((m) => m.id == id, orElse: () => muestras.first);

/// El total y cada renglón de [receta] calculados con un trabajo de muestra.
/// Con un error dice cuál y en qué renglón.
class VistaPreviaCobro extends ConsumerStatefulWidget {
  const VistaPreviaCobro({super.key, required this.receta});

  /// `null` si todavía no se puede calcular.
  final Receta? receta;

  @override
  ConsumerState<VistaPreviaCobro> createState() => _VistaPreviaCobroState();
}

class _VistaPreviaCobroState extends ConsumerState<VistaPreviaCobro> {
  String? _muestra;

  @override
  Widget build(BuildContext context) {
    final muestras = ref.watch(muestrasCobroProvider);
    final contexto = ref.watch(contextoCobroProvider);
    final receta = widget.receta;
    final Widget cuerpo;
    if (receta == null) {
      cuerpo = Text(
        TextosCobro.completaParaVerPrevia,
        style: Estilo.suave(context),
      );
    } else if (muestras.hasValue && contexto.hasValue) {
      final lista = muestras.requireValue;
      final m = muestraElegida(lista, _muestra);
      cuerpo = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CampoMuestra(
            key: const Key('campo_muestra'),
            muestras: lista,
            valor: m.id,
            alCambiar: (v) => setState(() => _muestra = v),
          ),
          const SizedBox(height: Espacio.m),
          _Resultado(
            receta: receta,
            resultado: calcularMuestra(contexto.requireValue, receta, m),
          ),
        ],
      );
    } else if (muestras.hasError || contexto.hasError) {
      cuerpo = Text(
        mensajeDeError(muestras.error ?? contexto.error!),
        style: Estilo.suave(context),
      );
    } else {
      cuerpo = const VistaCargando();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            TextosCobro.vistaPreviaTitulo,
            style: Estilo.negrita(context),
          ),
        ),
        const SizedBox(height: Espacio.s),
        Tarjeta(child: cuerpo),
      ],
    );
  }
}

class _Resultado extends StatelessWidget {
  const _Resultado({required this.receta, required this.resultado});

  final Receta receta;
  final PresupuestoDeOpcion resultado;

  @override
  Widget build(BuildContext context) {
    final r = resultado.resultado;
    final List<Problema> errores = [
      for (final p in r.problemas)
        if (p.gravedad == Gravedad.error) p,
    ];
    final ev = r.evaluacion;
    if (errores.isNotEmpty || ev == null) {
      return Column(
        key: const Key('previa_errores'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final p in errores)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacio.s),
              child: AvisoLinea(
                texto: describirProblemaDeCobro(p, receta),
                esError: true,
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(TextosCobro.total, style: Estilo.negrita(context)),
            ),
            Text(
              dinero(ev.total),
              key: const Key('previa_total'),
              style: Estilo.negrita(context),
            ),
          ],
        ),
        const SizedBox(height: Espacio.s),
        for (final l in ev.lineas)
          if (l.centavos != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      l.aplica ? l.nombre : TextosCobro.noAplica(l.nombre),
                      style: Estilo.base(context),
                    ),
                  ),
                  const SizedBox(width: Espacio.m),
                  Text(
                    l.aplica ? dinero(l.centavos!) : '—',
                    style: Estilo.base(context),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
