/// Funciones puras que ponen en palabras una forma de cobrar: una línea
/// simple, el redondeo y los errores de una fórmula. Sin interfaz: se prueban
/// aparte. Las claves internas solo salen en el editor avanzado.
library;

import '../../datos/modelos/configuracion.dart';
import '../../motor/error_motor.dart';
import '../../motor/problema.dart';
import '../../motor/recetas/editor_simple.dart';
import '../../motor/recetas/evaluador.dart' show funcionesFormula;
import '../../motor/recetas/nombres.dart';
import '../../motor/recetas/receta.dart';
import '../../motor/recetas/sintaxis.dart';
import '../formato.dart';
import '../textos.dart';
import 'textos_cobro.dart';
import 'unidades_cobro.dart';

/// Nombres que ve el usuario para cada clave.
class NombresDeCobro {
  const NombresDeCobro({
    this.tarifas = const {},
    this.datos = const {},
    this.tipos = const {},
  });

  /// Clave de tarifa → nombre.
  final Map<String, String> tarifas;

  /// Clave de dato del trabajo → nombre.
  final Map<String, String> datos;

  /// Id de tipo de trabajo → nombre.
  final Map<String, String> tipos;

  String tarifa(String c) => tarifas[c] ?? _legible(c);
  String dato(String c) => datos[c] ?? _legible(c);
  String tipo(String c) => tipos[c] ?? _legible(c);

  /// Nombre de un dato o de una tarifa de sí o no.
  String siNo(String c) => datos[c] ?? tarifas[c] ?? _legible(c);
}

String _legible(String clave) => clave.replaceAll('_', ' ');

String _minuscula(String t) =>
    t.isEmpty ? t : '${t[0].toLowerCase()}${t.substring(1)}';

/// Lo que el cobro conoce: tarifas y datos del trabajo vigentes.
class ReferenciasCobro {
  const ReferenciasCobro({required this.tarifas, required this.campos});

  final List<Tarifa> tarifas;
  final List<CampoTrabajo> campos;

  List<Tarifa> get tarifasNumericas => [
    for (final t in tarifas)
      if (t.tipo == TipoTarifa.numero) t,
  ];

  Set<String> get _datosNumericos => {
    for (final c in campos)
      if (c.tipo == TipoCampo.numero) c.clave,
  };

  Set<String> get _siNo => {
    for (final c in campos)
      if (c.tipo == TipoCampo.booleano) c.clave,
    for (final t in tarifas)
      if (t.tipo == TipoTarifa.booleano) t.clave,
  };

  Set<String> get _tarifasNumericas => {
    for (final t in tarifasNumericas) t.clave,
  };

  /// Datos del trabajo de tipo número.
  List<CampoTrabajo> get datosNumericos => [
    for (final c in campos)
      if (c.tipo == TipoCampo.numero) c,
  ];

  /// Las claves de las cosas de sí o no, con su nombre.
  List<(String, String)> get opcionesSiNo => [
    for (final c in campos)
      if (c.tipo == TipoCampo.booleano) (c.clave, c.nombre),
    for (final t in tarifas)
      if (t.tipo == TipoTarifa.booleano) (t.clave, t.nombre),
  ];

  /// Todos los nombres que una fórmula puede usar además de los de la
  /// plantilla: tarifas y datos.
  Set<String> get clavesUsables => {
    for (final t in tarifas) t.clave,
    for (final c in campos) c.clave,
  };

  /// La línea simple de [c], o `null` si solo se puede editar como fórmula.
  LineaSimple? lineaDe(Concepto c) => lineaSimpleDe(
    c,
    datosNumericos: _datosNumericos,
    nombresSiNo: _siNo,
    tarifas: _tarifasNumericas,
  );

  NombresDeCobro nombres(Map<String, String> tipos) => NombresDeCobro(
    tarifas: {for (final t in tarifas) t.clave: t.nombre},
    datos: {for (final c in campos) c.clave: c.nombre},
    tipos: tipos,
  );
}

// --- redondeo ---------------------------------------------------------------

String _pesos(double v) {
  final t = dinero((v * 100).round());
  return t.endsWith('.00') ? t.substring(0, t.length - 3) : t;
}

String _porcentaje(double p) => '${numero(p, decimales: 4)} %';

