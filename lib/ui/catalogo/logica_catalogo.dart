/// Lógica pura del catálogo: búsqueda, antigüedad del precio, nombre y clave
/// propuestos, y la conversión del formulario a un `Articulo`. Sin widgets,
/// para probarla sin interfaz.
library;

import 'package:collection/collection.dart';

import '../../datos/modelos/configuracion.dart';
import '../../motor/catalogo/articulo.dart';
import '../../motor/catalogo/derivados.dart';
import '../../motor/catalogo/pulgadas.dart';
import '../../motor/error_motor.dart';
import '../../motor/recetas/nombres.dart';
import '../formato.dart';
import 'textos_catalogo.dart';

// ---------------------------------------------------------------- búsqueda

const Map<String, String> _sinAcento = {
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ñ': 'n',
};

/// Minúsculas, sin acentos y con todo lo que no es letra o número hecho
/// espacio: `Ángulo 1 1/2"` → `angulo 1 1 2`.
String normalizar(String texto) {
  final b = StringBuffer();
  for (final ch in texto.toLowerCase().split('')) {
    final c = _sinAcento[ch] ?? ch;
    final u = c.codeUnitAt(0);
    final esLetraONumero = (u >= 0x61 && u <= 0x7a) || (u >= 0x30 && u <= 0x39);
    b.write(esLetraONumero ? c : ' ');
  }
  return b.toString().replaceAll(RegExp(r' +'), ' ').trim();
}

/// Todas las palabras de [consulta] deben aparecer en [nombre].
bool coincideBusqueda(String nombre, String consulta) {
  final palabras = normalizar(consulta).split(' ').where((p) => p.isNotEmpty);
  if (palabras.isEmpty) return true;
  final n = normalizar(nombre);
  return palabras.every(n.contains);
}

enum FiltroTipo { todos, perfiles, laminas, herrajes, consumibles }

extension TextoFiltro on FiltroTipo {
  String get texto => switch (this) {
    FiltroTipo.todos => TextosCatalogo.filtroTodos,
    FiltroTipo.perfiles => TextosCatalogo.filtroPerfiles,
    FiltroTipo.laminas => TextosCatalogo.filtroLaminas,
    FiltroTipo.herrajes => TextosCatalogo.filtroHerrajes,
    FiltroTipo.consumibles => TextosCatalogo.filtroConsumibles,
  };

  bool admite(TipoArticulo t) => switch (this) {
    FiltroTipo.todos => true,
    FiltroTipo.perfiles => t == TipoArticulo.perfil,
    FiltroTipo.laminas => t == TipoArticulo.lamina,
    FiltroTipo.herrajes => t == TipoArticulo.herraje,
    FiltroTipo.consumibles => t == TipoArticulo.consumible,
  };
}

/// Conserva el orden de [todos] (por tipo y nombre).
List<ArticuloGuardado> filtrarMateriales(
  List<ArticuloGuardado> todos, {
  String consulta = '',
  FiltroTipo filtro = FiltroTipo.todos,
}) => [
  for (final g in todos)
    if (filtro.admite(g.articulo.tipo) &&
        coincideBusqueda(g.articulo.nombre, consulta))
      g,
];

/// Un precio de más de 60 días se marca con el color de aviso.
const int diasPrecioViejo = 60;

bool precioViejo(DateTime actualizadoEn, DateTime ahora) =>
    ahora.difference(actualizadoEn).inDays > diasPrecioViejo;

/// `$740.00 por tramo`.
String textoPrecio(Articulo a) => TextosCatalogo.precioPorUnidad(
  dinero(_centavosDe(a.precio)),
  TextosCatalogo.unidad(a.unidadCompra),
);

int _centavosDe(double pesos) => (pesos * 100 + 0.5).floor();

/// Centavos de un precio en pesos, como los guarda la base.
int centavosDePrecio(double pesos) => _centavosDe(pesos);

