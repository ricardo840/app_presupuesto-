/// Direcciones de la app y la llave del navegador raíz. Van aparte de
/// `rutas.dart` para que cada sección las use sin importar las demás pantallas.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

abstract final class Rutas {
  static const String inicio = '/inicio';
  static const String proyectos = '/proyectos';
  static const String catalogo = '/catalogo';
  static const String cobro = '/cobro';
  static const String ajustes = '/ajustes';

  /// Cotizar: ocupa toda la pantalla, encima de la barra.
  static const String presupuesto = '/presupuesto';
}

/// Navegador raíz: lo que va por encima de la barra de pestañas.
final GlobalKey<NavigatorState> claveRaiz = GlobalKey<NavigatorState>(
  debugLabel: 'raiz',
);
