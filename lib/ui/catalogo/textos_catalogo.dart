/// Textos de la sección Catálogo, en español de México y sin jerga.
library;

import '../../motor/catalogo/articulo.dart';

abstract final class TextosCatalogo {
  // Lista
  static const String agregarMaterial = 'Agregar material';
  static const String avisoEjemplo =
      'Estos precios son de ejemplo. Cámbialos por los tuyos.';
  static const String buscarMaterial = 'Buscar por nombre, por ejemplo 2 14';
  static const String filtroTipo = 'Tipo';
  static const String filtroTodos = 'Todos';
  static const String filtroPerfiles = 'Perfiles';
  static const String filtroLaminas = 'Láminas';
  static const String filtroHerrajes = 'Herrajes';
  static const String filtroConsumibles = 'Consumibles';
  static const String nadaCoincide = 'Nada coincide con tu búsqueda';
  static const String nadaCoincideDetalle =
      'Prueba con otras palabras o cambia el tipo.';
  static const String mostrarTodo = 'Ver todos los materiales';
  static const String desactivado = 'Desactivado';
  static const String catalogoVacioAccion = 'Agregar mi primer material';
  static String cambiarPrecioDe(String nombre) => 'Cambiar precio de $nombre';
  static String actualizado(String haceCuanto) => 'Actualizado $haceCuanto';
  static String precioPorUnidad(String precio, String unidad) =>
      '$precio por $unidad';

  // Detalle
  static const String cambiarPrecio = 'Cambiar precio';
  static const String seccionDatos = 'Datos del material';
  static const String seccionHistorial = 'Precios anteriores';
  static const String historialVacio = 'Todavía no hay cambios de precio.';
  static const String medidas = 'Medidas';
  static const String espesor = 'Espesor';
  static const String peso = 'Peso';
  static const String seCompraPor = 'Se compra por';
  static const String largoTramo = 'Largo del tramo';
  static const String hoja = 'Medida de la hoja';
  static const String proveedor = 'Proveedor';
  static const String notas = 'Notas';
  static const String desactivar = 'Desactivar';
  static const String activar = 'Activar';
  static const String borrarMaterial = 'Borrar material';
  static const String confirmarBorrarTitulo = '¿Borrar este material?';
  static String confirmarBorrarMensaje(String nombre) =>
      'Se borrará "$nombre" del catálogo. Esto no se puede deshacer.';
  static const String desactivadoPorUso =
      'Este material está en uso en tus trabajos o formas de cobrar, así '
      'que no se borró: se desactivó. Ya no sale al cotizar, pero tus '
      'trabajos anteriores no cambian.';
  static const String materialInactivoAviso =
      'Este material está desactivado: no sale al cotizar.';
  static String kgPorMetro(String n) => '$n kg por metro';
  static String kgPorM2(String n) => '$n kg por m²';
  static String calibreDe(int n, String mm) => 'Calibre $n ($mm)';

  // Cambiar precio
  static const String precioNuevo = 'Precio nuevo';
  static String precioActual(String precio) => 'Precio actual: $precio';
  static const String sigueIgual = 'Sigue igual';
  static const String sigueIgualAyuda =
      'Confirma que el precio es el mismo y renueva su fecha.';
  static const String precioMayorQueCero = 'Escribe un precio mayor que cero.';
  static const String precioIgual = 'Es el mismo precio.';
  static String sube(String pct) => 'Sube $pct %';
  static String baja(String pct) => 'Baja $pct %';

