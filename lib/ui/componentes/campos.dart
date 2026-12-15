import 'package:cupertino_ui/cupertino_ui.dart';

import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'botones.dart';

/// Encabezado y pie comunes de un campo: etiqueta arriba; ayuda o error
/// debajo.
class _MarcoCampo extends StatelessWidget {
  const _MarcoCampo({
    required this.etiqueta,
    required this.campo,
    this.ayuda,
    this.error,
  });

  final String etiqueta;
  final Widget campo;
  final String? ayuda;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(etiqueta, style: Estilo.negrita(context)),
        const SizedBox(height: Espacio.xs),
        campo,
        if (error != null) ...[
          const SizedBox(height: Espacio.xs),
          Text(error!, style: Estilo.chica(context, color: p.error)),
        ] else if (ayuda != null) ...[
          const SizedBox(height: Espacio.xs),
          Text(ayuda!, style: Estilo.chica(context)),
        ],
      ],
    );
  }
}

/// Campo que lee lo escrito con [leer]. Conserva el texto del usuario aunque
/// esté mal y solo entrega el valor ya convertido (o `null`).
class _CampoLeido<T> extends StatefulWidget {
  const _CampoLeido({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alCambiar,
    required this.leer,
    required this.escribir,
    required this.mensajeInvalido,
    required this.teclado,
    this.unidad,
    this.prefijo,
    this.ayuda,
    this.error,
    this.lineas = 1,
  });

  final String etiqueta;
  final T? valor;
  final ValueChanged<T?> alCambiar;
  final T? Function(String texto) leer;
  final String Function(T valor) escribir;
  final String mensajeInvalido;
  final TextInputType teclado;
  final String? unidad;

  /// Va antes de lo escrito (`$`).
  final String? prefijo;
  final String? ayuda;
  final String? error;

  /// Más de una: el campo crece al escribir y Enter baja de renglón.
  final int lineas;

  @override
  State<_CampoLeido<T>> createState() => _CampoLeidoState<T>();
}

class _CampoLeidoState<T> extends State<_CampoLeido<T>> {
  late final TextEditingController _c = TextEditingController(
    text: widget.valor == null ? '' : widget.escribir(widget.valor as T),
  );
  bool _invalido = false;

  @override
  void didUpdateWidget(_CampoLeido<T> viejo) {
    super.didUpdateWidget(viejo);
    // Un valor nuevo desde fuera reemplaza el texto; el eco de lo que el
    // usuario acaba de escribir no.
    if (widget.valor != viejo.valor && widget.valor != widget.leer(_c.text)) {
      _c.text = widget.valor == null ? '' : widget.escribir(widget.valor as T);
      _invalido = false;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _cambio(String texto) {
    final v = widget.leer(texto);
    final vacio = texto.trim().isEmpty;
    setState(() => _invalido = v == null && !vacio);
    widget.alCambiar(v);
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final error = widget.error ?? (_invalido ? widget.mensajeInvalido : null);
    return _MarcoCampo(
      etiqueta: widget.etiqueta,
      ayuda: widget.ayuda,
      error: error,
      campo: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Espacio.toque),
        child: CupertinoTextField(
          controller: _c,
          keyboardType: widget.lineas > 1
              ? TextInputType.multiline
              : widget.teclado,
          minLines: widget.lineas > 1 ? widget.lineas : null,
          maxLines: widget.lineas > 1 ? null : 1,
          onChanged: _cambio,
          style: Estilo.base(context),
          cursorColor: p.acento,
          padding: const EdgeInsets.symmetric(
            horizontal: Espacio.m,
            vertical: Espacio.m,
          ),
          decoration: BoxDecoration(
            color: p.superficie,
            border: Border.all(
              color: error != null ? p.error : p.borde,
              width: error != null ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          prefix: widget.prefijo == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: Espacio.m),
                  child: Text(widget.prefijo!, style: Estilo.suave(context)),
                ),
          suffix: widget.unidad == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(right: Espacio.m),
                  child: Text(widget.unidad!, style: Estilo.suave(context)),
                ),
        ),
      ),
    );
  }
}

