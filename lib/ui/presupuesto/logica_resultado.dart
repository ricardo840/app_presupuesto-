/// Lo que la pantalla de resultado muestra, ya convertido en textos. Todo sale
/// del `ResultadoPresupuesto` del motor; aquí solo se da formato (sin Flutter).
library;

import '../../datos/modelos/configuracion.dart';
import '../../motor/catalogo/articulo.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/catalogo/derivados.dart';
import '../../motor/medicion/cortes.dart';
import '../../motor/medicion/medir.dart';
import '../../motor/numeros.dart' as num_motor;
import '../../motor/presupuesto.dart';
import '../../motor/recetas/ayuda.dart';
import '../../motor/recetas/evaluacion.dart';
import '../../motor/recetas/nombres.dart';
import '../../motor/recetas/receta.dart';
import '../formato.dart';
import 'formula_legible.dart';

String _minuscula(String t) {
  if (t.length < 2) return t.toLowerCase();
  // Una sigla (IVA, PTR) se queda como está.
  if (t[1] == t[1].toUpperCase() && t[1] != t[1].toLowerCase()) return t;
  return t[0].toLowerCase() + t.substring(1);
}

/// Nombres con que se leen las fórmulas: de las tarifas, los datos del
/// trabajo, los conceptos de la forma de cobrar, las cantidades de la
/// medición, los artículos y los tipos de trabajo.
class NombresDeCalculo {
  NombresDeCalculo({
    List<Tarifa> tarifas = const [],
    List<CampoTrabajo> campos = const [],
    Receta? receta,
    Catalogo? catalogo,
    Map<String, String> plantillas = const {},
  }) {
    for (final a in ayudaNombres) {
      nombres[a.nombre] = a.etiqueta;
      if (a.unidad == r'$') _dinero.add(a.nombre);
    }
    if (catalogo != null) {
      for (final a in catalogo.articulos) {
        nombres[a.clave] = a.nombre;
      }
    }
    nombres.addAll(plantillas);
    for (final c in receta?.conceptos ?? const <Concepto>[]) {
      nombres[c.clave] = _minuscula(c.nombre);
      if (c.categoria != Categoria.auxiliar.clave) _dinero.add(c.clave);
    }
    for (final t in tarifas) {
      nombres[t.clave] = _minuscula(t.nombre);
      if (t.unidad.startsWith(r'$')) _dinero.add(t.clave);
    }
    for (final c in campos) {
      nombres[c.clave] = _minuscula(c.nombre);
    }
  }

  /// Nombre interno → cómo se lee.
  final Map<String, String> nombres = {};
  final Set<String> _dinero = {};

  bool esDinero(String nombre) => _dinero.contains(nombre);

  /// El nombre para leer; sin conocerlo, el mismo.
  String de(String nombre) => nombres[nombre] ?? nombre;

  /// Un valor del rastro: dinero con signo de pesos, números sin ceros de
  /// sobra, sí o no, y las cadenas con el nombre que tengan.
  String valor(String nombre, Object v, {int decimales = 2}) => switch (v) {
    final bool b => b ? 'sí' : 'no',
    final String t => nombres[t] ?? t,
    final double d when esDinero(nombre) => dinero(num_motor.centavos(d)),
    final double d => numero(d, decimales: decimales),
    _ => '$v',
  };
}

// ------------------------------------------------------------------ desglose

/// Cómo se llama cada categoría para quien cotiza.
String etiquetaCategoria(Categoria c) => switch (c) {
  Categoria.material => 'Material',
  Categoria.manoObra => 'Mano de obra',
  Categoria.global => 'Precio todo incluido',
  Categoria.extra => 'Extra',
  Categoria.utilidad => 'Utilidad',
  Categoria.descuento => 'Descuento',
  Categoria.impuesto => 'Impuesto',
  Categoria.auxiliar => 'Cálculo de apoyo',
};

/// La unidad de una línea de apoyo, deducida de su nombre ("Horas
/// estimadas" → horas); vacía si no se reconoce.
String unidadDeApoyo(String nombre) {
  final n = nombre.toLowerCase();
  // Palabras completas: "pesos" es dinero y "ahora" no es una hora.
  bool tiene(String patron) => RegExp('\\b(?:$patron)\\b').hasMatch(n);
  if (tiene('horas?')) return 'horas';
  if (tiene('minutos?')) return 'min';
  if (tiene('kilos?|kg|peso')) return 'kg';
  return '';
}

/// El valor de una línea: dinero, o la cantidad de apoyo con su unidad.
String valorDeLinea(LineaEvaluada l) {
  final c = l.centavos;
  if (c != null) return dinero(c);
  final u = unidadDeApoyo(l.nombre);
  final n = numero(l.valorAuxiliar!, decimales: 2);
  return u.isEmpty ? n : '$n $u';
}

