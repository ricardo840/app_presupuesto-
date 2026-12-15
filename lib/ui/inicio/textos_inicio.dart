/// Textos de la pantalla de inicio.
library;

abstract final class TextosInicio {
  static const String nuevoPresupuesto = 'Nuevo presupuesto';
  static const String pendientes = 'Pendientes recientes';
  static const String vacioDetalle =
      'Toca «Nuevo presupuesto» para cotizar un trabajo. Se guarda solo.';
  static const String sinTotal = 'Sin total';
  static const String sinTitulo = 'Trabajo sin título';

  static String avisoPrecios(int n) =>
      n == 1 ? '1 precio por revisar' : '$n precios por revisar';
  static const String avisoPreciosDetalle =
      'Son de ejemplo o tienen más de 60 días. Toca para ir al catálogo.';

  static const String estadoBorrador = 'Borrador';
  static const String estadoEnviado = 'Enviado';
  static const String estadoAprobado = 'Aprobado';
  static const String estadoEnProceso = 'En proceso';

  static const String noSeAbrio =
      'No se pudo abrir ese presupuesto. Inténtalo de nuevo.';
}
