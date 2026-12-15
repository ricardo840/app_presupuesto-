/// Estado inmutable del presupuesto que se está editando
/// (`docs/ARQUITECTURA.md` §4.1).
library;

import '../../datos/presupuestos.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/problema.dart';
import '../../motor/recetas/receta.dart' show Ajustes;

/// Qué se está editando: un tipo de trabajo nuevo (`plantilla`) o una opción
/// que ya existe (`proyecto` y `opcion`).
typedef ArgsEdicion = ({String? plantilla, int? proyecto, int? opcion});

/// Cómo va el guardado del borrador.
enum EstadoGuardado { sinCambios, pendiente, guardando, guardado, error }

const Object _igual = Object();

class EstadoEdicion {
  EstadoEdicion({
    this.cargando = true,
    this.errorCarga,
    this.plantilla = '',
    this.nombrePlantilla = '',
    this.proyectoId,
    this.opcionId,
    this.soloLectura = false,
    Map<String, Object?> parametros = const {},
    Map<String, Object?> datosTrabajo = const {},
    this.recetaClave = '',
    this.ajustes = const Ajustes(),
    this.titulo = '',
    this.tituloManual = false,
    Set<String> vacios = const {},
    Set<String> datosVacios = const {},
    this.presupuesto,
    List<Problema> problemas = const [],
    this.guardado = EstadoGuardado.sinCambios,
    this.trabajoPerdido = false,
    this.catalogo,
  }) : parametros = Map.unmodifiable(parametros),
       datosTrabajo = Map.unmodifiable(datosTrabajo),
       vacios = Set.unmodifiable(vacios),
       datosVacios = Set.unmodifiable(datosVacios),
       problemas = List.unmodifiable(problemas);

  /// Mientras se lee el contexto y la opción.
  final bool cargando;

  /// Si no se pudo abrir (plantilla desconocida, opción que no existe).
  final Object? errorCarga;

  /// Identificador y nombre del tipo de trabajo.
  final String plantilla;
  final String nombrePlantilla;

  /// `null` hasta que el primer cambio crea el trabajo.
  final int? proyectoId;
  final int? opcionId;

  /// Opción congelada: se ve, no se cambia.
  final bool soloLectura;

  /// Valores de los campos de la plantilla (longitudes en mm). Un campo sin
  /// valor entendible está en `null`.
  final Map<String, Object?> parametros;

  /// Valores de los campos del trabajo (`null` si el texto no se entiende).
  final Map<String, Object?> datosTrabajo;
  final String recetaClave;

  /// Ajustes solo de este presupuesto (tarifas, renglones fijos y extra).
  final Ajustes ajustes;
  final String titulo;

  /// El usuario escribió su título: deja de seguir a las medidas.
  final bool tituloManual;

  /// Claves de campos visibles que no tienen valor.
  final Set<String> vacios;
  final Set<String> datosVacios;

  /// `null` mientras algún campo no tenga valor: no se calcula con lo que
  /// no está en pantalla.
  final PresupuestoDeOpcion? presupuesto;

  /// Errores y advertencias del cálculo.
  final List<Problema> problemas;
  final EstadoGuardado guardado;

  /// El trabajo ya no existe en la base: no se reintenta y se ofrece
  /// guardarlo como uno nuevo.
  final bool trabajoPerdido;

  /// Catálogo del contexto de cálculo (incluye materiales desactivados), para
  /// poner nombre a un material mientras la lista de activos carga.
  final Catalogo? catalogo;

  bool get hayErrores =>
      vacios.isNotEmpty ||
      datosVacios.isNotEmpty ||
      problemas.any((p) => p.esError);

  /// Total en centavos; `null` si hay errores o falta algún dato.
  int? get totalCentavos {
    final p = presupuesto;
    if (p == null || p.resultado.hayErrores) return null;
    return p.resultado.evaluacion?.total;
  }

  EstadoEdicion copyWith({
    bool? cargando,
    Object? errorCarga = _igual,
    String? plantilla,
    String? nombrePlantilla,
    Object? proyectoId = _igual,
    Object? opcionId = _igual,
    bool? soloLectura,
    Map<String, Object?>? parametros,
    Map<String, Object?>? datosTrabajo,
    String? recetaClave,
    Ajustes? ajustes,
    String? titulo,
    bool? tituloManual,
    Set<String>? vacios,
    Set<String>? datosVacios,
    Object? presupuesto = _igual,
    List<Problema>? problemas,
    EstadoGuardado? guardado,
    bool? trabajoPerdido,
    Catalogo? catalogo,
  }) => EstadoEdicion(
    cargando: cargando ?? this.cargando,
    errorCarga: identical(errorCarga, _igual) ? this.errorCarga : errorCarga,
    plantilla: plantilla ?? this.plantilla,
    nombrePlantilla: nombrePlantilla ?? this.nombrePlantilla,
    proyectoId: identical(proyectoId, _igual)
        ? this.proyectoId
        : proyectoId as int?,
    opcionId: identical(opcionId, _igual) ? this.opcionId : opcionId as int?,
    soloLectura: soloLectura ?? this.soloLectura,
    parametros: parametros ?? this.parametros,
    datosTrabajo: datosTrabajo ?? this.datosTrabajo,
    recetaClave: recetaClave ?? this.recetaClave,
    ajustes: ajustes ?? this.ajustes,
    titulo: titulo ?? this.titulo,
    tituloManual: tituloManual ?? this.tituloManual,
    vacios: vacios ?? this.vacios,
    datosVacios: datosVacios ?? this.datosVacios,
    presupuesto: identical(presupuesto, _igual)
        ? this.presupuesto
        : presupuesto as PresupuestoDeOpcion?,
    problemas: problemas ?? this.problemas,
    guardado: guardado ?? this.guardado,
    trabajoPerdido: trabajoPerdido ?? this.trabajoPerdido,
    catalogo: catalogo ?? this.catalogo,
  );
}