/// "Sube al siguiente múltiplo de $50".
String describirRedondeo(RedondeoTotal r) {
  final m = _pesos(r.multiplo);
  return switch (r.modo) {
    ModoRedondeo.ninguno => TextosCobro.noSeRedondea,
    ModoRedondeo.arriba => TextosCobro.subeAlSiguiente(m),
    ModoRedondeo.abajo => TextosCobro.bajaAlAnterior(m),
    ModoRedondeo.cercano => TextosCobro.redondeaAlCercano(m),
  };
}

// --- líneas simples ---------------------------------------------------------

String _valor(ValorSimple v, NombresDeCobro n, {bool dinero = true}) =>
    switch (v) {
      NumeroSimple(:final valor) =>
        dinero ? _pesos(valor) : numero(valor, decimales: 4),
      PorcentajeSimple(:final porcentaje) => _porcentaje(porcentaje),
      TarifaSimple(:final clave) => '«${n.tarifa(clave)}»',
      MasPorcentaje(:final extra) => TextosCobro.masValor(
        _valor(extra, n, dinero: false),
      ),
      PorTipo() => '',
    };

/// El término con un valor simple, sin condiciones por tipo.
String _frase(TerminoSimple t, ValorSimple v, NombresDeCobro n) {
  final x = _valor(v, n);
  switch (t.base) {
    case BaseSimple.fija:
      return v is NumeroSimple ? TextosCobro.fijos(x) : x;
    case BaseSimple.area:
      return TextosCobro.porMetroCuadrado(x);
    case BaseSimple.largo:
      return TextosCobro.porMetroLineal(x);
    case BaseSimple.peso:
      return TextosCobro.porKiloAcero(x);
    case BaseSimple.hojas:
      return TextosCobro.porHoja(x);
    case BaseSimple.pintura:
      return TextosCobro.porMetroPintado(x);
    case BaseSimple.uniones:
      return TextosCobro.porUnion(x);
    case BaseSimple.cortes:
      return TextosCobro.porCorte(x);
    case BaseSimple.material:
      return _sobre(
        v,
        n,
        cap: TextosCobro.elMaterialComprado,
        min: TextosCobro.queMaterialComprado,
      );
    case BaseSimple.herrajes:
      return _sobre(
        v,
        n,
        cap: TextosCobro.losHerrajes,
        min: TextosCobro.queHerrajes,
      );
    case BaseSimple.dato:
      return TextosCobro.porCadaDato(x, _minuscula(n.dato(t.dato ?? '')));
    case BaseSimple.sobreMaterial:
      return TextosCobro.sobreLoCobrado(_valor(v, n, dinero: false));
    case BaseSimple.sobreCosto:
      return TextosCobro.deUtilidad(_valor(v, n, dinero: false));
    case BaseSimple.descuento:
      return TextosCobro.deDescuento(_valor(v, n, dinero: false));
    case BaseSimple.impuesto:
      return TextosCobro.deIva(_valor(v, n, dinero: false));
  }
}

/// [cap] y [min] son el mismo artículo con y sin mayúscula inicial
/// ("El material comprado" y "el material comprado").
String _sobre(
  ValorSimple v,
  NombresDeCobro n, {
  required String cap,
  required String min,
}) => switch (v) {
  NumeroSimple(valor: 1) => cap,
  NumeroSimple(:final valor) => TextosCobro.vecesSobre(
    numero(valor, decimales: 4),
    min,
  ),
  PorcentajeSimple(:final porcentaje) => TextosCobro.porcentajeSobre(
    _porcentaje(porcentaje),
    min,
  ),
  TarifaSimple(:final clave) => TextosCobro.capPorTarifa(cap, n.tarifa(clave)),
  MasPorcentaje(:final extra) => TextosCobro.capMas(
    cap,
    _valor(MasPorcentaje(extra), n, dinero: false),
  ),
  PorTipo() => '',
};

/// Un término, con "si es X; si no, Y" cuando el valor depende del tipo.
String describirTermino(TerminoSimple t, NombresDeCobro n) {
  final v = t.valor;
  if (v is! PorTipo) return _frase(t, v, n);
  final partes = <String>[];
  var primero = true;
  for (final e in v.casos.entries) {
    final cuando = TextosCobro.siEs(_minuscula(n.tipo(e.key)));
    final texto = primero ? _frase(t, e.value, n) : _valorCorto(e.value, n);
    partes.add('$texto $cuando');
    primero = false;
  }
  partes.add(TextosCobro.siNo(_valorCorto(v.otro, n)));
  return partes.join('; ');
}

