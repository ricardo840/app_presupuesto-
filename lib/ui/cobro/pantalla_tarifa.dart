import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/recetas/nombres.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';
import 'nombres_cobro.dart';
import 'proveedores_cobro.dart';
import 'textos_cobro.dart';
import 'unidades_cobro.dart';
import 'vistas_cobro.dart';

/// Editar una tarifa: su valor, su descripción y, si nadie la usa, borrarla.
class PantallaTarifa extends ConsumerStatefulWidget {
  const PantallaTarifa({super.key, required this.id});

  final int? id;

  @override
  ConsumerState<PantallaTarifa> createState() => _PantallaTarifaState();
}

class _PantallaTarifaState extends ConsumerState<PantallaTarifa> {
  // Se conserva la primera lectura: al guardar o borrar, la lista cambia
  // antes de que se cierre la pantalla.
  Tarifa? _tarifa;

  @override
  Widget build(BuildContext context) {
    final tarifas = ref.watch(tarifasVivasProvider);
    final formas = ref.watch(formasVivasProvider);
    final error = tarifas.hasError
        ? tarifas
        : (formas.hasError ? formas : null);
    if (error != null && _tarifa == null) {
      return PantallaInterna(
        titulo: TextosCobro.tarifas,
        hijos: [
          VistaError(
            mensaje: mensajeDeError(error.error!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () {
              ref.invalidate(tarifasVivasProvider);
              ref.invalidate(formasVivasProvider);
            },
          ),
        ],
      );
    }
    if (_tarifa == null) {
      if (!tarifas.hasValue || !formas.hasValue) {
        return const PantallaInterna(
          titulo: TextosCobro.tarifas,
          hijos: [VistaCargando()],
        );
      }
      for (final t in tarifas.requireValue) {
        if (t.id == widget.id) _tarifa = t;
      }
      if (_tarifa == null) {
        return const PantallaNoExiste(
          titulo: TextosCobro.tarifas,
          texto: TextosCobro.tarifaNoExiste,
        );
      }
    }
    return _EditorTarifa(tarifa: _tarifa!, formas: formas.value ?? const []);
  }
}

class _EditorTarifa extends ConsumerStatefulWidget {
  const _EditorTarifa({required this.tarifa, required this.formas});

  final Tarifa tarifa;
  final List<RecetaGuardada> formas;

  @override
  ConsumerState<_EditorTarifa> createState() => _EditorTarifaState();
}

class _EditorTarifaState extends ConsumerState<_EditorTarifa> {
  late final UnidadCobro _unidad = unidadCobroDe(
    widget.tarifa.unidad,
    tipo: widget.tarifa.tipo,
  );
  late int? _centavos;
  late double? _numero;
  late bool _sino;
  late String _descripcion = widget.tarifa.descripcion;
  late final Object? _inicial;
  bool _intento = false;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final v = widget.tarifa.valor;
    _centavos = null;
    _numero = null;
    _sino = false;
    switch (_unidad.tipo) {
      case TipoValor.dinero:
        _centavos = centavosDePesos((v as num).toDouble());
        _inicial = _centavos;
      case TipoValor.porcentaje:
        _numero = porcentajeDeFraccion((v as num).toDouble());
        _inicial = _numero;
      case TipoValor.numero:
        _numero = (v as num).toDouble();
        _inicial = _numero;
      case TipoValor.sino:
        _sino = v as bool;
        _inicial = _sino;
    }
  }

  Object? get _actual => switch (_unidad.tipo) {
    TipoValor.dinero => _centavos,
    TipoValor.sino => _sino,
    _ => _numero,
  };

  bool get _hayCambios =>
      _actual != _inicial || _descripcion != widget.tarifa.descripcion;

  List<String> get _usos => formasQueUsan(widget.tarifa.clave, widget.formas);

  Future<void> _guardar(VoidCallback salir) async {
    final valor = switch (_unidad.tipo) {
      TipoValor.dinero =>
        _centavos == null ? null : pesosDeCentavos(_centavos!),
      TipoValor.porcentaje =>
        _numero == null ? null : fraccionDePorcentaje(_numero!),
      TipoValor.numero => _numero,
      TipoValor.sino => _sino,
    };
    if (valor == null) {
      setState(() => _intento = true);
      return;
    }
    setState(() => _guardando = true);
    try {
      await ref
          .read(tarifasProvider)
          .editar(widget.tarifa.id, valor: valor, descripcion: _descripcion);
      salir();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      await avisar(context, mensajeDeError(e));
    }
  }