/// Un subtotal del desglose.
class FilaSubtotal {
  const FilaSubtotal(this.clave, this.nombre, this.centavos);

  final String clave;
  final String nombre;
  final int centavos;
}

/// Líneas que se aplican, las que no y los subtotales, en el orden del motor.
class Desglose {
  const Desglose({
    required this.aplican,
    required this.noAplican,
    required this.subtotales,
  });

  final List<LineaEvaluada> aplican;
  final List<LineaEvaluada> noAplican;
  final List<FilaSubtotal> subtotales;
}

Desglose armarDesglose(Evaluacion ev) {
  final ag = ev.agregados;
  return Desglose(
    aplican: [
      for (final l in ev.lineas)
        if (l.aplica) l,
    ],
    noAplican: [
      for (final l in ev.lineas)
        if (!l.aplica) l,
    ],
    subtotales: [
      FilaSubtotal('costo_directo', 'Costo directo', ag['costo_directo']!),
      FilaSubtotal('subtotal', 'Subtotal', ag['subtotal']!),
      if (ag['total_impuesto']! != 0)
        FilaSubtotal('total_impuesto', 'Impuestos', ag['total_impuesto']!),
      if (ev.ajusteRedondeo != 0)
        FilaSubtotal(
          'ajuste_redondeo',
          'Ajuste por redondeo',
          ev.ajusteRedondeo,
        ),
    ],
  );
}

/// De dónde salió un número, en frases.
class OrigenTexto {
  const OrigenTexto({
    required this.titulo,
    this.explicacion,
    this.formula,
    this.conValores,
    this.resultado,
    this.condicion,
    this.valores = const [],
  });

  final String titulo;

  /// "Fijado a mano", "Agregado a mano" o la explicación de un subtotal.
  final String? explicacion;

  /// "horas × tarifa por hora × personas trabajando".
  final String? formula;

  /// "3.29 × $150.00 × 1 = $494.10".
  final String? conValores;
  final String? resultado;

  /// Cuándo se cobra, si la línea tiene condición.
  final String? condicion;

  /// Nombre y valor de cada cosa consultada.
  final List<(String, String)> valores;
}

OrigenTexto origenDeLinea(LineaEvaluada l, NombresDeCalculo n) {
  final resultado = valorDeLinea(l);
  final r = l.rastro;
  if (r == null) {
    return OrigenTexto(
      titulo: l.nombre,
      explicacion: l.origen == OrigenLinea.extra
          ? 'Agregado a mano'
          : 'Fijado a mano',
      resultado: resultado,
    );
  }
  final texto = {
    // Con tres decimales la cuenta se puede comprobar: 3.294 × $150.00 da
    // $494.10; con 3.29 no.
    for (final e in r.valores.entries)
      e.key: n.valor(e.key, e.value, decimales: 3),
  };
  return OrigenTexto(
    titulo: l.nombre,
    formula: formulaLegible(r.formula, n.nombres),
    conValores:
        '${formulaConValores(r.formula, texto, n.nombres)} = $resultado',
    resultado: resultado,
    condicion: r.condicion == null
        ? null
        : formulaLegible(r.condicion!, n.nombres),
    valores: [
      for (final e in r.valores.entries)
        (n.de(e.key), n.valor(e.key, e.value, decimales: 3)),
    ],
  );
}

/// Un subtotal: de qué partes se suma.
OrigenTexto origenDeSubtotal(FilaSubtotal f, NombresDeCalculo n) {
  final partes = agregadosCompuestos[f.clave];
  return OrigenTexto(
    titulo: f.nombre,
    explicacion: partes == null
        ? (f.clave == 'ajuste_redondeo'
              ? 'Lo que se sumó o se quitó para redondear el total.'
              : 'Suma de los conceptos de esta categoría.')
        : '${n.de(f.clave)} = ${partes.map(n.de).join(' + ')}',
    resultado: dinero(f.centavos),
  );
}

// ---------------------------------------------------------------- materiales

String _plural(int n, String uno, String varios) => n == 1 ? uno : varios;

/// Una fila de la lista de compra.
class FilaMaterial {
  const FilaMaterial({
    required this.nombre,
    required this.comprar,
    required this.usado,
    required this.kg,
    required this.costo,
  });

  final String nombre;

  /// "3 tramos de 6.00 m", "1 hoja", "6 piezas", "18.5 kg".
  final String comprar;

  /// "17.31 m usados"; vacío en un herraje.
  final String usado;
  final String kg;
  final String costo;
}

class ListaDeCompra {
  const ListaDeCompra({
    required this.filas,
    required this.totalMaterial,
    required this.pesoTotal,
  });

