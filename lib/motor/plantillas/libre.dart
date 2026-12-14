/// Plantilla `libre`: despiece capturado a mano
/// (`docs/MOTOR_MEDICION.md` §4.3). Longitudes en mm.
library;

import '../catalogo/articulo.dart';
import '../catalogo/catalogo.dart';
import '../medicion/modelo.dart';
import '../problema.dart';
import 'plantilla.dart';

/// Trabajo libre: el usuario o la IA dan la lista de piezas, paneles y herrajes.
class PlantillaLibre implements Plantilla {
  const PlantillaLibre();

  @override
  String get id => 'libre';

  @override
  String get nombre => 'Trabajo libre';

  @override
  List<ParametroDef> get esquema => const [
    ParametroDef(
      clave: 'ancho',
      etiqueta: 'Ancho',
      tipo: TipoParametro.longitud,
      min: 1,
      max: 50000,
      ayuda: 'Medida total de lado a lado. Sirve para cobrar por metro.',
    ),
    ParametroDef(
      clave: 'alto',
      etiqueta: 'Alto',
      tipo: TipoParametro.longitud,
      min: 1,
      max: 50000,
      ayuda: 'Medida total de arriba a abajo. Sirve para cobrar por metro.',
    ),
    ParametroDef(
      clave: 'piezas',
      etiqueta: 'Piezas',
      tipo: TipoParametro.lista,
      defecto: <Object?>[],
      ayuda: 'Los tramos que se cortan, cada uno con su largo.',
      campos: [
        ParametroDef(
          clave: 'grupo',
          etiqueta: 'Grupo',
          tipo: TipoParametro.texto,
          defecto: 'piezas',
          ayuda: 'A qué parte pertenece, por ejemplo: postes.',
        ),
        ParametroDef(
          clave: 'articulo',
          etiqueta: 'Artículo',
          tipo: TipoParametro.articulo,
          tiposArticulo: {TipoArticulo.perfil},
          ayuda: 'De qué perfil es la pieza.',
        ),
        ParametroDef(
          clave: 'largo',
          etiqueta: 'Largo',
          tipo: TipoParametro.longitud,
          min: 1,
          max: 50000,
          ayuda: 'A qué largo se corta.',
        ),
        ParametroDef(
          clave: 'cantidad',
          etiqueta: 'Cantidad',
          tipo: TipoParametro.entero,
          min: 1,
          max: 10000,
          ayuda: 'Cuántas piezas iguales se necesitan.',
        ),
        ParametroDef(
          clave: 'corte',
          etiqueta: 'Corte',
          tipo: TipoParametro.opcion,
          defecto: 'recto',
          opciones: ['recto', 'inglete'],
          etiquetasOpciones: {'recto': 'Recto', 'inglete': 'A inglete (45°)'},
          ayuda: 'Recto es a escuadra; a inglete, a 45 grados.',
        ),
      ],
    ),
    ParametroDef(
      clave: 'paneles',
      etiqueta: 'Paneles',
      tipo: TipoParametro.lista,
      defecto: <Object?>[],
      ayuda: 'Los pedazos de lámina que se cortan.',
      campos: [
        ParametroDef(
          clave: 'grupo',
          etiqueta: 'Grupo',
          tipo: TipoParametro.texto,
          defecto: 'paneles',
          ayuda: 'A qué parte pertenece, por ejemplo: hojas.',
        ),
        ParametroDef(
          clave: 'articulo',
          etiqueta: 'Artículo',
          tipo: TipoParametro.articulo,
          tiposArticulo: {TipoArticulo.lamina},
          ayuda: 'De qué lámina es.',
        ),
        ParametroDef(
          clave: 'ancho',
          etiqueta: 'Ancho',
          tipo: TipoParametro.longitud,
          min: 1,
          max: 50000,
          ayuda: 'Ancho del pedazo.',
        ),
        ParametroDef(
          clave: 'alto',
          etiqueta: 'Alto',
          tipo: TipoParametro.longitud,
          min: 1,
          max: 50000,
          ayuda: 'Alto del pedazo.',
        ),
        ParametroDef(
          clave: 'cantidad',
          etiqueta: 'Cantidad',
          tipo: TipoParametro.entero,
          min: 1,
          max: 10000,
          ayuda: 'Cuántos iguales se necesitan.',
        ),
      ],
    ),
    ParametroDef(
      clave: 'herrajes',
      etiqueta: 'Herrajes',
      tipo: TipoParametro.lista,
      defecto: <Object?>[],
      ayuda: 'Bisagras, chapas y lo que se compra por pieza.',
      campos: [
        ParametroDef(
          clave: 'articulo',
          etiqueta: 'Artículo',
          tipo: TipoParametro.articulo,
          tiposArticulo: {TipoArticulo.herraje},
          ayuda: 'Qué herraje es.',
        ),
        ParametroDef(
          clave: 'cantidad',
          etiqueta: 'Cantidad',
          tipo: TipoParametro.entero,
          min: 1,
          max: 10000,
          ayuda: 'Cuántos se necesitan.',
        ),
      ],
    ),
    ParametroDef(
      clave: 'uniones',
      etiqueta: 'Uniones',
      tipo: TipoParametro.entero,
      defecto: 0,
      min: 0,
      max: 100000,
      ayuda: 'Cuántas uniones se sueldan. Cuéntalas a mano.',
    ),
  ];

  @override
  List<Problema> validarReglas(
    Map<String, Object?> parametros,
    Catalogo catalogo,
  ) => const [];

  @override
  ModeloPiezas generar(Map<String, Object?> parametros, Catalogo catalogo) {
    List<Map<String, Object?>> lista(String k) =>
        (parametros[k]! as List<Object?>).cast<Map<String, Object?>>();
    final piezas = lista('piezas');
    final paneles = lista('paneles');
    final herrajes = lista('herrajes');
    return ModeloPiezas(
      plantilla: id,
      caja: (
        ancho: (parametros['ancho']! as num).toDouble(),
        alto: (parametros['alto']! as num).toDouble(),
      ),
      numHojas: 0,
      piezas: [
        for (var i = 0; i < piezas.length; i++)
          Pieza(
            id: 'pieza-${i + 1}',
            grupo: piezas[i]['grupo']! as String,
            articulo: piezas[i]['articulo']! as String,
            largo: (piezas[i]['largo']! as num).toDouble(),
            cantidad: piezas[i]['cantidad']! as int,
            corte: TipoCorte.values.byName(piezas[i]['corte']! as String),
          ),
      ],
      paneles: [
        for (var i = 0; i < paneles.length; i++)
          Panel(
            id: 'panel-${i + 1}',
            grupo: paneles[i]['grupo']! as String,
            articulo: paneles[i]['articulo']! as String,
            ancho: (paneles[i]['ancho']! as num).toDouble(),
            alto: (paneles[i]['alto']! as num).toDouble(),
            cantidad: paneles[i]['cantidad']! as int,
          ),
      ],
      herrajes: [
        for (final h in herrajes)
          Herraje(
            articulo: h['articulo']! as String,
            cantidad: h['cantidad']! as int,
          ),
      ],
      uniones: {'manual': parametros['uniones']! as int},
    );
  }
}
