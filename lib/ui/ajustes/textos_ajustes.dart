/// Textos de la sección Ajustes (los generales están en `textos.dart`).
library;

abstract final class TextosAjustes {
  // Lista principal
  static const String seccionNegocio = 'Mi negocio';
  static const String miTaller = 'Mi taller';
  static const String faltaNombre = 'Falta el nombre del taller';
  static const String condiciones = 'Condiciones';
  static const String medidasYCalculo = 'Medidas y cálculo';
  static const String respaldo = 'Respaldo';
  static const String muyPronto = 'Muy pronto';
  static const String acercaDe = 'Acerca de';
  static String resumenCondiciones(int anticipo, int dias) =>
      'Anticipo $anticipo %, vigencia $dias días';

  // Mi taller
  static const String tallerAyuda =
      'Aparecen en el presupuesto que recibe el cliente.';
  static const String nombre = 'Nombre del taller';
  static const String responsable = 'Responsable';
  static const String telefono = 'Teléfono';
  static const String correo = 'Correo';
  static const String direccion = 'Dirección';

  // Condiciones
  static const String condicionesAyuda =
      'Es lo que se le promete al cliente en cada presupuesto.';
  static const String anticipo = 'Anticipo';
  static const String anticipoAyuda = 'De 0 a 100 %. Normal: 50 %.';
  static const String anticipoFuera = 'Escribe un porcentaje de 0 a 100.';
  static const String vigencia = 'Vigencia del presupuesto';
  static const String vigenciaAyuda = 'De 1 a 365 días. Normal: 15 días.';
  static const String vigenciaFuera =
      'Escribe un número entero de días, de 1 a 365.';
  static const String dias = 'días';
  static const String tiempoEntrega = 'Tiempo de entrega';
  static const String garantia = 'Garantía';
  static const String notas = 'Notas para el cliente';
  static const String ivaTexto =
      'El IVA no se maneja aquí: se activa en tus tarifas, con las opciones '
      'de cobrar IVA y de su porcentaje.';
  static const String irATarifas = 'Ir a Tarifas';

  // Medidas y cálculo
  static const String medidas = 'Medidas';
  static const String unidadMedidas = 'Unidad para las medidas';
  static const String unidadAyuda =
      'En pulgadas se escribe como en la cinta: 47 1/2. En metros, las '
      'medidas chicas, como la separación entre barrotes, van en centímetros.';
  static const String pulgadas = 'Pulgadas';
  static const String metros = 'Metros';
  static const String centimetros = 'Centímetros';
  static const String milimetros = 'Milímetros';
  static String ejemploUnidad(String medida) =>
      'Ejemplo: una puerta de 2.10 m de alto se escribe $medida.';
  static const String avanzado = 'Avanzado';
  static const String avanzadoAyuda =
      'Cámbialos solo si sabes lo que haces. Con los valores normales las '
      'cuentas salen como en un taller común.';
  static const String corte = 'Material que se pierde en cada corte';
  static const String corteAyuda = 'Normal: 3 mm. Puede ir de 0 a 50 mm.';
  static const String corteFuera = 'Escribe un número de 0 a 50 mm.';
  static const String holgura = 'Holgura al comprar lámina';
  static const String holguraAyuda = 'Normal: 10 %. Puede ir de 0 a 100 %.';
  static const String holguraFuera = 'Escribe un porcentaje de 0 a 100.';
  static const String densidad = 'Densidad del acero';
  static const String densidadAyuda =
      'Normal: 7850 kg/m³. Puede ir de 1000 a 25000 kg/m³.';
  static const String densidadFuera =
      'Escribe un número de 1000 a 25000 kg/m³.';
  static const String volverNormales = 'Volver a los valores normales';
  static const String volverNormalesTitulo = '¿Volver a los valores normales?';
  static const String volverNormalesMensaje =
      'Se pierden los valores que escribiste.';
  static const String volver = 'Volver';

  // Calibres
  static const String calibres = 'Grosor por calibre';
  static const String calibresAyuda =
      'Con esta tabla se saca el peso de los perfiles y las láminas por '
      'calibre.';
  static String calibre(int n) => 'Calibre $n';
  static const String grosor = 'Grosor';
  static const String grosorFuera = 'Escribe un grosor de 0.1 a 50 mm.';
  static const String mm = 'mm';
  static const String quitarCalibre = 'Quitar calibre';
  static String quitarCalibreTitulo(int n) => '¿Quitar el calibre $n?';
  static const String quitarCalibreMensaje =
      'Los trabajos que lo usen ya no podrán calcular su peso.';
  static const String quitar = 'Quitar';
  static const String ultimoCalibre = 'Debe quedar al menos un calibre.';
  static const String agregarCalibre = 'Agregar un calibre';
  static const String numeroCalibre = 'Número de calibre';
  static const String calibreFuera = 'Escribe un número entero de 1 a 99.';
  static const String calibreRepetido = 'Ese calibre ya está en la tabla.';
  static const String volverTablaNormal = 'Volver a la tabla normal';
  static const String volverTablaTitulo = '¿Volver a la tabla normal?';
  static const String volverTablaMensaje =
      'Se pierden los calibres que agregaste o cambiaste.';

  // Acerca de
  static const String acercaDeTexto =
      'Cotizador de herrería para calcular precio, despiece y cortes con '
      'las mismas medidas.';

  // Guardado
  static const String guardado = 'Guardado';
  static const String noSeGuardo = 'No se pudo guardar. ';
}
