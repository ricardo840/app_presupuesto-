/// Reglas puras de la pantalla de proyectos: a qué vista pertenece cada uno,
/// cómo se llama su estado y qué pasos de estado se ofrecen.
library;

import '../../datos/estados.dart';
import '../../datos/modelos/proyecto.dart';
import 'textos_proyectos.dart';

enum VistaProyectos {
  pendientes(TextosProyectos.vistaPendientes),
  opciones(TextosProyectos.vistaOpciones),
  anteriores(TextosProyectos.vistaAnteriores);

  const VistaProyectos(this.texto);

  final String texto;
}

/// Un trabajo "abierto": todavía se puede decidir o ejecutar.
bool _abierto(EstadoTrabajo e) => !e.esFinal;

/// Si [r] se muestra en [vista]. Un borrador o enviado con varias opciones
/// está en Pendientes y también en Opciones, para decidir entre alternativas.
bool perteneceAVista(ResumenProyecto r, VistaProyectos vista) {
  final p = r.proyecto;
  final e = p.estado;
  return switch (vista) {
    VistaProyectos.pendientes =>
      p.tipo == TipoRegistro.trabajo && e != null && _abierto(e),
    VistaProyectos.opciones =>
      p.tipo == TipoRegistro.modelo ||
          (e != null &&
              (e == EstadoTrabajo.borrador || e == EstadoTrabajo.enviado) &&
              r.opciones > 1),
    VistaProyectos.anteriores =>
      p.tipo == TipoRegistro.trabajo && e != null && e.esFinal,
  };
}

List<ResumenProyecto> clasificar(
  List<ResumenProyecto> todos,
  VistaProyectos vista,
) => [
  for (final r in todos)
    if (perteneceAVista(r, vista)) r,
];

/// El estado en palabras; un modelo no tiene estado.
String textoEstado(EstadoTrabajo? e) => switch (e) {
  null => TextosProyectos.estadoModelo,
  EstadoTrabajo.borrador => TextosProyectos.estadoBorrador,
  EstadoTrabajo.enviado => TextosProyectos.estadoEnviado,
  EstadoTrabajo.aprobado => TextosProyectos.estadoAprobado,
  EstadoTrabajo.enProceso => TextosProyectos.estadoEnProceso,
  EstadoTrabajo.terminado => TextosProyectos.estadoTerminado,
  EstadoTrabajo.rechazado => TextosProyectos.estadoRechazado,
};

/// Lo que se puede hacer con un trabajo desde el detalle.
enum PasoEstado {
  enviar(TextosProyectos.marcarEnviado),
  reenviar(TextosProyectos.reenviar),
  aprobar(TextosProyectos.aprobo),
  empezar(TextosProyectos.empezar),
  terminar(TextosProyectos.terminar),
  rechazar(TextosProyectos.rechazar);

  const PasoEstado(this.texto);

  final String texto;

  /// El estado al que lleva; `null` en "volver a enviar", que no cambia de
  /// estado.
  EstadoTrabajo? get destino => switch (this) {
    enviar => EstadoTrabajo.enviado,
    reenviar => null,
    aprobar => EstadoTrabajo.aprobado,
    empezar => EstadoTrabajo.enProceso,
    terminar => EstadoTrabajo.terminado,
    rechazar => EstadoTrabajo.rechazado,
  };
}

/// Solo los pasos posibles desde [estado] (ver `docs/MODELO_DE_DATOS.md` §3).
/// "Volver a enviar" aparece si ya se envió y hay opciones sin congelar.
List<PasoEstado> pasosPosibles(
  EstadoTrabajo? estado, {
  required bool hayOpcionesSinCongelar,
}) => switch (estado) {
  null => const [],
  EstadoTrabajo.borrador => const [PasoEstado.enviar],
  EstadoTrabajo.enviado => [
    if (hayOpcionesSinCongelar) PasoEstado.reenviar,
    PasoEstado.aprobar,
    PasoEstado.rechazar,
  ],
  EstadoTrabajo.aprobado => const [PasoEstado.empezar, PasoEstado.rechazar],
  EstadoTrabajo.enProceso => const [PasoEstado.terminar],
  EstadoTrabajo.terminado || EstadoTrabajo.rechazado => const [],
};

/// Terminado o rechazado: ya no se cambia nada.
bool estaCerrado(EstadoTrabajo? estado) => estado?.esFinal ?? false;

/// Elegir la opción que se envía o se aprueba: en un modelo, en borrador y
/// en enviado (como lo permite el repositorio).
bool puedeElegirOpcion(EstadoTrabajo? estado) =>
    estado == null ||
    estado == EstadoTrabajo.borrador ||
    estado == EstadoTrabajo.enviado;

/// Se agrega o duplica mientras el trabajo no esté cerrado.
bool puedeAgregarOpcion(EstadoTrabajo? estado) => !estaCerrado(estado);

bool puedeDuplicarOpcion(Proyecto proyecto) =>
    puedeAgregarOpcion(proyecto.estado);

/// Reglas de `docs/MODELO_DE_DATOS.md` §2: una enviada (congelada) no se
/// borra, en un trabajo cerrado nada se borra, desde aprobado tampoco la
/// elegida, y siempre queda al menos una opción.
bool puedeBorrarOpcion(Proyecto proyecto, Opcion opcion, int totalOpciones) {
  final e = proyecto.estado;
  if (opcion.congelada || estaCerrado(e) || totalOpciones <= 1) return false;
  final desdeAprobado =
      e == EstadoTrabajo.aprobado || e == EstadoTrabajo.enProceso;
  return !(desdeAprobado && proyecto.opcionElegidaId == opcion.id);
}

/// Un modelo y un trabajo cerrado se pueden usar como base.
bool ofreceUsarComoBase(Proyecto proyecto) =>
    proyecto.tipo == TipoRegistro.modelo || estaCerrado(proyecto.estado);

/// Qué hacer al aprobar un trabajo.
sealed class DecisionAprobar {
  const DecisionAprobar();
}

/// Ya hay una opción elegida: se aprueba con ella.
class AprobarConElegida extends DecisionAprobar {
  const AprobarConElegida();
}

/// Sin elegida y una sola opción: se elige sola.
class AprobarEligiendo extends DecisionAprobar {
  const AprobarEligiendo(this.opcionId);

  final int opcionId;
}

/// Sin elegida y varias opciones: hay que preguntar.
class AprobarPreguntando extends DecisionAprobar {
  const AprobarPreguntando();
}

DecisionAprobar decidirAprobacion(Proyecto proyecto, List<Opcion> opciones) {
  if (proyecto.opcionElegidaId != null) return const AprobarConElegida();
  if (opciones.length == 1) return AprobarEligiendo(opciones.first.id);
  return const AprobarPreguntando();
}
