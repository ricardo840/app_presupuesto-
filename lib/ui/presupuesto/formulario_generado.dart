/// Formulario generado desde el esquema de una plantilla: un campo por
/// parámetro, según su tipo. Ninguna pantalla por plantilla
/// (`docs/MOTOR_MEDICION.md` §4).
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../datos/modelos/configuracion.dart';
import '../../motor/catalogo/articulo.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/numeros.dart';
import '../../motor/plantillas/plantilla.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import 'campo_lista.dart';
import 'logica_formulario.dart';
import 'textos_presupuesto.dart';

/// Los campos de un esquema, en su orden. Lo `avanzado` va plegado bajo
/// "Más opciones" y se abre solo si ahí hay un error.
class FormularioGenerado extends StatefulWidget {
  const FormularioGenerado({
    super.key,
    required this.esquema,
    required this.valores,
    required this.alCambiar,
    required this.materiales,
    this.errores = const {},
    this.unidad = UnidadMedida.metros,
    this.llaves = const {},
    this.materialesCargados = true,
    this.catalogo,
  });

  final List<ParametroDef> esquema;

  /// Valor de cada campo (longitudes en mm); `null` si no tiene.
  final Map<String, Object?> valores;
  final void Function(String clave, Object? valor) alCambiar;

  /// Materiales activos del catálogo.
  final List<ArticuloGuardado> materiales;

  /// La lista de materiales activos ya llegó. Mientras no, un material se
  /// nombra con el [catalogo] y nunca se da por desactivado.
  final bool materialesCargados;

  /// Catálogo del cálculo (con los desactivados): dice si un material existe.
  final Catalogo? catalogo;

  /// Mensaje por clave de parámetro.
  final Map<String, String> errores;
  final UnidadMedida unidad;

  /// Llaves para llevar el foco a un campo (por clave).
  final Map<String, GlobalKey> llaves;

  @override
  State<FormularioGenerado> createState() => _FormularioGeneradoState();
}

class _FormularioGeneradoState extends State<FormularioGenerado> {
  bool _abierto = false;

  bool _hayErrorAvanzado(Map<String, Object?> completos) => widget.esquema.any(
    (d) =>
        d.avanzado &&
        esVisible(d, completos) &&
        widget.errores.containsKey(d.clave),
  );

