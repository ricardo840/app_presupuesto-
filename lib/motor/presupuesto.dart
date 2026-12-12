/// La puerta de entrada del motor: de la plantilla y sus medidas al precio
/// (`docs/ARQUITECTURA.md` §3). Es el único punto de cálculo de la app.
library;

import 'package:collection/collection.dart';

import 'catalogo/catalogo.dart';
import 'error_motor.dart';
import 'lectura_json.dart';
import 'medicion/medir.dart';
import 'medicion/modelo.dart';
import 'plantillas/registro.dart';
import 'plantillas/registro_estandar.dart';
import 'plantillas/validacion.dart';
import 'problema.dart';
import 'recetas/evaluacion.dart';
import 'recetas/evaluar_receta.dart';
import 'recetas/receta.dart';

const DeepCollectionEquality _igualdad = DeepCollectionEquality();

/// Copia profunda e inmodificable de un valor de JSON.
Object? _congelar(Object? v) {
  if (v is Map) {
    return Map<String, Object?>.unmodifiable({
      for (final e in v.entries) '${e.key}': _congelar(e.value),
    });
  }
  if (v is List) return List<Object?>.unmodifiable(v.map(_congelar));
  return v;
}

Map<String, Object?> _congelarMapa(Map<String, Object?> m) =>
    _congelar(m)! as Map<String, Object?>;

/// Todo lo que hace falta para calcular un presupuesto. Se escribe y se lee
/// como el `entrada` de la instantánea (`docs/MODELO_DE_DATOS.md` §4).
class EntradaPresupuesto {
  /// Los mapas se copian y quedan inmodificables.
  EntradaPresupuesto({
    required this.plantilla,
    required Map<String, Object?> parametros,
    required Map<String, Object?> datosTrabajo,
    required this.catalogo,
    required Map<String, Object?> parametrosUsuario,
    required this.receta,
    required this.ajustes,
  }) : parametros = _congelarMapa(parametros),
       datosTrabajo = _congelarMapa(datosTrabajo),
       parametrosUsuario = _congelarMapa(parametrosUsuario);

  /// Lee la entrada de una instantánea. Un campo ausente o de otro tipo da
  /// `entrada_invalida` con la ruta en `detalle`; los errores propios de
  /// receta, ajustes y artículos pasan tal cual.
  factory EntradaPresupuesto.fromJson(Map<String, Object?> json) {
    final plantilla = json['plantilla'];
    if (plantilla is! String) _invalida('plantilla');
    final parametros = _mapaEn(json, 'parametros');
    final datos = _mapaEn(json, 'datos_trabajo', opcional: true);
    final ajustes = _mapaEn(json, 'ajustes', opcional: true);
    final receta = _mapaEn(json, 'receta');
    final usuario = _mapaEn(json, 'parametros_usuario');
    final catalogo = _mapaEn(json, 'catalogo');
    return EntradaPresupuesto(
      plantilla: plantilla,
      parametros: parametros,
      datosTrabajo: datos,
      catalogo: _leerCatalogo(catalogo),
      parametrosUsuario: usuario,
      receta: Receta.fromJson(receta),
      ajustes: Ajustes.fromJson(ajustes),
    );
  }

  /// Id de la plantilla (`porton_abatible`).
  final String plantilla;

  /// Medidas y materiales de la plantilla; longitudes en mm.
  final Map<String, Object?> parametros;

  /// Campos del trabajo (`con_instalacion`, `distancia_km`…).
  final Map<String, Object?> datosTrabajo;

  /// Artículos y constantes vigentes, o los de una instantánea.
  final Catalogo catalogo;

  /// Tarifas y rendimientos del usuario, en el valor que usan las fórmulas.
  final Map<String, Object?> parametrosUsuario;

  /// Forma de cobrar.
  final Receta receta;

  /// Ajustes de este presupuesto.
  final Ajustes ajustes;

