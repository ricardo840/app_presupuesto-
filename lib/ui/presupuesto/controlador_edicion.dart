/// Controlador del presupuesto en edición (`docs/ARQUITECTURA.md` §4.1):
/// recalcula en memoria con el contexto de cálculo en cada cambio y guarda
/// el borrador solo.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/error_datos.dart';
import '../../datos/estados.dart';
import '../../datos/modelos/proyecto.dart';
import '../../datos/presupuestos.dart';
import '../../datos/repositorios/ajustes.dart';
import '../../datos/repositorios/catalogo.dart';
import '../../datos/repositorios/cobro.dart';
import '../../datos/repositorios/proyectos.dart';
import '../../motor/plantillas/plantilla.dart';
import '../../motor/recetas/presentacion.dart';
import '../../motor/recetas/receta.dart';
import '../formato.dart';
import 'estado_edicion.dart';
import 'logica_formulario.dart';
import 'proveedores_presupuesto.dart';

class ControladorEdicion extends Notifier<EstadoEdicion> {
  ControladorEdicion(this.args);

  final ArgsEdicion args;

  late RepositorioProyectos _proyectos;
  late RepositorioAjustes _ajustes;
  late RepositorioCatalogo _catalogo;
  late RepositorioRecetas _recetas;
  late ServicioPresupuestos _servicio;
  late Duration _retardo;
  late List<Duration> _esperas;
  late Plantilla _plantilla;
  bool _plantillaLista = false;

  /// La de Ajustes al abrir: en ella se escribe el título automático.
  UnidadMedida _unidad = unidadPorDefecto;

  EstadoEdicion _s = EstadoEdicion();
  ContextoCalculo? _contexto;
  bool _iniciado = false;
  bool _cerrado = false;

  /// Lo que no se edita en el formulario y se conserva al guardar.
  Ajustes _ajustesOpcion = const Ajustes();
  var _datosBase = _DatosBase();
  String _nombreOpcion = '';
  bool _nombreSigueTitulo = true;

  Timer? _timer;
  Timer? _reintento;
  int _fallos = 0;
  bool _sucio = false;
  bool _tocado = false;
  Future<void>? _enCurso;
  String? _tituloGuardado;

  @override
  EstadoEdicion build() {
    _proyectos = ref.read(proyectosProvider);
    _ajustes = ref.read(ajustesProvider);
    _catalogo = ref.read(catalogoProvider);
    _recetas = ref.read(recetasProvider);
    _servicio = ref.read(presupuestosProvider);
    _retardo = ref.read(retardoGuardadoProvider);
    _esperas = ref.read(esperasReintentoProvider);

    final sub = _servicio.observarContexto().listen(
      _alContexto,
      onError: (Object e) => _alError(e),
    );
    // Al mandar la app al fondo se guarda lo pendiente.
    final ciclo = AppLifecycleListener(
      onStateChange: (s) {
        if (s != AppLifecycleState.resumed) unawaited(forzarGuardado());
      },
    );
    ref.onDispose(() {
      _cerrado = true;
      _timer?.cancel();
      _reintento?.cancel();
      sub.cancel();
      ciclo.dispose();
      unawaited(_alSalir());
    });
    _s = EstadoEdicion(
      proyectoId: args.proyecto,
      opcionId: args.opcion,
      plantilla: args.plantilla ?? '',
    );
    return _s;
  }

  // ----------------------------------------------------------------- estado

  void _poner(EstadoEdicion nuevo) {
    _s = nuevo;
    if (!_cerrado && ref.mounted) state = nuevo;
  }

  /// La opción se acaba de congelar (se marcó como enviada): el formulario y
  /// el resultado, que comparten este controlador, dejan de editar. Lo
  /// pendiente ya se escribió antes de enviar.
  void pasarASoloLectura() {
    _timer?.cancel();
    _timer = null;
    _sucio = false;
    if (!_s.soloLectura) _poner(_s.copyWith(soloLectura: true));
  }