/// "Sube 5.4 %", "Baja 3 %" o "Es el mismo precio."; `null` si no hay con
/// qué comparar.
String? textoDiferencia(int actual, int? nuevo) {
  if (nuevo == null || actual <= 0) return null;
  if (nuevo == actual) return TextosCatalogo.precioIgual;
  final pct = (nuevo - actual) * 100 / actual;
  final t = numero(pct.abs(), decimales: 1);
  return pct > 0 ? TextosCatalogo.sube(t) : TextosCatalogo.baja(t);
}

// --------------------------------------------------------- reglas de familia

/// Unidades de compra válidas por tipo (las mismas que exige el motor).
List<UnidadCompra> unidadesValidas(TipoArticulo t) => switch (t) {
  TipoArticulo.perfil => const [
    UnidadCompra.tramo,
    UnidadCompra.kg,
    UnidadCompra.m,
  ],
  TipoArticulo.lamina => const [
    UnidadCompra.hoja,
    UnidadCompra.m2,
    UnidadCompra.kg,
  ],
  TipoArticulo.herraje => const [UnidadCompra.pieza],
  TipoArticulo.consumible => const [
    UnidadCompra.pieza,
    UnidadCompra.kg,
    UnidadCompra.litro,
  ],
};

/// Familias que el herrero elige para un perfil, en el orden del taller.
const List<Familia> familiasDePerfil = [
  Familia.angulo,
  Familia.solera,
  Familia.cuadrado,
  Familia.redondo,
  Familia.tubular,
  Familia.tubo,
  Familia.otro,
];

/// Medidas de largo de la familia (todo menos el espesor `e`).
List<String> clavesMedida(Familia? f) => switch (f) {
  Familia.cuadrado || Familia.angulo || Familia.solera => const ['a'],
  Familia.redondo || Familia.tubo => const ['d'],
  Familia.tubular => const ['a', 'b'],
  Familia.otro => const ['cara', 'fondo'],
  Familia.lamina || null => const [],
};

bool llevaEspesor(Familia? f) => switch (f) {
  Familia.solera ||
  Familia.angulo ||
  Familia.tubular ||
  Familia.tubo ||
  Familia.lamina => true,
  _ => false,
};

String etiquetaMedida(Familia f, String clave) => switch ((f, clave)) {
  (Familia.cuadrado || Familia.angulo, 'a') => TextosCatalogo.lado,
  (Familia.redondo || Familia.tubo, 'd') => TextosCatalogo.diametro,
  (Familia.solera || Familia.tubular, 'a') => TextosCatalogo.ancho,
  (Familia.tubular, 'b') => TextosCatalogo.alto,
  (Familia.otro, 'cara') => TextosCatalogo.cara,
  (Familia.otro, 'fondo') => TextosCatalogo.fondo,
  _ => clave,
};

// ----------------------------------------------------------------- borrador

enum ModoEspesor { calibre, pulgadas, mm }

enum UnidadMedidas { pulgadas, mm }

const Object _sin = Object();

/// Lo que el usuario lleva escrito en el formulario. Las medidas ya van en
/// mm; lo que no se pudo leer queda sin valor.
class BorradorMaterial {
  const BorradorMaterial({
    this.tipo = TipoArticulo.perfil,
    this.familia,
    this.nombreManual,
    this.medidas = const {},
    this.modoEspesor = ModoEspesor.calibre,
    this.calibre,
    this.espesorMm,
    this.unidadCompra = UnidadCompra.tramo,
    this.largoTramoMm = 6000,
    this.hojaAnchoMm = 1219,
    this.hojaLargoMm = 3048,
    this.pesoManualKgM,
    this.precioCentavos,
    this.proveedor = '',
    this.notas = '',
  });

  final TipoArticulo tipo;
  final Familia? familia;

  /// `null`: se usa el nombre propuesto.
  final String? nombreManual;
  final Map<String, double> medidas;
  final ModoEspesor modoEspesor;
  final int? calibre;
  final double? espesorMm;
  final UnidadCompra unidadCompra;
  final double? largoTramoMm;
  final double? hojaAnchoMm;
  final double? hojaLargoMm;
  final double? pesoManualKgM;
  final int? precioCentavos;
  final String proveedor;
  final String notas;