  EntradaPresupuesto copyWith({
    String? plantilla,
    Map<String, Object?>? parametros,
    Map<String, Object?>? datosTrabajo,
    Catalogo? catalogo,
    Map<String, Object?>? parametrosUsuario,
    Receta? receta,
    Ajustes? ajustes,
  }) => EntradaPresupuesto(
    plantilla: plantilla ?? this.plantilla,
    parametros: parametros ?? this.parametros,
    datosTrabajo: datosTrabajo ?? this.datosTrabajo,
    catalogo: catalogo ?? this.catalogo,
    parametrosUsuario: parametrosUsuario ?? this.parametrosUsuario,
    receta: receta ?? this.receta,
    ajustes: ajustes ?? this.ajustes,
  );

  Map<String, Object?> toJson() => {
    'plantilla': plantilla,
    'parametros': parametros,
    'datos_trabajo': datosTrabajo,
    'ajustes': ajustes.toJson(),
    'receta': receta.toJson(),
    'parametros_usuario': parametrosUsuario,
    'catalogo': catalogo.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is EntradaPresupuesto &&
      other.plantilla == plantilla &&
      _igualdad.equals(other.parametros, parametros) &&
      _igualdad.equals(other.datosTrabajo, datosTrabajo) &&
      other.catalogo == catalogo &&
      _igualdad.equals(other.parametrosUsuario, parametrosUsuario) &&
      other.receta == receta &&
      other.ajustes == ajustes;

  @override
  int get hashCode => Object.hash(
    plantilla,
    _igualdad.hash(parametros),
    _igualdad.hash(datosTrabajo),
    catalogo,
    _igualdad.hash(parametrosUsuario),
    receta,
    ajustes,
  );
}

Never _invalida(String ruta) =>
    throw ErrorMotor('entrada_invalida', detalle: ruta);

/// Mapa con claves de texto; ausente da `{}` si [opcional].
Map<String, Object?> _mapaEn(
  Map<String, Object?> json,
  String campo, {
  bool opcional = false,
  String base = '',
}) {
  final ruta = base.isEmpty ? campo : '$base.$campo';
  final v = json[campo];
  if (v == null && opcional) return const {};
  if (v is! Map || v.keys.any((k) => k is! String)) _invalida(ruta);
  return v.cast<String, Object?>();
}

/// Revisa la forma del catálogo antes de dárselo a `Catalogo.fromJson`, que
/// asume tipos correctos.
Catalogo _leerCatalogo(Map<String, Object?> json) {
  final constantes = _mapaEn(
    json,
    'constantes',
    opcional: true,
    base: 'catalogo',
  );
  for (final k in const ['densidad_kg_m3', 'kerf_mm', 'desperdicio_lamina']) {
    final v = constantes[k];
    if (v != null && (v is! num || !v.isFinite)) {
      _invalida('catalogo.constantes.$k');
    }
  }
  final lista = json['articulos'];
  if (lista is! List) _invalida('catalogo.articulos');
  for (var i = 0; i < lista.length; i++) {
    final a = lista[i];
    if (a is! Map || a.keys.any((k) => k is! String)) {
      _invalida('catalogo.articulos[$i]');
    }
  }
  return Catalogo.fromJson({'constantes': constantes, 'articulos': lista});
}

/// Lo que devuelve [calcularPresupuesto]: según hasta dónde se llegó, algunas
/// partes son `null` y los [problemas] dicen por qué.
class ResultadoPresupuesto {
  ResultadoPresupuesto({
    required List<Problema> problemas,
    this.modelo,
    this.medicion,
    this.evaluacion,
  }) : problemas = List.unmodifiable(problemas);

  /// Errores primero por etapa y al final las advertencias de la medición.
  final List<Problema> problemas;
  final ModeloPiezas? modelo;
  final Medicion? medicion;
  final Evaluacion? evaluacion;