  void _alError(Object e) {
    if (_s.cargando) _poner(_s.copyWith(cargando: false, errorCarga: e));
  }

  void _alContexto(ContextoCalculo c) {
    final antes = _s.cargando || _plantillaLista == false ? null : _datos();
    _contexto = c;
    if (!_iniciado) {
      _iniciado = true;
      unawaited(_iniciar());
      return;
    }
    if (_s.cargando || _cerrado) return;
    _poner(_s.copyWith(catalogo: c.catalogo));
    if (_s.soloLectura) return;
    // Un campo nuevo del trabajo aparece con su valor inicial.
    final nuevos = {
      for (final e in c.iniciales.entries)
        if (!_s.datosTrabajo.containsKey(e.key)) e.key: e.value,
    };
    if (nuevos.isNotEmpty) {
      _poner(_s.copyWith(datosTrabajo: {..._s.datosTrabajo, ...nuevos}));
    }
    _recalcular();
    // Si precios, tarifas o la forma de cobrar cambiaron el resultado de un
    // trabajo ya guardado, el total guardado quedaría viejo.
    if (_s.opcionId != null && antes != null && antes != _datos()) {
      _marcarSucio();
    }
  }

  // ---------------------------------------------------------------- carga

  Future<void> _iniciar() async {
    try {
      _unidad = unidadMedidaDe(await _ajustes.leer(ClaveAjuste.unidades));
      if (args.opcion != null) {
        await _cargarExistente();
      } else {
        await _cargarNueva();
      }
    } on Object catch (e) {
      _alError(e);
    }
  }

  Future<void> _cargarNueva() async {
    final registro = ref.read(registroPlantillasProvider);
    _plantilla = registro.porId(args.plantilla!);
    _plantillaLista = true;
    final valores = valoresPorDefecto(_plantilla.esquema);

    // Materiales con que empieza: los últimos usados, si siguen activos.
    final guardados = await _ajustes.leer(ClaveAjuste.ultimosMateriales);
    final activos = {
      for (final a in await _catalogo.listar()) a.articulo.clave: a.articulo,
    };
    final porPlantilla = guardados is Map ? guardados[_plantilla.id] : null;
    if (porPlantilla is Map) {
      for (final d in _plantilla.esquema) {
        if (d.tipo != TipoParametro.articulo) continue;
        final clave = porPlantilla[d.clave];
        final a = clave is String ? activos[clave] : null;
        if (a != null && cumpleFiltro(d, a)) valores[d.clave] = clave;
      }
    }

    final asignada = (await _recetas.asignaciones())[_plantilla.id];
    final recetaClave =
        asignada ??
        (await _recetas.listar()).map((r) => r.receta.clave).firstOrNull ??
        '';
    if (_cerrado) return;

    _poner(
      _s.copyWith(
        cargando: false,
        catalogo: _contexto!.catalogo,
        plantilla: _plantilla.id,
        nombrePlantilla: _plantilla.nombre,
        parametros: valores,
        datosTrabajo: {..._contexto!.iniciales},
        recetaClave: recetaClave,
        titulo: tituloAutomatico(_plantilla.nombre, valores, unidad: _unidad),
      ),
    );
    _recalcular();
  }

