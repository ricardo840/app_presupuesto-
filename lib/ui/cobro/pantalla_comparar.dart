import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/modelos/configuracion.dart';
import '../../datos/presupuestos.dart';
import '../../motor/problema.dart';
import '../../motor/recetas/receta.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'comparacion_cobro.dart';
import 'descripcion_cobro.dart';
import 'muestras_cobro.dart';
import 'proveedores_cobro.dart';
import 'textos_cobro.dart';
import 'vista_previa_cobro.dart';

String _conSigno(int centavos) =>
    centavos >= 0 ? '+${dinero(centavos)}' : '-${dinero(-centavos)}';

/// Dos formas de cobrar sobre el mismo trabajo: totales, diferencia y cada
/// renglón por categoría.
class PantallaComparar extends ConsumerStatefulWidget {
  const PantallaComparar({super.key});

  @override
  ConsumerState<PantallaComparar> createState() => _PantallaCompararState();
}

class _PantallaCompararState extends ConsumerState<PantallaComparar> {
  String? _a;
  String? _b;
  String? _muestra;

  @override
  Widget build(BuildContext context) {
    final formas = ref.watch(formasVivasProvider);
    final muestras = ref.watch(muestrasCobroProvider);
    final contexto = ref.watch(contextoCobroProvider);
    final error = formas.hasError
        ? formas.error
        : (muestras.hasError ? muestras.error : contexto.error);
    final hijos = <Widget>[];
    if (error != null) {
      hijos.add(
        VistaError(
          mensaje: mensajeDeError(error),
          etiquetaAccion: Textos.reintentar,
          alAccion: () {
            ref.invalidate(formasVivasProvider);
            ref.invalidate(muestrasCobroProvider);
            ref.invalidate(contextoCobroProvider);
          },
        ),
      );
    } else if (!formas.hasValue || !muestras.hasValue || !contexto.hasValue) {
      hijos.add(const VistaCargando());
    } else if (formas.requireValue.length < 2) {
      hijos.add(
        const VistaVacia(
          icono: CupertinoIcons.arrow_right_arrow_left,
          texto: TextosCobro.necesitasDosFormas,
        ),
      );
    } else {
      hijos.addAll(
        _contenido(
          formas.requireValue,
          muestras.requireValue,
          contexto.requireValue,
        ),
      );
    }
    return PantallaInterna(titulo: TextosCobro.compararFormas, hijos: hijos);
  }

  List<Widget> _contenido(
    List<RecetaGuardada> formas,
    List<MuestraCobro> muestras,
    ContextoCalculo contexto,
  ) {
    final claveA = formas.any((f) => f.receta.clave == _a)
        ? _a!
        : formas[0].receta.clave;
    final claveB = formas.any((f) => f.receta.clave == _b)
        ? _b!
        : formas[1].receta.clave;
    final opciones = [
      for (final f in formas) OpcionCampo(f.receta.clave, f.receta.nombre),
    ];
    final m = muestraElegida(muestras, _muestra);
    final ra = contexto.recetas[claveA];
    final rb = contexto.recetas[claveB];
    if (ra == null || rb == null) {
      return const [
        AvisoLinea(texto: TextosCobro.formaNoExiste, esError: true),
      ];
    }
    final pa = calcularMuestra(contexto, ra, m);
    final pb = calcularMuestra(contexto, rb, m);
    return [
      CampoOpciones<String>(
        key: const Key('campo_forma_a'),
        etiqueta: TextosCobro.primeraForma,
        opciones: opciones,
        valor: claveA,
        maximoVisibles: 3,
        alCambiar: (v) => setState(() => _a = v),
      ),
      CampoOpciones<String>(
        key: const Key('campo_forma_b'),
        etiqueta: TextosCobro.segundaForma,
        opciones: opciones,
        valor: claveB,
        maximoVisibles: 3,
        alCambiar: (v) => setState(() => _b = v),
      ),
      CampoMuestra(
        key: const Key('campo_muestra'),
        muestras: muestras,
        valor: m.id,
        alCambiar: (v) => setState(() => _muestra = v),
      ),
      ..._resultado(ra, rb, pa, pb),
    ];
  }

  List<Widget> _resultado(
    Receta ra,
    Receta rb,
    PresupuestoDeOpcion pa,
    PresupuestoDeOpcion pb,
  ) {
    final ea = pa.resultado.evaluacion;
    final eb = pb.resultado.evaluacion;
    if (ea == null || eb == null) {
      return [
        for (final (r, p) in [(ra, pa), (rb, pb)])
          for (final x in p.resultado.problemas)
            if (x.gravedad == Gravedad.error)
              AvisoLinea(texto: describirProblemaDeCobro(x, r), esError: true),
      ];
    }
    final c = compararEvaluaciones(ea, eb);
    final d = c.diferencia;
    return [
      Tarjeta(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TotalFila(ra.nombre, dinero(c.totalA), const Key('total_a')),
            _TotalFila(rb.nombre, dinero(c.totalB), const Key('total_b')),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
              child: Text(
                TextosCobro.ajusteDelRedondeo(
                  _conSigno(c.ajusteA),
                  _conSigno(c.ajusteB),
                ),
                key: const Key('ajuste_redondeo'),
                style: Estilo.chica(context),
              ),
            ),
            const SizedBox(height: Espacio.s),
            Text(
              d == 0
                  ? TextosCobro.cobranLoMismo
                  : TextosCobro.diferencia(_conSigno(d)),
              key: const Key('comparar_diferencia'),
              style: Estilo.negrita(context),
            ),
          ],
        ),
      ),
      for (final g in c.grupos)
        Seccion(
          titulo:
              '${nombreDeCategoria(g.categoria)}: ${dinero(g.totalA)} / ${dinero(g.totalB)}',
          filas: [
            for (final r in g.renglones)
              FilaLista(
                titulo: r.nombre,
                subtitulo: TextosCobro.enCadaForma(
                  r.centavosA == null ? '—' : dinero(r.centavosA!),
                  r.centavosB == null ? '—' : dinero(r.centavosB!),
                ),
                valor: _conSigno(r.diferencia),
              ),
          ],
        ),
    ];
  }
}

class _TotalFila extends StatelessWidget {
  const _TotalFila(this.nombre, this.total, this.llave);

  final String nombre;
  final String total;
  final Key llave;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(nombre, style: Estilo.base(context))),
        const SizedBox(width: Espacio.m),
        Text(total, key: llave, style: Estilo.negrita(context)),
      ],
    ),
  );
}
