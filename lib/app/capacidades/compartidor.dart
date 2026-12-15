/// Compartir un archivo con otra app (Drive, WhatsApp, correo…).
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

abstract interface class Compartidor {
  /// `false` si esta plataforma no puede abrir la hoja de compartir.
  bool get disponible;

  /// Abre la hoja del sistema con [archivo]. Termina cuando se cierra.
  Future<void> compartirArchivo(File archivo, {String? titulo});
}

/// Usa la hoja de compartir del teléfono (`share_plus`).
class CompartidorReal implements Compartidor {
  const CompartidorReal();

  @override
  bool get disponible => Platform.isAndroid || Platform.isIOS;

  @override
  Future<void> compartirArchivo(File archivo, {String? titulo}) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(archivo.path)], subject: titulo),
    );
  }
}

/// Las pruebas lo sustituyen con `overrides`.
final compartidorProvider = Provider<Compartidor>(
  (ref) => const CompartidorReal(),
);
