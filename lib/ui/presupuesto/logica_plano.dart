/// Qué plano se muestra para el trabajo en edición. Solo decide y pide el
/// dibujo a `construirPlano`: no mide ni calcula precios.
library;

import '../../datos/presupuestos.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/medicion/modelo.dart';
import '../formato.dart';
import 'textos_presupuesto.dart';
import '../../visual/plano/plano.dart';

/// El plano y lo que dice de él el lector de pantalla.
typedef PlanoDelTrabajo = ({Plano plano, String descripcion});

/// El plano del trabajo, o `null` si no hay dibujo: faltan datos, hay
/// errores, no se pudo medir o es trabajo libre (no tiene dibujo automático).
///
/// Con [armado] da el plano de armado del taller: piezas marcadas y su lista.
///
/// El modelo sale del resultado que ya calculó el controlador; aquí no se
/// vuelve a medir.
PlanoDelTrabajo? planoDelTrabajo({
  required PresupuestoDeOpcion? presupuesto,
  required bool hayErrores,
  required Catalogo? catalogo,
  required UnidadMedida unidad,
  bool armado = false,
}) {
  if (presupuesto == null || hayErrores || presupuesto.resultado.hayErrores) {
    return null;
  }
  final modelo = presupuesto.resultado.modelo;
  final cat = presupuesto.entrada?.catalogo ?? catalogo;
  if (modelo == null || cat == null || modelo.plantilla == 'libre') return null;
  final plano = construirPlano(
    modelo,
    OpcionesPlano(
      catalogo: cat,
      escribirMedida: (mm) => medida(mm, unidad: unidad),
      armado: armado,
      escribirCorte: (c) => switch (c) {
        TipoCorte.recto => TextosPresupuesto.corteRecto,
        TipoCorte.inglete => TextosPresupuesto.corteInglete,
      },
    ),
  );
  final ancho = medida(modelo.caja.ancho, unidad: unidad);
  final alto = medida(modelo.caja.alto, unidad: unidad);
  return (
    plano: plano,
    descripcion: armado
        ? TextosPresupuesto.planoArmadoDescripcion(ancho, alto)
        : TextosPresupuesto.planoDescripcion(ancho, alto),
  );
}
