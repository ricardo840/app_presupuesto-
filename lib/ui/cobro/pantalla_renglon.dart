import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/modelos/configuracion.dart';
import '../../motor/recetas/ayuda.dart';
import '../../motor/recetas/editor_simple.dart';
import '../../motor/recetas/receta.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import 'descripcion_cobro.dart';
import 'edicion_cobro.dart';
import 'muestras_cobro.dart';
import 'nombres_cobro.dart';
import 'proveedores_cobro.dart';
import 'textos_cobro.dart';
import 'unidades_cobro.dart';
import 'valor_editable.dart';
import 'vista_previa_cobro.dart';
import 'vistas_cobro.dart';

enum _TipoCondicion { siempre, activo, mayorQueCero }

/// Editar o agregar un renglón de la forma de cobrar [clave]: en modo simple
/// (qué se cobra y a cuánto) o en modo avanzado (la fórmula como texto).
/// [indice] es `null` para un renglón nuevo.
class PantallaRenglon extends ConsumerWidget {
  const PantallaRenglon({super.key, required this.clave, required this.indice});

  final String clave;
  final int? indice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final borrador = ref.watch(borradoresCobroProvider)[clave];
    final refs = ref.watch(nombresCobroProvider);
    final formas = ref.watch(formasVivasProvider);
    if (refs.hasError) {
      return PantallaNoExiste(
        titulo: TextosCobro.renglon,
        texto: TextosCobro.formaNoExiste,
      );
    }
    if (borrador == null || !refs.hasValue || !formas.hasValue) {
      return const PantallaInterna(
        titulo: TextosCobro.renglon,
        hijos: [VistaCargando()],
      );
    }
    if (indice != null && indice! >= borrador.conceptos.length) {
      return const PantallaNoExiste(
        titulo: TextosCobro.renglon,
        texto: TextosCobro.renglonNoExiste,
      );
    }
    return _EditorRenglon(
      borrador: borrador,
      indice: indice,
      refs: refs.requireValue.ref,
      formas: formas.requireValue,
    );
  }
}

class _EditorRenglon extends ConsumerStatefulWidget {
  const _EditorRenglon({
    required this.borrador,
    required this.indice,
    required this.refs,
    required this.formas,
  });

  final Receta borrador;
  final int? indice;
  final ReferenciasCobro refs;
  final List<RecetaGuardada> formas;

  @override
  ConsumerState<_EditorRenglon> createState() => _EditorRenglonState();
}

class _EditorRenglonState extends ConsumerState<_EditorRenglon> {
  String _nombre = '';
  Categoria _categoria = Categoria.extra;
  bool _categoriaManual = false;
  List<TerminoEditable> _terminos = [];
  _TipoCondicion _tipoCond = _TipoCondicion.siempre;
  String? _condNombre;
  bool _visible = true;
  bool _avanzado = false;
  String _formula = '';
  String _condicion = '';
  bool _tocado = false;
  bool _intento = false;
  bool _verAyuda = false;

  Concepto? get _inicial =>
      widget.indice == null ? null : widget.borrador.conceptos[widget.indice!];

  @override
  void initState() {
    super.initState();
    final c = _inicial;
    if (c == null) {
      _terminos = [
        TerminoEditable(
          base: BaseSimple.fija,
          valor: ValorEditable.vacio(BaseSimple.fija),
        ),
      ];
      return;
    }
    _nombre = c.nombre;
    _visible = c.visibleCliente;
    _categoria = Categoria.porClave(c.categoria) ?? Categoria.extra;
    _categoriaManual = true;
    final l = widget.refs.lineaDe(c);
    if (l != null) {
      _cargar(l);
    } else {
      _avanzado = true;
      _formula = c.formula;
      _condicion = c.condicion ?? '';
    }
  }

  void _cargar(LineaSimple l) {
    _categoria = l.categoria;
    _visible = l.visibleCliente;
    _terminos = [for (final t in l.terminos) TerminoEditable.de(t)];
    switch (l.condicion) {
      case Siempre():
        _tipoCond = _TipoCondicion.siempre;
        _condNombre = null;
      case SiActivo(:final nombre):
        _tipoCond = _TipoCondicion.activo;
        _condNombre = nombre;
      case SiMayorQueCero(:final nombre):
        _tipoCond = _TipoCondicion.mayorQueCero;
        _condNombre = nombre;
    }
  }

