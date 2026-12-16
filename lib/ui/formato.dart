/// Formatos de dinero, medidas y fechas (funciones puras, sin `BuildContext`).
/// Internamente el dinero va en centavos y las medidas en milímetros; aquí se
/// convierte para mostrar y para leer lo que escribe el usuario.
library;

import '../motor/catalogo/pulgadas.dart';
import '../motor/error_motor.dart';

/// Unidad en la que el usuario ve y escribe las medidas.
enum UnidadMedida { pulgadas, metros, centimetros, milimetros }

/// La que se usa si en Ajustes no se eligió otra: Hugo mide en pulgadas.
const UnidadMedida unidadPorDefecto = UnidadMedida.pulgadas;

/// Lo guardado en el ajuste `unidades` (el nombre de la unidad); lo ausente o
/// raro cuenta como [unidadPorDefecto].
UnidadMedida unidadMedidaDe(Object? valor) => UnidadMedida.values.firstWhere(
  (u) => u.name == valor,
  orElse: () => unidadPorDefecto,
);

extension SufijoUnidad on UnidadMedida {
  /// `"`, `m`, `cm` o `mm`.
  String get sufijo => switch (this) {
    UnidadMedida.pulgadas => '"',
    UnidadMedida.metros => 'm',
    UnidadMedida.centimetros => 'cm',
    UnidadMedida.milimetros => 'mm',
  };
}

const String _sinDato = '—';

/// Espacio que no deja partir el renglón.
const String _sinCorte = '\u00A0';

String _miles(String digitos) {
  final b = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) b.write(',');
    b.write(digitos[i]);
  }
  return b.toString();
}

/// `1234567` → `$12,345.67`; negativo `-$1,217.98`.
String dinero(int centavos) {
  final negativo = centavos < 0;
  // Con texto y no con `abs()`: el entero más negativo no tiene opuesto.
  var d = centavos.toString();
  if (negativo) d = d.substring(1);
  d = d.padLeft(3, '0');
  final enteros = d.substring(0, d.length - 2);
  final cents = d.substring(d.length - 2);
  return '${negativo ? '-' : ''}\$${_miles(enteros)}.$cents';
}

final RegExp _enterosDinero = RegExp(r'^(\d+|\d{1,3}(,\d{3})+)$');
final RegExp _soloDigitos = RegExp(r'^\d+$');

/// Lee lo que el usuario escribió como dinero y lo da en centavos.
/// Acepta `12,345.5`, `$ 12345`, `-$1,217.98`; rechaza letras y más de dos
/// decimales.
int? leerDinero(String texto) {
  var t = texto.replaceAll(RegExp(r'\s'), '');
  var negativo = false;
  if (t.startsWith('-')) {
    negativo = true;
    t = t.substring(1);
  }
  if (t.startsWith('\$')) t = t.substring(1);
  if (!negativo && t.startsWith('-')) {
    negativo = true;
    t = t.substring(1);
  }
  final partes = t.split('.');
  if (partes.length > 2) return null;
  final enteros = partes[0];
  final decimales = partes.length == 2 ? partes[1] : '';
  if (enteros.isEmpty && decimales.isEmpty) return null;
  if (enteros.isNotEmpty && !_enterosDinero.hasMatch(enteros)) return null;
  if (partes.length == 2 &&
      (!_soloDigitos.hasMatch(decimales) || decimales.length > 2)) {
    return null;
  }
  final base = enteros.isEmpty ? 0 : int.tryParse(enteros.replaceAll(',', ''));
  if (base == null) return null;
  final cents = decimales.isEmpty ? 0 : int.parse(decimales.padRight(2, '0'));
  // Sin salirse de 64 bits: (2^63 - 1) ~/ 100.
  const tope = 92233720368547758;
  if (base > tope - 1) return null;
  final total = base * 100 + cents;
  return negativo ? -total : total;
}

