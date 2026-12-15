import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/recetas/nombres.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';
import 'nombres_cobro.dart';
import 'pantalla_datos.dart';
import 'proveedores_cobro.dart';
import 'textos_cobro.dart';
import 'vistas_cobro.dart';

/// Editar un dato del trabajo que ya existe.
class PantallaDato extends ConsumerStatefulWidget {
  const PantallaDato({super.key, required this.id});

  final int? id;

  @override
  ConsumerState<PantallaDato> createState() => _PantallaDatoState();
}

class _PantallaDatoState extends ConsumerState<PantallaDato> {
  // Se conserva la primera lectura: al guardar o borrar, la lista cambia
  // antes de que se cierre la pantalla.
  CampoTrabajo? _dato;

  @override
  Widget build(BuildContext context) {
    final campos = ref.watch(camposVivosProvider);
    final formas = ref.watch(formasVivasProvider);
    final error = campos.hasError ? campos : (formas.hasError ? formas : null);
    if (error != null && _dato == null) {
      return PantallaInterna(
        titulo: TextosCobro.datosDelTrabajo,
        hijos: [
          VistaError(
            mensaje: mensajeDeError(error.error!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () {
              ref.invalidate(camposVivosProvider);
              ref.invalidate(formasVivasProvider);
            },
          ),
        ],
      );
    }
    if (_dato == null) {
      if (!campos.hasValue || !formas.hasValue) {
        return const PantallaInterna(
          titulo: TextosCobro.datosDelTrabajo,
          hijos: [VistaCargando()],
        );
      }
      for (final c in campos.requireValue) {
        if (c.id == widget.id) _dato = c;
      }
      if (_dato == null) {
        return const PantallaNoExiste(
          titulo: TextosCobro.datosDelTrabajo,
          texto: TextosCobro.datoNoExiste,
        );
      }
    }
    return _FormularioDato(
      existente: _dato,
      formas: formas.value ?? const [],
      campos: campos.value ?? const [],
    );
  }
}

/// Agregar un dato del trabajo. La clave interna sale del nombre.
class PantallaDatoNuevo extends ConsumerWidget {
  const PantallaDatoNuevo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _FormularioDato(
    existente: null,
    formas: ref.watch(formasVivasProvider).value ?? const [],
    campos: ref.watch(camposVivosProvider).value ?? const [],
    tarifas: ref.watch(tarifasVivasProvider).value ?? const [],
  );
}

class _FormularioDato extends ConsumerStatefulWidget {
  const _FormularioDato({
    required this.existente,
    required this.formas,
    required this.campos,
    this.tarifas = const [],
  });

  final CampoTrabajo? existente;
  final List<RecetaGuardada> formas;
  final List<CampoTrabajo> campos;
  final List<Tarifa> tarifas;

  @override
  ConsumerState<_FormularioDato> createState() => _FormularioDatoState();
}

class _FormularioDatoState extends ConsumerState<_FormularioDato> {
  late String _nombre;
  late TipoCampo _tipo;
  double? _numero = 0;
  bool _sino = false;
  List<String> _opciones = ['', ''];
  String? _defectoOpcion;
  bool _intento = false;
  bool _guardando = false;
  String? _errorDelRepositorio;
  late final String _firmaInicial;

  bool get _esNuevo => widget.existente == null;

  @override
  void initState() {
    super.initState();
    final c = widget.existente;
    _nombre = c?.nombre ?? '';
    _tipo = c?.tipo ?? TipoCampo.numero;
    if (c != null) {
      final v = c.valorInicial;
      switch (c.tipo) {
        case TipoCampo.numero:
          _numero = (v as num).toDouble();
        case TipoCampo.booleano:
          _sino = v as bool;
        case TipoCampo.opcion:
          _opciones = [...c.opciones];
          _defectoOpcion = v as String;
      }
    }
    _firmaInicial = _firma;
  }

  String get _firma =>
      '$_nombre|$_tipo|$_numero|$_sino|${_opciones.join('\u0001')}|'
      '$_defectoOpcion';

  bool get _hayCambios => _firma != _firmaInicial;

  List<String> get _opcionesLimpias => [for (final o in _opciones) o.trim()];

  /// Las opciones sin vacías ni repetidas, para elegir cuál empieza.
  List<String> get _opcionesParaElegir {
    final vistas = <String>{};
    return [
      for (final o in _opcionesLimpias)
        if (o.isNotEmpty && vistas.add(o.toLowerCase())) o,
    ];
  }

  String? get _defectoEfectivo {
    final l = _opcionesParaElegir;
    if (l.isEmpty) return null;
    return l.contains(_defectoOpcion?.trim())
        ? _defectoOpcion!.trim()
        : l.first;
  }

  Set<String> get _ocupadas => clavesOcupadas(
    tarifas: widget.tarifas,
    campos: widget.campos,
    formas: widget.formas,
  );

  ProblemaNombre? get _problemaNombre => _esNuevo
      ? revisarNombre(_nombre, _ocupadas)
      : (_nombre.trim().isEmpty ? ProblemaNombre.vacio : null);

