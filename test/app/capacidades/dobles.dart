/// Dobles de las capacidades del teléfono, para las pruebas.
library;

import 'dart:io';

import 'package:linforge/app/capacidades/compartidor.dart';
import 'package:linforge/app/capacidades/selector_de_archivos.dart';

class CompartidorDoble implements Compartidor {
  CompartidorDoble({this.disponible = true, this.falla = false});

  @override
  final bool disponible;
  final bool falla;
  final List<File> compartidos = [];

  @override
  Future<void> compartirArchivo(File archivo, {String? titulo}) async {
    if (falla) throw StateError('sin hoja de compartir');
    compartidos.add(archivo);
  }
}

class SelectorDoble implements SelectorDeArchivos {
  SelectorDoble({this.disponible = true, this.archivo});

  @override
  final bool disponible;

  /// Lo que "elige" la persona; `null` simula que cancela.
  File? archivo;
  int pedidos = 0;

  @override
  Future<File?> elegirZip() async {
    pedidos++;
    return archivo;
  }
}