  Future<void> _cargarExistente() async {
    final o = await _proyectos.opcion(args.opcion!);
    if (o == null) {
      throw ErrorDatos('no_encontrado', detalle: 'opcion ${args.opcion}');
    }
    final p = await _proyectos.porId(o.proyectoId);
    if (p == null) {
      throw ErrorDatos('no_encontrado', detalle: 'proyecto ${o.proyectoId}');
    }
    final registro = ref.read(registroPlantillasProvider);
    _plantilla = registro.porId(o.datos.plantilla);
    _plantillaLista = true;
    final valores = valoresPorDefecto(_plantilla.esquema);
    for (final d in _plantilla.esquema) {
      if (o.datos.parametros.containsKey(d.clave)) {
        valores[d.clave] = normalizarValor(d, o.datos.parametros[d.clave]);
      }
    }
    final iniciales = _contexto!.iniciales;
    final datos = <String, Object?>{
      ...iniciales,
      for (final e in o.datos.datosTrabajo.entries)
        if (iniciales.containsKey(e.key)) e.key: e.value,
    };
    final congelada = o.congelada;
    final cerrado = p.estado?.esFinal ?? false;
    _ajustesOpcion = o.datos.ajustes;
    _datosBase = _DatosBase(
      presentacion: o.datos.presentacion,
      acabado: o.datos.acabado,
    );
    _nombreOpcion = o.datos.nombre;
    _nombreSigueTitulo = o.datos.nombre == p.titulo;
    _tituloGuardado = p.titulo;
    if (_cerrado) return;
    var nuevo = _s.copyWith(
      cargando: false,
      catalogo: _contexto!.catalogo,
      plantilla: _plantilla.id,
      nombrePlantilla: _plantilla.nombre,
      proyectoId: p.id,
      opcionId: o.id,
      soloLectura: congelada || cerrado,
      parametros: valores,
      datosTrabajo: datos,
      recetaClave: o.datos.recetaClave,
      ajustes: o.datos.ajustes,
      titulo: p.titulo,
      tituloManual: !esTituloAutomatico(p.titulo, _plantilla.nombre, valores),
    );
    if (congelada) {
      final pr = await _servicio.deOpcion(o);
      if (_cerrado) return;
      nuevo = nuevo.copyWith(
        presupuesto: pr,
        problemas: pr.resultado.problemas,
      );
      _poner(nuevo);
      return;
    }
    _poner(nuevo);
    _recalcular();
  }

  // --------------------------------------------------------------- cálculo

  DatosOpcion _datos() {
    final total = _s.totalCentavos;
    return DatosOpcion(
      nombre: _nombreSigueTitulo || _nombreOpcion.isEmpty
          ? _s.titulo.trim()
          : _nombreOpcion,
      plantilla: _s.plantilla,
      parametros: _s.parametros,
      datosTrabajo: {
        for (final e in _s.datosTrabajo.entries)
          if (e.value != null) e.key: e.value,
      },
      ajustes: _ajustesOpcion,
      recetaClave: _s.recetaClave,
      recetaVersion: _contexto?.recetas[_s.recetaClave]?.version ?? 1,
      presentacion: _datosBase.presentacion,
      acabado: _datosBase.acabado,
      totalCentavos: total,
    ).copyWith(sinTotal: total == null);
  }

  void _recalcular() {
    final c = _contexto;
    if (c == null || _s.cargando || _s.soloLectura) return;
    final completos = completar(_plantilla.esquema, _s.parametros);
    // Un campo visible sin valor no se calcula con el defecto: el usuario
    // vería un número que no es el de la pantalla.
    final vacios = <String>{
      for (final d in _plantilla.esquema)
        if (esVisible(d, completos) &&
            d.tipo != TipoParametro.articulo &&
            d.tipo != TipoParametro.lista &&
            d.tipo != TipoParametro.booleano &&
            (d.requerido || d.requeridoSi != null || d.defecto != null) &&
            _s.parametros[d.clave] == null)
          d.clave,
    };
    final datosVacios = <String>{
      for (final e in _s.datosTrabajo.entries)
        if (e.value == null) e.key,
    };
    final titulo = _s.tituloManual
        ? _s.titulo
        : tituloAutomatico(_plantilla.nombre, _s.parametros, unidad: _unidad);
    if (vacios.isNotEmpty || datosVacios.isNotEmpty) {
      _poner(
        _s.copyWith(
          vacios: vacios,
          datosVacios: datosVacios,
          presupuesto: null,
          problemas: const [],
          titulo: titulo,
        ),
      );
      return;
    }
    final p = c.calcular(_datos());
    _poner(
      _s.copyWith(
        vacios: vacios,
        datosVacios: datosVacios,
        presupuesto: p,
        problemas: p.resultado.problemas,
        titulo: titulo,
      ),
    );
  }