  // Formulario
  static const String tituloNuevo = 'Material nuevo';
  static const String tituloEditar = 'Editar material';
  static const String tipoMaterial = 'Tipo de material';
  static const String familia = 'Clase de perfil';
  static const String tipoPerfil = 'Perfil';
  static const String tipoLamina = 'Lámina';
  static const String tipoHerraje = 'Herraje';
  static const String tipoConsumible = 'Consumible';
  static const String famAngulo = 'Ángulo';
  static const String famSolera = 'Solera';
  static const String famCuadrado = 'Cuadrado macizo';
  static const String famRedondo = 'Redondo macizo';
  static const String famTubular = 'PTR o tubular';
  static const String famTubo = 'Tubo redondo';
  static const String famOtro = 'Otro';
  static const String elegirClase = 'Elige la clase de perfil para seguir.';
  static const String unidadMedidas = 'Escribir medidas en';
  static const String pulgadas = 'Pulgadas';
  static const String milimetros = 'Milímetros';
  static const String ayudaPulgadas = 'Como en la tienda: 2, 1 1/2, 3/16 o 1.5';
  static const String modoEspesor = 'Espesor por';
  static const String modoCalibre = 'Calibre';
  static const String calibre = 'Calibre';
  static const String nombre = 'Nombre';
  static const String ayudaNombre = 'Así lo verás en tus presupuestos.';
  static const String usarNombreSugerido = 'Usar el nombre sugerido';
  static const String unidadCompra = 'Se compra por';
  static const String largoTramoCampo = 'Largo del tramo';
  static const String hojaAncho = 'Ancho de la hoja';
  static const String hojaLargo = 'Largo de la hoja';
  static const String pesoManual = 'Peso por metro de tu proveedor';
  static const String pesoManualOpcional =
      'Peso por metro de tu proveedor (opcional)';
  static const String precio = 'Precio';
  static const String ayudaPrecio = 'Lo que te cuesta una unidad de compra.';
  static const String proveedorCampo = 'Proveedor (opcional)';
  static const String notasCampo = 'Notas (opcional)';
  static const String pesoCalculado = 'Peso calculado';

  // Medidas por familia
  static const String lado = 'Lado';
  static const String diametro = 'Diámetro';
  static const String ancho = 'Ancho';
  static const String alto = 'Alto';
  static const String cara = 'Cara (lo que se ve de frente)';
  static const String fondo = 'Fondo';

  // Errores del formulario
  static const String errNombre = 'Escribe el nombre del material.';
  static const String errFalta = 'Falta esta medida.';
  static const String errEspesor = 'Elige el calibre o escribe el espesor.';
  static const String errEspesorGrueso =
      'El espesor es demasiado grueso para esas medidas. Revísalo.';
  static const String errPrecio = 'Escribe el precio.';
  static const String errPeso =
      'Escribe el peso por metro que te da tu proveedor.';
  static const String errClase = 'Elige la clase de perfil.';
  static const String medidaPulgadasInvalida =
      'No entiendo esa medida. Escríbela como 2, 1 1/2, 3/16 o 1.5.';
  static const String medidaMmInvalida =
      'No entiendo esa medida. Escríbela en milímetros, por ejemplo 12.7.';

  // Salir sin guardar
  static const String salirTitulo = '¿Salir sin guardar?';
  static const String salirMensaje =
      'Hiciste cambios que todavía no guardas. Si sales, se pierden.';
  static const String salir = 'Salir';
  static const String seguirEditando = 'Seguir editando';

  static String tipo(TipoArticulo t) => switch (t) {
    TipoArticulo.perfil => tipoPerfil,
    TipoArticulo.lamina => tipoLamina,
    TipoArticulo.herraje => tipoHerraje,
    TipoArticulo.consumible => tipoConsumible,
  };

  static String familiaDe(Familia f) => switch (f) {
    Familia.angulo => famAngulo,
    Familia.solera => famSolera,
    Familia.cuadrado => famCuadrado,
    Familia.redondo => famRedondo,
    Familia.tubular => famTubular,
    Familia.tubo => famTubo,
    Familia.otro => famOtro,
    Familia.lamina => tipoLamina,
  };

  /// Igual que [unidad], con mayúscula inicial, para botones y listas.
  static String unidadTitulo(UnidadCompra u) {
    final t = unidad(u);
    return t[0].toUpperCase() + t.substring(1);
  }

  /// Unidad de compra, para "se compra por" y "$740.00 por tramo".
  static String unidad(UnidadCompra u) => switch (u) {
    UnidadCompra.tramo => 'tramo',
    UnidadCompra.kg => 'kilo',
    UnidadCompra.m => 'metro',
    UnidadCompra.m2 => 'm²',
    UnidadCompra.hoja => 'hoja',
    UnidadCompra.pieza => 'pieza',
    UnidadCompra.litro => 'litro',
  };
}
