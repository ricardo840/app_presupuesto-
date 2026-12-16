/// Pestaña "Cortes" del resultado: las esquinas a inglete, cada tramo con su
/// dibujo y el texto de siempre (D-047).
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../visual/cortes/dibujo_cortes.dart';
import '../../visual/cortes/pintor_cortes.dart';
import '../../visual/plano/pintor_plano.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import 'logica_resultado.dart';
import 'textos_presupuesto.dart';
import 'vista_plano.dart';

/// Alto del dibujo de una esquina.
const double altoEsquinaDibujo = 110;

EstiloPlano _estiloCortes(BuildContext context) {
  final e = estiloDelPlano(context);
  return EstiloPlano(
    perfil: e.perfil,
    lamina: e.lamina,
    contorno: e.contorno,
    cota: e.cota,
    texto: e.texto,
    fondo: e.fondo,
    familiaLetra: e.familiaLetra,
    tamanoTexto: 11,
  );
}

String _metrosPorOmision(double mm) => medida(mm);

class VistaCortes extends StatelessWidget {
  const VistaCortes({
    super.key,
    required this.perfiles,
    this.tramos = const [],
    this.esquinas = const [],
    this.escribirMedida = _metrosPorOmision,
  });

  final List<CortesDePerfil> perfiles;

  /// Dibujos de `dibujarTramos`; sin ellos solo va el texto.
  final List<DibujoTramo> tramos;
  final List<EsquinaInglete> esquinas;

  /// Escribe una medida en la unidad elegida.
  final String Function(double mm) escribirMedida;

  @override
  Widget build(BuildContext context) {
    if (perfiles.isEmpty) {
      return Text(TextosPresupuesto.sinCortes, style: Estilo.suave(context));
    }
    final estilo = _estiloCortes(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (esquinas.isNotEmpty) ...[
          Seccion(
            titulo: TextosPresupuesto.esquinasTitulo,
            filas: [
              for (final e in esquinas)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Espacio.l,
                    vertical: Espacio.m,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        TextosPresupuesto.esquinaTitulo(
                          e.letraHorizontal,
                          e.letraVertical,
                          e.material,
                        ),
                        style: Estilo.negrita(context),
                      ),
                      const SizedBox(height: Espacio.s),
                      Semantics(
                        label: TextosPresupuesto.esquinaDescripcion,
                        image: true,
                        excludeSemantics: true,
                        child: SizedBox(
                          height: altoEsquinaDibujo,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: PintorEsquina(
                              esquina: e,
                              estilo: estilo,
                              escribirMedida: escribirMedida,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: Espacio.s),
                      Text(
                        TextosPresupuesto.esquinaExplicacion,
                        style: Estilo.base(context),
                      ),
                      Text(
                        TextosPresupuesto.esquinaMedidas(
                          e.letraHorizontal,
                          escribirMedida(e.largoHorizontal),
                          e.letraVertical,
                          escribirMedida(e.largoVertical),
                        ),
                        style: Estilo.chica(context),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: Espacio.l),
        ],
        for (final c in perfiles) ...[
          Seccion(
            titulo: '${c.nombre} · ${c.resumen}',
            filas: [
              for (var i = 0; i < c.tramos.length; i++)
                _FilaTramo(
                  texto: c.tramos[i],
                  dibujo: _dibujoDe(c.nombre, i + 1),
                  estilo: estilo,
                  escribirMedida: escribirMedida,
                ),
            ],
          ),
          if (c.empalmes > 0) ...[
            const SizedBox(height: Espacio.s),
            AvisoLinea(texto: TextosPresupuesto.empalmesAviso(c.empalmes)),
          ],
          const SizedBox(height: Espacio.l),
        ],
      ],
    );
  }

  DibujoTramo? _dibujoDe(String nombre, int numero) {
    for (final t in tramos) {
      if (t.nombre == nombre && t.numero == numero) return t;
    }
    return null;
  }
}

class _FilaTramo extends StatelessWidget {
  const _FilaTramo({
    required this.texto,
    required this.dibujo,
    required this.estilo,
    required this.escribirMedida,
  });

  final TramoCortado texto;
  final DibujoTramo? dibujo;
  final EstiloPlano estilo;
  final String Function(double mm) escribirMedida;

  @override
  Widget build(BuildContext context) {
    final d = dibujo;
    final inclinados = d == null
        ? const <int>[]
        : [for (final c in d.cortesInclinados) c.numero];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Espacio.l,
        vertical: Espacio.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (d != null) ...[
            Semantics(
              label: TextosPresupuesto.tramoDescripcion,
              image: true,
              excludeSemantics: true,
              child: SizedBox(
                height: altoTramoDibujo,
                width: double.infinity,
                child: CustomPaint(
                  painter: PintorTramo(
                    tramo: d,
                    estilo: estilo,
                    escribirMedida: escribirMedida,
                  ),
                ),
              ),
            ),
            const SizedBox(height: Espacio.s),
          ],
          Text(texto.titulo, style: Estilo.negrita(context)),
          Text(texto.piezas, style: Estilo.base(context)),
          Text(texto.sobrante, style: Estilo.chica(context)),
          if (inclinados.isNotEmpty)
            Text(
              TextosPresupuesto.cortesIngleteLinea(inclinados),
              style: Estilo.chica(context),
            ),
        ],
      ),
    );
  }
}
