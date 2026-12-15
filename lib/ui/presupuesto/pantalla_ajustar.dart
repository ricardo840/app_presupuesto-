import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/modelos/configuracion.dart';
import '../../motor/recetas/receta.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import 'controlador_edicion.dart';
import 'estado_edicion.dart';
import 'logica_ajustes.dart';
import 'logica_resultado.dart' show etiquetaCategoria;
import 'proveedores_presupuesto.dart';
import 'proveedores_resultado.dart';
import 'textos_presupuesto.dart';

/// "Ajustar este presupuesto": cambios que valen solo para este trabajo, sin
/// tocar la forma de cobrar. Cada cambio va al controlador, que recalcula y
/// guarda; aquí solo se muestra el total que él entrega.
class PantallaAjustar extends ConsumerStatefulWidget {
  const PantallaAjustar({super.key, required this.args});

  final ArgsEdicion args;

  @override
  ConsumerState<PantallaAjustar> createState() => _EstadoAjustar();
}

class _EstadoAjustar extends ConsumerState<PantallaAjustar> {
  String? _tarifa;
  String? _renglon;
  String? _errorDescuento;

  // Renglón extra en captura.
  String _nombreExtra = '';
  Categoria _categoriaExtra = Categoria.extra;
  int? _montoExtra;
  bool _faltaExtra = false;
  int _generacion = 0;

  ControladorEdicion get _ctrl =>
      ref.read(controladorEdicionProvider(widget.args).notifier);

  void _poner(Ajustes a) => _ctrl.cambiarAjustes(a);

  @override
  Widget build(BuildContext context) {
    final e = ref.watch(controladorEdicionProvider(widget.args));
    final tarifas = ref.watch(tarifasDelResultadoProvider).value ?? const [];
    final campos = <String>[
      for (final c
          in ref.watch(camposDelTrabajoProvider).value ??
              const <CampoTrabajo>[])
        c.clave,
    ];
    final receta = e.presupuesto?.entrada?.receta;
    final errores = erroresDeAjustes(e.problemas);
    final a = e.ajustes;
    final total = e.totalCentavos;

    return PantallaInterna(
      titulo: TextosPresupuesto.tituloAjustar,
      hijos: [
        Text(TextosPresupuesto.ajIntro, style: Estilo.suave(context)),
        for (final m in errores.generales) AvisoLinea(texto: m, esError: true),
        _usuales(a, tarifas, errores),
        _tarifasAqui(a, tarifas, errores),
        _fijar(a, receta, errores),
        _extra(a, receta, tarifas, campos, errores),
      ],
      pie: _Pie(total: total, alListo: () => Navigator.of(context).maybePop()),
    );
  }

  // -------------------------------------------------------- descuento e IVA

  String _textoTarifa(Tarifa t, Object valor) {
    if (valor is bool) return valor ? 'Sí' : 'No';
    final n = numero((valor as num).toDouble(), decimales: 4);
    return t.unidad.isEmpty || t.unidad == 'fraccion' || t.unidad == 'factor'
        ? n
        : '$n ${t.unidad}';
  }

