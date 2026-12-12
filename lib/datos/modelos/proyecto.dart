import 'package:collection/collection.dart';

import '../../motor/recetas/presentacion.dart';
import '../../motor/recetas/receta.dart';
import '../estados.dart';

const _igualdad = DeepCollectionEquality();

/// Copia en profundidad y deja inmodificables los mapas y listas anidados:
/// un modelo no cambia aunque quien lo creó siga mutando sus datos.
Object? _congelar(Object? v) {
  if (v is Map) {
    return Map<Object?, Object?>.unmodifiable({
      for (final e in v.entries) e.key: _congelar(e.value),
    });
  }
  if (v is List) return List<Object?>.unmodifiable(v.map(_congelar));
  return v;
}

Map<String, Object?> _congelarMapa(Map<String, Object?> m) =>
    Map<String, Object?>.unmodifiable({
      for (final e in m.entries) e.key: _congelar(e.value),
    });

Map<String, Object?>? _congelarMapaOpcional(Map<String, Object?>? m) =>
    m == null ? null : _congelarMapa(m);

class Cliente {
  const Cliente({
    required this.id,
    required this.nombre,
    this.telefono,
    this.direccion,
    this.notas,
  });

  final int id;
  final String nombre;
  final String? telefono;
  final String? direccion;
  final String? notas;

  /// Un campo en `null` se conserva; para dejar uno en blanco usa
  /// `Cliente(...)` completo.
  Cliente copyWith({
    String? nombre,
    String? telefono,
    String? direccion,
    String? notas,
  }) => Cliente(
    id: id,
    nombre: nombre ?? this.nombre,
    telefono: telefono ?? this.telefono,
    direccion: direccion ?? this.direccion,
    notas: notas ?? this.notas,
  );

  @override
  bool operator ==(Object other) =>
      other is Cliente &&
      other.id == id &&
      other.nombre == nombre &&
      other.telefono == telefono &&
      other.direccion == direccion &&
      other.notas == notas;

  @override
  int get hashCode => Object.hash(id, nombre, telefono, direccion, notas);
}

/// Lo editable de una opción; sirve para crear y para guardar.
class DatosOpcion {
  DatosOpcion({
    required this.nombre,
    required this.plantilla,
    required Map<String, Object?> parametros,
    required Map<String, Object?> datosTrabajo,
    required this.ajustes,
    required this.recetaClave,
    required this.recetaVersion,
    this.presentacion = ModoPresentacion.categorias,
    this.acabado = 'negro_mate',
    this.totalCentavos,
  }) : parametros = _congelarMapa(parametros),
       datosTrabajo = _congelarMapa(datosTrabajo);

  final String nombre;
  final String plantilla;
  final Map<String, Object?> parametros;
  final Map<String, Object?> datosTrabajo;
  final Ajustes ajustes;
  final String recetaClave;
  final int recetaVersion;
  final ModoPresentacion presentacion;
  final String acabado;

  /// Copia del total para las listas; `null` si la opción tiene errores.
  final int? totalCentavos;

  /// `totalCentavos` no se puede dejar en `null` con `copyWith`; usa
  /// `sinTotal: true`.
  DatosOpcion copyWith({
    String? nombre,
    String? plantilla,
    Map<String, Object?>? parametros,
    Map<String, Object?>? datosTrabajo,
    Ajustes? ajustes,
    String? recetaClave,
    int? recetaVersion,
    ModoPresentacion? presentacion,
    String? acabado,
    int? totalCentavos,
    bool sinTotal = false,
  }) => DatosOpcion(
    nombre: nombre ?? this.nombre,
    plantilla: plantilla ?? this.plantilla,
    parametros: parametros ?? this.parametros,
    datosTrabajo: datosTrabajo ?? this.datosTrabajo,
    ajustes: ajustes ?? this.ajustes,
    recetaClave: recetaClave ?? this.recetaClave,
    recetaVersion: recetaVersion ?? this.recetaVersion,
    presentacion: presentacion ?? this.presentacion,
    acabado: acabado ?? this.acabado,
    totalCentavos: sinTotal ? null : (totalCentavos ?? this.totalCentavos),
  );