  void _cambiar(VoidCallback f) => setState(() {
    _tocado = true;
    f();
  });

  // --- conversión --------------------------------------------------------

  CondicionSimple? get _condicionSimple => switch (_tipoCond) {
    _TipoCondicion.siempre => const Siempre(),
    _TipoCondicion.activo =>
      _condNombre == null ? null : SiActivo(_condNombre!),
    _TipoCondicion.mayorQueCero =>
      _condNombre == null ? null : SiMayorQueCero(_condNombre!),
  };

  /// `null` mientras falte algún valor.
  LineaSimple? get _linea {
    final ts = <TerminoSimple>[];
    for (final t in _terminos) {
      final s = t.aSimple();
      if (s == null) return null;
      ts.add(s);
    }
    final cond = _condicionSimple;
    if (cond == null) return null;
    return LineaSimple(
      nombre: _nombre,
      categoria: _categoria,
      terminos: ts,
      condicion: cond,
      visibleCliente: _visible,
    );
  }

  Set<String> get _ocupadas => {
    ...clavesOcupadas(
      tarifas: widget.refs.tarifas,
      campos: widget.refs.campos,
      formas: widget.formas,
    ),
    for (final c in widget.borrador.conceptos) c.clave,
  };

  String get _claveRenglon =>
      _inicial?.clave ??
      claveDeRenglon(_nombre.trim().isEmpty ? 'renglon' : _nombre, _ocupadas);

  ErrorDeFormula? _errorTexto(String texto) => revisarTextoDeFormula(
    texto,
    conocidos: {
      ...widget.refs.clavesUsables,
      for (final c in widget.borrador.conceptos) c.clave,
      _claveRenglon,
    },
  );

  /// El concepto tal como está ahora, o `null` si no se puede armar todavía.
  Concepto? get _concepto {
    if (_avanzado) {
      if (_formula.trim().isEmpty ||
          _errorTexto(_formula) != null ||
          _errorTexto(_condicion) != null) {
        return null;
      }
      return Concepto(
        clave: _claveRenglon,
        nombre: _nombre,
        categoria: _categoria.clave,
        formula: _formula.trim(),
        condicion: _condicion.trim().isEmpty ? null : _condicion.trim(),
        visibleCliente: _visible,
      );
    }
    final l = _linea;
    if (l == null || revisarLinea(l).any((p) => p != ProblemaLinea.sinNombre)) {
      return null;
    }
    return conceptoDeLinea(l, clave: _claveRenglon);
  }

  Receta? get _recetaPrevia {
    final c = _concepto;
    if (c == null) return null;
    final conNombre = c.nombre.trim().isEmpty
        ? Concepto(
            clave: c.clave,
            nombre: TextosCobro.renglonNuevo,
            categoria: c.categoria,
            formula: c.formula,
            condicion: c.condicion,
            visibleCliente: c.visibleCliente,
          )
        : c;
    return ponerRenglon(widget.borrador, widget.indice, conNombre);
  }

  // --- acciones ----------------------------------------------------------

  Future<void> _aAvanzado() async {
    final l = _linea;
    if (l == null) {
      await avisar(context, TextosCobro.completaParaAvanzado);
      return;
    }
    _cambiar(() {
      _formula = formulaDeLinea(l);
      _condicion = condicionDeLinea(l) ?? '';
      _avanzado = true;
    });
  }

  Future<void> _aSimple() async {
    final c = Concepto(
      clave: _claveRenglon,
      nombre: _nombre,
      categoria: _categoria.clave,
      formula: _formula.trim(),
      condicion: _condicion.trim().isEmpty ? null : _condicion.trim(),
      visibleCliente: _visible,
    );
    final l = widget.refs.lineaDe(c);
    if (l == null) {
      await avisar(context, TextosCobro.noSePuedeSimple);
      return;
    }
    _cambiar(() {
      _cargar(l);
      _avanzado = false;
    });
  }