  Future<void> _borrar(VoidCallback salir) async {
    final t = widget.tarifa;
    final usos = _usos;
    if (usos.isNotEmpty) {
      await avisar(context, TextosCobro.noSePuedeBorrarTarifa(t.nombre, usos));
      return;
    }
    final seguro = await confirmar(
      context,
      TextosCobro.borrarTarifa,
      TextosCobro.confirmarBorrarTarifa(t.nombre),
      Textos.borrar,
      destructiva: true,
    );
    if (!seguro || !mounted) return;
    try {
      await ref.read(tarifasProvider).borrar(t.id);
      salir();
    } on Object catch (e) {
      if (!mounted) return;
      final formas = formasDeUnEnUso(e, widget.formas);
      await avisar(
        context,
        formas.isEmpty
            ? mensajeDeError(e)
            : TextosCobro.noSePuedeBorrarTarifa(t.nombre, formas),
      );
    }
  }

  Widget _campoValor() {
    final falta = _intento && _actual == null ? TextosCobro.faltaValor : null;
    switch (_unidad.tipo) {
      case TipoValor.dinero:
        return CampoDinero(
          key: const Key('campo_valor'),
          etiqueta: _unidad.sufijo.isEmpty
              ? TextosCobro.valor
              : TextosCobro.valorCon(_unidad.sufijo),
          centavos: _centavos,
          error: falta,
          alCambiar: (v) => setState(() => _centavos = v),
        );
      case TipoValor.porcentaje || TipoValor.numero:
        return CampoNumero(
          key: const Key('campo_valor'),
          etiqueta: TextosCobro.valor,
          valor: _numero,
          unidad: _unidad.sufijo.isEmpty ? null : _unidad.sufijo,
          error: falta,
          alCambiar: (v) => setState(() => _numero = v),
        );
      case TipoValor.sino:
        return CampoOpciones<bool>(
          key: const Key('campo_valor'),
          etiqueta: TextosCobro.valor,
          opciones: const [
            OpcionCampo(true, TextosCobro.activada),
            OpcionCampo(false, TextosCobro.desactivada),
          ],
          valor: _sino,
          alCambiar: (v) => setState(() => _sino = v),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tarifa;
    final usos = _usos;
    return SalidaProtegida(
      hayCambios: _hayCambios,
      construir: (context, salir) => PantallaInterna(
        titulo: t.nombre,
        pie: BotonPrincipal(
          texto: Textos.guardar,
          ocupado: _guardando,
          alTocar: () => _guardar(salir),
        ),
        hijos: [
          if (t.esEjemplo)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EtiquetaEjemplo(),
                const SizedBox(width: Espacio.m),
                Expanded(
                  child: Text(
                    TextosCobro.esEjemplo,
                    style: Estilo.chica(context),
                  ),
                ),
              ],
            ),
          _campoValor(),
          CampoTexto(
            key: const Key('campo_descripcion'),
            etiqueta: TextosCobro.descripcion,
            valor: _descripcion,
            alCambiar: (v) => setState(() => _descripcion = v),
          ),
          if (usos.isEmpty)
            Text(TextosCobro.sinUso, style: Estilo.suave(context))
          else
            Seccion(
              titulo: TextosCobro.usadaPor,
              filas: [for (final u in usos) FilaLista(titulo: u)],
            ),
          BotonSecundario(
            texto: TextosCobro.borrarTarifa,
            alTocar: () => _borrar(salir),
          ),
        ],
      ),
    );
  }
}

/// Agregar una tarifa. La clave interna sale del nombre y no se muestra.
class PantallaTarifaNueva extends ConsumerStatefulWidget {
  const PantallaTarifaNueva({super.key});

  @override
  ConsumerState<PantallaTarifaNueva> createState() =>
      _PantallaTarifaNuevaState();
}

class _PantallaTarifaNuevaState extends ConsumerState<PantallaTarifaNueva> {
  String _nombre = '';
  TipoValor _tipo = TipoValor.dinero;
  String _unidadLibre = '';
  int? _centavos;
  double? _numero;
  bool _sino = false;
  String _descripcion = '';
  bool _intento = false;
  bool _guardando = false;
  String? _errorDelRepositorio;

  bool get _hayCambios =>
      _nombre.isNotEmpty ||
      _descripcion.isNotEmpty ||
      _unidadLibre.isNotEmpty ||
      _centavos != null ||
      _numero != null ||
      _sino ||
      _tipo != TipoValor.dinero;

