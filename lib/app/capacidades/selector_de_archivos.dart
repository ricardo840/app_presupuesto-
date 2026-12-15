/// Elegir un archivo de respaldo del teléfono.
library;

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class SelectorDeArchivos {
  /// `false` si esta plataforma no puede abrir el selector de archivos.
  bool get disponible;

  /// Pide un archivo `.zip`. `null` si la persona cancela.
  Future<File?> elegirZip();
}

/// Usa el selector del sistema (`file_picker`).
class SelectorDeArchivosReal implements SelectorDeArchivos {
  const SelectorDeArchivosReal();

  @override
  bool get disponible => Platform.isAndroid || Platform.isIOS;

  @override
  Future<File?> elegirZip() async {
    final elegido = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    final ruta = elegido?.path;
    return ruta == null ? null : File(ruta);
  }
}

/// Las pruebas lo sustituyen con `overrides`.
final selectorDeArchivosProvider = Provider<SelectorDeArchivos>(
  (ref) => const SelectorDeArchivosReal(),
);