/// Texto libre.
class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alCambiar,
    this.ayuda,
    this.error,
    this.teclado = TextInputType.text,
    this.lineas = 1,
  });

  final String etiqueta;
  final String valor;
  final ValueChanged<String> alCambiar;
  final String? ayuda;
  final String? error;
  final TextInputType teclado;

  /// Renglones visibles; más de uno para notas y direcciones.
  final int lineas;

  @override
  Widget build(BuildContext context) => _CampoLeido<String>(
    etiqueta: etiqueta,
    valor: valor,
    alCambiar: (v) => alCambiar(v ?? ''),
    leer: (t) => t,
    escribir: (v) => v,
    mensajeInvalido: '',
    teclado: teclado,
    ayuda: ayuda,
    error: error,
    lineas: lineas,
  );
}

/// Número decimal (cantidades, porcentajes). Entrega `null` si está vacío o
/// mal escrito.
class CampoNumero extends StatelessWidget {
  const CampoNumero({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alCambiar,
    this.unidad,
    this.ayuda,
    this.error,
  });

  final String etiqueta;
  final double? valor;
  final ValueChanged<double?> alCambiar;
  final String? unidad;
  final String? ayuda;
  final String? error;

  @override
  Widget build(BuildContext context) => _CampoLeido<double>(
    etiqueta: etiqueta,
    valor: valor,
    alCambiar: alCambiar,
    leer: leerNumero,
    escribir: (v) => numero(v, decimales: 4),
    mensajeInvalido: Textos.numeroInvalido,
    teclado: const TextInputType.numberWithOptions(decimal: true),
    unidad: unidad,
    ayuda: ayuda,
    error: error,
  );
}

/// Dinero. Entrega centavos enteros.
class CampoDinero extends StatelessWidget {
  const CampoDinero({
    super.key,
    required this.etiqueta,
    required this.centavos,
    required this.alCambiar,
    this.ayuda,
    this.error,
  });

  final String etiqueta;
  final int? centavos;
  final ValueChanged<int?> alCambiar;
  final String? ayuda;
  final String? error;

  @override
  Widget build(BuildContext context) => _CampoLeido<int>(
    etiqueta: etiqueta,
    valor: centavos,
    alCambiar: alCambiar,
    leer: leerDinero,
    escribir: (v) => dinero(v).replaceFirst('\$', ''),
    mensajeInvalido: Textos.dineroInvalido,
    teclado: const TextInputType.numberWithOptions(decimal: true),
    prefijo: '\$',
    ayuda: ayuda,
    error: error,
  );
}

/// Medida: el usuario escribe en [unidad] y el campo entrega milímetros.
class CampoMedida extends StatelessWidget {
  const CampoMedida({
    super.key,
    required this.etiqueta,
    required this.mm,
    required this.alCambiar,
    this.unidad = UnidadMedida.metros,
    this.ayuda,
    this.error,
    this.alMilimetro = true,
  });

  final String etiqueta;
  final double? mm;
  final ValueChanged<double?> alCambiar;
  final UnidadMedida unidad;
  final String? ayuda;
  final String? error;

  /// Redondea al milímetro lo escrito (medidas de un trabajo).
  final bool alMilimetro;

  @override
  Widget build(BuildContext context) => _CampoLeido<double>(
    // Con otra unidad el texto se vuelve a escribir desde el valor.
    key: ValueKey(unidad),
    etiqueta: etiqueta,
    valor: mm,
    alCambiar: alCambiar,
    leer: (t) => leerMedida(t, unidad, alMilimetro: alMilimetro),
    escribir: (v) => textoMedida(v, unidad),
    mensajeInvalido: unidad == UnidadMedida.pulgadas
        ? Textos.pulgadasInvalidas
        : Textos.medidaInvalida,
    // En pulgadas hacen falta la diagonal y el guion (`47-1/2`): el teclado
    // de fechas los trae junto a los números.
    teclado: unidad == UnidadMedida.pulgadas
        ? TextInputType.datetime
        : const TextInputType.numberWithOptions(decimal: true),
    unidad: unidad.sufijo,
    ayuda: ayuda,
    error: error,
  );
}

