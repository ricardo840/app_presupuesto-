/// Lógica pura del formulario generado: qué campos se ven, con qué valores
/// empiezan, en qué unidad se capturan y qué mensaje lleva cada problema.
/// Nada de widgets: se prueba sin interfaz.
library;

import '../../motor/catalogo/articulo.dart';
import '../../motor/catalogo/pulgadas.dart';
import '../../motor/plantillas/plantilla.dart';
import '../../motor/problema.dart';
import '../formato.dart';
import '../textos.dart';
import 'textos_presupuesto.dart';

/// Los parámetros con su valor o, si falta, su defecto: así evalúa el motor
/// las condiciones de `requeridoSi`.
Map<String, Object?> completar(
  List<ParametroDef> esquema,
  Map<String, Object?> valores,
) => {for (final d in esquema) d.clave: valores[d.clave] ?? d.defecto};

/// Si el campo se muestra y se exige con estos valores.
bool esVisible(ParametroDef d, Map<String, Object?> completos) =>
    d.requeridoSi?.seCumple(completos) ?? true;

/// Valores con que empieza un trabajo: los defectos del esquema (longitudes
/// como decimales); los materiales quedan vacíos y los pone el controlador.
Map<String, Object?> valoresPorDefecto(List<ParametroDef> esquema) => {
  for (final d in esquema)
    if (d.defecto != null)
      d.clave: d.tipo == TipoParametro.longitud
          ? (d.defecto! as num).toDouble()
          : d.defecto,
};

/// Un elemento recién agregado a una lista: los defectos de sus campos y,
/// en un entero sin defecto, su mínimo; lo demás queda sin valor.
Map<String, Object?> elementoNuevo(ParametroDef lista) => {
  for (final c in lista.campos)
    c.clave: c.defecto != null
        ? (c.tipo == TipoParametro.longitud
              ? (c.defecto! as num).toDouble()
              : c.defecto)
        : (c.tipo == TipoParametro.entero ? c.min?.toInt() : null),
};

/// El elemento ya lleva algo capturado además de lo que traía al nacer.
bool elementoConDatos(ParametroDef lista, Map<String, Object?> elemento) {
  final base = elementoNuevo(lista);
  return lista.campos.any((c) {
    final v = elemento[c.clave];
    return v != null && v != base[c.clave];
  });
}

/// Los elementos de una lista como mapas; lo que no sea un mapa se ignora.
List<Map<String, Object?>> elementosDe(Object? valor) => [
  if (valor is List)
    for (final e in valor)
      if (e is Map) e.cast<String, Object?>(),
];

/// Lo que viene de la base (JSON) llevado a los tipos del formulario.
Object? normalizarValor(ParametroDef d, Object? v) {
  if (v == null) return null;
  return switch (d.tipo) {
    TipoParametro.longitud => v is num ? v.toDouble() : null,
    TipoParametro.entero => v is num ? v.toInt() : null,
    TipoParametro.articulo ||
    TipoParametro.opcion ||
    TipoParametro.texto => v is String ? v : null,
    TipoParametro.booleano => v is bool ? v : null,
    TipoParametro.lista => v is List ? v : null,
  };
}

/// Unidad en que se captura una longitud: la elegida en Ajustes. Con medidas
/// métricas, lo que llega a lo mucho a 1 m va en centímetros; en pulgadas
/// todo va en pulgadas, como en la cinta.
UnidadMedida unidadDe(ParametroDef d, UnidadMedida preferida) {
  if (preferida == UnidadMedida.pulgadas) return preferida;
  final max = d.max;
  return (max != null && max <= 1000) ? UnidadMedida.centimetros : preferida;
}

/// El artículo sirve para este parámetro (tipo y familia).
bool cumpleFiltro(ParametroDef d, Articulo a) =>
    (d.tiposArticulo.isEmpty || d.tiposArticulo.contains(a.tipo)) &&
    (d.familias.isEmpty ||
        (a.familia != null && d.familias.contains(a.familia)));