  /// Lee un resultado escrito con [toJson], sin recalcular. Un dato mal
  /// formado da `resultado_invalido` con su ruta en `detalle`; la evaluación
  /// da `evaluacion_invalida`.
  factory ResultadoPresupuesto.fromJson(Map<String, Object?> json) {
    final lista = listaJson(json['problemas'], 'problemas');
    final modelo = json['modelo'];
    final medicion = json['medicion'];
    final evaluacion = json['evaluacion'];
    return ResultadoPresupuesto(
      problemas: [
        for (var i = 0; i < lista.length; i++)
          Problema.fromJson(
            mapaJson(lista[i], 'problemas[$i]'),
            'problemas[$i]',
          ),
      ],
      modelo: modelo == null
          ? null
          : ModeloPiezas.fromJson(mapaJson(modelo, 'modelo'), 'modelo'),
      medicion: medicion == null
          ? null
          : Medicion.fromJson(mapaJson(medicion, 'medicion'), 'medicion'),
      evaluacion: evaluacion == null
          ? null
          : Evaluacion.fromJson(mapaJson(evaluacion, 'evaluacion')),
    );
  }

  bool get hayErrores => problemas.any((p) => p.esError);

  Map<String, Object?> toJson() => {
    'problemas': [for (final p in problemas) p.toJson()],
    'modelo': modelo?.toJson(),
    'medicion': medicion?.toJson(),
    'evaluacion': evaluacion?.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is ResultadoPresupuesto &&
      _igualdad.equals(problemas, other.problemas) &&
      other.modelo == modelo &&
      other.medicion == medicion &&
      other.evaluacion == evaluacion;

  @override
  int get hashCode =>
      Object.hash(_igualdad.hash(problemas), modelo, medicion, evaluacion);
}

Problema _deError(ErrorMotor e) => Problema(
  e.codigo,
  detalle: e.detalle,
  posicion: e.posicion,
  lugar: e.lugar,
);

Problema _deAdvertencia(Advertencia a) {
  final articulo = a.datos['articulo'];
  return Problema(
    a.codigo,
    gravedad: Gravedad.advertencia,
    detalle: articulo == null ? null : '$articulo',
    datos: a.datos,
  );
}

/// Calcula el presupuesto completo. Nunca lanza por un dato del usuario: los
/// errores esperados regresan en `problemas`. Sin [plantillas], usa el
/// registro estándar.
ResultadoPresupuesto calcularPresupuesto(
  EntradaPresupuesto entrada, {
  RegistroPlantillas? plantillas,
}) {
  final problemas = <Problema>[];
  ResultadoPresupuesto cierre({
    ModeloPiezas? modelo,
    Medicion? medicion,
    Evaluacion? evaluacion,
  }) {
    final avisos = medicion?.advertencias ?? modelo?.advertencias ?? const [];
    return ResultadoPresupuesto(
      problemas: [...problemas, for (final a in avisos) _deAdvertencia(a)],
      modelo: modelo,
      medicion: medicion,
      evaluacion: evaluacion,
    );
  }

  final constante = entrada.catalogo.constantes.fueraDeRango;
  if (constante != null) {
    problemas.add(
      Problema(
        'constante_invalida',
        detalle: constante,
        lugar: 'catalogo.constantes.$constante',
      ),
    );
    return cierre();
  }

  final registro = plantillas ?? plantillasEstandar;
  final ResultadoPlantilla generada;
  try {
    generada = aplicarPlantilla(
      registro.porId(entrada.plantilla),
      entrada.parametros,
      entrada.catalogo,
    );
  } on ErrorMotor catch (e) {
    problemas.add(_deError(e));
    return cierre();
  }
  problemas.addAll(generada.problemas);
  final modelo = generada.modelo;
  if (modelo == null) return cierre();

  final Medicion medicion;
  try {
    medicion = medir(modelo, entrada.catalogo);
  } on ErrorMotor catch (e) {
    problemas.add(_deError(e));
    return cierre(modelo: modelo);
  }

  try {
    final evaluacion = evaluarReceta(
      receta: entrada.receta,
      medicion: medicion,
      catalogo: entrada.catalogo,
      parametros: entrada.parametrosUsuario,
      datosTrabajo: entrada.datosTrabajo,
      tipo: entrada.plantilla,
      ajustes: entrada.ajustes,
    );
    return cierre(modelo: modelo, medicion: medicion, evaluacion: evaluacion);
  } on ErrorMotor catch (e) {
    problemas.add(_deError(e));
    return cierre(modelo: modelo, medicion: medicion);
  }
}