/// Número entero con botones − y + y el valor en medio, dentro del rango.
/// Tocar el número abre un teclado para escribirlo: 92 uniones no se
/// capturan a toques.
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

  Future<void> _escribir(BuildContext context) async {
    final v = await showCupertinoDialog<int>(
      context: context,
      builder: (_) => _DialogoEntero(
        etiqueta: etiqueta,
        inicial: valor ?? inicial,
        minimo: minimo,
        maximo: maximo,
      ),
    );
    if (v != null) alCambiar(v);
  }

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
              etiqueta: Textos.disminuir(etiqueta),
              alTocar: puedeBajar ? () => alCambiar(base - 1) : null,
            ),
            Expanded(
              child: Semantics(
                button: true,
                label: '$etiqueta: ${valor ?? Textos.sinValor}',
                hint: Textos.escribirValor(etiqueta),
                excludeSemantics: true,
                child: CupertinoButton(
                  minimumSize: const Size(Espacio.toque, Espacio.toque),
                  padding: EdgeInsets.zero,
                  onPressed: () => _escribir(context),
                  child: Text(
                    valor == null ? Textos.sinValor : '$valor',
                    textAlign: TextAlign.center,
                    style: Estilo.titulo(context),
                  ),
                ),
              ),
            ),
            BotonIcono(
              icono: CupertinoIcons.plus_circle,
              etiqueta: Textos.aumentar(etiqueta),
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

class _DialogoEntero extends StatefulWidget {
  const _DialogoEntero({
    required this.etiqueta,
    required this.inicial,
    this.minimo,
    this.maximo,
  });

  final String etiqueta;
  final int inicial;
  final int? minimo;
  final int? maximo;

  @override
  State<_DialogoEntero> createState() => _DialogoEnteroState();
}

class _DialogoEnteroState extends State<_DialogoEntero> {
  late final TextEditingController _c =
      TextEditingController(text: '${widget.inicial}')
        ..selection = TextSelection(
          baseOffset: 0,
          extentOffset: '${widget.inicial}'.length,
        );

  int? get _valor {
    final v = int.tryParse(_c.text.trim());
    if (v == null) return null;
    if (widget.minimo != null && v < widget.minimo!) return null;
    if (widget.maximo != null && v > widget.maximo!) return null;
    return v;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final v = _valor;
    return CupertinoAlertDialog(
      title: Text(widget.etiqueta),
      content: Column(
        children: [
          const SizedBox(height: Espacio.s),
          CupertinoTextField(
            controller: _c,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: Estilo.titulo(context),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (v != null) Navigator.of(context).pop(v);
            },
          ),
          if (v == null) ...[
            const SizedBox(height: Espacio.xs),
            Text(
              Textos.enteroEntre(widget.minimo, widget.maximo),
              style: Estilo.chica(context, color: p.error),
            ),
          ],
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Textos.cancelar),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: v == null ? null : () => Navigator.of(context).pop(v),
          child: const Text(Textos.listo),
        ),
      ],
    );
  }
}

/// Sí o no. Toda la fila se toca.
class CampoInterruptor extends StatelessWidget {
  const CampoInterruptor({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.alCambiar,
    this.ayuda,
  });