  @override
  Widget build(BuildContext context) {
    final completos = completar(widget.esquema, widget.valores);
    final visibles = [
      for (final d in widget.esquema)
        if (esVisible(d, completos)) d,
    ];
    final normales = visibles.where((d) => !d.avanzado).toList();
    final avanzados = visibles.where((d) => d.avanzado).toList();
    // Con un error adentro no se deja plegado: el usuario lo tiene que ver.
    final abierto = _abierto || _hayErrorAvanzado(completos);
    final p = Paleta.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final d in normales) ...[
          _campo(d),
          const SizedBox(height: Espacio.l),
        ],
        if (avanzados.isNotEmpty) ...[
          Semantics(
            button: true,
            expanded: abierto,
            label: TextosPresupuesto.masOpciones,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _abierto = !abierto),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Espacio.toque),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        TextosPresupuesto.masOpciones,
                        style: Estilo.negrita(context, color: p.acento),
                      ),
                    ),
                    Icon(
                      abierto
                          ? CupertinoIcons.chevron_up
                          : CupertinoIcons.chevron_down,
                      size: 22,
                      color: p.acento,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (abierto) ...[
            const SizedBox(height: Espacio.s),
            for (final d in avanzados) ...[
              _campo(d),
              const SizedBox(height: Espacio.l),
            ],
          ],
        ],
      ],
    );
  }

  Widget _campo(ParametroDef d) {
    final error = widget.errores[d.clave];
    final Widget campo;
    if (d.tipo == TipoParametro.lista) {
      campo = CampoLista(
        definicion: d,
        elementos: elementosDe(widget.valores[d.clave]),
        errores: widget.errores,
        alCambiar: (lista) => widget.alCambiar(d.clave, lista),
        construirCampo: (c, valor, error, alCambiar) =>
            construirCampo(c, valor, error, alCambiar, anidado: true),
      );
    } else {
      campo = construirCampo(
        d,
        widget.valores[d.clave],
        error,
        (v) => widget.alCambiar(d.clave, v),
      );
    }
    return KeyedSubtree(
      key: widget.llaves.putIfAbsent(d.clave, GlobalKey.new),
      child: campo,
    );
  }

  /// El campo de un parámetro según su tipo. Con [anidado] es un campo de
  /// un elemento de lista: un texto vacío se entrega vacío (y no `null`) para
  /// que no se cuele el defecto sin que se vea en pantalla.
  Widget construirCampo(
    ParametroDef d,
    Object? valor,
    String? error,
    ValueChanged<Object?> alCambiar, {
    bool anidado = false,
  }) {
    final ayuda = d.ayuda.isEmpty ? null : d.ayuda;
    switch (d.tipo) {
      case TipoParametro.longitud:
        return CampoMedida(
          etiqueta: d.etiqueta,
          mm: valor is num ? valor.toDouble() : null,
          unidad: unidadDe(d, widget.unidad),
          ayuda: ayuda,
          error: error,
          alCambiar: alCambiar,
        );
      case TipoParametro.entero:
        final v = valor is num ? valor.toInt() : null;
        return CampoEntero(
          etiqueta: d.etiqueta,
          valor: v,
          inicial: (d.defecto as num?)?.toInt() ?? d.min?.toInt() ?? 0,
          minimo: d.min?.toInt(),
          maximo: d.max?.toInt(),
          ayuda: ayuda,
          error: error,
          alCambiar: alCambiar,
        );
      case TipoParametro.opcion:
        return CampoOpciones<String>(
          etiqueta: d.etiqueta,
          valor: valor is String ? valor : null,
          opciones: [
            for (final o in d.opciones)
              OpcionCampo(o, d.etiquetasOpciones[o] ?? o),
          ],
          ayuda: ayuda,
          error: error,
          alCambiar: alCambiar,
        );
      case TipoParametro.booleano:
        return CampoInterruptor(
          etiqueta: d.etiqueta,
          valor: valor == true,
          ayuda: ayuda,
          alCambiar: alCambiar,
        );
      case TipoParametro.texto:
        return CampoTexto(
          etiqueta: d.etiqueta,
          valor: valor is String ? valor : '',
          ayuda: ayuda,
          error: error,
          alCambiar: (t) => alCambiar(anidado || t.isNotEmpty ? t : null),
        );
      case TipoParametro.articulo:
        return CampoMaterial(
          definicion: d,
          clave: valor is String ? valor : null,
          materiales: widget.materiales,
          cargados: widget.materialesCargados,
          catalogo: widget.catalogo,
          error: error,
          alCambiar: alCambiar,
        );
      case TipoParametro.lista:
        // Una lista dentro de otra lista no existe en ninguna plantilla.
        return const SizedBox.shrink();
    }
  }
}

/// Número entero con botones − y + y el valor en medio, dentro del rango.
class CampoEntero extends StatelessWidget {
  const CampoEntero({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.inicial,
    required this.alCambiar,
    this.minimo,
    this.maximo,
    this.ayuda,
    this.error,
  });

  final String etiqueta;

  /// `null` si el campo no tiene valor: se ve «—».
  final int? valor;

