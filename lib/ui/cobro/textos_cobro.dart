/// Textos de las pantallas de cobro: tarifas y datos del trabajo. Sin jerga:
/// nada de "receta", "parámetro" ni "campo".
library;

import 'nombres_cobro.dart';

abstract final class TextosCobro {
  // Pantalla principal
  static const String seccionPrecios = 'Precios y datos';
  static const String tarifas = 'Tarifas';
  static const String datosDelTrabajo = 'Datos del trabajo';
  static const String sinTipoDeTrabajo =
      'Aún no se usa en ningún tipo de trabajo';
  static String seUsaEn(List<String> tipos) => 'Se usa en: ${tipos.join(', ')}';
  static String cuantasTarifas(int n) => n == 1 ? '1 tarifa' : '$n tarifas';
  static String cuantosDatos(int n) => n == 1 ? '1 dato' : '$n datos';

  // Tarifas
  static const String agregarTarifa = 'Agregar tarifa';
  static const String tarifaNueva = 'Tarifa nueva';
  static const String tarifasVacioTexto = 'Aún no tienes tarifas';
  static const String tarifasVacioDetalle =
      'Una tarifa es un precio o una cantidad que usas para cobrar, como la '
      'hora de trabajo o el porcentaje de utilidad.';
  static const String avisoTarifasEjemplo =
      'Hay tarifas de ejemplo. Cámbialas por las tuyas: al editar una deja '
      'de ser ejemplo.';
  static const String buscarTarifa = 'Buscar tarifa';
  static const String sinCoincidencias = 'Ninguna coincide con tu búsqueda.';
  static const String tarifaNoExiste = 'Esa tarifa ya no existe.';

  // Editar tarifa
  static const String valor = 'Valor';
  static String valorCon(String unidad) => 'Valor ($unidad)';
  static const String descripcion = 'Descripción';
  static const String descripcionOpcional = 'Descripción (opcional)';
  static const String faltaValor = 'Escribe un valor.';
  static const String usadaPor = 'Se usa en estas formas de cobrar';
  static const String sinUso = 'Ninguna forma de cobrar la usa todavía.';
  static const String esEjemplo =
      'Esta tarifa es de ejemplo. Al guardar tus cambios deja de serlo.';
  static const String borrarTarifa = 'Borrar tarifa';
  static String confirmarBorrarTarifa(String nombre) =>
      '¿Borrar la tarifa «$nombre»? Esto no se puede deshacer.';
  static String noSePuedeBorrarTarifa(String nombre, List<String> formas) =>
      'No se puede borrar «$nombre» porque la usan estas formas de cobrar: '
      '${formas.join(', ')}. Quítala primero de ahí.';

  // Tarifa nueva
  static const String nombre = 'Nombre';
  static const String queTipoDeValor = '¿Qué tipo de valor es?';
  static const String tipoDinero = 'Dinero';
  static const String tipoPorcentaje = 'Porcentaje';
  static const String tipoNumero = 'Número';
  static const String tipoSiONo = 'Sí o no';
  static const String unidadLibre = 'Unidad (opcional, por ejemplo piezas)';
  static const String activada = 'Sí';
  static const String desactivada = 'No';

  // Nombres
  static String problemaDeNombre(ProblemaNombre p) => switch (p) {
    ProblemaNombre.vacio => 'Escribe un nombre.',
    ProblemaNombre.sinLetras => 'Escribe un nombre con letras o números.',
    ProblemaNombre.repetido => 'Ya tienes algo con ese nombre. Usa otro.',
    ProblemaNombre.reservado =>
      'Ese nombre ya lo usa la app por dentro. Usa otro.',
  };

  // Datos del trabajo
  static const String agregarDato = 'Agregar dato';
  static const String datoNuevo = 'Dato nuevo';
  static const String datosExplicacion =
      'Lo que la app te pregunta en cada trabajo y que tus formas de cobrar '
      'pueden usar.';
  static const String datosVacioTexto = 'Aún no tienes datos del trabajo';
  static const String datosVacioDetalle =
      'Un dato es algo que preguntas en cada trabajo, como la distancia a '
      'la obra o si lleva instalación.';
  static const String datoNoExiste = 'Ese dato ya no existe.';
  static String subir(String nombre) => 'Subir $nombre';
  static String bajar(String nombre) => 'Bajar $nombre';
  static const String tipoDato = 'Tipo de dato';
  static const String datoSiONo = 'Sí o no';
  static const String datoNumero = 'Número';
  static const String datoLista = 'Elegir de una lista';
  static const String tipoNoCambia = 'El tipo no se puede cambiar.';
  static const String empiezaEn = 'Valor con que empieza';
  static const String faltaValorInicial = 'Escribe el valor con que empieza.';
  static const String opciones = 'Opciones';
  static String opcion(int n) => 'Opción $n';
  static String quitarOpcion(int n) => 'Quitar opción $n';
  static const String agregarOpcion = 'Agregar opción';
  static const String borrarDato = 'Borrar dato';
  static String confirmarBorrarDato(String nombre) =>
      '¿Borrar el dato «$nombre»? Esto no se puede deshacer.';
  static String noSePuedeBorrarDato(String nombre, List<String> formas) =>
      'No se puede borrar «$nombre» porque lo usan estas formas de cobrar: '
      '${formas.join(', ')}. Quítalo primero de ahí.';
  static const String usadoPor = 'Lo usan estas formas de cobrar';
  static const String sinUsoDato = 'Ninguna forma de cobrar lo usa todavía.';
  static const String vistaPrevia = 'Así se verá la pregunta';
  static const String preguntaSinNombre = 'Nombre del dato';
  static String problemaDeOpciones(ProblemaOpciones p) => switch (p) {
    ProblemaOpciones.sinOpciones => 'Agrega al menos una opción.',
    ProblemaOpciones.vacia => 'Escribe cada opción o quítala.',
    ProblemaOpciones.repetida => 'Hay opciones repetidas. Deja solo una.',
  };
  static String empiezaDato(String valor) => 'empieza en $valor';
  static String cuantasOpciones(int n) =>
      n == 1 ? 'Lista de 1 opción' : 'Lista de $n opciones';

  // Salir sin guardar
  static const String cambiosSinGuardar = 'Hay cambios sin guardar';
  static const String cambiosSinGuardarMensaje =
      '¿Quieres salir sin guardarlos?';
  static const String salirSinGuardar = 'Salir sin guardar';
}