  final String etiqueta;
  final bool valor;
  final ValueChanged<bool> alCambiar;
  final String? ayuda;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Semantics(
      toggled: valor,
      label: etiqueta,
      excludeSemantics: true,
      onTap: () => alCambiar(!valor),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => alCambiar(!valor),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Espacio.toque),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(etiqueta, style: Estilo.base(context)),
                    if (ayuda != null)
                      Text(ayuda!, style: Estilo.chica(context)),
                  ],
                ),
              ),
              const SizedBox(width: Espacio.m),
              IgnorePointer(
                child: CupertinoSwitch(
                  value: valor,
                  activeTrackColor: p.acento,
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OpcionCampo<T> {
  const OpcionCampo(this.valor, this.texto);

  final T valor;
  final String texto;
}

/// Elegir una opción. Pocas opciones quedan a la vista; si son muchas, se
/// elige de una lista en una hoja.
class CampoOpciones<T> extends StatelessWidget {
  const CampoOpciones({
    super.key,
    required this.etiqueta,
    required this.opciones,
    required this.valor,
    required this.alCambiar,
    this.ayuda,
    this.error,
    this.maximoVisibles = 4,
  });

  final String etiqueta;
  final List<OpcionCampo<T>> opciones;
  final T? valor;
  final ValueChanged<T> alCambiar;
  final String? ayuda;
  final String? error;
  final int maximoVisibles;

  OpcionCampo<T>? get _actual {
    for (final o in opciones) {
      if (o.valor == valor) return o;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final Widget campo;
    if (opciones.length <= maximoVisibles) {
      campo = Wrap(
        spacing: Espacio.s,
        runSpacing: Espacio.s,
        children: [
          for (final o in opciones)
            _Opcion(
              texto: o.texto,
              elegida: o.valor == valor,
              alTocar: () => alCambiar(o.valor),
            ),
        ],
      );
    } else {
      campo = Semantics(
        button: true,
        label: '$etiqueta: ${_actual?.texto ?? Textos.sinElegir}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () async {
            final r = await showCupertinoModalPopup<OpcionCampo<T>>(
              context: context,
              builder: (c) => _HojaOpciones<T>(
                titulo: etiqueta,
                opciones: opciones,
                valor: valor,
              ),
            );
            if (r != null) alCambiar(r.valor);
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.superficie,
              border: Border.all(color: error != null ? p.error : p.borde),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Espacio.toque),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Espacio.m,
                  vertical: Espacio.m,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _actual?.texto ?? Textos.sinElegir,
                        style: Estilo.base(context),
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
      );
    }
    return _MarcoCampo(
      etiqueta: etiqueta,
      campo: campo,
      ayuda: ayuda,
      error: error,
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.texto,
    required this.elegida,
    required this.alTocar,
  });

  final String texto;
  final bool elegida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Semantics(
      button: true,
      selected: elegida,
      label: texto,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: alTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: Espacio.toque,
            minWidth: Espacio.toque,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: elegida ? p.acento : p.superficie,
              border: Border.all(color: elegida ? p.acento : p.borde),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Espacio.l,
                vertical: Espacio.m,
              ),
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: Estilo.base(
                  context,
                  color: elegida ? p.textoSobreAcento : p.texto,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HojaOpciones<T> extends StatelessWidget {
  const _HojaOpciones({
    required this.titulo,
    required this.opciones,
    required this.valor,
  });

  final String titulo;
  final List<OpcionCampo<T>> opciones;
  final T? valor;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final alto = MediaQuery.sizeOf(context).height * 0.7;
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(Espacio.l),
                  child: Text(titulo, style: Estilo.negrita(context)),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final o in opciones)
                        _FilaOpcion(
                          texto: o.texto,
                          elegida: o.valor == valor,
                          alTocar: () => Navigator.of(context).pop(o),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilaOpcion extends StatelessWidget {
  const _FilaOpcion({
    required this.texto,
    required this.elegida,
    required this.alTocar,
  });

  final String texto;
  final bool elegida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Semantics(
      button: true,
      selected: elegida,
      label: texto,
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
                Expanded(child: Text(texto, style: Estilo.base(context))),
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

/// Caja de búsqueda con lupa y botón de borrar de 48 px. Si no recibe
/// [controlador], usa uno propio.
class Buscador extends StatefulWidget {
  const Buscador({
    super.key,
    required this.alCambiar,
    this.controlador,
    this.sugerencia = Textos.buscar,
  });

  final ValueChanged<String> alCambiar;
  final TextEditingController? controlador;
  final String sugerencia;

  @override
  State<Buscador> createState() => _BuscadorState();
}

class _BuscadorState extends State<Buscador> {
  TextEditingController? _propio;

  TextEditingController get _c =>
      widget.controlador ?? (_propio ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _c.addListener(_cambio);
  }

  @override
  void didUpdateWidget(Buscador viejo) {
    super.didUpdateWidget(viejo);
    if (viejo.controlador != widget.controlador) {
      (viejo.controlador ?? _propio)?.removeListener(_cambio);
      _c.addListener(_cambio);
    }
  }

  @override
  void dispose() {
    _c.removeListener(_cambio);
    _propio?.dispose();
    super.dispose();
  }

  void _cambio() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Espacio.toque),
      child: CupertinoTextField(
        controller: _c,
        onChanged: widget.alCambiar,
        placeholder: widget.sugerencia,
        placeholderStyle: Estilo.suave(context),
        style: Estilo.base(context),
        cursorColor: p.acento,
        padding: const EdgeInsets.all(Espacio.m),
        prefix: Padding(
          padding: const EdgeInsets.only(left: Espacio.m),
          child: Icon(CupertinoIcons.search, color: p.textoSuave),
        ),
        suffix: _c.text.isEmpty
            ? null
            : BotonIcono(
                icono: CupertinoIcons.clear_circled_solid,
                etiqueta: Textos.limpiarBusqueda,
                alTocar: () {
                  _c.clear();
                  widget.alCambiar('');
                },
              ),
        decoration: BoxDecoration(
          color: p.superficie,
          border: Border.all(color: p.borde),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