  /// De dónde parten los botones cuando no hay valor.
  final int inicial;
  final int? minimo;
  final int? maximo;
  final ValueChanged<int> alCambiar;
  final String? ayuda;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final base = valor ?? inicial;
    final puedeBajar = minimo == null || base > minimo!;
    final puedeSubir = maximo == null || base < maximo!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: Estilo.negrita(context)),
        const SizedBox(height: Espacio.xs),
        Row(
          children: [
            BotonIcono(
              icono: CupertinoIcons.minus_circle,
              etiqueta: TextosPresupuesto.disminuir(etiqueta),
              alTocar: puedeBajar ? () => alCambiar(base - 1) : null,
            ),
            Expanded(
              child: Semantics(
                label: '$etiqueta: ${valor ?? TextosPresupuesto.sinValor}',
                excludeSemantics: true,
                child: Text(
                  valor == null ? TextosPresupuesto.sinValor : '$valor',
                  textAlign: TextAlign.center,
                  style: Estilo.titulo(context),
                ),
              ),
            ),
            BotonIcono(
              icono: CupertinoIcons.plus_circle,
              etiqueta: TextosPresupuesto.aumentar(etiqueta),
              alTocar: puedeSubir ? () => alCambiar(base + 1) : null,
            ),
          ],
        ),
        if (error != null)
          Text(error!, style: Estilo.chica(context, color: p.error))
        else if (ayuda != null)
          Text(ayuda!, style: Estilo.chica(context)),
      ],
    );
  }
}

String _unidadCompra(UnidadCompra u) => switch (u) {
  UnidadCompra.tramo => 'tramo',
  UnidadCompra.kg => 'kg',
  UnidadCompra.m => 'm',
  UnidadCompra.m2 => 'm²',
  UnidadCompra.hoja => 'hoja',
  UnidadCompra.pieza => 'pieza',
  UnidadCompra.litro => 'litro',
};

String _precio(Articulo a) =>
    '${dinero(centavos(a.precio))} por ${_unidadCompra(a.unidadCompra)}';

/// Elegir un material del catálogo activo, filtrado por los tipos y las
/// familias del parámetro. Si no es requerido, ofrece «Sin» y el nombre.
class CampoMaterial extends StatelessWidget {
  const CampoMaterial({
    super.key,
    required this.definicion,
    required this.clave,
    required this.materiales,
    required this.alCambiar,
    this.cargados = true,
    this.catalogo,
    this.error,
  });

  final ParametroDef definicion;
  final String? clave;
  final List<ArticuloGuardado> materiales;

  /// La lista de activos ya llegó; si no, no se concluye nada de ella.
  final bool cargados;

  /// Catálogo del cálculo, con los materiales desactivados.
  final Catalogo? catalogo;
  final ValueChanged<String?> alCambiar;
  final String? error;

  List<ArticuloGuardado> get _opciones => [
    for (final m in materiales)
      if (cumpleFiltro(definicion, m.articulo)) m,
  ];

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final d = definicion;
    final elegido = clave == null
        ? null
        : materiales.where((m) => m.articulo.clave == clave).firstOrNull;
    // Del catálogo del cálculo sale el nombre mientras la lista carga y el de
    // un material desactivado; si ahí tampoco está, ya no existe.
    final delCatalogo = clave != null && (catalogo?.contiene(clave!) ?? false)
        ? catalogo!.articulo(clave!)
        : null;
    final desactivado =
        cargados && clave != null && elegido == null && delCatalogo != null;
    final noExiste =
        cargados && clave != null && elegido == null && delCatalogo == null;
    final obligatorio = d.requerido || d.requeridoSi != null;
    final nombre = clave == null
        ? (obligatorio
              ? TextosPresupuesto.sinElegir
              : TextosPresupuesto.sin(d.etiqueta))
        : (elegido?.articulo.nombre ??
              delCatalogo?.nombre ??
              (noExiste
                  ? TextosPresupuesto.materialNoEsta
                  : TextosPresupuesto.materialCargando));
    final nombreVisible = nombre;
    final conPrecio = elegido?.articulo ?? delCatalogo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(d.etiqueta, style: Estilo.negrita(context)),
        const SizedBox(height: Espacio.xs),
        Semantics(
          button: true,
          label: '${d.etiqueta}: $nombreVisible',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final r = await showCupertinoModalPopup<_Eleccion>(
                context: context,
                builder: (c) => _HojaMateriales(
                  titulo: d.etiqueta,
                  opciones: _opciones,
                  actual: clave,
                  puedeQuitar: !obligatorio,
                  textoSin: TextosPresupuesto.sin(d.etiqueta),
                ),
              );
              if (r != null) alCambiar(r.clave);
            },
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.superficie,
                border: Border.all(
                  color: error != null ? p.error : p.borde,
                  width: error != null ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Espacio.toque),
                child: Padding(
                  padding: const EdgeInsets.all(Espacio.m),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(nombreVisible, style: Estilo.base(context)),
                            if (conPrecio != null)
                              Text(
                                _precio(conPrecio),
                                style: Estilo.chica(context),
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        CupertinoIcons.chevron_down,
                        size: 20,
                        color: p.textoSuave,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: Espacio.xs),
          Text(error!, style: Estilo.chica(context, color: p.error)),
        ] else if (desactivado || noExiste) ...[
          const SizedBox(height: Espacio.xs),
          Text(
            desactivado
                ? TextosPresupuesto.materialDesactivado
                : TextosPresupuesto.materialNoEstaAviso,
            style: Estilo.chica(context, color: p.aviso),
          ),
        ] else if (d.ayuda.isNotEmpty) ...[
          const SizedBox(height: Espacio.xs),
          Text(d.ayuda, style: Estilo.chica(context)),
        ],
      ],
    );
  }
}

