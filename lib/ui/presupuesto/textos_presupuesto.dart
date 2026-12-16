/// Textos de las pantallas para cotizar. Sin jerga: nada de claves ni de
/// milímetros sueltos.
library;

abstract final class TextosPresupuesto {
  // Elegir el tipo de trabajo
  static const String tituloNuevo = 'Nuevo presupuesto';
  static const String elegirTipo = '¿Qué vas a cotizar?';
  static const String muyPronto = 'Muy pronto';
  static const String tipoCargando = 'Cargando…';

  // Formulario
  static const String seccionMedidas = 'Medidas y materiales';
  static const String masOpciones = 'Más opciones';
  static const String seccionDatos = 'Datos del trabajo';
  static const String seccionCobro = 'Forma de cobrar';
  static const String formaDeCobrar = 'Forma de cobrar';
  static const String campoTitulo = 'Título del trabajo';
  static const String ayudaTitulo =
      'Se llena solo con el tipo y las medidas; puedes escribir el tuyo.';
  static const String sinElegir = 'Sin elegir';
  static const String buscarMaterial = 'Buscar material';
  static const String sinResultados = 'No hay materiales con ese nombre.';
  static const String sinMateriales =
      'No hay materiales activos de este tipo en tu catálogo.';
  static const String materialDesactivado =
      'Este material está desactivado en tu catálogo. Puedes cambiarlo.';
  static const String materialInactivo = 'Material desactivado';
  static const String materialNoEsta = 'Material que ya no está';
  static const String materialNoEstaAviso =
      'Ese material ya no está en tu catálogo. Elige otro.';
  static const String materialCargando = 'Cargando…';
  static const String trabajoPerdido =
      'Este trabajo ya no existe, así que no se pudo guardar.';
  static const String guardarComoNuevo = 'Guardar como nuevo';
  static const String cerrar = 'Cerrar';

  static String sin(String etiqueta) => 'Sin ${_minuscula(etiqueta)}';

  // Pie
  static const String total = 'Total';
  static const String verResultado = 'Ver resultado';
  static const String faltanDatosSolo = 'Faltan datos';
  static String faltanDatos(int n) => 'Faltan datos · $n';
  static String revisaMedidas(int n) => 'Revisa las medidas · $n';
  static String masAvisos(String aviso, int otros) =>
      otros == 0 ? aviso : '$aviso (y $otros más)';

  // Guardado
  static const String noSeGuardo =
      'No se pudo guardar el borrador. Se intentará de nuevo con el '
      'siguiente cambio.';
  static const String guardando = 'Guardando…';
  static const String guardado = 'Borrador guardado';

  // Solo lectura
  static const String soloLectura =
      'Este presupuesto ya se envió y no se puede cambiar.';
  static const String duplicar = 'Duplicar para modificar';
  static const String duplicarFallo =
      'No se pudo hacer la copia. Inténtalo de nuevo.';

  // Mensajes por campo
  static const String escribeMedida =
      'Escribe una medida válida, por ejemplo 1.20.';
  static const String escribePulgadas =
      'Escribe una medida válida, por ejemplo 47 1/2.';
  static const String escribeEntero = 'Escribe un número entero.';
  static const String escribeNumero = 'Escribe un número, por ejemplo 2.5.';
  static const String escribeTexto = 'Escribe un texto.';
  static const String eligeOpcion = 'Elige una de las opciones.';
  static const String materialNoExiste =
      'Ese material ya no existe en tu catálogo. Elige otro.';
  static const String materialNoSirve =
      'Ese material no sirve para esta parte. Elige otro.';
  static String elige(String etiqueta) => 'Elige ${_minuscula(etiqueta)}';
  static String falta(String etiqueta) => 'Falta ${_minuscula(etiqueta)}';

  /// [max], [min] y el máximo de [entreMedidas] llevan ya su unidad.
  static String entreMedidas(String min, String max) =>
      'Debe medir entre $min y $max';
  static String almenosMedida(String min) => 'Debe medir al menos $min';
  static String amasMedida(String max) => 'Debe medir máximo $max';
  static String entreNumeros(String min, String max) =>
      'Debe ser un número entre $min y $max';
  static const String revisaFormaDeCobrar =
      'Revisa la forma de cobrar de este trabajo.';

  // Resultado
  static const String tituloResultado = 'Resultado';
  static const String resultadoTotal = 'Total';
  static const String resultadoSinLineas = 'Sin renglones para mostrar.';
  static const String resultadoSinTotal =
      'Este presupuesto aún no tiene total. Regresa y revisa los datos.';