String _valorCorto(ValorSimple v, NombresDeCobro n) => switch (v) {
  NumeroSimple(:final valor) => _pesos(valor),
  _ => _valor(v, n, dinero: false),
};

String _condicion(CondicionSimple c, NombresDeCobro n) => switch (c) {
  Siempre() => '',
  SiActivo(:final nombre) => TextosCobro.soloSi(_minuscula(n.siNo(nombre))),
  SiMayorQueCero(:final nombre) => TextosCobro.soloSiMayorQueCero(
    n.tarifa(nombre),
  ),
};

/// "$1,850 por metro cuadrado si es portón; si no, $1,100", "5 % sobre el
/// material comprado", "$500 fijos + $12 por cada distancia, solo si …".
String describirLinea(LineaSimple l, NombresDeCobro n) {
  final terminos = l.terminos.map((t) => describirTermino(t, n)).join(' + ');
  final cond = _condicion(l.condicion, n);
  return cond.isEmpty ? terminos : '$terminos, $cond';
}

/// Cómo cobra [c] y si hace falta el editor avanzado para cambiarlo.
({String texto, bool avanzado}) describirConcepto(
  Concepto c,
  ReferenciasCobro ref,
  NombresDeCobro nombres,
) {
  final l = ref.lineaDe(c);
  if (l != null) return (texto: describirLinea(l, nombres), avanzado: false);
  final cond = c.condicion;
  final texto = (cond == null || cond.trim().isEmpty)
      ? c.formula
      : TextosCobro.formulaSoloSi(c.formula, cond);
  return (texto: texto, avanzado: true);
}

// --- grupos y nombres de las bases -------------------------------------------

enum GrupoBase {
  medida(TextosCobro.grupoMedida),
  manoObra(TextosCobro.grupoManoObra),
  material(TextosCobro.grupoMaterial),
  porcentajes(TextosCobro.grupoPorcentajes),
  fija(TextosCobro.grupoFija),
  dato(TextosCobro.grupoDato);

  const GrupoBase(this.nombre);
  final String nombre;
}

GrupoBase grupoDe(BaseSimple b) => switch (b) {
  BaseSimple.area ||
  BaseSimple.largo ||
  BaseSimple.peso ||
  BaseSimple.hojas ||
  BaseSimple.pintura => GrupoBase.medida,
  BaseSimple.uniones || BaseSimple.cortes => GrupoBase.manoObra,
  BaseSimple.material || BaseSimple.herrajes => GrupoBase.material,
  BaseSimple.sobreMaterial ||
  BaseSimple.sobreCosto ||
  BaseSimple.descuento ||
  BaseSimple.impuesto => GrupoBase.porcentajes,
  BaseSimple.fija => GrupoBase.fija,
  BaseSimple.dato => GrupoBase.dato,
};

String nombreDeBase(BaseSimple b) => switch (b) {
  BaseSimple.fija => TextosCobro.baseFija,
  BaseSimple.area => TextosCobro.baseArea,
  BaseSimple.largo => TextosCobro.baseLargo,
  BaseSimple.peso => TextosCobro.basePeso,
  BaseSimple.hojas => TextosCobro.baseHojas,
  BaseSimple.pintura => TextosCobro.basePintura,
  BaseSimple.uniones => TextosCobro.baseUniones,
  BaseSimple.cortes => TextosCobro.baseCortes,
  BaseSimple.material => TextosCobro.baseMaterial,
  BaseSimple.herrajes => TextosCobro.baseHerrajes,
  BaseSimple.dato => TextosCobro.baseDato,
  BaseSimple.sobreMaterial => TextosCobro.baseSobreMaterial,
  BaseSimple.sobreCosto => TextosCobro.baseSobreCosto,
  BaseSimple.descuento => TextosCobro.baseDescuento,
  BaseSimple.impuesto => TextosCobro.baseImpuesto,
};

String nombreDeCategoria(Categoria c) => switch (c) {
  Categoria.material => TextosCobro.catMaterial,
  Categoria.manoObra => TextosCobro.catManoObra,
  Categoria.global => TextosCobro.catGlobal,
  Categoria.extra => TextosCobro.catExtra,
  Categoria.utilidad => TextosCobro.catUtilidad,
  Categoria.descuento => TextosCobro.catDescuento,
  Categoria.impuesto => TextosCobro.catImpuesto,
  Categoria.auxiliar => TextosCobro.catAuxiliar,
};