  void _listo(VoidCallback salir) {
    final c = _concepto;
    if (_nombre.trim().isEmpty || c == null) {
      setState(() => _intento = true);
      return;
    }
    final conNombre = Concepto(
      clave: c.clave,
      nombre: _nombre.trim(),
      categoria: c.categoria,
      formula: c.formula,
      condicion: c.condicion,
      visibleCliente: c.visibleCliente,
    );
    final clave = widget.borrador.clave;
    ref
        .read(borradoresCobroProvider.notifier)
        .poner(clave, ponerRenglon(widget.borrador, widget.indice, conNombre));
    salir();
  }

  void _insertar(String texto) => _cambiar(() {
    final f = _formula;
    final pegar = f.isEmpty || f.endsWith(' ') || f.endsWith('(');
    _formula = pegar ? '$f$texto' : '$f $texto';
  });

  void _alCambiarBase(int i, BaseSimple base) {
    final t = _terminos[i];
    t.base = base;
    if (!modosPara(base).contains(t.valor.modo)) {
      t.valor = ValorEditable.vacio(base);
    }
    if (base != BaseSimple.dato) t.dato = null;
    if (i == 0) _ajustarCategoria();
  }

  void _ajustarCategoria() {
    if (!_categoriaManual || !_permitidas().contains(_categoria)) {
      _categoria = _terminos.first.base.categoriaSugerida;
      _categoriaManual = false;
    }
  }

  List<Categoria> _permitidas() {
    final dummy = [
      for (final t in _terminos)
        TerminoSimple(
          base: t.base,
          valor: const NumeroSimple(1),
          dato: t.dato ?? 'dato',
        ),
    ];
    return [
      for (final c in Categoria.values)
        if (!revisarLinea(
          LineaSimple(nombre: 'x', categoria: c, terminos: dummy),
        ).contains(ProblemaLinea.categoriaNoPermitida))
          c,
    ];
  }

