/// Todo el texto visible de la app, en español de México, y el mensaje de
/// cada código de error. Sin jerga: "receta" es "forma de cobrar" y
/// "parámetro" es "tarifa".
library;

import '../datos/error_datos.dart';
import '../motor/error_motor.dart';
import '../motor/problema.dart';
import '../visual/error_visual.dart';

abstract final class Textos {
  static const String nombreApp = 'LinForge';

  // Pestañas y títulos
  static const String pestanaInicio = 'Inicio';
  static const String pestanaProyectos = 'Proyectos';
  static const String pestanaCatalogo = 'Catálogo';
  static const String pestanaCobro = 'Cobro';
  static const String pestanaAjustes = 'Ajustes';
  static const String tituloInicio = 'Inicio';
  static const String tituloProyectos = 'Proyectos';
  static const String tituloCatalogo = 'Catálogo';
  static const String tituloCobro = 'Formas de cobrar';
  static const String tituloAjustes = 'Ajustes';

  // Generales
  static const String atras = 'Atrás';
  static const String cancelar = 'Cancelar';
  static const String guardar = 'Guardar';
  static const String agregar = 'Agregar';
  static const String borrar = 'Borrar';
  static const String editar = 'Editar';
  static const String entendido = 'Entendido';
  static const String reintentar = 'Reintentar';
  static const String irAlInicio = 'Ir al inicio';
  static const String cargando = 'Cargando…';
  static const String ejemplo = 'EJEMPLO';
  static const String sinDato = 'Sin dato';
  static const String listo = 'Listo';

  // Campo de números enteros
  static const String sinValor = '—';
  static String disminuir(String etiqueta) => 'Quitar uno: $etiqueta';
  static String aumentar(String etiqueta) => 'Agregar uno: $etiqueta';
  static String escribirValor(String etiqueta) =>
      '$etiqueta: toca para escribirlo';
  static String enteroEntre(int? min, int? max) => switch ((min, max)) {
    (final int a, final int b) => 'Escribe un número entero de $a a $b.',
    (final int a, null) => 'Escribe un número entero de $a o más.',
    (null, final int b) => 'Escribe un número entero hasta $b.',
    _ => 'Escribe un número entero.',
  };

  // Arranque y errores generales
  static const String arranqueFallo = 'No se pudo abrir la app';
  static const String rutaDesconocida = 'Esa pantalla no existe.';
  static const String errorGenerico =
      'Algo salió mal. Inténtalo de nuevo; si sigue pasando, cierra y abre '
      'la app.';

  // Inicio
  static const String inicioVacioTexto = 'Aún no hay cotizaciones';
  static const String inicioVacioDetalle =
      'Aquí empezarás tus cotizaciones. Mientras tanto, revisa tu catálogo '
      'de materiales y tus formas de cobrar.';

  // Proyectos
  static const String proyectosVacioTexto = 'Aún no tienes trabajos';
  static const String proyectosVacioDetalle =
      'Cuando guardes un presupuesto aparecerá aquí.';

  // Catálogo y cobro
  static String materiales(int n) => n == 1 ? '1 material' : '$n materiales';
  static String formasDeCobrar(int n) =>
      n == 1 ? '1 forma de cobrar' : '$n formas de cobrar';
  static const String catalogoVacioTexto = 'Aún no tienes materiales';
  static const String catalogoVacioDetalle =
      'Los materiales y sus precios aparecerán aquí.';
  static const String cobroVacioTexto = 'Aún no tienes formas de cobrar';
  static const String cobroVacioDetalle =
      'Una forma de cobrar dice cómo se calcula el precio de un trabajo.';

  // Ajustes
  static const String seccionApariencia = 'Apariencia';
  static const String seccionAcercaDe = 'Acerca de';
  static const String tema = 'Tema';
  static const String temaSistema = 'Como el teléfono';
  static const String temaClaro = 'Claro';
  static const String temaOscuro = 'Oscuro';
  static const String temaAyuda = 'Elige cómo se ve la app.';
  static const String version = 'Versión';

  // Campos
  static const String medidaInvalida =
      'No entiendo esa medida. Escribe un número, por ejemplo 1.20.';
  static const String guardado = 'Guardado';
  static const String noSeGuardo = 'No se pudo guardar. ';
  static const String pulgadasInvalidas =
      'No entiendo esa medida. Escribe pulgadas, por ejemplo 47 1/2, 47-1/2 '
      'o 47.5.';
  static const String numeroInvalido =
      'No entiendo ese número. Escribe solo cifras, por ejemplo 2.5.';
  static const String dineroInvalido =
      'No entiendo esa cantidad. Escribe algo como 1,250.00.';
  static const String elegir = 'Elegir';
  static const String sinElegir = 'Sin elegir';
  static const String buscar = 'Buscar';
  static const String limpiarBusqueda = 'Borrar búsqueda';
}

