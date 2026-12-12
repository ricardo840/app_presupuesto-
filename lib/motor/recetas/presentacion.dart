/// Presentación al cliente (`docs/MOTOR_RECETAS.md` §7): lo oculto (utilidad,
/// consumibles, redondeo) se reparte entre lo visible y la suma da el total.
/// Todo en centavos enteros.
library;

import 'package:collection/collection.dart';

import '../error_motor.dart';
import '../numeros.dart';
import 'evaluacion.dart';
import 'receta.dart';

const ListEquality<ItemPresentacion> _igualdadItems =
    ListEquality<ItemPresentacion>();

/// Cuánto detalle se enseña al cliente.
enum ModoPresentacion { total, categorias, conceptos }

Never _invalida(String ruta) =>
    throw ErrorMotor('presentacion_invalida', detalle: ruta);

/// Un renglón que ve el cliente.
class ItemPresentacion {
  const ItemPresentacion({required this.nombre, required this.centavos});

  factory ItemPresentacion.fromJson(Object? json, [String base = 'items']) {
    if (json is! Map) _invalida(base);
    final nombre = json['nombre'];
    final centavos = json['centavos'];
    if (nombre is! String) _invalida('$base.nombre');
    if (centavos is! int) _invalida('$base.centavos');
    return ItemPresentacion(nombre: nombre, centavos: centavos);
  }

  final String nombre;

  /// Monto del renglón, en centavos.
  final int centavos;

  Map<String, Object?> toJson() => {'nombre': nombre, 'centavos': centavos};

  @override
  bool operator ==(Object other) =>
      other is ItemPresentacion &&
      other.nombre == nombre &&
      other.centavos == centavos;

  @override
  int get hashCode => Object.hash(nombre, centavos);
}

/// Lo que se enseña y se imprime. En modo `total` no hay renglones.
class Presentacion {
  Presentacion({
    required this.modo,
    required List<ItemPresentacion> items,
    required this.impuesto,
    required this.total,
  }) : items = List.unmodifiable(items);

  factory Presentacion.fromJson(Map<String, Object?> json) {
    final nombreModo = json['modo'];
    final modos = ModoPresentacion.values.where((m) => m.name == nombreModo);
    if (modos.isEmpty) _invalida('modo');
    final crudos = json['items'];
    if (crudos is! List) _invalida('items');
    final items = [
      for (var i = 0; i < crudos.length; i++)
        ItemPresentacion.fromJson(crudos[i], 'items[$i]'),
    ];
    final impuesto = json['impuesto_centavos'];
    if (impuesto is! int) _invalida('impuesto_centavos');
    final total = json['total_centavos'];
    if (total is! int) _invalida('total_centavos');
    return Presentacion(
      modo: modos.first,
      items: items,
      impuesto: impuesto,
      total: total,
    );
  }

  final ModoPresentacion modo;

  /// Renglones en orden; inmodificable.
  final List<ItemPresentacion> items;

  /// Impuesto mostrado, en centavos.
  final int impuesto;

  /// Total del presupuesto, en centavos.
  final int total;

  Map<String, Object?> toJson() => {
    'modo': modo.name,
    'items': [for (final i in items) i.toJson()],
    'impuesto_centavos': impuesto,
    'total_centavos': total,
  };

  @override
  bool operator ==(Object other) =>
      other is Presentacion &&
      other.modo == modo &&
      other.impuesto == impuesto &&
      other.total == total &&
      _igualdadItems.equals(other.items, items);

  @override
  int get hashCode =>
      Object.hash(modo, impuesto, total, _igualdadItems.hash(items));
}

/// Categorías que se enseñan, en orden, con su etiqueta.
const List<(Categoria, String)> _etiquetas = [
  (Categoria.material, 'Materiales'),
  (Categoria.manoObra, 'Mano de obra'),
  (Categoria.global, 'Trabajo de herrería'),
  (Categoria.extra, 'Extras'),
  (Categoria.descuento, 'Descuento'),
];

const String _etiquetaGlobal = 'Trabajo de herrería';

/// Arma lo que ve el cliente a partir de [evaluacion] según [modo].
Presentacion presentar(Evaluacion evaluacion, ModoPresentacion modo) {
  final t = evaluacion.total;
  final i = evaluacion.agregados['total_impuesto']!;
  final b = evaluacion.agregados['base_impuesto']!;

  int baseMostrada;
  int impuestoMostrado;
  if (i != 0) {
    if (b > 0 && b + i > 0) {
      final tasa = i / b;
      baseMostrada = redondear(t / (1 + tasa)).toInt();
    } else {
      // Impuesto fijado a mano sobre nada: no hay tasa que aplicar.
      baseMostrada = t - i;
    }
    impuestoMostrado = t - baseMostrada;
  } else {
    baseMostrada = t;
    impuestoMostrado = 0;
  }

  final visibles = [
    for (final l in evaluacion.lineas)
      if (_etiquetas.any((e) => e.$1 == l.categoria) &&
          l.aplica &&
          l.visibleCliente &&
          l.centavos != 0)
        l,
  ];

  final nombres = <String>[];
  final montos = <int>[];
  switch (modo) {
    case ModoPresentacion.conceptos:
      for (final l in visibles) {
        nombres.add(l.nombre);
        montos.add(l.centavos!);
      }
    case ModoPresentacion.categorias:
      for (final (cat, etiqueta) in _etiquetas) {
        var monto = 0;
        for (final l in visibles) {
          if (l.categoria == cat) monto += l.centavos!;
        }
        if (monto != 0) {
          nombres.add(etiqueta);
          montos.add(monto);
        }
      }
    case ModoPresentacion.total:
      break;
  }

  if (modo != ModoPresentacion.total) {
    final positivos = [
      for (var k = 0; k < montos.length; k++)
        if (montos[k] > 0) k,
    ];
    if (positivos.isEmpty) {
      nombres
        ..clear()
        ..add(_etiquetaGlobal);
      montos
        ..clear()
        ..add(baseMostrada);
    } else {
      final suma = montos.fold<int>(0, (a, m) => a + m);
      final diferencia = baseMostrada - suma;
      final signo = diferencia < 0 ? -1 : 1;
      final porRepartir = BigInt.from(diferencia.abs());
      var pesoTotal = BigInt.zero;
      for (final k in positivos) {
        pesoTotal += BigInt.from(montos[k]);
      }
      final cocientes = <BigInt>[];
      final residuos = <BigInt>[];
      var repartido = BigInt.zero;
      for (final k in positivos) {
        final prod = porRepartir * BigInt.from(montos[k]);
        final c = prod ~/ pesoTotal;
        cocientes.add(c);
        residuos.add(prod - c * pesoTotal);
        repartido += c;
      }
      final sobrante = (porRepartir - repartido).toInt();
      // Resto mayor; en empate, el primero (orden estable por índice).
      final orden = List<int>.generate(positivos.length, (j) => j)
        ..sort((a, c) {
          final cmp = residuos[c].compareTo(residuos[a]);
          return cmp != 0 ? cmp : a.compareTo(c);
        });
      final ganadores = orden.take(sobrante).toSet();
      for (var j = 0; j < positivos.length; j++) {
        final parte = cocientes[j].toInt() + (ganadores.contains(j) ? 1 : 0);
        montos[positivos[j]] += signo * parte;
      }
    }
  }

  return Presentacion(
    modo: modo,
    items: [
      for (var k = 0; k < nombres.length; k++)
        ItemPresentacion(nombre: nombres[k], centavos: montos[k]),
    ],
    impuesto: impuestoMostrado,
    total: t,
  );
}