  // --- vista ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final titulo = _nombre.trim().isEmpty ? TextosCobro.renglonNuevo : _nombre;
    return SalidaProtegida(
      hayCambios: _tocado,
      construir: (context, salir) => PantallaInterna(
        titulo: titulo,
        pie: BotonPrincipal(
          texto: TextosCobro.listo,
          alTocar: () => _listo(salir),
        ),
        hijos: [
          CampoTexto(
            key: const Key('campo_nombre'),
            etiqueta: TextosCobro.nombre,
            valor: _nombre,
            error: _intento && _nombre.trim().isEmpty
                ? textoDeProblemaLinea(ProblemaLinea.sinNombre)
                : null,
            alCambiar: (v) => _cambiar(() => _nombre = v),
          ),
          if (_avanzado) ..._avanzadoHijos() else ..._simpleHijos(),
          CampoInterruptor(
            etiqueta: TextosCobro.clienteLoVePregunta,
            valor: _visible,
            alCambiar: (v) => _cambiar(() => _visible = v),
          ),
          VistaPreviaCobro(receta: _recetaPrevia),
        ],
      ),
    );
  }

  Widget _campoCategoria(List<Categoria> opciones, {String? error}) =>
      CampoOpciones<Categoria>(
        key: const Key('campo_categoria'),
        etiqueta: TextosCobro.categoria,
        opciones: [
          for (final c in opciones) OpcionCampo(c, nombreDeCategoria(c)),
        ],
        valor: _categoria,
        error: error,
        maximoVisibles: 3,
        alCambiar: (v) => _cambiar(() {
          _categoria = v;
          _categoriaManual = true;
        }),
      );

  // --- modo simple -------------------------------------------------------

  List<Widget> _simpleHijos() {
    final linea = _linea;
    final problemas = linea == null ? <ProblemaLinea>[] : revisarLinea(linea);
    bool hay(ProblemaLinea p) => problemas.contains(p);
    final generales = [
      for (final p in problemas)
        if (p != ProblemaLinea.sinNombre &&
            p != ProblemaLinea.categoriaNoPermitida &&
            p != ProblemaLinea.faltaDato)
          p,
    ];
    return [
      for (var i = 0; i < _terminos.length; i++) _termino(i),
      if (_intento && linea == null)
        const AvisoLinea(texto: TextosCobro.faltanValores, esError: true),
      for (final p in generales)
        AvisoLinea(texto: textoDeProblemaLinea(p), esError: true),
      if (_terminos.first.base != BaseSimple.descuento &&
          _terminos.first.base != BaseSimple.impuesto)
        BotonSecundario(
          texto: TextosCobro.sumarOtroCobro,
          alTocar: () => _cambiar(() {
            _terminos.add(
              TerminoEditable(
                base: BaseSimple.fija,
                valor: ValorEditable.vacio(BaseSimple.fija),
              ),
            );
          }),
        ),
      _condicionSimpleCampos(),
      _campoCategoria(
        _permitidas(),
        error: hay(ProblemaLinea.categoriaNoPermitida)
            ? textoDeProblemaLinea(ProblemaLinea.categoriaNoPermitida)
            : null,
      ),
      BotonSecundario(
        key: const Key('boton_avanzado'),
        texto: TextosCobro.editarComoFormula,
        alTocar: _aAvanzado,
      ),
    ];
  }

  Widget _termino(int i) {
    final t = _terminos[i];
    final grupo = grupoDe(t.base);
    final bases = [
      for (final b in BaseSimple.values)
        if (grupoDe(b) == grupo) b,
    ];
    final datos = widget.refs.datosNumericos;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_terminos.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: Espacio.s),
              child: Text(
                TextosCobro.cobroNumero(i + 1),
                style: Estilo.negrita(context),
              ),
            ),
          CampoOpciones<GrupoBase>(
            key: Key('campo_grupo_$i'),
            etiqueta: TextosCobro.queSeCobra,
            opciones: [
              for (final g in GrupoBase.values) OpcionCampo(g, g.nombre),
            ],
            valor: grupo,
            maximoVisibles: 6,
            alCambiar: (g) => _cambiar(() {
              _alCambiarBase(
                i,
                BaseSimple.values.firstWhere((b) => grupoDe(b) == g),
              );
            }),
          ),
          if (bases.length > 1) ...[
            const SizedBox(height: Espacio.m),
            CampoOpciones<BaseSimple>(
              key: Key('campo_base_$i'),
              etiqueta: TextosCobro.cual,
              opciones: [
                for (final b in bases) OpcionCampo(b, nombreDeBase(b)),
              ],
              valor: t.base,
              maximoVisibles: 5,
              alCambiar: (b) => _cambiar(() => _alCambiarBase(i, b)),
            ),
          ],
          if (t.base == BaseSimple.dato) ...[
            const SizedBox(height: Espacio.m),
            datos.isEmpty
                ? Text(
                    TextosCobro.sinDatosNumericos,
                    style: Estilo.suave(context),
                  )
                : CampoOpciones<String>(
                    key: Key('campo_dato_$i'),
                    etiqueta: TextosCobro.queDato,
                    opciones: [
                      for (final d in datos) OpcionCampo(d.clave, d.nombre),
                    ],
                    valor: t.dato,
                    maximoVisibles: 3,
                    error: _intento && t.dato == null
                        ? textoDeProblemaLinea(ProblemaLinea.faltaDato)
                        : null,
                    alCambiar: (v) => _cambiar(() => t.dato = v),
                  ),
          ],
          const SizedBox(height: Espacio.m),
          _EditorValor(
            clave: 'v$i',
            base: t.base,
            valor: t.valor,
            refs: widget.refs,
            intento: _intento,
            alCambiar: _cambiar,
            tipos: ref.watch(tiposDeTrabajoProvider),
          ),
          if (_terminos.length > 1) ...[
            const SizedBox(height: Espacio.s),
            BotonSecundario(
              texto: TextosCobro.quitarEsteCobro,
              alTocar: () => _cambiar(() {
                _terminos.removeAt(i);
                _ajustarCategoria();
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _condicionSimpleCampos() {
    final siNo = widget.refs.opcionesSiNo;
    final numericas = widget.refs.tarifasNumericas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CampoOpciones<_TipoCondicion>(
          key: const Key('campo_condicion_tipo'),
          etiqueta: TextosCobro.cuandoAplica,
          opciones: const [
            OpcionCampo(_TipoCondicion.siempre, TextosCobro.siempre),
            OpcionCampo(_TipoCondicion.activo, TextosCobro.siEstaActivo),
            OpcionCampo(
              _TipoCondicion.mayorQueCero,
              TextosCobro.siEsMayorQueCero,
            ),
          ],
          valor: _tipoCond,
          maximoVisibles: 3,
          alCambiar: (v) => _cambiar(() {
            _tipoCond = v;
            _condNombre = null;
          }),
        ),
        if (_tipoCond == _TipoCondicion.activo) ...[
          const SizedBox(height: Espacio.m),
          CampoOpciones<String>(
            key: const Key('campo_condicion_nombre'),
            etiqueta: TextosCobro.cualDato,
            opciones: [for (final s in siNo) OpcionCampo(s.$1, s.$2)],
            valor: _condNombre,
            maximoVisibles: 3,
            error: _intento && _condNombre == null
                ? TextosCobro.eligeUno
                : null,
            alCambiar: (v) => _cambiar(() => _condNombre = v),
          ),
        ],
        if (_tipoCond == _TipoCondicion.mayorQueCero) ...[
          const SizedBox(height: Espacio.m),
          CampoOpciones<String>(
            key: const Key('campo_condicion_nombre'),
            etiqueta: TextosCobro.cualTarifa,
            opciones: [
              for (final t in numericas) OpcionCampo(t.clave, t.nombre),
            ],
            valor: _condNombre,
            maximoVisibles: 3,
            error: _intento && _condNombre == null
                ? TextosCobro.eligeUno
                : null,
            alCambiar: (v) => _cambiar(() => _condNombre = v),
          ),
        ],
      ],
    );
  }

  // --- modo avanzado -----------------------------------------------------

  List<Widget> _avanzadoHijos() {
    final errF = _errorTexto(_formula);
    final errC = _errorTexto(_condicion);
    return [
      Text(TextosCobro.avisoAvanzado, style: Estilo.suave(context)),
      CampoTexto(
        key: const Key('campo_formula'),
        etiqueta: TextosCobro.formula,
        valor: _formula,
        lineas: 3,
        error:
            errF?.mensaje ??
            (_intento && _formula.trim().isEmpty
                ? TextosCobro.faltaFormula
                : null),
        alCambiar: (v) => _cambiar(() => _formula = v),
      ),
      if (errF != null && errF.tieneLugar) _Marcador(_formula, errF),
      CampoTexto(
        key: const Key('campo_condicion'),
        etiqueta: TextosCobro.condicionOpcional,
        valor: _condicion,
        error: errC?.mensaje,
        alCambiar: (v) => _cambiar(() => _condicion = v),
      ),
      if (errC != null && errC.tieneLugar) _Marcador(_condicion, errC),
      _campoCategoria(Categoria.values),
      BotonSecundario(
        key: const Key('boton_nombres'),
        texto: _verAyuda ? TextosCobro.ocultarNombres : TextosCobro.verNombres,
        alTocar: () => setState(() => _verAyuda = !_verAyuda),
      ),
      if (_verAyuda) _ayudaDeNombres(),
      BotonSecundario(
        key: const Key('boton_simple'),
        texto: TextosCobro.volverAlModoSimple,
        alTocar: _aSimple,
      ),
    ];
  }

  Widget _ayudaDeNombres() {
    FilaLista fila(String nombre, String sub, [String? insertar]) => FilaLista(
      titulo: nombre,
      subtitulo: sub,
      alTocar: () => _insertar(insertar ?? nombre),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(TextosCobro.ayudaNombres, style: Estilo.chica(context)),
        const SizedBox(height: Espacio.s),
        Seccion(
          titulo: TextosCobro.tusTarifas,
          filas: [for (final t in widget.refs.tarifas) fila(t.clave, t.nombre)],
        ),
        const SizedBox(height: Espacio.m),
        Seccion(
          titulo: TextosCobro.tusDatos,
          filas: [for (final c in widget.refs.campos) fila(c.clave, c.nombre)],
        ),
        const SizedBox(height: Espacio.m),
        Seccion(
          titulo: TextosCobro.delTrabajo,
          filas: [
            for (final a in ayudaNombres)
              fila(
                a.nombre,
                a.unidad.isEmpty
                    ? a.descripcion
                    : '${a.descripcion} (${a.unidad})',
                a.tipo == TipoAyuda.funcion ? a.uso : null,
              ),
          ],
        ),
      ],
    );
  }
}

