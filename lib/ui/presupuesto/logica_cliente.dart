/// Lo que se le enseña al cliente, ya armado en textos. Solo lee lo que el
/// cálculo ya produjo (la presentación elegida y el plano): no suma ni mide, y
/// nada interno (utilidad, costos, fórmulas, cortes) pasa por aquí.
library;

import '../../datos/modelos/configuracion.dart';
import '../../datos/modelos/proyecto.dart';
import '../../datos/presupuestos.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/error_motor.dart';
import '../../motor/medicion/modelo.dart';
import '../../motor/plantillas/descripcion.dart';
import '../../motor/plantillas/registro.dart';
import '../../visual/plano/plano.dart';
import '../formato.dart';
import 'logica_formulario.dart';
import 'logica_plano.dart';
import 'textos_presupuesto.dart';

/// Un renglón del desglose que ve el cliente.
typedef RenglonCliente = ({String nombre, String monto});

/// Una página del modo cliente: una opción del trabajo.
class PaginaCliente {
  const PaginaCliente({
    required this.opcionId,
    required this.titulo,
    required this.total,
    required this.renglones,
    required this.esEjemplo,
    this.etiquetaOpcion,
    this.nombreOpcion,
    this.descripcion,
    this.plano,
    this.rutaMontaje,
  });

  final int opcionId;

  /// Título del trabajo, con las medidas sin partir en dos renglones.
  final String titulo;

  /// `Opción 1 de 3`; `null` si el trabajo tiene una sola.
  final String? etiquetaOpcion;
  final String? nombreOpcion;
  final String? descripcion;

  /// Total en dinero, listo para mostrar.
  final String total;

  /// Vacío en modo `total`; con IVA, el último renglón es el impuesto.
  final List<RenglonCliente> renglones;

  /// Hay datos de muestra en el cálculo: se marca EJEMPLO.
  final bool esEjemplo;

  /// `null` en el trabajo libre, que no tiene dibujo.
  final PlanoDelTrabajo? plano;

  /// Foto de montaje de la opción, relativa a la carpeta de fotos; `null` si
  /// no hay y se enseña el plano.
  final String? rutaMontaje;
}

/// La imagen del trabajo, con una sola regla para el PDF, la imagen y el modo
/// cliente: la foto de `montaje` más reciente (id mayor) de la opción; si no
/// hay, `null` y se usa el plano.
Foto? elegirFotoDeMontaje(List<Foto> fotos, int opcionId) {
  Foto? mejor;
  for (final f in fotos) {
    if (f.tipo != TipoFoto.montaje || f.opcionId != opcionId) continue;
    if (mejor == null || f.id > mejor.id) mejor = f;
  }
  return mejor;
}

/// La descripción del trabajo en la unidad de Ajustes; `null` si no se puede
/// escribir (sin modelo o con un error del motor).
String? descripcionDelTrabajo(
  PresupuestoDeOpcion presupuesto,
  RegistroPlantillas registro,
  UnidadMedida unidad,
) {
  final entrada = presupuesto.entrada;
  final modelo = presupuesto.resultado.modelo;
  if (entrada == null || modelo == null) return null;
  try {
    return describirTrabajo(
      modelo,
      completar(registro.porId(entrada.plantilla).esquema, entrada.parametros),
      entrada.catalogo,
      datosTrabajo: entrada.datosTrabajo,
      escribirMedidas: (a, b) => anchoPorAlto(a, b, unidad: unidad),
    );
  } on ErrorMotor {
    return null;
  }
}

/// El plano del modo cliente (con cotas, sin marcas); `null` en el trabajo
/// libre, que no tiene dibujo.
PlanoDelTrabajo? planoParaCliente(
  ModeloPiezas modelo,
  Catalogo catalogo,
  UnidadMedida unidad,
) {
  if (modelo.plantilla == 'libre') return null;
  final dibujo = construirPlano(
    modelo,
    OpcionesPlano(
      catalogo: catalogo,
      escribirMedida: (mm) => medida(mm, unidad: unidad),
      modoCliente: true,
    ),
  );
  return (
    plano: dibujo,
    descripcion: TextosPresupuesto.planoDescripcion(
      medida(modelo.caja.ancho, unidad: unidad),
      medida(modelo.caja.alto, unidad: unidad),
    ),
  );
}