  BorradorMaterial copyWith({
    TipoArticulo? tipo,
    Object? familia = _sin,
    Object? nombreManual = _sin,
    Map<String, double>? medidas,
    ModoEspesor? modoEspesor,
    Object? calibre = _sin,
    Object? espesorMm = _sin,
    UnidadCompra? unidadCompra,
    Object? largoTramoMm = _sin,
    Object? hojaAnchoMm = _sin,
    Object? hojaLargoMm = _sin,
    Object? pesoManualKgM = _sin,
    Object? precioCentavos = _sin,
    String? proveedor,
    String? notas,
  }) => BorradorMaterial(
    tipo: tipo ?? this.tipo,
    familia: familia == _sin ? this.familia : familia as Familia?,
    nombreManual: nombreManual == _sin
        ? this.nombreManual
        : nombreManual as String?,
    medidas: medidas ?? this.medidas,
    modoEspesor: modoEspesor ?? this.modoEspesor,
    calibre: calibre == _sin ? this.calibre : calibre as int?,
    espesorMm: espesorMm == _sin ? this.espesorMm : espesorMm as double?,
    unidadCompra: unidadCompra ?? this.unidadCompra,
    largoTramoMm: largoTramoMm == _sin
        ? this.largoTramoMm
        : largoTramoMm as double?,
    hojaAnchoMm: hojaAnchoMm == _sin
        ? this.hojaAnchoMm
        : hojaAnchoMm as double?,
    hojaLargoMm: hojaLargoMm == _sin
        ? this.hojaLargoMm
        : hojaLargoMm as double?,
    pesoManualKgM: pesoManualKgM == _sin
        ? this.pesoManualKgM
        : pesoManualKgM as double?,
    precioCentavos: precioCentavos == _sin
        ? this.precioCentavos
        : precioCentavos as int?,
    proveedor: proveedor ?? this.proveedor,
    notas: notas ?? this.notas,
  );

  /// Cambia el tipo y deja lo que no aplique en su estado de partida.
  BorradorMaterial conTipo(TipoArticulo t) {
    if (t == tipo) return this;
    return BorradorMaterial(
      tipo: t,
      familia: t == TipoArticulo.lamina ? Familia.lamina : null,
      unidadCompra: unidadesValidas(t).first,
      largoTramoMm: t == TipoArticulo.perfil ? 6000 : null,
      hojaAnchoMm: t == TipoArticulo.lamina ? 1219 : null,
      hojaLargoMm: t == TipoArticulo.lamina ? 3048 : null,
      precioCentavos: precioCentavos,
      proveedor: proveedor,
      notas: notas,
    );
  }

  /// Cambia la familia del perfil conservando las medidas que siguen
  /// valiendo (de solera a ángulo, el ancho).
  BorradorMaterial conFamilia(Familia f) {
    if (f == familia) return this;
    final validas = clavesMedida(f);
    return copyWith(
      familia: f,
      medidas: {
        for (final e in medidas.entries)
          if (validas.contains(e.key)) e.key: e.value,
      },
      modoEspesor: (f == Familia.solera || f == Familia.angulo)
          ? ModoEspesor.pulgadas
          : ModoEspesor.calibre,
      calibre: null,
      espesorMm: null,
    );
  }

  BorradorMaterial conMedida(String clave, double? mm) {
    final m = Map<String, double>.of(medidas);
    if (mm == null) {
      m.remove(clave);
    } else {
      m[clave] = mm;
    }
    return copyWith(medidas: m);
  }

  @override
  bool operator ==(Object other) =>
      other is BorradorMaterial &&
      other.tipo == tipo &&
      other.familia == familia &&
      other.nombreManual == nombreManual &&
      const MapEquality<String, double>().equals(other.medidas, medidas) &&
      other.modoEspesor == modoEspesor &&
      other.calibre == calibre &&
      other.espesorMm == espesorMm &&
      other.unidadCompra == unidadCompra &&
      other.largoTramoMm == largoTramoMm &&
      other.hojaAnchoMm == hojaAnchoMm &&
      other.hojaLargoMm == hojaLargoMm &&
      other.pesoManualKgM == pesoManualKgM &&
      other.precioCentavos == precioCentavos &&
      other.proveedor == proveedor &&
      other.notas == notas;

