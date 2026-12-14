/// Arranque: termina lo que quedó a medias, carga las semillas y solo
/// entonces muestra la app.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datos/error_datos.dart';
import '../motor/error_motor.dart';
import '../ui/componentes/componentes.dart';
import '../ui/estilo.dart';
import '../ui/textos.dart';
import 'proveedores.dart';

final arranqueProvider = FutureProvider<void>((ref) async {
  final respaldo = await ref.watch(respaldoProvider.future);
  await respaldo.recuperar();
  if (!ref.mounted) return;
  await ref.read(cargadorSemillasProvider).cargarSiHaceFalta();
});

/// Muestra [hijo] cuando el arranque terminó; antes, la carga o el error.
class PuertaDeArranque extends ConsumerWidget {
  const PuertaDeArranque({super.key, required this.hijo});

  final Widget hijo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arranque = ref.watch(arranqueProvider);
    if (arranque.hasError && !arranque.isLoading) {
      return _Fondo(
        child: VistaError(
          mensaje:
              '${Textos.arranqueFallo}\n${mensajeDeError(arranque.error!)}',
          codigo: _codigo(arranque.error!),
          etiquetaAccion: Textos.reintentar,
          alAccion: () {
            ref.invalidate(respaldoProvider);
            ref.invalidate(arranqueProvider);
          },
        ),
      );
    }
    if (!arranque.hasValue) return const _Fondo(child: VistaCargando());
    return hijo;
  }

  /// Dato técnico para quien da soporte; va aparte, en letra chica.
  static String _codigo(Object error) => switch (error) {
    ErrorMotor(:final codigo) => codigo,
    ErrorDatos(:final codigo) => codigo,
    _ => error.runtimeType.toString(),
  };
}

class _Fondo extends StatelessWidget {
  const _Fondo({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Paleta.de(context).fondo,
    child: SafeArea(child: child),
  );
}