/// Un decimal sin ceros de sobra: `2.50` → `2.5`, `3.0` → `3`.
String numero(double valor, {int decimales = 2}) {
  if (!valor.isFinite) return _sinDato;
  var t = valor.toStringAsFixed(decimales);
  if (t.contains('.')) {
    t = t.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return (t == '-0') ? '0' : t;
}

/// En pulgadas al dieciseisavo más cercano, como se lee en la cinta:
/// `47 1/2`, `3/4`, `48`.
String _textoPulgadas(double mm) {
  final dieciseisavos = mm / mmPorPulgada * 16;
  // Fuera de lo que cabe en un entero, con decimales y sin fracción.
  if (dieciseisavos.abs() >= 9e15) return numero(mm / mmPorPulgada);
  final n = dieciseisavos.round();
  final negativo = n < 0;
  final a = negativo ? -n : n;
  final enteras = a ~/ 16;
  var numerador = a % 16;
  var den = 16;
  while (numerador > 0 && numerador.isEven) {
    numerador ~/= 2;
    den ~/= 2;
  }
  final signo = negativo ? '-' : '';
  if (numerador == 0) return '$signo$enteras';
  return enteras == 0
      ? '$signo$numerador/$den'
      : '$signo$enteras $numerador/$den';
}

/// Lo que se escribe en un campo de medida, sin la unidad: `1.20`, `120`,
/// `47 1/2`.
String textoMedida(double mm, UnidadMedida unidad) {
  if (!mm.isFinite) return '';
  switch (unidad) {
    case UnidadMedida.pulgadas:
      return _textoPulgadas(mm);
    case UnidadMedida.metros:
      if (mm.abs() >= 9e15) return (mm / 1000).toStringAsFixed(2);
      final r = mm.round();
      final negativo = r < 0;
      final a = negativo ? -r : r;
      final metros = a ~/ 1000;
      final resto = a % 1000;
      // Dos decimales si los milímetros caben en ellos; si no, tres.
      final dec = resto % 10 == 0
          ? (resto ~/ 10).toString().padLeft(2, '0')
          : resto.toString().padLeft(3, '0');
      return '${negativo ? '-' : ''}$metros.$dec';
    case UnidadMedida.centimetros:
      return numero(mm / 10, decimales: 1);
    case UnidadMedida.milimetros:
      return numero(mm, decimales: 1);
  }
}

/// `47 1/4"`, `1.20 m`, `120 cm` o `1200 mm`.
String medida(double mm, {UnidadMedida unidad = UnidadMedida.metros}) {
  if (!mm.isFinite) return _sinDato;
  if (unidad == UnidadMedida.pulgadas) {
    // Espacio que no se parte: `3 15/16"` no queda en dos renglones.
    return '${textoMedida(mm, unidad).replaceAll(' ', _sinCorte)}"';
  }
  return '${textoMedida(mm, unidad)} ${unidad.sufijo}';
}

final RegExp _decimalPuro = RegExp(r'^(\d+(\.\d*)?|\.\d+)$');
final RegExp _milesComa = RegExp(r'^\d{1,3}(,\d{3})+$');

/// Mueve el punto decimal [lugares] a la derecha trabajando con el texto, para
/// que `1.005 m` dé exactamente `1005 mm`.
double? _desplazar(String t, int lugares) {
  if (!_decimalPuro.hasMatch(t) || t == '.') return null;
  final i = t.indexOf('.');
  final enteros = i < 0 ? t : t.substring(0, i);
  var frac = i < 0 ? '' : t.substring(i + 1);
  frac = frac.padRight(lugares, '0');
  final salida =
      '${enteros.isEmpty ? '0' : enteros}'
      '${frac.substring(0, lugares)}'
      '${frac.length > lugares ? '.${frac.substring(lugares)}' : ''}';
  final v = double.tryParse(salida);
  return (v == null || !v.isFinite) ? null : v;
}

/// Ancho por alto con la unidad una vez, al final: `47 1/4 × 39 3/8"` o
/// `1.20 × 1.00 m`. Para leerse, no para escribirse en un campo.
String anchoPorAlto(
  double anchoMm,
  double altoMm, {
  UnidadMedida unidad = UnidadMedida.metros,
}) {
  final ancho = textoMedida(anchoMm, unidad).replaceAll(' ', _sinCorte);
  return '$ancho × ${medida(altoMm, unidad: unidad)}';
}

final RegExp _enteroYFraccion = RegExp(r'(\d) (\d+/\d+)');
final RegExp _numeroYUnidad = RegExp(r'(\d) (mm|cm|m)\b');

/// Junta los enteros con su fracción (`86 5/8"`) y el número con su unidad
/// métrica (`1.00 m`) con un espacio que no se parte, para que un nombre como
/// "Portón 118 1/8 × 86 5/8"" no deje una medida partida en dos renglones.
/// Solo para mostrar.
String sinPartirMedidas(String texto) => texto
    .replaceAllMapped(_enteroYFraccion, (m) => '${m[1]}$_sinCorte${m[2]}')
    .replaceAllMapped(_numeroYUnidad, (m) => '${m[1]}$_sinCorte${m[2]}');

final RegExp _finPulgadas = RegExp(r'\s*("|pulgadas|pulgada|pulg|in)$');
final RegExp _cero = RegExp(r'^0*(\.0*)?$');

/// Pulgadas como en la cinta: `47 1/2`, `47-1/2`, `3/4`, `47.5`, `47,5`, con
/// `"` o `pulg` al final si se quiere.
double? _leerPulgadas(String texto) {
  var t = texto
      .replaceAll(_sinCorte, ' ')
      .trim()
      .toLowerCase()
      .replaceFirst(_finPulgadas, '')
      .trim();
  if (RegExp(r'^\d*,\d+$').hasMatch(t)) t = t.replaceFirst(',', '.');
  if (t.startsWith('.')) t = '0$t';
  if (t.isEmpty) return null;
  if (_cero.hasMatch(t)) return 0;
  try {
    // A la millonésima, para que 1 1/2" sea 38.1 y no 38.0999…
    return (pulgadasAMm(t) * 1e6).round() / 1e6;
  } on ErrorMotor {
    return null;
  }
}

/// Lee una medida escrita en [unidad] y la da en mm. Acepta punto decimal y
/// coma decimal (`1,20`); `1,200` es ambiguo: en metros y centímetros da
/// `null`, en milímetros es 1200. En pulgadas acepta fracciones (`47 1/2`).
double? leerMedida(
  String texto,
  UnidadMedida unidad, {
  bool alMilimetro = false,
}) {
  if (unidad == UnidadMedida.pulgadas) {
    final mm = _leerPulgadas(texto);
    return alMilimetro ? mm?.roundToDouble() : mm;
  }
  var t = texto.replaceAll(RegExp(r'\s'), '').toLowerCase();
  if (t.endsWith(unidad.sufijo)) {
    t = t.substring(0, t.length - unidad.sufijo.length);
  }
  if (t.isEmpty) return null;
  if (t.contains(',')) {
    if (t.contains('.')) return null;
    if (_milesComa.hasMatch(t)) {
      // Con comas de miles solo cabe la lectura en milímetros.
      if (unidad != UnidadMedida.milimetros) return null;
      t = t.replaceAll(',', '');
    } else if (RegExp(r'^\d*,\d+$').hasMatch(t)) {
      t = t.replaceFirst(',', '.');
    } else {
      return null;
    }
  }
  final mm = switch (unidad) {
    UnidadMedida.pulgadas => null,
    UnidadMedida.metros => _desplazar(t, 3),
    UnidadMedida.centimetros => _desplazar(t, 1),
    UnidadMedida.milimetros => _desplazar(t, 0),
  };
  // Las medidas de un trabajo se capturan al milímetro, como en el taller: así
  // lo escrito, lo guardado y lo que se ve al volver a abrir coinciden. Las de
  // un material (1/2" = 12.7 mm) se leen exactas.
  return alMilimetro ? mm?.roundToDouble() : mm;
}

/// Lee un número decimal con punto o coma decimal (no acepta miles).
double? leerNumero(String texto) {
  var t = texto.replaceAll(RegExp(r'\s'), '');
  if (t.isEmpty) return null;
  if (t.contains(',')) {
    if (t.contains('.') || RegExp(',.*,').hasMatch(t)) return null;
    t = t.replaceFirst(',', '.');
  }
  if (!_decimalPuro.hasMatch(t) || t == '.') return null;
  final v = double.tryParse(t);
  return (v == null || !v.isFinite) ? null : v;
}

String kilos(double kg) => '${numero(kg)} kg';

String metrosLineales(double m) => '${numero(m)} m';

String metrosCuadrados(double m2) => '${numero(m2)} m²';

/// "hoy", "ayer", "hace 5 días", "hace 3 meses", "hace 1 año".
String haceCuanto(DateTime fecha, DateTime ahora) {
  final f = fecha.toLocal();
  final a = ahora.toLocal();
  // Días de calendario (en UTC para que el cambio de horario no cuente).
  final dias = DateTime.utc(
    a.year,
    a.month,
    a.day,
  ).difference(DateTime.utc(f.year, f.month, f.day)).inDays;
  if (dias <= 0) return 'hoy';
  if (dias == 1) return 'ayer';
  if (dias < 30) return 'hace $dias días';
  if (dias < 365) {
    final meses = dias ~/ 30;
    return meses == 1 ? 'hace 1 mes' : 'hace $meses meses';
  }
  final anios = dias ~/ 365;
  return anios == 1 ? 'hace 1 año' : 'hace $anios años';
}

const List<String> _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// `14 dic 2026`, en hora local.
String fecha(DateTime f) {
  final l = f.toLocal();
  return '${l.day} ${_meses[l.month - 1]} ${l.year}';
}

const List<String> _mesesLargos = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// `16 de diciembre de 2026`, en hora local: la fecha del PDF.
String fechaLarga(DateTime f) {
  final l = f.toLocal();
  return '${l.day} de ${_mesesLargos[l.month - 1]} de ${l.year}';
}