  // Resultado: forma de cobrar y pestañas
  static const String cambiar = 'Cambiar';
  static const String cambiarFormaTitulo = '¿Cómo quieres cobrar?';
  static const String formaSinTotal = 'No se puede calcular';
  static const String pestanaPlano = 'Plano';
  static const String pestanaArmado = 'Armado';
  static const String pestana3d = '3D';
  static const String vista3dNoDisponible = 'El 3D se ve en el teléfono';
  static const String vista3dError = 'No se pudo mostrar el 3D.';
  static const String vista3dFrente = 'Frente';
  static const String vista3dTresCuartos = 'Tres cuartos';
  static const String vista3dDescripcion =
      'Vista en 3D del trabajo. Se gira con el dedo y se acerca con dos dedos.';
  static const String pestanaDesglose = 'Desglose';
  static const String pestanaMateriales = 'Materiales';
  static const String pestanaCortes = 'Cortes';
  static const String pestanas = 'Ver';
  static const String planoEspera =
      'El dibujo aparece cuando las medidas estén completas';
  static const String planoCerrar = 'Cerrar';
  static const String planoAbrir = 'Abrir el dibujo en pantalla completa';
  static String planoDescripcion(String ancho, String alto) =>
      'Dibujo del trabajo: $ancho por $alto';
  static String planoArmadoDescripcion(String ancho, String alto) =>
      'Plano de armado con las piezas marcadas: $ancho por $alto';
  static const String corteRecto = 'recto';
  static const String corteInglete = '45°';
  static const String armadoTitulo = 'Piezas por marca';
  static String armadoPiezas(int n) => '$n ${n == 1 ? 'pieza' : 'piezas'}';
  static const String volverMedidas = 'Volver a las medidas';
  static const String faltaParaTotal = 'Falta esto para calcular el total:';

  static const String guardarCotizacion = 'Guardar cotización';
  static const String verElTrabajo = 'Ver el trabajo';
  static const String agregarOtraOpcion = 'Agregar otra opción';

  // Desglose
  static const String soloTuLoVes = 'Solo tú lo ves';
  static const String noAplica = 'No aplica';
  static const String noAplicanTitulo = 'Lo que no aplica';
  static const String costoDirecto = 'Costo directo';
  static const String origenComoSeCalculo = 'Cómo se calculó';
  static const String origenConValores = 'Con los valores de este trabajo';
  static const String origenValores = 'Valores usados';
  static const String origenSeCobraSi = 'Se cobra solo si';
  static const String origenNoAplica = 'No se cobra porque no se cumple';
  static String origenNoAplicaPorque(String condicion) =>
      'No se cobra porque no se cumple: $condicion';
  static String origenSeCobraSiTexto(String condicion) =>
      'Se cobra solo si: $condicion';

  // Materiales y cortes
  static const String listaCompra = 'Lista de compra';
  static const String totalMaterial = 'Total de material';
  static const String pesoTotal = 'Peso total';
  static const String sinMaterialesLista = 'Este trabajo no lleva materiales.';
  static const String sinCortes = 'Este trabajo no lleva perfiles que cortar.';
  static String empalmesAviso(int n) => n == 1
      ? 'Hay 1 empalme: una pieza es más larga que el tramo y se une.'
      : 'Hay $n empalmes: algunas piezas son más largas que el tramo y se unen.';

  // Trabajo libre
  static String elementoLista(String clave, String etiqueta, int n) =>
      '${_singular[clave] ?? etiqueta} $n';
  static String agregarElemento(String clave, String etiqueta) =>
      'Agregar ${_minuscula(_singular[clave] ?? etiqueta)}';
  static String quitarElemento(String nombre) => 'Quitar ${_minuscula(nombre)}';
  static String duplicarElemento(String nombre) =>
      'Duplicar ${_minuscula(nombre)}';
  static const String listaVacia = 'Todavía no hay nada aquí.';
  static const String quitarTitulo = '¿Quitar este renglón?';
  static String quitarMensaje(String nombre) =>
      'Se borra lo que capturaste en «$nombre». No se puede deshacer.';
  static const String quitar = 'Quitar';
  static const Map<String, String> _singular = {
    'piezas': 'Pieza',
    'paneles': 'Panel',
    'herrajes': 'Herraje',
  };

  static String _minuscula(String t) =>
      t.isEmpty ? t : t[0].toLowerCase() + t.substring(1);

