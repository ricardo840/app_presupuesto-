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

  // Formas de cobrar: lista y asignación
  static const String nuevaForma = 'Nueva forma de cobrar';
  static const String seccionAsignacion = 'Qué forma usa cada trabajo';
  static const String seccionArchivadas = 'Archivadas';
  static const String compararFormas = 'Comparar formas de cobrar';
  static const String sinFormaAsignada = 'Sin forma de cobrar';

  // Detalle de una forma
  static const String formaDeCobrar = 'Forma de cobrar';
  static const String formaNoExiste = 'Esa forma de cobrar ya no existe.';
  static const String faltaNombreForma = 'Escribe un nombre.';
  static const String nombreFormaRepetido =
      'Ya tienes una forma de cobrar con ese nombre. Usa otro.';
  static const String formaEsEjemplo =
      'Esta forma de cobrar es de ejemplo. Al guardar tus cambios deja de '
      'serlo.';
  static const String formaArchivada =
      'Está archivada: no aparece al elegir una forma de cobrar.';
  static const String redondeoDelTotal = 'Redondeo del total';
  static const String sinRedondeo = 'No redondear';
  static const String redondeoArriba = 'Subir';
  static const String redondeoAbajo = 'Bajar';
  static const String redondeoCercano = 'Al más cercano';
  static const String multiplo = 'Múltiplo';
  static const String renglones = 'Renglones';
  static const String sinRenglones =
      'Todavía no tiene renglones. Agrega el primero.';
  static const String agregarRenglon = 'Agregar renglón';
  static const String versiones = 'Versiones guardadas';
  static String version(int n) => 'Versión $n';
  static const String laActual = 'La actual';
  static const String archivar = 'Archivar esta forma de cobrar';
  static const String desarchivar = 'Volver a usar esta forma de cobrar';
  static String noSePuedeArchivar(String nombre, List<String> tipos) =>
      'No se puede archivar «$nombre» porque la usan estos tipos de trabajo: '
      '${tipos.join(', ')}. Cambia primero la forma de cobrar de esos '
      'trabajos.';
  static const String clienteLoVe = 'El cliente lo ve';
  static const String clienteNoLoVe = 'Solo tú lo ves';
  static const String avanzado = 'avanzado';
  static String editarRenglon(String n) => 'Editar $n';
  static String quitarRenglon(String n) => 'Quitar $n';

  // Vista previa
  static const String vistaPreviaTitulo = 'Así cobraría';
  static const String trabajoDeMuestra = 'Trabajo de muestra';
  static const String completaParaVerPrevia =
      'Completa el renglón para ver cuánto cobra.';
  static const String total = 'Total';
  static String noAplica(String n) => '$n (no aplica)';

  // Editor de renglón
  static const String renglon = 'Renglón';
  static const String renglonNuevo = 'Renglón nuevo';
  static const String renglonNoExiste = 'Ese renglón ya no existe.';
  static const String listo = 'Listo';
  static const String clienteLoVePregunta = 'El cliente ve este renglón';
  static const String categoria = 'Categoría';
  static const String faltanValores = 'Faltan valores por escribir.';
  static const String sumarOtroCobro = 'Sumar otro cobro';
  static String cobroNumero(int n) => 'Cobro $n';
  static const String queSeCobra = 'Qué se cobra';
  static const String cual = 'Cuál';
  static const String queDato = 'Qué dato del trabajo';
  static const String sinDatosNumericos =
      'No tienes datos del trabajo con número. Agrégalos en «Datos del '
      'trabajo».';
  static const String quitarEsteCobro = 'Quitar este cobro';
  static const String cuandoAplica = 'Cuándo aplica';
  static const String siempre = 'Siempre';
  static const String siEstaActivo = 'Si un dato está en sí';
  static const String siEsMayorQueCero = 'Si una tarifa es mayor que cero';
  static const String cualDato = 'Cuál dato o tarifa';
  static const String cualTarifa = 'Cuál tarifa';
  static const String eligeUno = 'Elige una opción.';
  static const String aCuanto = 'A cuánto';
  static const String valorDelTipo = 'Valor';
  static const String losDemasTipos = 'Valor para los demás tipos';
  static const String modoCantidad = 'Una cantidad';
  static const String modoVeces = 'Un número de veces';
  static const String modoPorcentaje = 'Un porcentaje';
  static const String modoTarifa = 'Una tarifa de mi lista';
  static const String modoMasPorcentaje = 'El costo más un porcentaje';
  static const String modoPorTipo = 'Distinto por tipo de trabajo';
  static const String cantidad = 'Cantidad';
  static const String veces = 'Veces';
  static const String porcentaje = 'Porcentaje';
  static const String elExtraEs = 'Lo que se suma es';
  static const String unPorcentaje = 'Un porcentaje';
  static const String unaTarifa = 'Una tarifa';
  static const String sinTarifas =
      'No tienes tarifas con número. Agrégalas en «Tarifas».';
  static const String cuandoElTrabajoEs = 'Cuando el trabajo es';
  static const String quitarEsteTipo = 'Quitar este tipo';
  static const String agregarTipo = 'Agregar un tipo de trabajo';
  static const String editarComoFormula = 'Escribir como fórmula (avanzado)';
  static const String volverAlModoSimple = 'Volver al modo simple';
  static const String completaParaAvanzado =
      'Completa los valores antes de pasar a la fórmula.';
  static const String noSePuedeSimple =
      'Esta fórmula no se puede mostrar en el modo simple. Se queda como '
      'fórmula.';

  // Editor avanzado
  static const String avisoAvanzado =
      'Aquí escribes la fórmula con los nombres de tus tarifas y datos.';
  static const String formula = 'Fórmula';
  static const String faltaFormula = 'Escribe la fórmula.';
  static const String condicionOpcional = 'Condición (opcional)';
  static const String verNombres = 'Ver nombres que puedo usar';
  static const String ocultarNombres = 'Ocultar nombres';
  static const String ayudaNombres =
      'Toca un nombre para agregarlo al final de la fórmula.';
  static const String tusTarifas = 'Tus tarifas';
  static const String tusDatos = 'Tus datos del trabajo';
  static const String delTrabajo = 'Del trabajo y del cálculo';
  static String errorEnTexto(String texto, int a, int b) =>
      'Error en «${texto.substring(a, b)}»';

  // Comparar
  static const String necesitasDosFormas =
      'Necesitas al menos dos formas de cobrar para compararlas.';
  static const String primeraForma = 'Primera forma de cobrar';
  static const String segundaForma = 'Segunda forma de cobrar';
  static const String cobranLoMismo = 'Las dos cobran lo mismo.';
  static String diferencia(String d) =>
      'Diferencia de la segunda contra la primera: $d';
  static String enCadaForma(String a, String b) => 'Primera: $a · Segunda: $b';

  static String ajusteDelRedondeo(String a, String b) =>
      'Ajuste por redondeo del total: primera $a · segunda $b';
  static String asignada(String tipo, String forma) =>
      '«$forma» quedó asignada a $tipo.';
  static const String archivarSinGuardar =
      'Si archivas ahora, los cambios sin guardar se pierden.';
  static const String archivarDeTodos = 'Archivar y descartar';
  static const String cargandoAsignaciones = 'Cargando…';

  // Forma nueva
  static const String formaNueva = 'Forma de cobrar nueva';
  static const String crear = 'Crear';
  static const String comoEmpezar = 'Cómo empezar';
  static const String enBlanco = 'En blanco';
  static String copiaDe(String n) => 'Copia de $n';

  // Descripción de renglones en palabras
  static const String noSeRedondea = 'No se redondea el total';
  static String subeAlSiguiente(String m) => 'Sube al siguiente múltiplo de $m';
  static String bajaAlAnterior(String m) => 'Baja al múltiplo de $m anterior';
  static String redondeaAlCercano(String m) =>
      'Redondea al múltiplo de $m más cercano';
  static String masValor(String v) => 'más $v';
  static String fijos(String x) => '$x fijos';
  static String porMetroCuadrado(String x) => '$x por metro cuadrado';
  static String porMetroLineal(String x) => '$x por metro lineal';
  static String porKiloAcero(String x) => '$x por kilo de acero';
  static String porHoja(String x) => '$x por hoja';
  static String porMetroPintado(String x) => '$x por metro cuadrado pintado';
  static String porUnion(String x) => '$x por unión soldada';
  static String porCorte(String x) => '$x por corte';
  static String porCadaDato(String x, String dato) => '$x por cada $dato';
  static String sobreLoCobrado(String p) => '$p sobre lo cobrado de material';
  static String deUtilidad(String p) => '$p de utilidad sobre el costo';
  static String deDescuento(String p) => '$p de descuento';
  static String deIva(String p) => '$p de IVA';
  static const String elMaterialComprado = 'El material comprado';
  static const String queMaterialComprado = 'el material comprado';
  static const String losHerrajes = 'Los herrajes';
  static const String queHerrajes = 'los herrajes';
  static String vecesSobre(String n, String que) => '$n veces $que';
  static String porcentajeSobre(String p, String que) => '$p sobre $que';
  static String capPorTarifa(String cap, String tarifa) => '$cap por «$tarifa»';
  static String capMas(String cap, String extra) => '$cap $extra';
  static String siEs(String tipo) => 'si es $tipo';
  static String siNo(String valor) => 'si no, $valor';
  static String soloSi(String que) => 'solo si $que';
  static String soloSiMayorQueCero(String tarifa) =>
      'solo si «$tarifa» es mayor que cero';
  static String formulaSoloSi(String formula, String cond) =>
      '$formula, solo si $cond';

  // Grupos, bases y categorías
  static const String grupoMedida = 'Precio por medida';
  static const String grupoManoObra = 'Mano de obra';
  static const String grupoMaterial = 'Sobre el material';
  static const String grupoPorcentajes = 'Porcentajes';
  static const String grupoFija = 'Cantidad fija';
  static const String grupoDato = 'Por un dato del trabajo';
  static const String baseFija = 'Una cantidad fija';
  static const String baseArea = 'Por metro cuadrado';
  static const String baseLargo = 'Por metro lineal';
  static const String basePeso = 'Por kilo de acero';
  static const String baseHojas = 'Por hoja';
  static const String basePintura = 'Por metro cuadrado pintado';
  static const String baseUniones = 'Por unión soldada';
  static const String baseCortes = 'Por corte';
  static const String baseMaterial = 'Sobre el material comprado';
  static const String baseHerrajes = 'Sobre los herrajes';
  static const String baseDato = 'Por cada unidad de un dato';
  static const String baseSobreMaterial =
      'Porcentaje sobre lo cobrado de material';
  static const String baseSobreCosto = 'Utilidad sobre el costo';
  static const String baseDescuento = 'Descuento';
  static const String baseImpuesto = 'Impuesto (IVA)';
  static const String catMaterial = 'Material';
  static const String catManoObra = 'Mano de obra';
  static const String catGlobal = 'Trabajo completo';
  static const String catExtra = 'Extras';
  static const String catUtilidad = 'Utilidad';
  static const String catDescuento = 'Descuento';
  static const String catImpuesto = 'Impuesto';
  static const String catAuxiliar = 'No se cobra (solo para cálculos)';

  // Problemas de una línea simple
  static const String probSinNombre = 'Escribe un nombre para el renglón.';
  static const String probSinTerminos = 'Agrega al menos una cosa que cobrar.';
  static const String probValorNegativo =
      'El valor no puede ser negativo. Para restar usa un descuento.';
  static const String probValorNoFinito = 'Ese número es demasiado grande.';
  static const String probPorcentajeFueraDeRango =
      'Ese porcentaje es demasiado grande. El descuento no pasa de 100 %.';
  static const String probBaseNoVaConOtras =
      'El descuento y el impuesto van solos, sin sumar otras cosas.';
  static const String probCategoriaNoPermitida =
      'Esa categoría no va con lo que se cobra. Elige otra.';
  static const String probFaltaDato = 'Elige el dato del trabajo.';
  static const String probValorNoPermitido =
      'Ese valor no se puede usar aquí. Elige otro.';

  // Errores de una fórmula
  static String noConozco(String d) =>
      'No conozco «$d». Toca un nombre de la lista para usarlo.';
  static String noConozcoOperacion(String d) =>
      'No conozco la operación «$d». Toca una de la lista para usarla.';
  static const String argumentosSinNombre =
      'A una operación le sobran o le faltan datos.';
  static String argumentosDe(String d) =>
      'A la operación «$d» le sobran o le faltan datos.';
  static const String errTipo =
      'Se mezclan cosas que no se pueden combinar, como un sí o no con un '
      'número.';
  static const String errDivision =
      'Se divide entre cero. Revisa que ese dato no valga cero.';
  static const String errNoFinito =
      'Una cuenta dio un resultado imposible o demasiado grande.';
  static const String errMaterialSinNombre =
      'Hay un material que no está en tu catálogo.';
  static String errMaterial(String d) =>
      'El material «$d» no está en tu catálogo.';
  static const String errFaltaParentesis = 'Falta cerrar un paréntesis';
  static const String errIncompleta =
      'La fórmula está incompleta: falta un valor al final';
  static const String errComillas = 'Falta cerrar las comillas';
  static const String errPuntoDecimal =
      'Usa punto decimal: escribe 1.5 y no 1,5';
  static const String errPunto =
      'Un número no puede terminar en punto: escribe cifras después';
  static const String errSobraParentesis = 'Sobra un paréntesis';
  static const String errSinAcentos = 'Los nombres no llevan ñ ni acentos';
  static String errNoEsperaba(String d) => 'No esperaba «$d» aquí';
  static String errNoEntiendo(String d) => 'No entiendo «$d» en ese lugar';
  static String errCiclo(String nombres) =>
      'Estos renglones se piden uno al otro y no se pueden calcular: '
      '$nombres. Quita la dependencia de uno de ellos.';
  static String enRenglon(String nombre, String cuerpo) =>
      'En «$nombre»: $cuerpo';
}