/// "Reja de ventana 47 1/4 × 39 3/8\"" o "Reja de ventana 1.20 × 1.00 m",
/// en la unidad elegida; sin medidas entendibles, solo el nombre.
String tituloAutomatico(
  String nombre,
  Map<String, Object?> valores, {
  required UnidadMedida unidad,
}) {
  final ancho = valores['ancho'];
  final alto = valores['alto'];
  if (ancho is num && alto is num) {
    final fin = unidad == UnidadMedida.pulgadas ? '"' : ' ${unidad.sufijo}';
    return '$nombre ${textoMedida(ancho.toDouble(), unidad)} × '
        '${textoMedida(alto.toDouble(), unidad)}$fin';
  }
  return nombre;
}

/// El título es el automático en alguna unidad: si se cambió la unidad en
/// Ajustes, el de antes sigue sin contar como escrito a mano.
bool esTituloAutomatico(
  String titulo,
  String nombre,
  Map<String, Object?> valores,
) => UnidadMedida.values.any(
  (u) => titulo == tituloAutomatico(nombre, valores, unidad: u),
);

/// Clave del parámetro de primer nivel al que se refiere un problema
/// (`piezas[2].largo` → `piezas`).
String? claveDeProblema(Problema p) {
  final r = p.parametro;
  if (r == null) return null;
  return r.split(RegExp(r'[\[.]')).first;
}

String _num(num v) => numero(v.toDouble());

/// Límite de un rango en pulgadas, al dieciseisavo que queda dentro: el
/// mínimo hacia arriba y el máximo hacia abajo, para que lo que dice el
/// mensaje sí se pueda escribir.
double _dentro(num mm, {required bool minimo}) {
  final s = mm / mmPorPulgada * 16;
  final n = minimo ? (s - 1e-9).ceil() : (s + 1e-9).floor();
  return n * mmPorPulgada / 16;
}

/// Mensaje de un problema de un campo, en la unidad que se ve.
String mensajeDeCampo(Problema p, ParametroDef d, UnidadMedida unidad) {
  switch (p.codigo) {
    case 'fuera_de_rango':
      if (d.tipo == TipoParametro.longitud) {
        final pulg = unidad == UnidadMedida.pulgadas;
        // En métrico la unidad va una vez, al final: "entre 0.20 y 6.00 m".
        String sin(num v, bool minimo) => pulg
            ? medida(_dentro(v, minimo: minimo), unidad: unidad)
            : textoMedida(v.toDouble(), unidad);
        String con(num v, bool minimo) =>
            pulg ? sin(v, minimo) : medida(v.toDouble(), unidad: unidad);
        if (d.min != null && d.max != null) {
          return TextosPresupuesto.entreMedidas(
            sin(d.min!, true),
            con(d.max!, false),
          );
        }
        if (d.min != null) {
          return TextosPresupuesto.almenosMedida(con(d.min!, true));
        }
        if (d.max != null) {
          return TextosPresupuesto.amasMedida(con(d.max!, false));
        }
      }
      if (d.tipo == TipoParametro.entero && d.min != null && d.max != null) {
        return TextosPresupuesto.entreNumeros(_num(d.min!), _num(d.max!));
      }
      if (d.tipo == TipoParametro.opcion) return TextosPresupuesto.eligeOpcion;
      return mensajeDeCodigo(p.codigo);
    case 'valor_invalido':
      return switch (d.tipo) {
        TipoParametro.longitud =>
          unidad == UnidadMedida.pulgadas
              ? TextosPresupuesto.escribePulgadas
              : TextosPresupuesto.escribeMedida,
        TipoParametro.entero => TextosPresupuesto.escribeEntero,
        TipoParametro.texto => TextosPresupuesto.escribeTexto,
        TipoParametro.opcion => TextosPresupuesto.eligeOpcion,
        TipoParametro.articulo => TextosPresupuesto.elige(d.etiqueta),
        _ => mensajeDeCodigo(p.codigo),
      };
    case 'parametro_faltante':
      return d.tipo == TipoParametro.articulo
          ? TextosPresupuesto.elige(d.etiqueta)
          : TextosPresupuesto.falta(d.etiqueta);
    case 'articulo_desconocido':
      return TextosPresupuesto.materialNoExiste;
    case 'familia_no_permitida':
      return TextosPresupuesto.materialNoSirve;
    default:
      return mensajeDeCodigo(p.codigo);
  }
}