  @override
  int get hashCode => Object.hash(
    tipo,
    familia,
    nombreManual,
    const MapEquality<String, double>().hash(medidas),
    modoEspesor,
    calibre,
    espesorMm,
    unidadCompra,
    largoTramoMm,
    hojaAnchoMm,
    hojaLargoMm,
    pesoManualKgM,
    precioCentavos,
    proveedor,
    notas,
  );
}

/// El espesor en mm según el modo elegido; `null` si falta.
double? espesorDe(BorradorMaterial b, Map<int, double> calibres) =>
    b.modoEspesor == ModoEspesor.calibre
    ? (b.calibre == null ? null : calibres[b.calibre])
    : b.espesorMm;

/// El calibre de [calibres] cuyo espesor es [mm], si hay uno.
int? calibreDeEspesor(double mm, Map<int, double> calibres) {
  for (final e in calibres.entries) {
    if ((e.value - mm).abs() < 0.0005) return e.key;
  }
  return null;
}

/// Lee una medida en pulgadas como en la tienda; `null` si no se entiende.
double? leerPulgadas(String texto) {
  try {
    // Se redondea a la millonésima para que 1 1/2" sea 38.1 y no 38.0999…
    return (pulgadasAMm(texto) * 1e6).round() / 1e6;
  } on ErrorMotor {
    return null;
  }
}

/// Lee milímetros (`12.7`, `12,7`); `null` si no se entiende o no es > 0.
double? leerMilimetros(String texto) {
  final v = leerMedida(texto, UnidadMedida.milimetros);
  return (v != null && v > 0) ? v : null;
}

/// Borrador a partir de un material guardado, para editarlo.
BorradorMaterial borradorDe(ArticuloGuardado g, Map<int, double> calibres) {
  final a = g.articulo;
  final e = a.geometria['e'];
  var modo = ModoEspesor.calibre;
  int? calibre;
  if (e != null) {
    calibre = calibreDeEspesor(e, calibres);
    if (calibre == null) {
      modo = mmATextoPulgadas(e) != null
          ? ModoEspesor.pulgadas
          : ModoEspesor.mm;
    }
  }
  return BorradorMaterial(
    tipo: a.tipo,
    familia: a.familia,
    medidas: {
      for (final k in clavesMedida(a.familia))
        if (a.geometria[k] != null) k: a.geometria[k]!,
    },
    modoEspesor: modo,
    calibre: calibre,
    espesorMm: calibre == null ? e : null,
    unidadCompra: a.unidadCompra,
    largoTramoMm: a.largoTramoMm,
    hojaAnchoMm: a.hojaMm?.ancho,
    hojaLargoMm: a.hojaMm?.largo,
    pesoManualKgM: a.pesoKgMManual,
    precioCentavos: _centavosDe(a.precio),
    proveedor: g.proveedor ?? '',
    notas: g.notas ?? '',
  );
}

/// Si todas las medidas de largo caben en pulgadas comerciales, conviene
/// escribirlas así; si no, en mm.
UnidadMedidas unidadInicial(BorradorMaterial b) {
  final todas = [
    ...b.medidas.values,
    if (b.modoEspesor == ModoEspesor.pulgadas && b.espesorMm != null)
      b.espesorMm!,
  ];
  return todas.every((m) => mmATextoPulgadas(m) != null)
      ? UnidadMedidas.pulgadas
      : UnidadMedidas.mm;
}

// --------------------------------------------------------------- validación

/// Errores de las medidas, por campo: `familia`, cada medida, `espesor`.
Map<String, String> validarGeometria(
  BorradorMaterial b,
  Map<int, double> calibres,
) {
  final errores = <String, String>{};
  if (b.tipo == TipoArticulo.perfil && b.familia == null) {
    errores['familia'] = TextosCatalogo.errClase;
    return errores;
  }
  for (final k in clavesMedida(b.familia)) {
    if (b.medidas[k] == null) errores[k] = TextosCatalogo.errFalta;
  }
  if (llevaEspesor(b.familia)) {
    final e = espesorDe(b, calibres);
    if (e == null) {
      errores['espesor'] = TextosCatalogo.errEspesor;
    } else if (errores.isEmpty) {
      final m = b.medidas;
      final grueso = switch (b.familia) {
        Familia.tubular => 2 * e >= (m['a']! < m['b']! ? m['a']! : m['b']!),
        Familia.tubo => 2 * e >= m['d']!,
        Familia.angulo => e >= m['a']!,
        _ => false,
      };
      if (grueso) errores['espesor'] = TextosCatalogo.errEspesorGrueso;
    }
  }
  return errores;
}