  @override
  bool operator ==(Object other) =>
      other is DatosOpcion &&
      other.nombre == nombre &&
      other.plantilla == plantilla &&
      _igualdad.equals(other.parametros, parametros) &&
      _igualdad.equals(other.datosTrabajo, datosTrabajo) &&
      other.ajustes == ajustes &&
      other.recetaClave == recetaClave &&
      other.recetaVersion == recetaVersion &&
      other.presentacion == presentacion &&
      other.acabado == acabado &&
      other.totalCentavos == totalCentavos;

  @override
  int get hashCode => Object.hash(
    nombre,
    plantilla,
    _igualdad.hash(parametros),
    _igualdad.hash(datosTrabajo),
    ajustes,
    recetaClave,
    recetaVersion,
    presentacion,
    acabado,
    totalCentavos,
  );
}

class Opcion {
  Opcion({
    required this.id,
    required this.proyectoId,
    required this.orden,
    required this.datos,
    required this.congelada,
    required this.actualizadoEn,
    Map<String, Object?>? instantanea,
  }) : instantanea = _congelarMapaOpcional(instantanea);

  final int id;
  final int proyectoId;
  final int orden;
  final DatosOpcion datos;
  final bool congelada;
  final Map<String, Object?>? instantanea;
  final DateTime actualizadoEn;

  Opcion copyWith({
    int? orden,
    DatosOpcion? datos,
    bool? congelada,
    Map<String, Object?>? instantanea,
    DateTime? actualizadoEn,
  }) => Opcion(
    id: id,
    proyectoId: proyectoId,
    orden: orden ?? this.orden,
    datos: datos ?? this.datos,
    congelada: congelada ?? this.congelada,
    instantanea: instantanea ?? this.instantanea,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );

  @override
  bool operator ==(Object other) =>
      other is Opcion &&
      other.id == id &&
      other.proyectoId == proyectoId &&
      other.orden == orden &&
      other.datos == datos &&
      other.congelada == congelada &&
      _igualdad.equals(other.instantanea, instantanea) &&
      other.actualizadoEn == actualizadoEn;

  @override
  int get hashCode => Object.hash(
    id,
    proyectoId,
    orden,
    datos,
    congelada,
    _igualdad.hash(instantanea),
    actualizadoEn,
  );
}

class Proyecto {
  const Proyecto({
    required this.id,
    required this.folio,
    required this.titulo,
    required this.tipo,
    required this.creadoEn,
    required this.actualizadoEn,
    this.estado,
    this.clienteId,
    this.direccionObra,
    this.notas,
    this.opcionElegidaId,
    this.enviadoEn,
    this.aprobadoEn,
    this.terminadoEn,
  });

  final int id;
  final String folio;
  final String titulo;
  final TipoRegistro tipo;

  /// Un trabajo siempre tiene estado; un modelo nunca.
  final EstadoTrabajo? estado;
  final int? clienteId;
  final String? direccionObra;
  final String? notas;
  final int? opcionElegidaId;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
  final DateTime? enviadoEn;
  final DateTime? aprobadoEn;
  final DateTime? terminadoEn;

  /// Un campo en `null` se conserva.
  Proyecto copyWith({
    String? titulo,
    EstadoTrabajo? estado,
    int? clienteId,
    String? direccionObra,
    String? notas,
    int? opcionElegidaId,
    DateTime? actualizadoEn,
    DateTime? enviadoEn,
    DateTime? aprobadoEn,
    DateTime? terminadoEn,
  }) => Proyecto(
    id: id,
    folio: folio,
    titulo: titulo ?? this.titulo,
    tipo: tipo,
    estado: estado ?? this.estado,
    clienteId: clienteId ?? this.clienteId,
    direccionObra: direccionObra ?? this.direccionObra,
    notas: notas ?? this.notas,
    opcionElegidaId: opcionElegidaId ?? this.opcionElegidaId,
    creadoEn: creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    enviadoEn: enviadoEn ?? this.enviadoEn,
    aprobadoEn: aprobadoEn ?? this.aprobadoEn,
    terminadoEn: terminadoEn ?? this.terminadoEn,
  );