  // ---------------------------------------------------------------- cambios

  /// Cambios del usuario: se aplican, se recalcula y se programa el guardado.
  void _aplicar(EstadoEdicion Function(EstadoEdicion) cambio) {
    if (_s.cargando || _s.soloLectura || _cerrado) return;
    _poner(cambio(_s));
    _tocado = true;
    _recalcular();
    _marcarSucio();
  }

  void cambiarParametro(String clave, Object? valor) =>
      _aplicar((s) => s.copyWith(parametros: {...s.parametros, clave: valor}));

  void cambiarDato(String clave, Object? valor) => _aplicar(
    (s) => s.copyWith(datosTrabajo: {...s.datosTrabajo, clave: valor}),
  );

  void cambiarReceta(String clave) =>
      _aplicar((s) => s.copyWith(recetaClave: clave));

  /// Ajustes solo de este presupuesto: recalcula y se guardan solos.
  void cambiarAjustes(Ajustes ajustes) {
    if (_s.cargando || _s.soloLectura || _cerrado) return;
    _ajustesOpcion = ajustes;
    _aplicar((s) => s.copyWith(ajustes: ajustes));
  }

  /// Un título vacío devuelve el automático.
  void cambiarTitulo(String texto) {
    _aplicar((s) {
      if (texto.trim().isEmpty) {
        return s.copyWith(
          tituloManual: false,
          titulo: tituloAutomatico(
            s.nombrePlantilla,
            s.parametros,
            unidad: _unidad,
          ),
        );
      }
      return s.copyWith(tituloManual: true, titulo: texto);
    });
  }

  // --------------------------------------------------------------- guardado

  void _marcarSucio() {
    if (_s.trabajoPerdido) return;
    _sucio = true;
    _poner(_s.copyWith(guardado: EstadoGuardado.pendiente));
    _timer?.cancel();
    _timer = Timer(_retardo, () => unawaited(_drenar()));
  }

  /// Escribe ya lo pendiente (al salir, al pasar al fondo, al ver el
  /// resultado) y espera a que termine.
  Future<void> forzarGuardado() async {
    _timer?.cancel();
    _timer = null;
    if (!_sucio && _enCurso == null) return;
    await _drenar();
  }

  /// Guarda aunque el usuario no haya cambiado nada: se usa al pedir el
  /// resultado de un trabajo nuevo. Devuelve el trabajo y la opción.
  Future<({int proyecto, int opcion})?> asegurarGuardado() async {
    if (_s.soloLectura && _s.opcionId != null && _s.proyectoId != null) {
      return (proyecto: _s.proyectoId!, opcion: _s.opcionId!);
    }
    if (_s.cargando) return null;
    if (_s.opcionId == null) {
      _tocado = true;
      _sucio = true;
    }
    await forzarGuardado();
    final p = _s.proyectoId;
    final o = _s.opcionId;
    return (p == null || o == null) ? null : (proyecto: p, opcion: o);
  }

  Future<void> _drenar() => _enCurso ??= _bucle().whenComplete(() {
    _enCurso = null;
  });