  String? get _errorNombre {
    if (_errorDelRepositorio != null) return _errorDelRepositorio;
    if (_nombre.isEmpty && !_intento) return null;
    final p = _problemaNombre;
    return p == null ? null : TextosCobro.problemaDeNombre(p);
  }

  ProblemaOpciones? get _problemaOpciones =>
      _tipo == TipoCampo.opcion ? revisarOpciones(_opciones) : null;

  String? get _errorOpciones {
    final p = _problemaOpciones;
    if (p == null) return null;
    if (_intento || p == ProblemaOpciones.repetida) {
      return TextosCobro.problemaDeOpciones(p);
    }
    return null;
  }

  Object? get _defecto => switch (_tipo) {
    TipoCampo.numero => _numero,
    TipoCampo.booleano => _sino,
    TipoCampo.opcion => _defectoEfectivo,
  };

  Future<void> _guardar(VoidCallback salir) async {
    if (_problemaNombre != null ||
        _problemaOpciones != null ||
        _defecto == null) {
      setState(() => _intento = true);
      return;
    }
    setState(() => _guardando = true);
    final nombre = _nombre.trim();
    final lista = _opcionesLimpias;
    try {
      final repo = ref.read(camposProvider);
      final c = widget.existente;
      if (c == null) {
        await repo.crear(
          clave: clavePara(nombre, _ocupadas),
          nombre: nombre,
          tipo: _tipo,
          opciones: _tipo == TipoCampo.opcion ? lista : const [],
          defecto: _defecto,
        );
      } else {
        await repo.editar(
          c.id,
          nombre: nombre,
          opciones: _tipo == TipoCampo.opcion ? lista : null,
          defecto: _defecto,
        );
      }
      salir();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        if (esErrorDeNombre(e)) _errorDelRepositorio = mensajeDeError(e);
      });
      if (!esErrorDeNombre(e)) await avisar(context, mensajeDeError(e));
    }
  }

  Future<void> _borrar(VoidCallback salir) async {
    final c = widget.existente!;
    final usos = formasQueUsan(c.clave, widget.formas);
    if (usos.isNotEmpty) {
      await avisar(context, TextosCobro.noSePuedeBorrarDato(c.nombre, usos));
      return;
    }
    final seguro = await confirmar(
      context,
      TextosCobro.borrarDato,
      TextosCobro.confirmarBorrarDato(c.nombre),
      Textos.borrar,
      destructiva: true,
    );
    if (!seguro || !mounted) return;
    try {
      await ref.read(camposProvider).borrar(c.id);
      salir();
    } on Object catch (e) {
      if (!mounted) return;
      final formas = formasDeUnEnUso(e, widget.formas);
      await avisar(
        context,
        formas.isEmpty
            ? mensajeDeError(e)
            : TextosCobro.noSePuedeBorrarDato(c.nombre, formas),
      );
    }
  }

  Widget _valorInicial() {
    switch (_tipo) {
      case TipoCampo.numero:
        return CampoNumero(
          key: const Key('campo_valor_inicial'),
          etiqueta: TextosCobro.empiezaEn,
          valor: _numero,
          error: _intento && _numero == null
              ? TextosCobro.faltaValorInicial
              : null,
          alCambiar: (v) => setState(() => _numero = v),
        );
      case TipoCampo.booleano:
        return CampoOpciones<bool>(
          key: const Key('campo_valor_inicial'),
          etiqueta: TextosCobro.empiezaEn,
          opciones: const [
            OpcionCampo(true, TextosCobro.activada),
            OpcionCampo(false, TextosCobro.desactivada),
          ],
          valor: _sino,
          alCambiar: (v) => setState(() => _sino = v),
        );
      case TipoCampo.opcion:
        final l = _opcionesParaElegir;
        if (l.isEmpty) return const SizedBox.shrink();
        return CampoOpciones<String>(
          key: const Key('campo_valor_inicial'),
          etiqueta: TextosCobro.empiezaEn,
          opciones: [for (final o in l) OpcionCampo(o, o)],
          valor: _defectoEfectivo,
          alCambiar: (v) => setState(() => _defectoOpcion = v),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.existente;
    final usos = c == null
        ? const <String>[]
        : formasQueUsan(c.clave, widget.formas);
    return SalidaProtegida(
      hayCambios: _hayCambios,
      construir: (context, salir) => PantallaInterna(
        titulo: c?.nombre ?? TextosCobro.datoNuevo,
        pie: BotonPrincipal(
          texto: Textos.guardar,
          ocupado: _guardando,
          alTocar: () => _guardar(salir),
        ),
        hijos: [
          CampoTexto(
            key: const Key('campo_nombre'),
            etiqueta: TextosCobro.nombre,
            valor: _nombre,
            error: _errorNombre,
            alCambiar: (v) => setState(() {
              _nombre = v;
              _errorDelRepositorio = null;
            }),
          ),
          if (_esNuevo)
            CampoOpciones<TipoCampo>(
              key: const Key('campo_tipo'),
              etiqueta: TextosCobro.tipoDato,
              opciones: const [
                OpcionCampo(TipoCampo.booleano, TextosCobro.datoSiONo),
                OpcionCampo(TipoCampo.numero, TextosCobro.datoNumero),
                OpcionCampo(TipoCampo.opcion, TextosCobro.datoLista),
              ],
              valor: _tipo,
              alCambiar: (v) => setState(() => _tipo = v),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(TextosCobro.tipoDato, style: Estilo.negrita(context)),
                Text(nombreDeTipoDato(_tipo), style: Estilo.base(context)),
                Text(TextosCobro.tipoNoCambia, style: Estilo.chica(context)),
              ],
            ),
          if (_tipo == TipoCampo.opcion)
            _EditorOpciones(
              inicial: _opciones,
              error: _errorOpciones,
              alCambiar: (l) => setState(() => _opciones = l),
            ),
          _valorInicial(),
          _VistaPrevia(
            nombre: _nombre.trim(),
            tipo: _tipo,
            numero: _numero,
            sino: _sino,
            opciones: _opcionesParaElegir,
            defecto: _defectoEfectivo,
          ),
          if (c != null)
            if (usos.isEmpty)
              Text(TextosCobro.sinUsoDato, style: Estilo.suave(context))
            else
              Seccion(
                titulo: TextosCobro.usadoPor,
                filas: [for (final u in usos) FilaLista(titulo: u)],
              ),
          if (c != null)
            BotonSecundario(
              texto: TextosCobro.borrarDato,
              alTocar: () => _borrar(salir),
            ),
        ],
      ),
    );
  }
}

