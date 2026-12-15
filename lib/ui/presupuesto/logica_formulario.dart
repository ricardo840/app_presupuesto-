/// Lógica pura del formulario generado: qué campos se ven, con qué valores
/// empiezan, en qué unidad se capturan y qué mensaje lleva cada problema.
/// Nada de widgets: se prueba sin interfaz.
library;

import '../../motor/catalogo/articulo.dart';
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

/// Unidad en que se captura una longitud: hasta 1 m de máximo, centímetros;
/// el resto, la unidad elegida en Ajustes.
UnidadMedida unidadDe(ParametroDef d, UnidadMedida preferida) {
  final max = d.max;
  return (max != null && max <= 1000) ? UnidadMedida.centimetros : preferida;
}

/// Lo guardado en el ajuste `unidades`; lo ausente o raro cuenta como metros.
UnidadMedida unidadDeAjuste(Object? valor) => switch (valor) {
  'centimetros' => UnidadMedida.centimetros,
  'milimetros' => UnidadMedida.milimetros,
  _ => UnidadMedida.metros,
};

/// El artículo sirve para este parámetro (tipo y familia).
bool cumpleFiltro(ParametroDef d, Articulo a) =>
    (d.tiposArticulo.isEmpty || d.tiposArticulo.contains(a.tipo)) &&
    (d.familias.isEmpty ||
        (a.familia != null && d.familias.contains(a.familia)));

/// "Reja de ventana 1.20 × 1.00 m"; sin medidas entendibles, solo el nombre.
String tituloAutomatico(String nombre, Map<String, Object?> valores) {
  final ancho = valores['ancho'];
  final alto = valores['alto'];
  if (ancho is num && alto is num) {
    return '$nombre ${textoMedida(ancho.toDouble(), UnidadMedida.metros)} × '
        '${textoMedida(alto.toDouble(), UnidadMedida.metros)} m';
  }
  return nombre;
}

/// Clave del parámetro de primer nivel al que se refiere un problema
/// (`piezas[2].largo` → `piezas`).
String? claveDeProblema(Problema p) {
  final r = p.parametro;
  if (r == null) return null;
  return r.split(RegExp(r'[\[.]')).first;
}

String _num(num v) => numero(v.toDouble());

/// Mensaje de un problema de un campo, en la unidad que se ve.
String mensajeDeCampo(Problema p, ParametroDef d, UnidadMedida unidad) {
  switch (p.codigo) {
    case 'fuera_de_rango':
      if (d.tipo == TipoParametro.longitud) {
        final u = unidad.sufijo;
        String m(num v) => textoMedida(v.toDouble(), unidad);
        if (d.min != null && d.max != null) {
          return TextosPresupuesto.entreMedidas(m(d.min!), m(d.max!), u);
        }
        if (d.min != null) return TextosPresupuesto.almenosMedida(m(d.min!), u);
        if (d.max != null) return TextosPresupuesto.amasMedida(m(d.max!), u);
      }
      if (d.tipo == TipoParametro.entero && d.min != null && d.max != null) {
        return TextosPresupuesto.entreNumeros(_num(d.min!), _num(d.max!));
      }
      if (d.tipo == TipoParametro.opcion) return TextosPresupuesto.eligeOpcion;
      return mensajeDeCodigo(p.codigo);
    case 'valor_invalido':
      return switch (d.tipo) {
        TipoParametro.longitud => TextosPresupuesto.escribeMedida,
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
String mensajeDeVacio(ParametroDef d) => switch (d.tipo) {
  TipoParametro.longitud => TextosPresupuesto.escribeMedida,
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
      porCampo[d.clave] = mensajeDeVacio(d);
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