/// Todos los errores del formulario. [nombre] es el que se guardaría.
Map<String, String> validarBorrador(
  BorradorMaterial b,
  Map<int, double> calibres, {
  required String nombre,
}) {
  final errores = <String, String>{...validarGeometria(b, calibres)};
  if (nombre.trim().isEmpty) errores['nombre'] = TextosCatalogo.errNombre;
  if (b.tipo == TipoArticulo.perfil) {
    if (b.largoTramoMm == null) errores['largo'] = TextosCatalogo.errFalta;
    if (b.familia == Familia.otro && b.pesoManualKgM == null) {
      errores['peso'] = TextosCatalogo.errPeso;
    }
  }
  if (b.tipo == TipoArticulo.lamina) {
    if (b.hojaAnchoMm == null) errores['hojaAncho'] = TextosCatalogo.errFalta;
    if (b.hojaLargoMm == null) errores['hojaLargo'] = TextosCatalogo.errFalta;
  }
  final p = b.precioCentavos;
  if (p == null) {
    errores['precio'] = TextosCatalogo.errPrecio;
  } else if (p <= 0) {
    errores['precio'] = TextosCatalogo.precioMayorQueCero;
  }
  return errores;
}

/// El artículo del motor a partir de un borrador ya validado.
Articulo construirArticulo(
  BorradorMaterial b, {
  required String clave,
  required String nombre,
  required Map<int, double> calibres,
}) {
  final esPerfil = b.tipo == TipoArticulo.perfil;
  final esLamina = b.tipo == TipoArticulo.lamina;
  final e = espesorDe(b, calibres);
  return Articulo(
    clave: clave,
    nombre: nombre.trim(),
    tipo: b.tipo,
    unidadCompra: b.unidadCompra,
    precio: (b.precioCentavos ?? 0) / 100,
    familia: (esPerfil || esLamina) ? b.familia : null,
    geometria: {
      for (final k in clavesMedida(b.familia)) k: b.medidas[k]!,
      if (llevaEspesor(b.familia)) 'e': ?e,
    },
    largoTramoMm: esPerfil ? b.largoTramoMm : null,
    hojaMm: esLamina ? (ancho: b.hojaAnchoMm!, largo: b.hojaLargoMm!) : null,
    pesoKgMManual: esPerfil ? b.pesoManualKgM : null,
  );
}

/// Derivados del borrador (peso) si sus medidas están completas.
Derivados? derivadosDelBorrador(
  BorradorMaterial b,
  Map<int, double> calibres,
  double densidadKgM3,
) {
  if (b.tipo != TipoArticulo.perfil && b.tipo != TipoArticulo.lamina) {
    return null;
  }
  if (validarGeometria(b, calibres).isNotEmpty) return null;
  if (b.familia == Familia.otro && b.pesoManualKgM == null) return null;
  final a = construirArticulo(
    b,
    clave: 'provisional',
    nombre: 'provisional',
    calibres: calibres,
  );
  return calcularDerivados(a, densidadKgM3);
}

/// "4.55 kg por metro", "7.47 kg por m²" o `null`.
String? textoPeso(Derivados? d) => switch (d) {
  DerivadosPerfil(:final pesoKgM) => TextosCatalogo.kgPorMetro(numero(pesoKgM)),
  DerivadosLamina(:final pesoKgM2) => TextosCatalogo.kgPorM2(numero(pesoKgM2)),
  _ => null,
};

// ------------------------------------------------------- nombre y clave