  @override
  bool operator ==(Object other) =>
      other is Proyecto &&
      other.id == id &&
      other.folio == folio &&
      other.titulo == titulo &&
      other.tipo == tipo &&
      other.estado == estado &&
      other.clienteId == clienteId &&
      other.direccionObra == direccionObra &&
      other.notas == notas &&
      other.opcionElegidaId == opcionElegidaId &&
      other.creadoEn == creadoEn &&
      other.actualizadoEn == actualizadoEn &&
      other.enviadoEn == enviadoEn &&
      other.aprobadoEn == aprobadoEn &&
      other.terminadoEn == terminadoEn;

  @override
  int get hashCode => Object.hash(
    id,
    folio,
    titulo,
    tipo,
    estado,
    clienteId,
    direccionObra,
    notas,
    opcionElegidaId,
    creadoEn,
    actualizadoEn,
    enviadoEn,
    aprobadoEn,
    terminadoEn,
  );
}

/// Una fila de la lista de proyectos.
class ResumenProyecto {
  const ResumenProyecto({
    required this.proyecto,
    required this.opciones,
    this.cliente,
    this.totalCentavos,
  });

  final Proyecto proyecto;

  /// Nombre del cliente, si tiene.
  final String? cliente;
  final int opciones;

  /// Total de la opción elegida; sin elegida, el de la primera por orden.
  final int? totalCentavos;

  @override
  bool operator ==(Object other) =>
      other is ResumenProyecto &&
      other.proyecto == proyecto &&
      other.cliente == cliente &&
      other.opciones == opciones &&
      other.totalCentavos == totalCentavos;

  @override
  int get hashCode => Object.hash(proyecto, cliente, opciones, totalCentavos);
}

enum TipoFoto {
  lugar('lugar'),
  referencia('referencia'),
  terminado('terminado'),
  montaje('montaje'),
  render('render');

  const TipoFoto(this.clave);

  final String clave;

  static TipoFoto? porClave(String? clave) {
    for (final t in values) {
      if (t.clave == clave) return t;
    }
    return null;
  }
}

class Foto {
  Foto({
    required this.id,
    required this.proyectoId,
    required this.tipo,
    required this.ruta,
    required this.creadaEn,
    this.opcionId,
    Map<String, Object?>? datos,
  }) : datos = _congelarMapaOpcional(datos);

  final int id;
  final int proyectoId;
  final int? opcionId;
  final TipoFoto tipo;

  /// Relativa a la carpeta de la app.
  final String ruta;
  final Map<String, Object?>? datos;
  final DateTime creadaEn;

  @override
  bool operator ==(Object other) =>
      other is Foto &&
      other.id == id &&
      other.proyectoId == proyectoId &&
      other.opcionId == opcionId &&
      other.tipo == tipo &&
      other.ruta == ruta &&
      _igualdad.equals(other.datos, datos) &&
      other.creadaEn == creadaEn;

  @override
  int get hashCode => Object.hash(
    id,
    proyectoId,
    opcionId,
    tipo,
    ruta,
    _igualdad.hash(datos),
    creadaEn,
  );
}

class RegistroHoras {
  const RegistroHoras({
    required this.id,
    required this.proyectoId,
    required this.fecha,
    required this.horas,
    required this.personas,
    this.nota,
  });

  final int id;
  final int proyectoId;
  final DateTime fecha;
  final double horas;
  final int personas;
  final String? nota;

  @override
  bool operator ==(Object other) =>
      other is RegistroHoras &&
      other.id == id &&
      other.proyectoId == proyectoId &&
      other.fecha == fecha &&
      other.horas == horas &&
      other.personas == personas &&
      other.nota == nota;

  @override
  int get hashCode => Object.hash(id, proyectoId, fecha, horas, personas, nota);
}
