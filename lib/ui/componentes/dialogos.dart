import 'package:cupertino_ui/cupertino_ui.dart';

import '../textos.dart';

/// Pide confirmación. Devuelve `true` solo si el usuario eligió [accion].
Future<bool> confirmar(
  BuildContext context,
  String titulo,
  String mensaje,
  String accion, {
  bool destructiva = false,
}) async {
  final r = await showCupertinoDialog<bool>(
    context: context,
    builder: (c) => CupertinoAlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(c).pop(false),
          child: const Text(Textos.cancelar),
        ),
        CupertinoDialogAction(
          isDestructiveAction: destructiva,
          isDefaultAction: !destructiva,
          onPressed: () => Navigator.of(c).pop(true),
          child: Text(accion),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Aviso corto que se cierra con un toque.
Future<void> avisar(BuildContext context, String mensaje) =>
    showCupertinoDialog<void>(
      context: context,
      builder: (c) => CupertinoAlertDialog(
        content: Text(mensaje),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(c).pop(),
            child: const Text(Textos.entendido),
          ),
        ],
      ),
    );