/// `2"`, `1 1/2"` o, si no es una medida de tienda, `50.3 mm`.
String medidaDeNombre(double mm) {
  final p = mmATextoPulgadas(mm);
  return p != null ? '$p"' : '${numero(mm, decimales: 2)} mm';
}

bool _enPies(double mm) {
  final pies = mm / 304.8;
  return (pies - pies.round()).abs() * 304.8 < 1 && pies.round() > 0;
}

String _espesorDeNombre(BorradorMaterial b, Map<int, double> calibres) {
  if (b.modoEspesor == ModoEspesor.calibre) return 'cal. ${b.calibre}';
  return medidaDeNombre(espesorDe(b, calibres)!);
}

/// Nombre del taller: `PTR 2" x 2" cal. 14`. Vacío si faltan medidas. Si ya
/// existe uno igual en [ocupados] agrega `(2)`, `(3)`…
String nombrePropuesto(
  BorradorMaterial b,
  Map<int, double> calibres, {
  Set<String> ocupados = const {},
}) {
  if (b.tipo == TipoArticulo.herraje || b.tipo == TipoArticulo.consumible) {
    return '';
  }
  if (validarGeometria(b, calibres).isNotEmpty) return '';
  final m = b.medidas;
  final esp = llevaEspesor(b.familia) ? _espesorDeNombre(b, calibres) : '';
  final base = switch (b.familia!) {
    Familia.cuadrado => 'Cuadrado macizo ${medidaDeNombre(m['a']!)}',
    Familia.redondo => 'Redondo macizo ${medidaDeNombre(m['d']!)}',
    Familia.solera =>
      'Solera ${medidaDeNombre(m['a']!)} x ${medidaDeNombre(espesorDe(b, calibres)!)}',
    Familia.angulo =>
      'Ángulo ${medidaDeNombre(m['a']!)} x ${medidaDeNombre(espesorDe(b, calibres)!)}',
    Familia.tubular =>
      'PTR ${medidaDeNombre(m['a']!)} x ${medidaDeNombre(m['b']!)} $esp',
    Familia.tubo => 'Tubo redondo ${medidaDeNombre(m['d']!)} $esp',
    Familia.otro =>
      'Perfil ${medidaDeNombre(m['cara']!)} x ${medidaDeNombre(m['fondo']!)}',
    Familia.lamina => 'Lámina lisa $esp${_hojaEnPies(b)}',
  };
  return _sinRepetir(base.trim(), ocupados);
}

/// ` (4' x 10')` cuando la hoja mide pies completos; si no, nada.
String _hojaEnPies(BorradorMaterial b) {
  final (a, l) = (b.hojaAnchoMm, b.hojaLargoMm);
  if (a == null || l == null || !_enPies(a) || !_enPies(l)) return '';
  return " (${(a / 304.8).round()}' x ${(l / 304.8).round()}')";
}

String _sinRepetir(String nombre, Set<String> ocupados) {
  final usados = {for (final o in ocupados) normalizar(o)};
  if (!usados.contains(normalizar(nombre))) return nombre;
  for (var n = 2; ; n++) {
    final c = '$nombre ($n)';
    if (!usados.contains(normalizar(c))) return c;
  }
}

String _fichaMedida(double mm) {
  final p = mmATextoPulgadas(mm);
  return p != null
      ? p.replaceAll(RegExp(r'[ /]'), '-')
      : '${numero(mm, decimales: 2)}mm';
}