/// El texto con el tramo del error marcado.
class _Marcador extends StatelessWidget {
  const _Marcador(this.texto, this.error);

  final String texto;
  final ErrorDeFormula error;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final largo = texto.length;
    final a = error.inicio!.clamp(0, largo);
    final b = error.fin!.clamp(a, largo);
    final marca = TextStyle(
      inherit: false,
      fontFamily: Estilo.familia,
      fontSize: Estilo.letraBase,
      fontWeight: FontWeight.w700,
      color: p.error,
      decoration: TextDecoration.underline,
      decorationColor: p.error,
    );
    return Semantics(
      label: TextosCobro.errorEnTexto(texto, a, b),
      excludeSemantics: true,
      child: Text.rich(
        key: const Key('marcador_error'),
        TextSpan(
          style: Estilo.base(context),
          children: [
            TextSpan(text: texto.substring(0, a)),
            if (b > a)
              TextSpan(text: texto.substring(a, b), style: marca)
            else
              TextSpan(text: '▲', style: marca),
            TextSpan(text: texto.substring(b)),
          ],
        ),
      ),
    );
  }
}

/// A cuánto: número, porcentaje, tarifa, "el costo más un porcentaje" o uno
/// distinto por tipo de trabajo.
class _EditorValor extends StatelessWidget {
  const _EditorValor({
    required this.clave,
    required this.base,
    required this.valor,
    required this.refs,
    required this.intento,
    required this.alCambiar,
    required this.tipos,
    this.enCaso = false,
    this.etiqueta,
  });