class _Eleccion {
  const _Eleccion(this.clave);

  final String? clave;
}

class _HojaMateriales extends StatefulWidget {
  const _HojaMateriales({
    required this.titulo,
    required this.opciones,
    required this.actual,
    required this.puedeQuitar,
    required this.textoSin,
  });

  final String titulo;
  final List<ArticuloGuardado> opciones;
  final String? actual;
  final bool puedeQuitar;
  final String textoSin;

  @override
  State<_HojaMateriales> createState() => _HojaMaterialesState();
}

class _HojaMaterialesState extends State<_HojaMateriales> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final alto = MediaQuery.sizeOf(context).height * 0.85;
    final q = _q.trim().toLowerCase();
    final lista = [
      for (final m in widget.opciones)
        if (q.isEmpty || m.articulo.nombre.toLowerCase().contains(q)) m,
    ];
    return Align(
      alignment: Alignment.bottomCenter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.superficie,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: alto),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Espacio.l,
                      Espacio.l,
                      Espacio.s,
                      Espacio.s,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.titulo,
                            style: Estilo.negrita(context),
                          ),
                        ),
                        BotonIcono(
                          icono: CupertinoIcons.xmark_circle,
                          etiqueta: TextosPresupuesto.cerrar,
                          alTocar: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
                    child: Buscador(
                      sugerencia: TextosPresupuesto.buscarMaterial,
                      alCambiar: (t) => setState(() => _q = t),
                    ),
                  ),
                  const SizedBox(height: Espacio.s),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        if (widget.puedeQuitar)
                          _FilaMaterial(
                            titulo: widget.textoSin,
                            elegida: widget.actual == null,
                            alTocar: () =>
                                Navigator.of(context)
                                    .pop(const _Eleccion(null)),
                          ),
                        for (final m in lista)
                          _FilaMaterial(
                            titulo: m.articulo.nombre,
                            subtitulo: _precio(m.articulo),
                            elegida: m.articulo.clave == widget.actual,
                            alTocar: () =>
                                Navigator.of(context)
                                    .pop(_Eleccion(m.articulo.clave)),
                          ),
                        if (lista.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(Espacio.l),
                            child: Text(
                              widget.opciones.isEmpty
                                  ? TextosPresupuesto.sinMateriales
                                  : TextosPresupuesto.sinResultados,
                              style: Estilo.suave(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilaMaterial extends StatelessWidget {
  const _FilaMaterial({
    required this.titulo,
    required this.elegida,
    required this.alTocar,
    this.subtitulo,
  });

  final String titulo;
  final String? subtitulo;
  final bool elegida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Semantics(
      button: true,
      selected: elegida,
      label: subtitulo == null ? titulo : '$titulo, $subtitulo',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Espacio.toque),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Espacio.l,
              vertical: Espacio.m,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: Estilo.base(context)),
                      if (subtitulo != null)
                        Text(subtitulo!, style: Estilo.chica(context)),
                    ],
                  ),
                ),
                if (elegida)
                  Icon(CupertinoIcons.checkmark, size: 22, color: p.acento),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