  // Ajustes del presupuesto
  static const String ajustar = 'Ajustar';
  static const String tituloAjustar = 'Ajustar este presupuesto';
  static const String ajIntro =
      'Estos cambios valen solo para este trabajo. Tu forma de cobrar no '
      'se toca.';
  static const String ajUsual = 'Descuento e IVA';
  static const String ajDescuento = 'Descuento';
  static const String ajDescuentoUnidad = '%';
  static const String ajDescuentoFuera = 'El descuento va de 0 a 100 %.';
  static String ajNormal(String valor) => 'Valor normal: $valor';
  static const String ajIva = 'Agregar IVA';
  static const String ajVolverNormal = 'Volver al valor normal';
  static const String ajTarifaTitulo = 'Cambiar una tarifa solo aquí';
  static const String ajTarifa = 'Tarifa';
  static const String ajTarifaValor = 'Valor en este trabajo';
  static const String ajCambiadas = 'Cambiadas en este trabajo';
  static String ajCambiadaFila(String normal) => 'Normal: $normal';
  static const String ajFijarTitulo = 'Fijar un renglón a mano';
  static const String ajRenglon = 'Renglón';
  static const String ajMonto = 'Monto';
  static const String ajFijadoAMano = 'Fijado a mano';
  static const String ajQuitar = 'Quitar';
  static const String ajTarifaVieja = 'Una tarifa que ya no existe';
  static const String ajRenglonViejo = 'Un renglón que ya no existe';
  static const String ajExtraTitulo = 'Agregar un renglón extra';
  static const String ajExtraNombre = 'Nombre del renglón';
  static const String ajExtraCategoria = 'Categoría';
  static const String ajExtraAgregar = 'Agregar renglón';
  static const String ajExtraFalta = 'Escribe un nombre y un monto.';
  static const String ajExtraLista = 'Renglones agregados';
  static const String ajListo = 'Listo';
  static const String ajTotal = 'Total';
  static const String ajSinTotal = 'Sin total por ahora';
  static const String ajSinTarifas = 'No hay tarifas para cambiar.';

  // Modo cliente
  static const String ensenarAlCliente = 'Enseñar al cliente';
  static const String montarEnFoto = 'Montar en la foto';
  static const String clienteSalir = 'Salir';
  static const String clienteAvisoSalir = 'Mantén presionado para salir';
  static const String clienteIva = 'IVA';
  static const String clienteSinNada = 'No hay nada que enseñar todavía.';
  static String clienteOpcion(int n, int de) => 'Opción $n de $de';
  static const String clienteFoto = 'Foto';
  static const String clientePlano = 'Plano';

  // Enviar al cliente
  static const String enviarAlCliente = 'Enviar al cliente';
  static const String enviarPdfCliente = 'PDF para el cliente';
  static const String enviarImagen = 'Imagen para WhatsApp';
  static const String enviarPdfTaller = 'PDF con hoja del taller';
  static const String envioNoDisponible =
      'Este teléfono no puede abrir la hoja de compartir.';
  static const String envioNoSePudo =
      'No se pudo armar o compartir el archivo. Intenta de nuevo.';
  static const String envioTituloCompartir = 'Presupuesto';
  static const String envioPreguntaTitulo = '¿Lo marcas como enviado?';
  static const String envioPreguntaMensaje =
      'El precio ya no cambiará aunque suban los materiales.';
  static const String envioMarcar = 'Marcar como enviado';
  static const String envioTodaviaNo = 'Todavía no';
  static const String envioNoSeMarco =
      'No se pudo marcar como enviado. Inténtalo desde el trabajo.';
  static const String envioAnticipo = 'Anticipo';
  static const String envioVigencia = 'Vigencia';
  static const String envioEntrega = 'Tiempo de entrega';
  static const String envioGarantia = 'Garantía';
  static const String envioNotas = 'Notas';
  static const String envioListaCompra = 'Lista de compra';
  static const String envioCortes = 'Cortes por tramo';

  // Dibujo de los cortes (D-047)
  static const String esquinasTitulo = 'Esquinas';
  static String esquinaTitulo(String a, String b, String material) =>
      '$a con $b · $material';
  static const String esquinaExplicacion =
      'Corta a 45° las dos puntas de cada pieza, en sentidos contrarios, '
      'para que cierren en escuadra.';
  static String esquinaMedidas(String a, String ma, String b, String mb) =>
      'Mide por la orilla larga: $a $ma, $b $mb.';
  static const String esquinaDescripcion =
      'Esquina a inglete vista de frente, con la línea de 45° donde se juntan.';
  static const String tramoDescripcion =
      'Tramo con sus piezas, sus cortes numerados y el sobrante.';

  static String cortesIngleteLinea(List<int> numeros) {
    final t = [for (final n in numeros) '$n'];
    final lista = t.length == 1
        ? t.first
        : '${t.sublist(0, t.length - 1).join(', ')} y ${t.last}';
    return '${t.length == 1 ? 'Corte' : 'Cortes'} $lista: 45°, '
        'por la orilla larga.';
  }
}
