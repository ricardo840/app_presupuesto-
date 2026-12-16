/// Pestaña "3D" del resultado: el visor de three.js dentro de un WebView,
/// servido por el servidor local de la app (D-046). El widget solo muestra la
/// escena que arma `construirEscena`; no mide ni calcula.
library;

import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart' show EagerGestureRecognizer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../app/proveedores.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/medicion/modelo.dart';
import '../../visual/escena/acabados.dart';
import '../../visual/escena/escena.dart';
import '../../visual/escena/mensajes_visor.dart';
import '../../visual/error_visual.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';
import 'textos_presupuesto.dart';

/// Alto del visor en la pestaña del resultado.
const double altoVisor3d = 380;

/// Gris muy claro, como el de un estudio de fotos.
const Color fondoVisor3d = Color(0xFFE6E9ED);

/// La pestaña 3D del trabajo: el visor, o el mensaje si el modelo no se pudo
/// armar como escena.
Widget vista3dDelTrabajo({
  required ModeloPiezas modelo,
  required Catalogo catalogo,
}) {
  try {
    return Vista3D(
      escena: construirEscena(modelo, catalogo, acabadoPorDefecto),
    );
  } on ErrorVisual catch (e) {
    return VistaError(mensaje: mensajeDeError(e));
  }
}

class Vista3D extends ConsumerStatefulWidget {
  const Vista3D({super.key, required this.escena});

  final Escena escena;

  @override
  ConsumerState<Vista3D> createState() => _EstadoVista3D();
}

enum _Carga { cargando, lista, error }

class _EstadoVista3D extends ConsumerState<Vista3D> {
  WebViewController? _controlador;
  Uri? _inicio;
  _Carga _carga = _Carga.cargando;
  String? _mensajeError;

  @override
  void didUpdateWidget(Vista3D anterior) {
    super.didUpdateWidget(anterior);
    // La escena se arma de nuevo en cada reconstrucción; solo se recarga si
    // de verdad cambió (así la cámara no vuelve al inicio).
    if (_carga == _Carga.lista &&
        jsonEncode(anterior.escena.toJson()) !=
            jsonEncode(widget.escena.toJson())) {
      _cargarEscena();
    }
  }

  void _cargarEscena() {
    _controlador?.runJavaScript(llamadaCargarEscena(widget.escena));
  }

  void _alRecibir(String texto) {
    if (!mounted) return;
    switch (leerMensajeVisor(texto)) {
      case MensajeListo():
        _cargarEscena();
      case MensajeEscenaCargada():
        setState(() => _carga = _Carga.lista);
      case MensajeError(:final mensaje):
        setState(() {
          _carga = _Carga.error;
          _mensajeError = mensaje;
        });
      case MensajeCaptura() || null:
        break;
    }
  }

  WebViewController _crear(Uri inicio) {
    return WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..addJavaScriptChannel(
        'Visor',
        onMessageReceived: (m) => _alRecibir(m.message),
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (e) {
            if (!mounted) return;
            setState(() {
              _carga = _Carga.error;
              _mensajeError = e.description;
            });
          },
        ),
      )
      ..loadRequest(inicio);
  }

  void _vista(VistaVisor v) =>
      _controlador?.runJavaScript(llamadaFijarVista(v));

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(visor3dDisponibleProvider)) {
      return const Padding(
        padding: EdgeInsets.all(Espacio.xl),
        child: Center(
          child: AvisoLinea(texto: TextosPresupuesto.vista3dNoDisponible),
        ),
      );
    }
    final servidor = ref.watch(servidorVisorProvider);
    return servidor.when(
      loading: () => const VistaCargando(),
      error: (e, _) =>
          const VistaError(mensaje: TextosPresupuesto.vista3dError),
      data: (s) {
        if (_controlador == null || _inicio != s.inicio) {
          _inicio = s.inicio;
          _controlador = _crear(s.inicio);
        }
        return _cuerpo(context);
      },
    );
  }

  Widget _cuerpo(BuildContext context) {
    final p = Paleta.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: altoVisor3d,
          child: Semantics(
            label: TextosPresupuesto.vista3dDescripcion,
            image: true,
            child: DecoratedBox(
              // Fondo claro de estudio en los dos temas: el negro, el acabado
              // más común, casi no se veía sobre el gris oscuro.
              decoration: BoxDecoration(
                color: fondoVisor3d,
                borderRadius: BorderRadius.circular(Espacio.m),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Espacio.m),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    WebViewWidget(
                      controller: _controlador!,
                      gestureRecognizers: {
                        Factory<EagerGestureRecognizer>(
                          EagerGestureRecognizer.new,
                        ),
                      },
                    ),
                    if (_carga == _Carga.cargando)
                      ColoredBox(
                        color: p.superficie,
                        child: const VistaCargando(),
                      ),
                    if (_carga == _Carga.error)
                      ColoredBox(
                        color: p.superficie,
                        child: VistaError(
                          mensaje: TextosPresupuesto.vista3dError,
                          codigo: _mensajeError,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Espacio.m),
        Row(
          children: [
            Expanded(
              child: BotonSecundario(
                texto: TextosPresupuesto.vista3dFrente,
                alTocar: _carga == _Carga.lista
                    ? () => _vista(VistaVisor.frente)
                    : null,
              ),
            ),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: BotonSecundario(
                texto: TextosPresupuesto.vista3dTresCuartos,
                alTocar: _carga == _Carga.lista
                    ? () => _vista(VistaVisor.tresCuartos)
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