/// Mensaje para el usuario de un error cualquiera. Los desconocidos dan un
/// mensaje general: nunca se muestra el texto técnico.
String mensajeDeError(Object error) => switch (error) {
  ErrorMotor(:final codigo, :final detalle) => mensajeDeCodigo(
    codigo,
    detalle: detalle,
  ),
  ErrorDatos(:final codigo, :final detalle) => mensajeDeCodigo(
    codigo,
    detalle: detalle,
  ),
  Problema(:final codigo, :final detalle) => mensajeDeCodigo(
    codigo,
    detalle: detalle,
  ),
  ErrorVisual(:final codigo, :final detalle) => mensajeDeCodigo(
    codigo,
    detalle: detalle,
  ),
  _ => Textos.errorGenerico,
};

/// Mensaje de un código estable. [detalle] es un dato técnico y no se
/// muestra; queda en la firma por si un mensaje futuro lo necesita.
String mensajeDeCodigo(String codigo, {String? detalle}) =>
    mensajesPorCodigo[codigo] ?? Textos.errorGenerico;

/// Un mensaje por cada código de `lib/motor` y `lib/datos`. Una prueba falla
/// si aparece un código sin mensaje.
const Map<String, String> mensajesPorCodigo = {
  // Medidas, materiales y plantillas
  'articulo_desconocido':
      'Ese material no está en tu catálogo. Elige otro o agrégalo al catálogo.',
  'articulo_invalido':
      'Los datos de un material están incompletos. Revísalos en el catálogo.',
  'caso_invalido':
      'Un caso de comprobación está mal escrito. Corrígelo o quítalo.',
  'clave_invalida':
      'Ese nombre interno no sirve. Usa solo letras minúsculas, números y '
      'guion bajo.',
  'clave_inmutable': 'Ese nombre interno ya no se puede cambiar.',
  'clave_repetida': 'Ya existe algo con ese nombre interno. Usa otro.',
  'familia_no_permitida':
      'Ese material no se puede usar en este lugar. Elige uno de otro tipo.',
  'medida_invalida':
      'Esa medida no es válida. Escríbela como 1.20 o en pulgadas, por '
      'ejemplo 1 1/2.',
  'parametro_desconocido':
      'Hay una medida que este trabajo no usa. Quítala e inténtalo de nuevo.',
  'parametro_faltante': 'Falta una medida. Complétala para poder calcular.',
  'parametro_sin_efecto':
      'Una de las medidas no cambia nada en este trabajo. Revísala.',
  'plantilla_desconocida':
      'No reconozco ese tipo de trabajo. Elige uno de la lista.',
  'valor_invalido': 'Ese valor no es válido. Revísalo e inténtalo de nuevo.',
  'fuera_de_rango':
      'Ese valor queda fuera de lo permitido. Usa uno dentro del rango.',
  'rango_invalido':
      'El mínimo no puede ser mayor que el máximo. Corrige los límites.',
  'unidad_no_soportada':
      'Esa unidad no se puede usar en este material. Elige otra.',
  'relleno_no_soportado': 'Ese tipo de relleno aún no está disponible.',
  'no_finito':
      'Una cuenta dio un resultado imposible. Revisa que no haya ceros o '
      'cantidades enormes.',
  'sin_barrotes':
      'Con estas medidas no cabe ningún barrote. Agranda el claro o '
      'reduce la separación.',
  'hoja_ancha':
      'La hoja queda muy ancha y puede pandearse. Considera dividirla en '
      'dos.',
  'pieza_mayor_que_tramo':
      'Una pieza es más larga que el tramo del proveedor. Se unirá con '
      'empalmes; revisa si conviene otro material.',
  'panel_no_cabe_en_hoja':
      'Un panel es más grande que la lámina que se vende. Pide una lámina '
      'mayor o divide el panel.',

  // Formas de cobrar
  'sintaxis':
      'La fórmula está mal escrita. Revisa paréntesis, signos y nombres.',
  'variable_desconocida':
      'La fórmula usa un dato que no existe. Revisa el nombre.',
  'ciclo':
      'Dos conceptos se piden uno al otro y no se puede calcular. Quita '
      'uno de los dos.',
  'tipo': 'La fórmula mezcla cosas que no se pueden combinar. Revísala.',
  'evaluacion_invalida':
      'El resultado de una forma de cobrar está dañado. Vuelve a calcular.',
  'presentacion_invalida':
      'La forma de mostrarle el precio al cliente está incompleta. '
      'Revísala.',
  'redondeo_invalido':
      'El redondeo del total no es válido. Elige una de las opciones.',
  'division_entre_cero':
      'La fórmula divide entre cero. Revisa que ese dato no valga cero.',
  'funcion_desconocida':
      'La fórmula usa una operación que no existe. Revisa cómo está escrita.',
  'argumentos':
      'Una operación de la fórmula tiene de más o de menos datos. Revísala.',
  'receta_invalida':
      'Esa forma de cobrar está incompleta o dañada. Revísala o elige otra.',
  'ajustes_invalidos':
      'Los ajustes de esa forma de cobrar no son válidos. Corrígelos.',
  'categoria_invalida':
      'Un concepto tiene una categoría que no existe. Elige una de la lista.',
  'linea_fija_desconocida':
      'Una línea fija de la forma de cobrar no existe. Revísala.',
  'sin_casos': 'Falta al menos un caso de comprobación. Agrega uno.',
  'receta_desconocida':
      'Esa forma de cobrar ya no existe. Elige otra para el trabajo.',
  'constante_invalida':
      'Un valor general de la app está fuera de lo permitido. Corrígelo en '
      'Ajustes.',
  'claro_insuficiente':
      'El claro es muy pequeño para este trabajo. Agrándalo o cambia el '
      'diseño.',
  'entrada_invalida':
      'Los datos del trabajo están incompletos. Revísalos e inténtalo otra '
      'vez.',
  'resultado_invalido':
      'El resultado guardado está dañado. Vuelve a calcular el trabajo.',

  // Montaje sobre la foto
  'puntos_invalidos':
      'Las cuatro esquinas no forman un hueco. Acomódalas en las esquinas '
      'del vano.',

  'escena_invalida':
      'La escena 3D está dañada. Vuelve a generarla desde el trabajo.',

  // Datos guardados
  'documento_invalido':
      'Hay un dato guardado que no se puede leer. Restaura un respaldo o '
      'vuelve a capturarlo.',
  'documento_mas_nuevo':
      'Esos datos son de una versión más nueva de la app. Actualiza la app.',
  'respaldo_invalido':
      'Ese archivo no es un respaldo válido. Elige otro archivo.',
  'respaldo_mas_nuevo':
      'Ese respaldo es de una versión más nueva de la app. Actualiza la '
      'app para abrirlo.',
  'semilla_invalida':
      'No se pudieron cargar los datos de ejemplo. Cierra la app y vuelve a '
      'abrirla; si sigue igual, reinstálala.',
  'fila_invalida': 'Hay un registro dañado en los datos. Restaura un respaldo.',
  'no_encontrado': 'Eso ya no existe. Regresa e inténtalo de nuevo.',
  'nombre_duplicado': 'Ya existe uno con ese nombre. Usa otro nombre.',
  'nombre_reservado': 'Ese nombre está reservado. Usa otro.',
  'en_uso':
      'No se puede quitar porque otro trabajo lo está usando. Quítalo '
      'primero de ahí.',
  'horas_no_permitidas':
      'Las horas reales solo se anotan en trabajos que ya empezaron.',
  'transicion_invalida':
      'Ese cambio de estado no se puede hacer desde donde está el trabajo.',
  'proyecto_cerrado':
      'Este trabajo ya está cerrado y no se puede cambiar. Haz una copia '
      'para modificarlo.',
  'proyecto_sin_opciones':
      'Este trabajo no tiene ninguna opción. Agrega una para continuar.',
  'falta_elegir_opcion':
      'Hay varias opciones. Elige cuál se va a enviar al cliente.',
  'sin_opciones_validas':
      'Ninguna opción se puede calcular todavía. Corrige sus medidas.',
  'opcion_con_errores':
      'La opción tiene medidas con errores. Corrígelas antes de continuar.',
  'opcion_ajena': 'Esa opción pertenece a otro trabajo.',
  'opcion_congelada':
      'Esa opción ya se envió y no se puede cambiar. Haz una copia.',
  'instantanea_invalida':
      'El presupuesto guardado está dañado. Restaura un respaldo.',
  'instantanea_no_reproducible':
      'Este presupuesto guardado no se puede volver a calcular con los '
      'datos de hoy. Se conserva tal como se envió.',
};