  // Uno a la vez y en orden: un guardado lento no se pisa con uno nuevo; si
  // llegan cambios mientras se escribe, se vuelve a escribir al terminar.
  Future<void> _bucle() async {
    while (_sucio) {
      _sucio = false;
      _poner(_s.copyWith(guardado: EstadoGuardado.guardando));
      try {
        await _escribir();
        _fallos = 0;
        _reintento?.cancel();
        _poner(
          _s.copyWith(
            guardado: _sucio
                ? EstadoGuardado.pendiente
                : EstadoGuardado.guardado,
          ),
        );
      } on ErrorDatos catch (e) {
        _sucio = true;
        if (e.codigo == 'no_encontrado' && _s.opcionId != null) {
          // El trabajo ya no existe: reintentar no sirve de nada.
          _reintento?.cancel();
          _poner(
            _s.copyWith(guardado: EstadoGuardado.error, trabajoPerdido: true),
          );
          return;
        }
        _fallo();
        return;
      } on Object {
        _sucio = true;
        _fallo();
        return;
      }
    }
  }

  // Se reintenta solo, con esperas crecientes, y también con el siguiente
  // cambio.
  void _fallo() {
    _poner(_s.copyWith(guardado: EstadoGuardado.error));
    if (_cerrado) return;
    final espera =
        _esperas[_fallos < _esperas.length ? _fallos : _esperas.length - 1];
    _fallos++;
    _reintento?.cancel();
    _reintento = Timer(espera, () => unawaited(_drenar()));
  }

  /// El trabajo desapareció: crea otro con lo capturado.
  Future<void> guardarComoNuevo() async {
    if (!_s.trabajoPerdido) return;
    _tituloGuardado = null;
    _fallos = 0;
    _poner(
      _s.copyWith(
        proyectoId: null,
        opcionId: null,
        trabajoPerdido: false,
        guardado: EstadoGuardado.pendiente,
      ),
    );
    _sucio = true;
    await forzarGuardado();
  }

  Future<void> _escribir() async {
    final datos = _datos();
    final titulo = _s.titulo.trim();
    if (_s.proyectoId == null) {
      final p = await _proyectos.crear(
        titulo: titulo,
        tipo: TipoRegistro.trabajo,
        opcion: datos,
      );
      _tituloGuardado = titulo;
      _poner(_s.copyWith(proyectoId: p.id));
    }
    if (_s.opcionId == null) {
      final primera = (await _proyectos.opciones(_s.proyectoId!)).first;
      _poner(_s.copyWith(opcionId: primera.id));
      if (primera.datos == datos) return;
    }
    await _proyectos.guardarOpcion(_s.opcionId!, datos);
    if (_tituloGuardado != titulo) {
      await _proyectos.editar(_s.proyectoId!, titulo: titulo);
      _tituloGuardado = titulo;
    }
  }

  /// Al salir: lo pendiente y, con un resultado válido, los materiales usados
  /// para que el siguiente trabajo del mismo tipo empiece con ellos.
  Future<void> _alSalir() async {
    try {
      await forzarGuardado();
      if (!_tocado ||
          _s.soloLectura ||
          _s.trabajoPerdido ||
          _s.totalCentavos == null) {
        return;
      }
      final completos = completar(_plantilla.esquema, _s.parametros);
      final usados = <String, Object?>{
        for (final d in _plantilla.esquema)
          if (d.tipo == TipoParametro.articulo &&
              esVisible(d, completos) &&
              _s.parametros[d.clave] != null)
            d.clave: _s.parametros[d.clave],
      };
      final actual = await _ajustes.leer(ClaveAjuste.ultimosMateriales);
      final todos = <String, Object?>{
        if (actual is Map) ...actual.cast<String, Object?>(),
      };
      final previo = todos[_plantilla.id];
      todos[_plantilla.id] = {
        if (previo is Map) ...previo.cast<String, Object?>(),
        ...usados,
      };
      await _ajustes.guardar(ClaveAjuste.ultimosMateriales, todos);
    } on Object {
      // Salir no debe fallar por esto; el borrador ya quedó escrito.
    }
  }
}

class _DatosBase {
  _DatosBase({
    this.presentacion = ModoPresentacion.categorias,
    this.acabado = 'negro_mate',
  });

  final ModoPresentacion presentacion;
  final String acabado;
}