  final List<FilaMaterial> filas;
  final String totalMaterial;
  final String pesoTotal;
}

ListaDeCompra armarListaDeCompra(Medicion m, Catalogo catalogo) {
  final filas = <FilaMaterial>[];
  for (final e in m.porArticulo.entries) {
    final a = catalogo.articulo(e.key);
    final x = e.value;
    final d = catalogo.derivados(e.key);
    String comprar;
    String usado = '';
    switch (x.tipo) {
      case TipoArticulo.perfil:
        usado =
            '${medida(x.metros * 1000, unidad: UnidadMedida.metros)} usados';
        comprar = switch (a.unidadCompra) {
          UnidadCompra.tramo =>
            '${x.tramos} ${_plural(x.tramos, 'tramo', 'tramos')} de '
                '${medida(a.largoTramoMm!, unidad: UnidadMedida.metros)}',
          UnidadCompra.kg when d is DerivadosPerfil =>
            // Los tramos completos que se compran, pesados.
            kilos(x.tramos * a.largoTramoMm! / 1000 * d.pesoKgM),
          _ => medida(x.metros * 1000, unidad: UnidadMedida.metros),
        };
      case TipoArticulo.lamina:
        usado = '${metrosCuadrados(x.m2)} usados';
        final areaHoja = a.hojaMm!.ancho * a.hojaMm!.largo / 1e6;
        comprar = switch (a.unidadCompra) {
          UnidadCompra.hoja =>
            '${x.hojas} ${_plural(x.hojas, 'hoja', 'hojas')}',
          UnidadCompra.kg when d is DerivadosLamina => kilos(
            x.hojas * areaHoja * d.pesoKgM2,
          ),
          _ => metrosCuadrados(
            x.m2 * (1 + catalogo.constantes.desperdicioLamina),
          ),
        };
      case TipoArticulo.herraje:
      case TipoArticulo.consumible:
        comprar = '${x.cantidad} ${_plural(x.cantidad, 'pieza', 'piezas')}';
    }
    filas.add(
      FilaMaterial(
        nombre: a.nombre,
        comprar: comprar,
        usado: usado,
        kg: x.kg > 0 ? kilos(x.kg) : '',
        costo: dinero(num_motor.centavos(x.costoCompra)),
      ),
    );
  }
  final c = m.cantidades;
  return ListaDeCompra(
    filas: filas,
    totalMaterial: dinero(num_motor.centavos(c['costo_material_compra'] ?? 0)),
    pesoTotal: kilos(c['kg_acero'] ?? 0),
  );
}

// -------------------------------------------------------------------- cortes

class TramoCortado {
  const TramoCortado({
    required this.titulo,
    required this.piezas,
    required this.sobrante,
  });

  final String titulo;

  /// "1.98 m, 1.98 m, 1.98 m".
  final String piezas;
  final String sobrante;
}

class CortesDePerfil {
  const CortesDePerfil({
    required this.nombre,
    required this.resumen,
    required this.tramos,
    required this.empalmes,
  });

  final String nombre;

  /// "3 tramos".
  final String resumen;
  final List<TramoCortado> tramos;

  /// 0 si ninguna pieza es más larga que el tramo.
  final int empalmes;
}

List<CortesDePerfil> armarCortes(
  Medicion m,
  Catalogo catalogo,
  UnidadMedida unidad,
) => [
  for (final e in m.cortes.entries)
    _cortesDe(catalogo.articulo(e.key).nombre, e.value, unidad),
];

CortesDePerfil _cortesDe(String nombre, PlanCortes p, UnidadMedida unidad) =>
    CortesDePerfil(
      nombre: nombre,
      resumen: '${p.tramos} ${_plural(p.tramos, 'tramo', 'tramos')}',
      empalmes: p.empalmes,
      tramos: [
        for (var i = 0; i < p.barras.length; i++)
          TramoCortado(
            titulo: 'Tramo ${i + 1}',
            piezas: p.barras[i]
                .map((l) => medida(l, unidad: unidad))
                .join(', '),
            sobrante: 'Sobra ${medida(p.sobrantesMm[i], unidad: unidad)}',
          ),
      ],
    );

// ---------------------------------------------------------- forma de cobrar

/// Lo que daría cada forma de cobrar con este mismo trabajo, en centavos;
/// `null` si con esa forma no se puede calcular. Cada total sale de
/// `calcularPresupuesto`.
Map<String, int?> totalesPorForma(
  EntradaPresupuesto entrada,
  List<Receta> formas,
) => {
  for (final f in formas)
    f.clave: _total(calcularPresupuesto(entrada.copyWith(receta: f))),
};

int? _total(ResultadoPresupuesto r) =>
    r.hayErrores ? null : r.evaluacion?.total;
