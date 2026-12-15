/// Lógica pura de "Ajustar este presupuesto": cómo cambian los ajustes de la
/// opción y qué error toca a cada uno. No calcula dinero: el total sale del
/// controlador.
library;

import '../../datos/modelos/configuracion.dart';
import '../../motor/numeros.dart' as num_motor;
import '../../motor/problema.dart';
import '../../motor/recetas/nombres.dart';
import '../../motor/recetas/receta.dart';
import '../textos.dart';
import 'textos_presupuesto.dart';

/// Las dos tarifas que se ajustan más: tienen su propio lugar arriba.
const String claveDescuento = 'pct_descuento';
const String claveIva = 'con_iva';

/// Tarifas que se pueden cambiar "solo aquí" aparte de descuento e IVA.
List<Tarifa> tarifasCambiables(List<Tarifa> todas) => [
  for (final t in todas)
    if (t.clave != claveDescuento && t.clave != claveIva) t,
];

Tarifa? tarifaDe(List<Tarifa> tarifas, String clave) {
  for (final t in tarifas) {
    if (t.clave == clave) return t;
  }
  return null;
}

/// Valor que se usa en este trabajo: el ajustado o, si no hay, el normal.
Object valorEnTrabajo(Ajustes a, Tarifa t) => a.parametros[t.clave] ?? t.valor;

bool hayCambioDeTarifa(Ajustes a, String clave) =>
    a.parametros.containsKey(clave);

bool _mismo(Object a, Object b) =>
    a is num && b is num ? a.toDouble() == b.toDouble() : a == b;

/// Pone [valor] a la tarifa solo para este trabajo. Si es el valor normal (o
/// `null`), el cambio se quita.
Ajustes ponerTarifa(Ajustes a, Tarifa t, Object? valor) {
  final nuevos = {...a.parametros};
  if (valor == null || _mismo(valor, t.valor)) {
    nuevos.remove(t.clave);
  } else {
    nuevos[t.clave] = valor is num ? valor.toDouble() : valor;
  }
  return _con(a, parametros: nuevos);
}

Ajustes quitarTarifa(Ajustes a, String clave) =>
    _con(a, parametros: {...a.parametros}..remove(clave));

/// El descuento se escribe en por ciento y viaja como fracción.
double fraccionDePorciento(double porciento) => porciento / 100;

/// Por ciento para mostrar; sin los residuos de la multiplicación.
double porcientoDeFraccion(double fraccion) =>
    double.parse((fraccion * 100).toStringAsFixed(4));

/// Mensaje si [porciento] no puede ser un descuento; `null` si es válido.
String? errorDeDescuento(double porciento) => porciento < 0 || porciento > 100
    ? TextosPresupuesto.ajDescuentoFuera
    : null;

Ajustes ponerLineaFija(Ajustes a, String clave, int centavos) =>
    _con(a, fijas: {...a.lineasFijas, clave: centavos / 100});

Ajustes quitarLineaFija(Ajustes a, String clave) =>
    _con(a, fijas: {...a.lineasFijas}..remove(clave));

int centavosDeFija(double pesos) => num_motor.centavos(pesos);

/// Agrega un renglón extra con clave sacada de su nombre. Devuelve los
/// mismos ajustes si el nombre está vacío o la categoría no es dinero.
Ajustes agregarExtra(
  Ajustes a, {
  required String nombre,
  required Categoria categoria,
  required int centavos,
  Set<String> ocupados = const {},
}) {
  final texto = nombre.trim();
  if (texto.isEmpty || !categoria.esDinero) return a;
  final usadas = {...ocupados, for (final e in a.lineasExtra) e.clave};
  final clave = clavePara(texto, usadas);
  return _con(
    a,
    extra: [
      ...a.lineasExtra,
      LineaExtra(
        clave: clave,
        nombre: texto,
        categoria: categoria.clave,
        valor: centavos / 100,
      ),
    ],
  );
}

Ajustes quitarExtra(Ajustes a, String clave) => _con(
  a,
  extra: [
    for (final e in a.lineasExtra)
      if (e.clave != clave) e,
  ],
);

Ajustes _con(
  Ajustes a, {
  Map<String, Object>? parametros,
  Map<String, double>? fijas,
  List<LineaExtra>? extra,
}) => Ajustes(
  parametros: Map.unmodifiable(parametros ?? a.parametros),
  lineasFijas: Map.unmodifiable(fijas ?? a.lineasFijas),
  lineasExtra: List.unmodifiable(extra ?? a.lineasExtra),
);

/// Categorías de dinero en que cabe un renglón extra.
List<Categoria> categoriasParaExtra() => [
  for (final c in Categoria.values)
    if (c.esDinero) c,
];

/// Un renglón de la forma de cobrar que se puede fijar a mano.
class RenglonAjustable {
  const RenglonAjustable(this.clave, this.nombre);

  final String clave;
  final String nombre;
}

List<RenglonAjustable> renglonesAjustables(Receta receta) => [
  for (final c in receta.conceptos)
    if (c.categoria != Categoria.auxiliar.clave)
      RenglonAjustable(c.clave, c.nombre),
];

/// Claves que un renglón extra nuevo no puede repetir.
Set<String> clavesOcupadas({
  required Receta? receta,
  required List<Tarifa> tarifas,
  required Iterable<String> campos,
}) => {
  ...?receta?.conceptos.map((c) => c.clave),
  for (final t in tarifas) t.clave,
  ...campos,
};

/// Errores del motor sobre un ajuste, ya en palabras del taller y agrupados
/// por el ajuste al que tocan.
class ErroresDeAjustes {
  const ErroresDeAjustes({
    this.porTarifa = const {},
    this.porRenglon = const {},
    this.porExtra = const {},
    this.generales = const [],
  });

  final Map<String, String> porTarifa;
  final Map<String, String> porRenglon;

  /// Por posición en la lista de renglones extra.
  final Map<int, String> porExtra;
  final List<String> generales;

  bool get hay =>
      porTarifa.isNotEmpty ||
      porRenglon.isNotEmpty ||
      porExtra.isNotEmpty ||
      generales.isNotEmpty;
}

final RegExp _lugarExtra = RegExp(r'^lineas_extra\[(\d+)\]');

ErroresDeAjustes erroresDeAjustes(List<Problema> problemas) {
  final tarifa = <String, String>{};
  final renglon = <String, String>{};
  final extra = <int, String>{};
  final generales = <String>[];
  for (final p in problemas) {
    final lugar = p.lugar;
    if (!p.esError || lugar == null) continue;
    final mensaje = mensajeDeCodigo(p.codigo, detalle: p.detalle);
    const t = 'ajustes.parametros.';
    const r = 'ajustes.lineas_fijas.';
    if (lugar.startsWith(t)) {
      tarifa.putIfAbsent(lugar.substring(t.length), () => mensaje);
    } else if (lugar.startsWith(r)) {
      renglon.putIfAbsent(lugar.substring(r.length), () => mensaje);
    } else if (_lugarExtra.firstMatch(lugar) case final m?) {
      extra.putIfAbsent(int.parse(m.group(1)!), () => mensaje);
    } else if (lugar.startsWith('ajustes')) {
      generales.add(mensaje);
    }
  }
  return ErroresDeAjustes(
    porTarifa: tarifa,
    porRenglon: renglon,
    porExtra: extra,
    generales: generales,
  );
}