  final Map<String, String> tipos;
  final String? etiqueta;
  final String clave;
  final BaseSimple base;
  final ValorEditable valor;
  final ReferenciasCobro refs;
  final bool intento;
  final void Function(VoidCallback) alCambiar;
  final bool enCaso;

  String _nombreModo(ModoValor m) => switch (m) {
    ModoValor.numero =>
      baseEsDinero(base) ? TextosCobro.modoCantidad : TextosCobro.modoVeces,
    ModoValor.porcentaje => TextosCobro.modoPorcentaje,
    ModoValor.tarifa => TextosCobro.modoTarifa,
    ModoValor.masPorcentaje => TextosCobro.modoMasPorcentaje,
    ModoValor.porTipo => TextosCobro.modoPorTipo,
  };

  @override
  Widget build(BuildContext context) {
    final modos = modosPara(base, enCaso: enCaso);
    final falta = intento ? TextosCobro.faltaValor : null;
    final widgets = <Widget>[
      CampoOpciones<ModoValor>(
        key: Key('${clave}_modo'),
        etiqueta:
            etiqueta ??
            (enCaso ? TextosCobro.valorDelTipo : TextosCobro.aCuanto),
        opciones: [for (final m in modos) OpcionCampo(m, _nombreModo(m))],
        valor: valor.modo,
        maximoVisibles: 5,
        alCambiar: (m) => alCambiar(() {
          valor.modo = m;
          if (m == ModoValor.porTipo) {
            valor.otro ??= ValorEditable.vacio(base, enCaso: true);
          }
        }),
      ),
      const SizedBox(height: Espacio.m),
    ];
    switch (valor.modo) {
      case ModoValor.numero:
        widgets.add(
          baseEsDinero(base)
              ? CampoDinero(
                  key: Key('${clave}_numero'),
                  etiqueta: TextosCobro.cantidad,
                  centavos: valor.numero == null
                      ? null
                      : centavosDePesos(valor.numero!),
                  error: valor.numero == null ? falta : null,
                  alCambiar: (c) => alCambiar(
                    () => valor.numero = c == null ? null : pesosDeCentavos(c),
                  ),
                )
              : CampoNumero(
                  key: Key('${clave}_numero'),
                  etiqueta: TextosCobro.veces,
                  valor: valor.numero,
                  error: valor.numero == null ? falta : null,
                  alCambiar: (v) => alCambiar(() => valor.numero = v),
                ),
        );
      case ModoValor.porcentaje:
        widgets.add(_porcentaje(falta));
      case ModoValor.tarifa:
        widgets.add(_tarifa(falta));
      case ModoValor.masPorcentaje:
        widgets
          ..add(
            CampoOpciones<bool>(
              key: Key('${clave}_extra'),
              etiqueta: TextosCobro.elExtraEs,
              opciones: const [
                OpcionCampo(false, TextosCobro.unPorcentaje),
                OpcionCampo(true, TextosCobro.unaTarifa),
              ],
              valor: valor.extraEsTarifa,
              alCambiar: (v) => alCambiar(() => valor.extraEsTarifa = v),
            ),
          )
          ..add(const SizedBox(height: Espacio.m))
          ..add(valor.extraEsTarifa ? _tarifa(falta) : _porcentaje(falta));
      case ModoValor.porTipo:
        widgets.addAll(_porTipo());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widgets,
    );
  }

