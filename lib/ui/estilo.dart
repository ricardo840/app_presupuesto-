/// Colores, tamaños y letra de la app. Identidad: acero y forja (grises
/// azulados y un acento naranja quemado), sin degradados ni adornos.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

/// Un texto sobre un fondo, para comprobar su contraste.
class ParContraste {
  const ParContraste(this.nombre, this.texto, this.fondo);

  final String nombre;
  final Color texto;
  final Color fondo;

  double get contraste => contrasteEntre(texto, fondo);
}

/// Razón de contraste de WCAG entre dos colores opacos (de 1 a 21).
double contrasteEntre(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final claro = la > lb ? la : lb;
  final oscuro = la > lb ? lb : la;
  return (claro + 0.05) / (oscuro + 0.05);
}

/// Colores de un tema. Todo texto usado sobre un fondo de la paleta tiene al
/// menos 4.5:1 de contraste (`pares` lo enumera para la prueba).
class Paleta {
  const Paleta({
    required this.fondo,
    required this.superficie,
    required this.borde,
    required this.texto,
    required this.textoSuave,
    required this.acento,
    required this.textoSobreAcento,
    required this.error,
    required this.aviso,
    required this.ok,
  });

  final Color fondo;
  final Color superficie;
  final Color borde;
  final Color texto;
  final Color textoSuave;
  final Color acento;
  final Color textoSobreAcento;
  final Color error;
  final Color aviso;
  final Color ok;

  static const Paleta clara = Paleta(
    fondo: Color(0xFFF1F4F8),
    superficie: Color(0xFFFFFFFF),
    borde: Color(0xFFB9C2CF),
    texto: Color(0xFF1B2430),
    textoSuave: Color(0xFF475467),
    acento: Color(0xFFB5430A),
    textoSobreAcento: Color(0xFFFFFFFF),
    error: Color(0xFFB3261E),
    aviso: Color(0xFF855400),
    ok: Color(0xFF1B6B3A),
  );

  static const Paleta oscura = Paleta(
    fondo: Color(0xFF11161D),
    superficie: Color(0xFF1B222C),
    borde: Color(0xFF3A4554),
    texto: Color(0xFFE8EDF3),
    textoSuave: Color(0xFFA9B4C2),
    acento: Color(0xFFFF9A56),
    textoSobreAcento: Color(0xFF11161D),
    error: Color(0xFFFF8A80),
    aviso: Color(0xFFFFCC66),
    ok: Color(0xFF6FD39A),
  );

  /// La paleta del tema que se está mostrando (claro, oscuro o el del sistema).
  static Paleta de(BuildContext context) =>
      CupertinoTheme.brightnessOf(context) == Brightness.dark ? oscura : clara;

  /// Cada texto con el fondo sobre el que se usa.
  List<ParContraste> get pares => [
    ParContraste('texto sobre fondo', texto, fondo),
    ParContraste('texto sobre superficie', texto, superficie),
    ParContraste('texto suave sobre fondo', textoSuave, fondo),
    ParContraste('texto suave sobre superficie', textoSuave, superficie),
    ParContraste('acento sobre fondo', acento, fondo),
    ParContraste('acento sobre superficie', acento, superficie),
    ParContraste('texto sobre acento', textoSobreAcento, acento),
    ParContraste('error sobre fondo', error, fondo),
    ParContraste('error sobre superficie', error, superficie),
    ParContraste('aviso sobre fondo', aviso, fondo),
    ParContraste('aviso sobre superficie', aviso, superficie),
    ParContraste('listo sobre fondo', ok, fondo),
    ParContraste('listo sobre superficie', ok, superficie),
  ];
}

/// Separaciones y tamaños.
abstract final class Espacio {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;

  /// Zona de toque mínima.
  static const double toque = 48;
}

/// Estilos de letra. La letra crece con el tamaño de texto del sistema.
abstract final class Estilo {
  /// La misma que usan los controles de Cupertino: la del sistema en iOS y,
  /// donde no existe (Android), la del teléfono.
  static const String familia = 'CupertinoSystemText';

  static const double letraChica = 14;
  static const double letraBase = 18;
  static const double letraTitulo = 28;
  static const double letraNumero = 44;

  static TextStyle base(BuildContext context, {Color? color}) => TextStyle(
    inherit: false,
    fontFamily: familia,
    fontSize: letraBase,
    height: 1.25,
    color: color ?? Paleta.de(context).texto,
  );

  static TextStyle suave(BuildContext context) =>
      base(context, color: Paleta.de(context).textoSuave);

  static TextStyle chica(BuildContext context, {Color? color}) => TextStyle(
    inherit: false,
    fontFamily: familia,
    fontSize: letraChica,
    height: 1.25,
    color: color ?? Paleta.de(context).textoSuave,
  );

  static TextStyle negrita(BuildContext context, {Color? color}) =>
      base(context, color: color).copyWith(fontWeight: FontWeight.w600);

  static TextStyle titulo(BuildContext context) => TextStyle(
    inherit: false,
    fontFamily: familia,
    fontSize: letraTitulo,
    height: 1.15,
    fontWeight: FontWeight.w700,
    color: Paleta.de(context).texto,
  );

  /// Cifras grandes (totales); tabulares para que no bailen al cambiar.
  static TextStyle numero(BuildContext context) => TextStyle(
    inherit: false,
    fontFamily: familia,
    fontSize: letraNumero,
    height: 1.1,
    fontWeight: FontWeight.w700,
    color: Paleta.de(context).texto,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Tema de la app. [brillo] `null` sigue al sistema.
  static CupertinoThemeData tema(Brightness? brillo) {
    const clara = Paleta.clara;
    const oscura = Paleta.oscura;
    return CupertinoThemeData(
      brightness: brillo,
      primaryColor: const CupertinoDynamicColor.withBrightness(
        color: Color(0xFFB5430A),
        darkColor: Color(0xFFFF9A56),
      ),
      scaffoldBackgroundColor: const CupertinoDynamicColor.withBrightness(
        color: Color(0xFFF1F4F8),
        darkColor: Color(0xFF11161D),
      ),
      barBackgroundColor: const CupertinoDynamicColor.withBrightness(
        color: Color(0xFFFFFFFF),
        darkColor: Color(0xFF1B222C),
      ),
      textTheme: CupertinoTextThemeData(
        primaryColor: const CupertinoDynamicColor.withBrightness(
          color: Color(0xFFB5430A),
          darkColor: Color(0xFFFF9A56),
        ),
        textStyle: TextStyle(
          inherit: false,
          fontFamily: familia,
          fontSize: letraBase,
          color: CupertinoDynamicColor.withBrightness(
            color: clara.texto,
            darkColor: oscura.texto,
          ),
        ),
      ),
    );
  }
}