class _Op {
  _Op(this.id, this.texto);

  final int id;
  String texto;
}

/// Lista de opciones: cada una se escribe, se quita, y se pueden agregar más.
class _EditorOpciones extends StatefulWidget {
  const _EditorOpciones({
    required this.inicial,
    required this.alCambiar,
    this.error,
  });

  final List<String> inicial;
  final ValueChanged<List<String>> alCambiar;
  final String? error;

  @override
  State<_EditorOpciones> createState() => _EditorOpcionesState();
}

class _EditorOpcionesState extends State<_EditorOpciones> {
  int _siguiente = 0;
  late final List<_Op> _items = [
    for (final t in widget.inicial) _Op(_siguiente++, t),
  ];

  void _emitir() => widget.alCambiar([for (final o in _items) o.texto]);

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(TextosCobro.opciones, style: Estilo.negrita(context)),
        ),
        const SizedBox(height: Espacio.s),
        for (var i = 0; i < _items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: Espacio.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: CampoTexto(
                    key: ValueKey(_items[i].id),
                    etiqueta: TextosCobro.opcion(i + 1),
                    valor: _items[i].texto,
                    alCambiar: (v) {
                      _items[i].texto = v;
                      _emitir();
                    },
                  ),
                ),
                BotonIcono(
                  icono: CupertinoIcons.minus_circle,
                  etiqueta: TextosCobro.quitarOpcion(i + 1),
                  alTocar: () {
                    setState(() => _items.removeAt(i));
                    _emitir();
                  },
                ),
              ],
            ),
          ),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Espacio.s),
            child: Text(
              widget.error!,
              style: Estilo.chica(context, color: p.error),
            ),
          ),
        BotonSecundario(
          texto: TextosCobro.agregarOpcion,
          alTocar: () {
            setState(() => _items.add(_Op(_siguiente++, '')));
            _emitir();
          },
        ),
      ],
    );
  }
}

/// Cómo se verá la pregunta en el formulario del trabajo. Solo se mira.
class _VistaPrevia extends StatelessWidget {
  const _VistaPrevia({
    required this.nombre,
    required this.tipo,
    required this.numero,
    required this.sino,
    required this.opciones,
    required this.defecto,
  });

  final String nombre;
  final TipoCampo tipo;
  final double? numero;
  final bool sino;
  final List<String> opciones;
  final String? defecto;

  @override
  Widget build(BuildContext context) {
    final etiqueta = nombre.isEmpty ? TextosCobro.preguntaSinNombre : nombre;
    final Widget pregunta = switch (tipo) {
      TipoCampo.numero => CampoNumero(
        etiqueta: etiqueta,
        valor: numero,
        alCambiar: (_) {},
      ),
      TipoCampo.booleano => CampoInterruptor(
        etiqueta: etiqueta,
        valor: sino,
        alCambiar: (_) {},
      ),
      TipoCampo.opcion => CampoOpciones<String>(
        etiqueta: etiqueta,
        opciones: [for (final o in opciones) OpcionCampo(o, o)],
        valor: defecto,
        alCambiar: (_) {},
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(TextosCobro.vistaPrevia, style: Estilo.negrita(context)),
        ),
        const SizedBox(height: Espacio.s),
        Tarjeta(
          key: const Key('vista_previa'),
          child: ExcludeSemantics(child: IgnorePointer(child: pregunta)),
        ),
      ],
    );
  }
}