/// Clave al estilo del catálogo (`ptr-2x2-c14`), sin repetir ninguna de
/// [ocupadas]. Nunca se muestra al usuario.
String claveSugerida(
  BorradorMaterial b,
  String nombre,
  Map<int, double> calibres,
  Set<String> ocupadas,
) {
  String esp() => b.modoEspesor == ModoEspesor.calibre
      ? 'c${b.calibre}'
      : 'e${_fichaMedida(espesorDe(b, calibres)!)}';
  String texto = nombre;
  if (validarGeometria(b, calibres).isEmpty &&
      (b.tipo == TipoArticulo.perfil || b.tipo == TipoArticulo.lamina)) {
    final m = b.medidas;
    texto = switch (b.familia!) {
      Familia.cuadrado => 'cuadrado-${_fichaMedida(m['a']!)}',
      Familia.redondo => 'redondo-${_fichaMedida(m['d']!)}',
      Familia.solera =>
        'solera-${_fichaMedida(m['a']!)}x${_fichaMedida(espesorDe(b, calibres)!)}',
      Familia.angulo =>
        'angulo-${_fichaMedida(m['a']!)}x${_fichaMedida(espesorDe(b, calibres)!)}',
      Familia.tubular =>
        'ptr-${_fichaMedida(m['a']!)}x${_fichaMedida(m['b']!)}-${esp()}',
      Familia.tubo => 'tubo-${_fichaMedida(m['d']!)}-${esp()}',
      Familia.otro =>
        'perfil-${_fichaMedida(m['cara']!)}x${_fichaMedida(m['fondo']!)}',
      Familia.lamina => 'lamina-${esp()}',
    };
  }
  // `clavePara` trabaja con guion bajo; el catálogo usa guion.
  final ocupadasBajo = {for (final c in ocupadas) c.replaceAll('-', '_')};
  return clavePara(texto, ocupadasBajo).replaceAll('_', '-');
}

// ------------------------------------------------------------ para mostrar

/// `2" x 2"`; si alguna no es medida de tienda, todas en mm: `50.3 x 50.3 mm`.
/// `null` si el material no tiene medidas de largo.
String? textoMedidasDe(Articulo a) {
  final claves = clavesMedida(a.familia);
  final valores = [for (final k in claves) ?a.geometria[k]];
  if (valores.isEmpty || valores.length != claves.length) return null;
  if (valores.every((v) => mmATextoPulgadas(v) != null)) {
    return valores.map((v) => '${mmATextoPulgadas(v)}"').join(' x ');
  }
  return '${valores.map((v) => numero(v, decimales: 2)).join(' x ')} mm';
}

/// `Calibre 14 (1.905 mm)`, `1/8" (3.175 mm)` o `1.5 mm`.
String? textoEspesorDe(Articulo a, Map<int, double> calibres) {
  final e = a.geometria['e'];
  if (e == null) return null;
  final mm = '${numero(e, decimales: 3)} mm';
  final cal = calibreDeEspesor(e, calibres);
  if (cal != null) return TextosCatalogo.calibreDe(cal, mm);
  final p = mmATextoPulgadas(e);
  return p != null ? '$p" ($mm)' : mm;
}

// -------------------------------------------------------------- agrupación

/// Un grupo de la lista: su título y sus materiales, en el orden recibido.
class GrupoMateriales {
  const GrupoMateriales(this.titulo, this.materiales);

  final String titulo;
  final List<ArticuloGuardado> materiales;
}

/// Perfiles por clase (ángulo, solera…), luego láminas, herrajes y
/// consumibles. Los grupos vacíos no aparecen.
List<GrupoMateriales> agruparMateriales(List<ArticuloGuardado> lista) {
  int orden(ArticuloGuardado g) {
    final a = g.articulo;
    if (a.tipo != TipoArticulo.perfil) return 100 + a.tipo.index;
    final i = familiasDePerfil.indexOf(a.familia ?? Familia.otro);
    return i < 0 ? familiasDePerfil.length : i;
  }

  String titulo(ArticuloGuardado g) {
    final a = g.articulo;
    return switch (a.tipo) {
      TipoArticulo.perfil => TextosCatalogo.familiaDe(
        a.familia ?? Familia.otro,
      ),
      TipoArticulo.lamina => TextosCatalogo.filtroLaminas,
      TipoArticulo.herraje => TextosCatalogo.filtroHerrajes,
      TipoArticulo.consumible => TextosCatalogo.filtroConsumibles,
    };
  }

  final porOrden = <int, List<ArticuloGuardado>>{};
  for (final g in lista) {
    porOrden.putIfAbsent(orden(g), () => []).add(g);
  }
  return [
    for (final k in porOrden.keys.sorted((a, b) => a.compareTo(b)))
      GrupoMateriales(titulo(porOrden[k]!.first), porOrden[k]!),
  ];
}