  Widget _porcentaje(String? falta) => CampoNumero(
    key: Key('${clave}_numero'),
    etiqueta: TextosCobro.porcentaje,
    valor: valor.numero,
    unidad: '%',
    error: valor.numero == null ? falta : null,
    alCambiar: (v) => alCambiar(() => valor.numero = v),
  );

  Widget _tarifa(String? falta) {
    final tarifas = refs.tarifasNumericas;
    if (tarifas.isEmpty) {
      return Builder(
        builder: (c) => Text(TextosCobro.sinTarifas, style: Estilo.suave(c)),
      );
    }
    return CampoOpciones<String>(
      key: Key('${clave}_tarifa'),
      etiqueta: TextosCobro.cualTarifa,
      opciones: [
        for (final t in tarifas) OpcionCampo(t.clave, etiquetaDeTarifa(t)),
      ],
      valor: valor.tarifa,
      maximoVisibles: 3,
      error: valor.tarifa == null ? falta : null,
      alCambiar: (v) => alCambiar(() => valor.tarifa = v),
    );
  }

  List<Widget> _porTipo() {
    return [
      for (var i = 0; i < valor.casos.length; i++) ...[
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoOpciones<String>(
                key: Key('${clave}_caso${i}_tipo'),
                etiqueta: TextosCobro.cuandoElTrabajoEs,
                opciones: [
                  for (final e in tipos.entries) OpcionCampo(e.key, e.value),
                ],
                valor: valor.casos[i].tipo,
                maximoVisibles: 3,
                error: intento && valor.casos[i].tipo == null
                    ? TextosCobro.eligeUno
                    : null,
                alCambiar: (v) => alCambiar(() => valor.casos[i].tipo = v),
              ),
              const SizedBox(height: Espacio.m),
              _EditorValor(
                clave: '${clave}_caso$i',
                base: base,
                valor: valor.casos[i].valor,
                refs: refs,
                intento: intento,
                alCambiar: alCambiar,
                tipos: tipos,
                enCaso: true,
              ),
              BotonSecundario(
                texto: TextosCobro.quitarEsteTipo,
                alTocar: () => alCambiar(() => valor.casos.removeAt(i)),
              ),
            ],
          ),
        ),
        const SizedBox(height: Espacio.m),
      ],
      BotonSecundario(
        key: Key('${clave}_agregar_tipo'),
        texto: TextosCobro.agregarTipo,
        alTocar: () => alCambiar(
          () => valor.casos.add(
            CasoEditable(valor: ValorEditable.vacio(base, enCaso: true)),
          ),
        ),
      ),
      const SizedBox(height: Espacio.m),
      _EditorValor(
        clave: '${clave}_otro',
        base: base,
        valor: valor.otro ??= ValorEditable.vacio(base, enCaso: true),
        refs: refs,
        intento: intento,
        alCambiar: alCambiar,
        tipos: tipos,
        enCaso: true,
        etiqueta: TextosCobro.losDemasTipos,
      ),
    ];
  }
}