String textoDeProblemaLinea(ProblemaLinea p) => switch (p) {
  ProblemaLinea.sinNombre => TextosCobro.probSinNombre,
  ProblemaLinea.sinTerminos => TextosCobro.probSinTerminos,
  ProblemaLinea.valorNegativo => TextosCobro.probValorNegativo,
  ProblemaLinea.valorNoFinito => TextosCobro.probValorNoFinito,
  ProblemaLinea.porcentajeFueraDeRango =>
    TextosCobro.probPorcentajeFueraDeRango,
  ProblemaLinea.baseNoVaConOtras => TextosCobro.probBaseNoVaConOtras,
  ProblemaLinea.categoriaNoPermitida => TextosCobro.probCategoriaNoPermitida,
  ProblemaLinea.faltaDato => TextosCobro.probFaltaDato,
  ProblemaLinea.valorNoPermitido => TextosCobro.probValorNoPermitido,
};

// --- errores de una fórmula --------------------------------------------------

/// Lo que se le dice al usuario de un error de fórmula y qué tramo del texto
/// marcar (`inicio` y `fin`, `null` si no hay lugar que señalar).
class ErrorDeFormula {
  const ErrorDeFormula(this.mensaje, {this.inicio, this.fin});

  final String mensaje;
  final int? inicio;
  final int? fin;

  bool get tieneLugar => inicio != null;
}

bool _esLetraRara(String c) =>
    c.isNotEmpty && RegExp(r'^\p{L}$', unicode: true).hasMatch(c);

/// Traduce un error de `MOTOR_RECETAS.md` §2.5 a lo que escribió el usuario.
/// [formula] es el texto donde ocurrió.
ErrorDeFormula explicarErrorDeFormula({
  required String codigo,
  String? detalle,
  int? posicion,
  String formula = '',
}) {
  final d = detalle ?? '';
  switch (codigo) {
    case 'sintaxis':
      return _sintaxis(d, posicion, formula);
    case 'variable_desconocida':
      return ErrorDeFormula(
        TextosCobro.noConozco(d),
        inicio: posicion,
        fin: posicion == null ? null : posicion + d.length,
      );
    case 'funcion_desconocida':
      return ErrorDeFormula(
        TextosCobro.noConozcoOperacion(d),
        inicio: posicion,
        fin: posicion == null ? null : posicion + d.length,
      );
    case 'argumentos':
      return ErrorDeFormula(
        d.isEmpty
            ? TextosCobro.argumentosSinNombre
            : TextosCobro.argumentosDe(d),
        inicio: posicion,
        fin: posicion == null ? null : posicion + d.length,
      );
    case 'tipo':
      return const ErrorDeFormula(TextosCobro.errTipo);
    case 'division_entre_cero':
      return const ErrorDeFormula(TextosCobro.errDivision);
    case 'no_finito':
      return const ErrorDeFormula(TextosCobro.errNoFinito);
    case 'articulo_desconocido':
      return ErrorDeFormula(
        d.isEmpty
            ? TextosCobro.errMaterialSinNombre
            : TextosCobro.errMaterial(d),
      );
  }
  return ErrorDeFormula(mensajeDeCodigo(codigo, detalle: detalle));
}

ErrorDeFormula _sintaxis(String d, int? pos, String formula) {
  final fin = pos ?? formula.length;
  ErrorDeFormula en(String m, {int? largo}) =>
      ErrorDeFormula(m, inicio: fin, fin: fin + (largo ?? d.length));
  if (d.isEmpty) {
    // El texto se acabó antes de tiempo.
    final abiertos = '('.allMatches(formula).length;
    final cerrados = ')'.allMatches(formula).length;
    final m = abiertos > cerrados
        ? TextosCobro.errFaltaParentesis
        : TextosCobro.errIncompleta;
    return ErrorDeFormula(m, inicio: formula.length, fin: formula.length);
  }
  if (d == '"' || d == "'") {
    return en(TextosCobro.errComillas, largo: formula.length - fin);
  }
  if (d == ',' && fin > 0 && fin < formula.length - 1) {
    final antes = formula[fin - 1];
    final despues = formula[fin + 1];
    if (RegExp(r'\d').hasMatch(antes) && RegExp(r'\d').hasMatch(despues)) {
      return en(TextosCobro.errPuntoDecimal);
    }
  }
  if (d == '.') {
    return en(TextosCobro.errPunto);
  }
  if (d == ')') return en(TextosCobro.errSobraParentesis);
  if (_esLetraRara(d)) {
    return en(TextosCobro.errSinAcentos);
  }
  if (d == '(' || d == ',') return en(TextosCobro.errNoEsperaba(d));
  return en(TextosCobro.errNoEntiendo(d));
}

