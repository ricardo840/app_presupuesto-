/// Piezas comunes de las pantallas de ajustes: guardado diferido, marco que
/// resuelve cargando y error, y los indicadores de "Guardado".
library;

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';
import 'textos_ajustes.dart';

/// Qué pasó con el último guardado.
class EstadoGuardado {
  const EstadoGuardado({this.guardado = false, this.error});

  final bool guardado;
  final String? error;
}

/// Junta lo que se escribe y lo guarda 500 ms después de la última tecla.
/// Cada tema (clave) guarda solo lo último; `vaciar` y `cerrar` escriben ya.
class Guardador {
  Guardador({this.retraso = const Duration(milliseconds: 500)});

  final Duration retraso;
  final ValueNotifier<EstadoGuardado> estado = ValueNotifier(
    const EstadoGuardado(),
  );
  final Map<String, Future<void> Function()> _pendientes = {};
  Timer? _reloj;
  bool _cerrado = false;

  void programar(String tema, Future<void> Function() guardar) {
    _pendientes[tema] = guardar;
    _reloj?.cancel();
    _reloj = Timer(retraso, () => unawaited(vaciar()));
  }

  /// Escribe ya lo pendiente, en orden.
  Future<void> vaciar() async {
    _reloj?.cancel();
    final lista = _pendientes.values.toList();
    _pendientes.clear();
    for (final g in lista) {
      await _ejecutar(g);
    }
  }

  /// Guarda sin esperar (un botón, una elección); antes escribe lo pendiente.
  Future<void> ahora(Future<void> Function() guardar) async {
    await vaciar();
    await _ejecutar(guardar);
  }

  Future<void> _ejecutar(Future<void> Function() guardar) async {
    try {
      await guardar();
      if (!_cerrado) estado.value = const EstadoGuardado(guardado: true);
    } catch (e) {
      if (!_cerrado) estado.value = EstadoGuardado(error: mensajeDeError(e));
    }
  }

  /// Al salir: lo pendiente se escribe sin esperar.
  void cerrar() {
    _reloj?.cancel();
    final lista = _pendientes.values.toList();
    _pendientes.clear();
    for (final g in lista) {
      unawaited(_ejecutar(g));
    }
    _cerrado = true;
  }
}

/// Da un [Guardador] al estado de una pantalla: guarda al salir y cuando la
/// app pasa al fondo. Se usa con `with WidgetsBindingObserver, GuardadoAlSalir`.
mixin GuardadoAlSalir<W extends StatefulWidget>
    on State<W>, WidgetsBindingObserver {
  final Guardador guardador = Guardador();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(guardador.vaciar());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    guardador.cerrar();
    super.dispose();
  }
}

/// "Guardado", discreto, para la barra de la pantalla.
class IndicadorGuardado extends StatelessWidget {
  const IndicadorGuardado({super.key, required this.guardador});

  final Guardador guardador;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return ValueListenableBuilder<EstadoGuardado>(
      valueListenable: guardador.estado,
      builder: (_, e, _) => e.guardado
          ? Semantics(
              liveRegion: true,
              child: Text(
                TextosAjustes.guardado,
                style: Estilo.chica(context, color: p.ok),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// El error del último guardado, si lo hubo.
class AvisoGuardado extends StatelessWidget {
  const AvisoGuardado({super.key, required this.guardador});

  final Guardador guardador;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<EstadoGuardado>(
    valueListenable: guardador.estado,
    builder: (_, e, _) => e.error == null
        ? const SizedBox.shrink()
        : AvisoLinea(
            esError: true,
            texto: '${TextosAjustes.noSeGuardo}${e.error}',
          ),
  );
}

/// Lee lo guardado y, si ya está, arma la pantalla; antes, cargando o error
/// (con "Reintentar").
class MarcoAjustes<T> extends ConsumerWidget {
  const MarcoAjustes({
    super.key,
    required this.titulo,
    required this.proveedor,
    required this.construir,
  });

  final String titulo;
  final FutureProvider<T> proveedor;
  final Widget Function(BuildContext context, T datos) construir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valor = ref.watch(proveedor);
    if (valor.hasValue) return construir(context, valor.requireValue);
    final p = Paleta.de(context);
    return CupertinoPageScaffold(
      backgroundColor: p.fondo,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: p.superficie,
        border: Border(bottom: BorderSide(color: p.borde)),
        previousPageTitle: Textos.atras,
        middle: Text(titulo, style: Estilo.negrita(context)),
      ),
      child: SafeArea(
        child: VistaDeAsync<T>(
          valor: valor,
          construir: (_, _) => const SizedBox.shrink(),
          alReintentar: () => ref.invalidate(proveedor),
        ),
      ),
    );
  }
}

/// Pantalla interna como `PantallaInterna`, pero con el botón de regreso
/// etiquetado para los lectores de pantalla.
