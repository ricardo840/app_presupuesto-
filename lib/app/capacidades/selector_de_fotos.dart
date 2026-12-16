/// Tomar una foto con la cámara o elegirla de la galería.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum OrigenFoto { camara, galeria }

abstract interface class SelectorDeFotos {
  /// `false` si esta plataforma no tiene cámara ni galería que abrir.
  bool get disponible;

  /// Pide una foto. `null` si la persona cancela.
  Future<Uint8List?> elegir(OrigenFoto origen);
}

/// Usa la cámara y el selector de fotos del sistema (`image_picker`). Reduce
/// la foto a 2048 px por lado para gastar menos memoria.
class SelectorDeFotosReal implements SelectorDeFotos {
  const SelectorDeFotosReal();

  @override
  bool get disponible => Platform.isAndroid || Platform.isIOS;

  @override
  Future<Uint8List?> elegir(OrigenFoto origen) async {
    final foto = await ImagePicker().pickImage(
      source: switch (origen) {
        OrigenFoto.camara => ImageSource.camera,
        OrigenFoto.galeria => ImageSource.gallery,
      },
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 90,
    );
    return foto?.readAsBytes();
  }
}