/// Primer error de [texto] como fórmula o condición: sintaxis y nombres. Los
/// errores que dependen de los valores (división entre cero…) los da la vista
/// previa. [conocidos] son los nombres de tarifas, datos y renglones.
ErrorDeFormula? revisarTextoDeFormula(
  String texto, {
  required Set<String> conocidos,
}) {
  if (texto.trim().isEmpty) return null;
  final Nodo arbol;
  try {
    arbol = analizarFormula(texto);
  } on ErrorMotor catch (e) {
    return explicarErrorDeFormula(
      codigo: e.codigo,
      detalle: e.detalle,
      posicion: e.posicion,
      formula: texto,
    );
  }
  final usados = nombresDe(arbol);
  for (final f in usados.funciones.entries) {
    if (!funcionesFormula.contains(f.key)) {
      return explicarErrorDeFormula(
        codigo: 'funcion_desconocida',
        detalle: f.key,
        posicion: f.value,
        formula: texto,
      );
    }
  }
  final propios = {...cantidadesEstandar, ...agregados, 'tipo', ...conocidos};
  for (final v in usados.variables.entries) {
    if (!propios.contains(v.key) && !v.key.startsWith('x_')) {
      return explicarErrorDeFormula(
        codigo: 'variable_desconocida',
        detalle: v.key,
        posicion: v.value,
        formula: texto,
      );
    }
  }
  return null;
}

/// Lo que dice la vista previa de un problema de la forma de cobrar [r].
String describirProblemaDeCobro(Problema p, Receta r) {
  if (p.codigo == 'ciclo') {
    final claves = (p.detalle ?? '').split(', ');
    final nombres = [
      for (final c in r.conceptos)
        if (claves.contains(c.clave)) c.nombre,
    ];
    return TextosCobro.errCiclo(nombres.join(', '));
  }
  final cuerpo = _codigosDeFormula.contains(p.codigo)
      ? explicarErrorDeFormula(
          codigo: p.codigo,
          detalle: p.detalle,
          posicion: p.posicion,
          formula: _formulaDe(p, r),
        ).mensaje
      : mensajeDeCodigo(p.codigo, detalle: p.detalle);
  final nombre = nombreDeRenglon(p.lugar, r);
  return nombre == null ? cuerpo : TextosCobro.enRenglon(nombre, cuerpo);
}

const Set<String> _codigosDeFormula = {
  'sintaxis',
  'variable_desconocida',
  'funcion_desconocida',
  'argumentos',
  'tipo',
  'division_entre_cero',
  'no_finito',
  'articulo_desconocido',
};

final RegExp _lugarConcepto = RegExp(r'^conceptos\[(\d+)\](?:\.(\w+))?');

/// El nombre del renglón que cita un `lugar` como `conceptos[2].formula`.
String? nombreDeRenglon(String? lugar, Receta r) {
  final m = lugar == null ? null : _lugarConcepto.firstMatch(lugar);
  if (m == null) return null;
  final i = int.parse(m.group(1)!);
  return i < r.conceptos.length ? r.conceptos[i].nombre : null;
}

String _formulaDe(Problema p, Receta r) {
  final m = p.lugar == null ? null : _lugarConcepto.firstMatch(p.lugar!);
  if (m == null) return '';
  final i = int.parse(m.group(1)!);
  if (i >= r.conceptos.length) return '';
  final c = r.conceptos[i];
  return m.group(2) == 'condicion' ? (c.condicion ?? '') : c.formula;
}

/// Mensaje de un error al guardar una forma de cobrar: con el renglón si se
/// sabe cuál es.
String mensajeDeErrorDeForma(Object e, Receta r) {
  if (e is ErrorMotor) {
    return describirProblemaDeCobro(
      Problema(
        e.codigo,
        detalle: e.detalle,
        posicion: e.posicion,
        lugar: e.lugar,
      ),
      r,
    );
  }
  return mensajeDeError(e);
}

/// `true` si [v] se muestra como dinero.
bool baseEsDinero(BaseSimple b) => switch (b) {
  BaseSimple.material || BaseSimple.herrajes => false,
  _ => !b.esPorcentaje,
};

/// Texto del valor actual de una tarifa, para elegirla de la lista.
String etiquetaDeTarifa(Tarifa t) => '${t.nombre} (${textoValorTarifa(t)})';
