/// Las tres pestañas del resultado: desglose, materiales y cortes. Solo
/// pintan lo que arman `logica_resultado.dart` y el motor.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../motor/recetas/evaluacion.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import 'logica_resultado.dart';
import 'textos_presupuesto.dart';

/// Selector de pestañas: botones que pasan a otra línea si no caben.
class SelectorPestanas extends StatelessWidget {
  const SelectorPestanas({
    super.key,
    required this.etiquetas,
    required this.elegida,
    required this.alElegir,
  });

  final List<String> etiquetas;
  final int elegida;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Wrap(
      spacing: Espacio.s,
      runSpacing: Espacio.s,
      children: [
        for (var i = 0; i < etiquetas.length; i++)
          Semantics(
            button: true,
            selected: i == elegida,
            excludeSemantics: true,
            label: etiquetas[i],
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => alElegir(i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: Espacio.toque,
                  minWidth: Espacio.toque,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: i == elegida ? p.acento : p.superficie,
                    border: Border.all(
                      color: i == elegida ? p.acento : p.borde,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Espacio.l,
                      vertical: Espacio.m,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        etiquetas[i],
                        style: Estilo.negrita(
                          context,
                          color: i == elegida ? p.textoSobreAcento : p.texto,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Fila del desglose: nombre, categoría y valor; atenuada si no aplica.
class _FilaDesglose extends StatelessWidget {
  const _FilaDesglose({
    required this.titulo,
    this.subtitulo,
    this.etiqueta,
    required this.valor,
    this.atenuada = false,
    this.alTocar,
  });

  final String titulo;
  final String? subtitulo;

  /// Marca aparte, como "Solo tú lo ves".
  final String? etiqueta;
  final String valor;
  final bool atenuada;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final estilo = atenuada ? Estilo.suave(context) : Estilo.base(context);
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
                    Text(titulo, style: estilo),
                    if (subtitulo != null)
                      Text(subtitulo!, style: Estilo.chica(context)),
                    if (etiqueta != null)
                      Text(
                        etiqueta!,
                        style: Estilo.chica(
                          context,
                          color: p.aviso,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: Espacio.m),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: medidas.maxWidth / 2),
                  child: Text(
                    valor,
                    textAlign: TextAlign.end,
                    style: atenuada ? estilo : Estilo.negrita(context),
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

class VistaDesglose extends StatelessWidget {
  const VistaDesglose({
    super.key,
    required this.desglose,
    required this.alTocarLinea,
    required this.alTocarSubtotal,
  });

  final Desglose desglose;
  final void Function(LineaEvaluada linea) alTocarLinea;
  final void Function(FilaSubtotal fila) alTocarSubtotal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Seccion(
          filas: [
            for (final l in desglose.aplican)
              _FilaDesglose(
                titulo: l.nombre,
                subtitulo: etiquetaCategoria(l.categoria),
                etiqueta: l.visibleCliente
                    ? null
                    : TextosPresupuesto.soloTuLoVes,
                valor: valorDeLinea(l),
                alTocar: () => alTocarLinea(l),
              ),
            for (final f in desglose.subtotales)
              _FilaDesglose(
                titulo: f.nombre,
                valor: dinero(f.centavos),
                alTocar: () => alTocarSubtotal(f),
              ),
          ],
        ),
        if (desglose.noAplican.isNotEmpty) ...[
          const SizedBox(height: Espacio.l),
          Seccion(
            titulo: TextosPresupuesto.noAplicanTitulo,
            filas: [
              for (final l in desglose.noAplican)
                _FilaDesglose(
                  titulo: l.nombre,
                  subtitulo: etiquetaCategoria(l.categoria),
                  etiqueta: l.visibleCliente
                      ? null
                      : TextosPresupuesto.soloTuLoVes,
                  valor: TextosPresupuesto.noAplica,
                  atenuada: true,
                  alTocar: () => alTocarLinea(l),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class VistaMateriales extends StatelessWidget {
  const VistaMateriales({super.key, required this.lista});

  final ListaDeCompra lista;

  @override
  Widget build(BuildContext context) {
    if (lista.filas.isEmpty) {
      return Text(
        TextosPresupuesto.sinMaterialesLista,
        style: Estilo.suave(context),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Seccion(
          titulo: TextosPresupuesto.listaCompra,
          filas: [
            for (final f in lista.filas)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Espacio.l,
                  vertical: Espacio.m,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.nombre, style: Estilo.negrita(context)),
                    Text(f.costo, style: Estilo.negrita(context)),
                    Text(f.comprar, style: Estilo.base(context)),
                    Wrap(
                      spacing: Espacio.m,
                      children: [
                        if (f.usado.isNotEmpty)
                          Text(f.usado, style: Estilo.chica(context)),
                        if (f.kg.isNotEmpty)
                          Text(f.kg, style: Estilo.chica(context)),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: Espacio.l),
        Seccion(
          filas: [
            _FilaDesglose(
              titulo: TextosPresupuesto.totalMaterial,
              valor: lista.totalMaterial,
            ),
            _FilaDesglose(
              titulo: TextosPresupuesto.pesoTotal,
              valor: lista.pesoTotal,
            ),
          ],
        ),
      ],
    );
  }
}

class VistaCortes extends StatelessWidget {
  const VistaCortes({super.key, required this.perfiles});

  final List<CortesDePerfil> perfiles;

  @override
  Widget build(BuildContext context) {
    if (perfiles.isEmpty) {
      return Text(TextosPresupuesto.sinCortes, style: Estilo.suave(context));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in perfiles) ...[
          Seccion(
            titulo: '${c.nombre} · ${c.resumen}',
            filas: [
              for (final t in c.tramos)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Espacio.l,
                    vertical: Espacio.m,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.titulo, style: Estilo.negrita(context)),
                      Text(t.piezas, style: Estilo.base(context)),
                      Text(t.sobrante, style: Estilo.chica(context)),
                    ],
                  ),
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
}

/// Hoja con el origen de un número.
Future<void> mostrarOrigen(BuildContext context, OrigenTexto o) {
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (c) {
      final p = Paleta.de(c);
      final alto = MediaQuery.sizeOf(c).height * 0.85;
      Widget titulo(String t) => Padding(
        padding: const EdgeInsets.only(top: Espacio.l, bottom: Espacio.xs),
        child: Text(t, style: Estilo.chica(c)),
      );
      return Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: alto),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.superficie,
              border: Border.all(color: p.borde),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(Espacio.l),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(o.titulo, style: Estilo.titulo(c)),
                            ),
                            if (o.explicacion != null) ...[
                              const SizedBox(height: Espacio.s),
                              Text(o.explicacion!, style: Estilo.base(c)),
                            ],
                            if (o.formula != null) ...[
                              titulo(TextosPresupuesto.origenComoSeCalculo),
                              Text(o.formula!, style: Estilo.base(c)),
                            ],
                            if (o.conValores != null) ...[
                              titulo(TextosPresupuesto.origenConValores),
                              Text(o.conValores!, style: Estilo.negrita(c)),
                            ],
                            if (o.condicion != null) ...[
                              titulo(TextosPresupuesto.origenSeCobraSi),
                              Text(o.condicion!, style: Estilo.base(c)),
                            ],
                            if (o.valores.isNotEmpty) ...[
                              titulo(TextosPresupuesto.origenValores),
                              for (final v in o.valores)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: Espacio.xs,
                                  ),
                                  child: Text(
                                    '${v.$1}: ${v.$2}',
                                    style: Estilo.base(c),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Espacio.l),
                    BotonSecundario(
                      texto: TextosPresupuesto.cerrar,
                      alTocar: () => Navigator.of(c).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
