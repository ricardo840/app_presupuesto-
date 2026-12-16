/// Textos de la sección Proyectos, en español de México y sin jerga.
library;

abstract final class TextosProyectos {
  // Lista y vistas
  static const String vistas = 'Vista de proyectos';
  static const String vistaPendientes = 'Pendientes';
  static const String vistaOpciones = 'Opciones';
  static const String vistaAnteriores = 'Anteriores';
  static const String nuevoPresupuesto = 'Nuevo presupuesto';
  static const String buscarProyecto = 'Buscar por folio, trabajo o cliente';
  static const String vacioPendientesTexto = 'No tienes trabajos pendientes';
  static const String vacioPendientesDetalle =
      'Aquí aparecen los trabajos que aún no terminas.';
  static const String vacioOpcionesTexto = 'Aún no tienes opciones guardadas';
  static const String vacioOpcionesDetalle =
      'Aquí van los modelos para reutilizar y los trabajos con varias '
      'alternativas por decidir.';
  static const String vacioAnterioresTexto = 'Aún no hay trabajos anteriores';
  static const String vacioAnterioresDetalle =
      'Los trabajos terminados y rechazados se guardan aquí.';
  static const String nadaCoincide = 'Nada coincide con tu búsqueda';
  static const String nadaCoincideDetalle =
      'Prueba con otro folio, nombre o cliente.';
  static const String sinCliente = 'Sin cliente';
  static const String sinTotal = 'Sin total';
  static String folio(String f) => 'Folio $f';
  static String opciones(int n) => n == 1 ? '1 opción' : '$n opciones';
  static String movido(String haceCuanto) => 'Movido $haceCuanto';

  // Estados
  static const String estadoBorrador = 'Borrador';
  static const String estadoEnviado = 'Enviado';
  static const String estadoAprobado = 'Aprobado';
  static const String estadoEnProceso = 'En proceso';
  static const String estadoTerminado = 'Terminado';
  static const String estadoRechazado = 'Rechazado';
  static const String estadoModelo = 'Modelo';

  // Detalle
  static const String tituloDetalle = 'Proyecto';
  static const String noExiste = 'Este proyecto ya no existe';
  static const String noExisteDetalle = 'Regresa a la lista de proyectos.';
  static const String seccionDatos = 'Datos del trabajo';
  static const String campoTitulo = 'Nombre del trabajo';
  static const String campoDireccionObra = 'Dirección de la obra';
  static const String campoNotas = 'Notas';
  static const String tituloVacio = 'Escribe el nombre del trabajo.';
  static const String seccionCliente = 'Cliente';
  static const String elegirCliente = 'Elegir cliente';
  static const String cambiarCliente = 'Cambiar cliente';
  static const String quitarCliente = 'Quitar cliente';
  static const String sinClienteElegido = 'Todavía no tiene cliente.';
  static const String buscarCliente = 'Buscar cliente por nombre o teléfono';
  static const String clienteNuevo = 'Cliente nuevo';
  static const String ningunCliente = 'Aún no tienes clientes guardados.';
  static const String campoNombreCliente = 'Nombre del cliente';
  static const String campoTelefono = 'Teléfono';
  static const String campoDireccionCliente = 'Dirección del cliente';
  static const String guardarCliente = 'Guardar cliente';
  static const String nombreClienteVacio = 'Escribe el nombre del cliente.';
  static const String cerrar = 'Cerrar';
  static const String seccionOpciones = 'Opciones';
  static const String elegida = 'Elegida';
  static const String enviadaNoCambia = 'Enviada, no cambia';
  static const String conErrores = 'Con errores en las medidas';
  static const String elegirEstaOpcion = 'Elegir esta opción';
  static const String duplicarOpcion = 'Duplicar para modificar';
  static const String borrarOpcion = 'Borrar opción';
  static const String agregarOpcion = 'Agregar otra opción';
  static String abrirOpcion(String nombre) => 'Abrir $nombre';
  static const String borrarOpcionTitulo = '¿Borrar esta opción?';
  static String borrarOpcionMensaje(String nombre) =>
      'Se borrará "$nombre". No se puede deshacer.';

  // Estado y pasos
  static const String seccionEstado = 'Estado del trabajo';
  static const String estadoActual = 'Ahora está';
  static const String marcarEnviado = 'Marcar como enviado';
  static const String aprobo = 'Aprobó el cliente';
  static const String empezar = 'Empezar el trabajo';
  static const String terminar = 'Terminado';
  static const String rechazar = 'Rechazado';
  static const String reenviar = 'Volver a enviar';
  static const String enviarTitulo = '¿Marcar como enviado?';
  static const String enviarMensaje =
      'Los precios quedan fijos: aunque después cambien los materiales, '
      'este presupuesto no cambia.';
  static const String reenviarTitulo = '¿Volver a enviar?';
  static const String reenviarMensaje =
      'Las opciones nuevas quedan con los precios de hoy y ya no cambian.';
  static const String rechazarTitulo = '¿Marcar como rechazado?';
  static const String rechazarMensaje =
      'Ya no se podrá seguir con este trabajo.';
  static const String elegirOpcionTitulo = '¿Cuál opción aprobó el cliente?';
  static const String terminarTitulo = '¿Marcar como terminado?';
  static const String terminarMensaje =
      'El trabajo pasa a Anteriores y ya no se podrá cambiar.';
  static const String confirmarTermino = 'Sí, terminado';
  static const String enviar = 'Enviar';
  static const String confirmarRechazo = 'Sí, rechazado';

  // Usar como base y borrar
  static const String usarComoBase = 'Usar como base';
  static const String guardarComoModelo = 'Guardar como modelo';
  static const String usarComoTitulo = '¿Qué vas a crear?';
  static const String comoTrabajo = 'Un trabajo nuevo';
  static const String comoModelo = 'Un modelo nuevo';
  static const String borrarProyecto = 'Borrar proyecto';
  static const String borrarProyectoTitulo = '¿Borrar este proyecto?';
  static const String borrarProyectoMensaje =
      'Se borra con todas sus opciones. No se puede deshacer.';
  static const String modeloGuardado = 'Modelo guardado en Opciones';

  // Modo cliente
  static const String ensenarAlCliente = 'Enseñar al cliente';
}