/// Mensaje de un campo que se quedó sin valor entendible.
String mensajeDeVacio(ParametroDef d, UnidadMedida unidad) => switch (d.tipo) {
  TipoParametro.longitud =>
    unidad == UnidadMedida.pulgadas
        ? TextosPresupuesto.escribePulgadas
        : TextosPresupuesto.escribeMedida,
  TipoParametro.entero => TextosPresupuesto.escribeEntero,
  TipoParametro.texto => TextosPresupuesto.escribeTexto,
  TipoParametro.articulo => TextosPresupuesto.elige(d.etiqueta),
  TipoParametro.opcion => TextosPresupuesto.eligeOpcion,
  _ => TextosPresupuesto.falta(d.etiqueta),
};

/// Lo que el formulario muestra de los problemas.
class ErroresFormulario {
  const ErroresFormulario({
    this.porCampo = const {},
    this.generales = const [],
    this.avisos = const [],
    this.faltan = false,
  });

  /// Mensaje por clave de parámetro (o `datos:<clave>` en los datos del
  /// trabajo).
  final Map<String, String> porCampo;

  /// Errores que no son de un campo (la forma de cobrar, un cálculo).
  final List<String> generales;

  /// Advertencias, que no quitan el total.
  final List<String> avisos;

  /// Todos los errores son datos que faltan (y no medidas mal puestas).
  final bool faltan;

  int get cantidad => porCampo.length + generales.length;
  bool get hayErrores => cantidad > 0;
}

/// Junta los problemas del motor y los campos sin valor en lo que se pinta.
ErroresFormulario resumirErrores({
  required List<ParametroDef> esquema,
  required List<Problema> problemas,
  required Set<String> vacios,
  required Set<String> datosVacios,
  required UnidadMedida unidadPreferida,
}) {
  final porClave = {for (final d in esquema) d.clave: d};
  final porCampo = <String, String>{};
  final generales = <String>[];
  final avisos = <String>[];
  var soloFaltan = true;

  for (final d in esquema) {
    if (vacios.contains(d.clave)) {
      porCampo[d.clave] = mensajeDeVacio(d, _u(d, unidadPreferida));
    }
  }
  for (final c in datosVacios) {
    porCampo['datos:$c'] = TextosPresupuesto.escribeNumero;
    soloFaltan = false;
  }
  for (final p in problemas) {
    if (!p.esError) {
      final m = mensajeDeCodigo(p.codigo);
      if (!avisos.contains(m)) avisos.add(m);
      continue;
    }
    final clave = claveDeProblema(p);
    final d = clave == null ? null : porClave[clave];
    // Un problema de un elemento (`piezas[2].largo`) va junto a su campo.
    final m = RegExp(r'^(\w+)\[\d+\]\.(\w+)$').firstMatch(p.parametro ?? '');
    final campo = m == null || d == null
        ? null
        : d.campos.where((c) => c.clave == m.group(2)).firstOrNull;
    if (campo != null) {
      if (p.codigo != 'parametro_faltante') soloFaltan = false;
      porCampo.putIfAbsent(
        p.parametro!,
        () => mensajeDeCampo(p, campo, _u(campo, unidadPreferida)),
      );
      continue;
    }
    if (d == null) {
      final m = p.codigo == 'receta_desconocida'
          ? TextosPresupuesto.revisaFormaDeCobrar
          : mensajeDeCodigo(p.codigo);
      if (!generales.contains(m)) generales.add(m);
      soloFaltan = false;
      continue;
    }
    if (p.codigo != 'parametro_faltante') soloFaltan = false;
    // Un campo sin valor ya tiene su mensaje; el primer problema manda.
    porCampo.putIfAbsent(
      d.clave,
      () => mensajeDeCampo(p, d, _u(d, unidadPreferida)),
    );
  }
  return ErroresFormulario(
    porCampo: porCampo,
    generales: generales,
    avisos: avisos,
    faltan: soloFaltan && (porCampo.isNotEmpty || generales.isNotEmpty),
  );
}

UnidadMedida _u(ParametroDef d, UnidadMedida p) =>
    d.tipo == TipoParametro.longitud ? unidadDe(d, p) : p;