  Widget _usuales(Ajustes a, List<Tarifa> tarifas, ErroresDeAjustes errores) {
    final desc = tarifaDe(tarifas, claveDescuento);
    final iva = tarifaDe(tarifas, claveIva);
    if (desc == null && iva == null) return const SizedBox.shrink();
    return Seccion(
      titulo: TextosPresupuesto.ajUsual,
      filas: [
        if (desc != null)
          Padding(
            padding: const EdgeInsets.all(Espacio.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CampoNumero(
                  etiqueta: TextosPresupuesto.ajDescuento,
                  valor: porcientoDeFraccion(
                    (valorEnTrabajo(a, desc) as num).toDouble(),
                  ),
                  unidad: TextosPresupuesto.ajDescuentoUnidad,
                  ayuda: TextosPresupuesto.ajNormal(
                    '${numero(porcientoDeFraccion((desc.valor as num).toDouble()), decimales: 4)} %',
                  ),
                  error: _errorDescuento ?? errores.porTarifa[claveDescuento],
                  alCambiar: (v) {
                    // Lo mal escrito no se aplica: el campo avisa solo.
                    if (v == null) return;
                    final mal = errorDeDescuento(v);
                    setState(() => _errorDescuento = mal);
                    if (mal != null) return;
                    _poner(ponerTarifa(a, desc, fraccionDePorciento(v)));
                  },
                ),
                if (hayCambioDeTarifa(a, claveDescuento)) ...[
                  const SizedBox(height: Espacio.s),
                  BotonSecundario(
                    texto: TextosPresupuesto.ajVolverNormal,
                    anchoCompleto: false,
                    alTocar: () {
                      setState(() => _errorDescuento = null);
                      _poner(quitarTarifa(a, claveDescuento));
                    },
                  ),
                ],
              ],
            ),
          ),
        if (iva != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CampoInterruptor(
                  etiqueta: TextosPresupuesto.ajIva,
                  valor: valorEnTrabajo(a, iva) == true,
                  alCambiar: (v) => _poner(ponerTarifa(a, iva, v)),
                ),
                if (errores.porTarifa[claveIva] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Espacio.m),
                    child: AvisoLinea(
                      texto: errores.porTarifa[claveIva]!,
                      esError: true,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // ------------------------------------------------------- otras tarifas

  Widget _tarifasAqui(
    Ajustes a,
    List<Tarifa> tarifas,
    ErroresDeAjustes errores,
  ) {
    final cambiables = tarifasCambiables(tarifas);
    final elegida = _tarifa == null ? null : tarifaDe(cambiables, _tarifa!);
    final cambiadas = [
      for (final c in a.parametros.keys)
        if (c != claveDescuento && c != claveIva) c,
    ];
    return Seccion(
      titulo: TextosPresupuesto.ajTarifaTitulo,
      filas: [
        Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: cambiables.isEmpty
              ? Text(
                  TextosPresupuesto.ajSinTarifas,
                  style: Estilo.suave(context),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CampoOpciones<String>(
                      etiqueta: TextosPresupuesto.ajTarifa,
                      opciones: [
                        for (final t in cambiables)
                          OpcionCampo(t.clave, t.nombre),
                      ],
                      valor: elegida?.clave,
                      alCambiar: (c) => setState(() => _tarifa = c),
                    ),
                    if (elegida != null) ...[
                      const SizedBox(height: Espacio.m),
                      _editorTarifa(a, elegida, errores),
                    ],
                  ],
                ),
        ),
        if (cambiadas.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Espacio.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
                  child: Text(
                    TextosPresupuesto.ajCambiadas,
                    style: Estilo.negrita(context),
                  ),
                ),
                for (final c in cambiadas)
                  _filaCambiada(a, tarifas, c, errores),
              ],
            ),
          ),
      ],
    );
  }

  Widget _editorTarifa(Ajustes a, Tarifa t, ErroresDeAjustes errores) {
    final actual = valorEnTrabajo(a, t);
    final error = errores.porTarifa[t.clave];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (t.tipo == TipoTarifa.booleano)
          CampoInterruptor(
            etiqueta: t.nombre,
            valor: actual == true,
            ayuda: TextosPresupuesto.ajNormal(_textoTarifa(t, t.valor)),
            alCambiar: (v) => _poner(ponerTarifa(a, t, v)),
          )
        else
          CampoNumero(
            key: ValueKey('tarifa_${t.clave}'),
            etiqueta: TextosPresupuesto.ajTarifaValor,
            valor: (actual as num).toDouble(),
            unidad: t.unidad.isEmpty || t.unidad == 'fraccion'
                ? null
                : t.unidad,
            ayuda: TextosPresupuesto.ajNormal(_textoTarifa(t, t.valor)),
            error: error,
            alCambiar: (v) {
              if (v != null) _poner(ponerTarifa(a, t, v));
            },
          ),
        if (t.tipo == TipoTarifa.booleano && error != null)
          AvisoLinea(texto: error, esError: true),
        if (hayCambioDeTarifa(a, t.clave)) ...[
          const SizedBox(height: Espacio.s),
          BotonSecundario(
            texto: TextosPresupuesto.ajVolverNormal,
            anchoCompleto: false,
            alTocar: () => _poner(quitarTarifa(a, t.clave)),
          ),
        ],
      ],
    );
  }

  Widget _filaCambiada(
    Ajustes a,
    List<Tarifa> tarifas,
    String clave,
    ErroresDeAjustes errores,
  ) {
    final t = tarifaDe(tarifas, clave);
    final error = errores.porTarifa[clave];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilaLista(
          titulo: t?.nombre ?? TextosPresupuesto.ajTarifaVieja,
          subtitulo: t == null
              ? null
              : TextosPresupuesto.ajCambiadaFila(_textoTarifa(t, t.valor)),
          valor: t == null ? null : _textoTarifa(t, a.parametros[clave]!),
          alTocar: t == null ? null : () => setState(() => _tarifa = clave),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
            child: AvisoLinea(texto: error, esError: true),
          ),
        if (t == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
            child: _quitar(
              TextosPresupuesto.ajTarifaVieja,
              () => _poner(quitarTarifa(a, clave)),
            ),
          ),
      ],
    );
  }

  Widget _quitar(String nombre, VoidCallback alTocar) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: Espacio.s),
      child: Semantics(
        label: '${TextosPresupuesto.ajQuitar}: $nombre',
        button: true,
        excludeSemantics: true,
        onTap: alTocar,
        child: BotonSecundario(
          texto: TextosPresupuesto.ajQuitar,
          anchoCompleto: false,
          alTocar: alTocar,
        ),
      ),
    ),
  );

  // ------------------------------------------------------ fijar a mano

  Widget _fijar(Ajustes a, Receta? receta, ErroresDeAjustes errores) {
    final renglones = receta == null
        ? const <RenglonAjustable>[]
        : renglonesAjustables(receta);
    String nombreDe(String clave) {
      for (final r in renglones) {
        if (r.clave == clave) return r.nombre;
      }
      return TextosPresupuesto.ajRenglonViejo;
    }

    final elegido =
        _renglon != null && renglones.any((r) => r.clave == _renglon)
        ? _renglon
        : null;
    return Seccion(
      titulo: TextosPresupuesto.ajFijarTitulo,
      filas: [
        Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CampoOpciones<String>(
                etiqueta: TextosPresupuesto.ajRenglon,
                opciones: [
                  for (final r in renglones) OpcionCampo(r.clave, r.nombre),
                ],
                valor: elegido,
                alCambiar: (c) => setState(() => _renglon = c),
              ),
              if (elegido != null) ...[
                const SizedBox(height: Espacio.m),
                CampoDinero(
                  key: ValueKey('fijo_$elegido'),
                  etiqueta: TextosPresupuesto.ajMonto,
                  centavos: a.lineasFijas[elegido] == null
                      ? null
                      : centavosDeFija(a.lineasFijas[elegido]!),
                  error: errores.porRenglon[elegido],
                  alCambiar: (c) {
                    if (c != null) _poner(ponerLineaFija(a, elegido, c));
                  },
                ),
              ],
            ],
          ),
        ),
        for (final e in a.lineasFijas.entries)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilaLista(
                titulo: nombreDe(e.key),
                subtitulo: TextosPresupuesto.ajFijadoAMano,
                valor: dinero(centavosDeFija(e.value)),
              ),
              if (errores.porRenglon[e.key] != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
                  child: AvisoLinea(
                    texto: errores.porRenglon[e.key]!,
                    esError: true,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
                child: _quitar(
                  nombreDe(e.key),
                  () => _poner(quitarLineaFija(a, e.key)),
                ),
              ),
            ],
          ),
      ],
    );
  }

  // --------------------------------------------------------- renglón extra

  Widget _extra(
    Ajustes a,
    Receta? receta,
    List<Tarifa> tarifas,
    List<String> campos,
    ErroresDeAjustes errores,
  ) {
    return Seccion(
      titulo: TextosPresupuesto.ajExtraTitulo,
      filas: [
        Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoTexto(
                key: ValueKey('extra_nombre_$_generacion'),
                etiqueta: TextosPresupuesto.ajExtraNombre,
                valor: _nombreExtra,
                alCambiar: (t) => _nombreExtra = t,
              ),
              const SizedBox(height: Espacio.m),
              CampoOpciones<Categoria>(
                etiqueta: TextosPresupuesto.ajExtraCategoria,
                opciones: [
                  for (final c in categoriasParaExtra())
                    OpcionCampo(c, etiquetaCategoria(c)),
                ],
                valor: _categoriaExtra,
                alCambiar: (c) => setState(() => _categoriaExtra = c),
              ),
              const SizedBox(height: Espacio.m),
              CampoDinero(
                key: ValueKey('extra_monto_$_generacion'),
                etiqueta: TextosPresupuesto.ajMonto,
                centavos: _montoExtra,
                alCambiar: (c) => _montoExtra = c,
              ),
              if (_faltaExtra) ...[
                const SizedBox(height: Espacio.s),
                const AvisoLinea(
                  texto: TextosPresupuesto.ajExtraFalta,
                  esError: true,
                ),
              ],
              const SizedBox(height: Espacio.m),
              BotonSecundario(
                texto: TextosPresupuesto.ajExtraAgregar,
                alTocar: () => _agregarExtra(a, receta, tarifas, campos),
              ),
            ],
          ),
        ),
        for (var i = 0; i < a.lineasExtra.length; i++)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilaLista(
                titulo: a.lineasExtra[i].nombre,
                subtitulo:
                    Categoria.porClave(a.lineasExtra[i].categoria) == null
                    ? null
                    : etiquetaCategoria(
                        Categoria.porClave(a.lineasExtra[i].categoria)!,
                      ),
                valor: dinero(centavosDeFija(a.lineasExtra[i].valor)),
              ),
              if (errores.porExtra[i] != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
                  child: AvisoLinea(texto: errores.porExtra[i]!, esError: true),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
                child: _quitar(
                  a.lineasExtra[i].nombre,
                  () => _poner(quitarExtra(a, a.lineasExtra[i].clave)),
                ),
              ),
            ],
          ),
      ],
    );
  }

  void _agregarExtra(
    Ajustes a,
    Receta? receta,
    List<Tarifa> tarifas,
    List<String> campos,
  ) {
    final monto = _montoExtra;
    if (_nombreExtra.trim().isEmpty || monto == null) {
      setState(() => _faltaExtra = true);
      return;
    }
    _poner(
      agregarExtra(
        a,
        nombre: _nombreExtra,
        categoria: _categoriaExtra,
        centavos: monto,
        ocupados: clavesOcupadas(
          receta: receta,
          tarifas: tarifas,
          campos: campos,
        ),
      ),
    );
    setState(() {
      _nombreExtra = '';
      _montoExtra = null;
      _faltaExtra = false;
      _generacion++;
    });
  }
}

/// Total en vivo y "Listo".
class _Pie extends StatelessWidget {
  const _Pie({required this.total, required this.alListo});

  final int? total;
  final VoidCallback alListo;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Espacio.m,
          children: [
            Text(TextosPresupuesto.ajTotal, style: Estilo.negrita(context)),
            Semantics(
              label:
                  '${TextosPresupuesto.ajTotal}: ${total == null ? TextosPresupuesto.ajSinTotal : dinero(total!)}',
              excludeSemantics: true,
              child: Text(
                total == null ? TextosPresupuesto.ajSinTotal : dinero(total!),
                key: const Key('total_ajustes'),
                style: Estilo.negrita(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: Espacio.s),
        BotonPrincipal(texto: TextosPresupuesto.ajListo, alTocar: alListo),
      ],
    );
  }
}