  Set<String> get _ocupadas => clavesOcupadas(
    tarifas: ref.watch(tarifasVivasProvider).value ?? const [],
    campos: ref.watch(camposVivosProvider).value ?? const [],
    formas: ref.watch(formasVivasProvider).value ?? const [],
  );

  void _elegirTipo(TipoValor t) => setState(() {
    _tipo = t;
    _centavos = null;
    _numero = null;
    _intento = false;
  });

  Object? get _valor => switch (_tipo) {
    TipoValor.dinero => _centavos == null ? null : pesosDeCentavos(_centavos!),
    TipoValor.porcentaje =>
      _numero == null ? null : fraccionDePorcentaje(_numero!),
    TipoValor.numero => _numero,
    TipoValor.sino => _sino,
  };

  Future<void> _guardar(VoidCallback salir) async {
    final ocupadas = _ocupadas;
    final valor = _valor;
    if (revisarNombre(_nombre, ocupadas) != null || valor == null) {
      setState(() => _intento = true);
      return;
    }
    setState(() => _guardando = true);
    final nombre = _nombre.trim();
    try {
      await ref
          .read(tarifasProvider)
          .crear(
            clave: clavePara(nombre, ocupadas),
            nombre: nombre,
            tipo: _tipo == TipoValor.sino
                ? TipoTarifa.booleano
                : TipoTarifa.numero,
            valor: valor,
            unidad: unidadGuardadaDe(_tipo, unidadLibre: _unidadLibre),
            descripcion: _descripcion.trim(),
          );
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

  String? get _errorNombre {
    if (_errorDelRepositorio != null) return _errorDelRepositorio;
    if (_nombre.isEmpty && !_intento) return null;
    final p = revisarNombre(_nombre, _ocupadas);
    return p == null ? null : TextosCobro.problemaDeNombre(p);
  }

  Widget _campoValor() {
    final falta = _intento && _valor == null ? TextosCobro.faltaValor : null;
    switch (_tipo) {
      case TipoValor.dinero:
        return CampoDinero(
          key: const Key('campo_valor'),
          etiqueta: TextosCobro.valor,
          centavos: _centavos,
          error: falta,
          alCambiar: (v) => setState(() => _centavos = v),
        );
      case TipoValor.porcentaje || TipoValor.numero:
        final u = _tipo == TipoValor.porcentaje ? '%' : _unidadLibre.trim();
        return CampoNumero(
          key: const Key('campo_valor'),
          etiqueta: TextosCobro.valor,
          valor: _numero,
          unidad: u.isEmpty ? null : u,
          error: falta,
          alCambiar: (v) => setState(() => _numero = v),
        );
      case TipoValor.sino:
        return CampoOpciones<bool>(
          key: const Key('campo_valor'),
          etiqueta: TextosCobro.valor,
          opciones: const [
            OpcionCampo(true, TextosCobro.activada),
            OpcionCampo(false, TextosCobro.desactivada),
          ],
          valor: _sino,
          alCambiar: (v) => setState(() => _sino = v),
        );
    }
  }

  @override
  Widget build(BuildContext context) => SalidaProtegida(
    hayCambios: _hayCambios,
    construir: (context, salir) => PantallaInterna(
      titulo: TextosCobro.tarifaNueva,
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
        CampoOpciones<TipoValor>(
          key: const Key('campo_tipo'),
          etiqueta: TextosCobro.queTipoDeValor,
          opciones: const [
            OpcionCampo(TipoValor.dinero, TextosCobro.tipoDinero),
            OpcionCampo(TipoValor.porcentaje, TextosCobro.tipoPorcentaje),
            OpcionCampo(TipoValor.numero, TextosCobro.tipoNumero),
            OpcionCampo(TipoValor.sino, TextosCobro.tipoSiONo),
          ],
          valor: _tipo,
          alCambiar: _elegirTipo,
        ),
        if (_tipo == TipoValor.numero)
          CampoTexto(
            key: const Key('campo_unidad'),
            etiqueta: TextosCobro.unidadLibre,
            valor: _unidadLibre,
            alCambiar: (v) => setState(() => _unidadLibre = v),
          ),
        _campoValor(),
        CampoTexto(
          key: const Key('campo_descripcion'),
          etiqueta: TextosCobro.descripcionOpcional,
          valor: _descripcion,
          alCambiar: (v) => setState(() => _descripcion = v),
        ),
      ],
    ),
  );
}