/// Si el cálculo usa algo marcado como ejemplo: su forma de cobrar, una
/// tarifa o un material de los que mide.
bool usaDatosDeEjemplo(
  PresupuestoDeOpcion presupuesto, {
  required List<ArticuloGuardado> materiales,
  required List<Tarifa> tarifas,
  required List<RecetaGuardada> formas,
}) {
  final entrada = presupuesto.entrada;
  if (entrada == null) return false;
  final usados = presupuesto.resultado.medicion?.porArticulo.keys.toSet() ?? {};
  return formas.any(
        (f) => f.esEjemplo && f.receta.clave == entrada.receta.clave,
      ) ||
      tarifas.any(
        (t) => t.esEjemplo && entrada.parametrosUsuario.containsKey(t.clave),
      ) ||
      materiales.any((m) => m.esEjemplo && usados.contains(m.articulo.clave));
}

/// Una página por cada opción con resultado sin errores, en su orden. Una
/// opción enviada trae su instantánea (lo que el cliente recibió), y de ahí
/// sale todo lo que se muestra.
List<PaginaCliente> armarPaginasCliente({
  required String tituloTrabajo,
  required List<({Opcion opcion, PresupuestoDeOpcion presupuesto})> opciones,
  required RegistroPlantillas registro,
  required UnidadMedida unidad,
  required bool Function(PresupuestoDeOpcion) esEjemplo,
  List<Foto> fotos = const [],
}) {
  final validas = [
    for (final o in opciones)
      if (!o.presupuesto.resultado.hayErrores &&
          o.presupuesto.resultado.evaluacion != null &&
          o.presupuesto.presentacion != null &&
          o.presupuesto.entrada != null)
        o,
  ];
  return [
    for (var i = 0; i < validas.length; i++)
      _pagina(
        tituloTrabajo: tituloTrabajo,
        opcion: validas[i].opcion,
        presupuesto: validas[i].presupuesto,
        registro: registro,
        unidad: unidad,
        esEjemplo: esEjemplo(validas[i].presupuesto),
        montaje: elegirFotoDeMontaje(fotos, validas[i].opcion.id),
        posicion: validas.length > 1 ? (i + 1, validas.length) : null,
      ),
  ];
}

PaginaCliente _pagina({
  required String tituloTrabajo,
  required Opcion opcion,
  required PresupuestoDeOpcion presupuesto,
  required RegistroPlantillas registro,
  required UnidadMedida unidad,
  required bool esEjemplo,
  required Foto? montaje,
  required (int, int)? posicion,
}) {
  final entrada = presupuesto.entrada!;
  final pres = presupuesto.presentacion!;
  final modelo = presupuesto.resultado.modelo;

  final descripcion = descripcionDelTrabajo(presupuesto, registro, unidad);
  final plano = modelo == null
      ? null
      : planoParaCliente(modelo, entrada.catalogo, unidad);

  return PaginaCliente(
    opcionId: opcion.id,
    titulo: sinPartirMedidas(tituloTrabajo),
    etiquetaOpcion: posicion == null
        ? null
        : TextosPresupuesto.clienteOpcion(posicion.$1, posicion.$2),
    nombreOpcion: posicion == null
        ? null
        : sinPartirMedidas(opcion.datos.nombre),
    descripcion: descripcion == null ? null : sinPartirMedidas(descripcion),
    total: dinero(pres.total),
    renglones: [
      for (final i in pres.items) (nombre: i.nombre, monto: dinero(i.centavos)),
      if (pres.items.isNotEmpty && pres.impuesto != 0)
        (nombre: TextosPresupuesto.clienteIva, monto: dinero(pres.impuesto)),
    ],
    esEjemplo: esEjemplo,
    plano: plano,
    rutaMontaje: montaje?.ruta,
  );
}

/// La página con que se abre: la de [opcionId], o la primera.
int paginaInicial(List<PaginaCliente> paginas, int? opcionId) {
  final i = paginas.indexWhere((p) => p.opcionId == opcionId);
  return i < 0 ? 0 : i;
}
