/// Carga de la letra del PDF desde `assets/fuentes/`.
library;

import 'package:flutter/services.dart';

import 'datos_pdf.dart';

/// Lee Roboto normal y negrita. Sin [bundle], usa `rootBundle`.
Future<FuentesPdf> cargarFuentesPdf([AssetBundle? bundle]) async {
  final b = bundle ?? rootBundle;
  return FuentesPdf(
    normal: await b.load('assets/fuentes/Roboto-Regular.ttf'),
    negrita: await b.load('assets/fuentes/Roboto-Bold.ttf'),
  );
}
