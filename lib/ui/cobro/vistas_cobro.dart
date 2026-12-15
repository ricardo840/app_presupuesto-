/// Piezas compartidas por las pantallas de cobro.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../datos/error_datos.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/error_motor.dart';
import '../componentes/componentes.dart';
import '../textos.dart';
import 'textos_cobro.dart';

/// Lo que va en la lista de una pantalla según el estado de [valor]:
/// cargando, error con "Reintentar", vacío o los [datos].
List<Widget> hijosSegun<T>(
  AsyncValue<T> valor, {
  required VoidCallback reintentar,
  required bool Function(T) estaVacio,
  required Widget vacio,
  required List<Widget> Function(T) datos,
}) {
  if (valor.hasValue) {
    final v = valor.requireValue;
    return estaVacio(v) ? [vacio] : datos(v);
  }
  if (valor.hasError) {
    return [
      VistaError(
        mensaje: mensajeDeError(valor.error!),
        etiquetaAccion: Textos.reintentar,
        alAccion: reintentar,
      ),
    ];
  }
  return const [VistaCargando()];
}

/// Pregunta antes de salir si hay cambios sin guardar. [construir] recibe
/// `salir`, que cierra la pantalla sin preguntar (para después de guardar).
class SalidaProtegida extends StatefulWidget {
  const SalidaProtegida({
    super.key,
    required this.hayCambios,
    required this.construir,
  });

  final bool hayCambios;
  final Widget Function(BuildContext context, VoidCallback salir) construir;

  @override
  State<SalidaProtegida> createState() => _SalidaProtegidaState();
}

class _SalidaProtegidaState extends State<SalidaProtegida> {
  bool _libre = false;

  void _salir() {
    setState(() => _libre = true);
    // La pantalla ya no protege la salida cuando se vuelve a dibujar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _libre || !widget.hayCambios,
    onPopInvokedWithResult: (salio, _) async {
      if (salio) return;
      final salir = await confirmar(
        context,
        TextosCobro.cambiosSinGuardar,
        TextosCobro.cambiosSinGuardarMensaje,
        TextosCobro.salirSinGuardar,
        destructiva: true,
      );
      if (salir && mounted) _salir();
    },
    child: widget.construir(context, _salir),
  );
}

/// Pantalla interna con un mensaje de que lo buscado ya no existe.
class PantallaNoExiste extends StatelessWidget {
  const PantallaNoExiste({
    super.key,
    required this.titulo,
    required this.texto,
  });

  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) => PantallaInterna(
    titulo: titulo,
    hijos: [
      VistaError(
        mensaje: texto,
        etiquetaAccion: Textos.atras,
        alAccion: () => context.pop(),
      ),
    ],
  );
}

/// Los campos del formulario que se pueden marcar con un error de nombre.
bool esErrorDeNombre(Object error) => switch (error) {
  ErrorMotor(:final codigo) =>
    codigo == 'nombre_duplicado' ||
        codigo == 'nombre_reservado' ||
        codigo == 'clave_invalida',
  _ => false,
};

/// Nombres de las formas de cobrar que cita un error `en_uso` (por clave en
/// el detalle).
List<String> formasDeUnEnUso(Object error, List<RecetaGuardada> formas) {
  if (error is! ErrorDatos || error.codigo != 'en_uso') return const [];
  final claves = (error.detalle ?? '').split(',');
  return [
    for (final f in formas)
      if (claves.contains(f.receta.clave)) f.receta.nombre,
  ]..sort();
}
