/// Estado editable de un término del editor simple: lo que el usuario va
/// capturando, que puede estar incompleto, y su paso a `editor_simple.dart`.
library;

import '../../motor/recetas/editor_simple.dart';

/// Cómo se da el valor.
enum ModoValor { numero, porcentaje, tarifa, masPorcentaje, porTipo }

/// Los modos que ofrece cada base (`porTipo` no va dentro de un caso).
List<ModoValor> modosPara(BaseSimple b, {bool enCaso = false}) {
  final l = switch (b) {
    BaseSimple.material || BaseSimple.herrajes => [
      ModoValor.numero,
      ModoValor.porcentaje,
      ModoValor.tarifa,
      ModoValor.masPorcentaje,
      ModoValor.porTipo,
    ],
    _ when b.esPorcentaje => [
      ModoValor.porcentaje,
      ModoValor.tarifa,
      ModoValor.porTipo,
    ],
    _ => [ModoValor.numero, ModoValor.tarifa, ModoValor.porTipo],
  };
  return enCaso
      ? [
          for (final m in l)
            if (m != ModoValor.porTipo) m,
        ]
      : l;
}

class CasoEditable {
  CasoEditable({this.tipo, required this.valor});

  String? tipo;
  ValorEditable valor;
}

class ValorEditable {
  ValorEditable({
    this.modo = ModoValor.numero,
    this.numero,
    this.tarifa,
    this.extraEsTarifa = false,
    List<CasoEditable>? casos,
    this.otro,
  }) : casos = casos ?? [];

  ModoValor modo;

  /// Pesos, porcentaje o veces según el modo; también el extra de "más".
  double? numero;
  String? tarifa;

  /// En `masPorcentaje`: el extra es una tarifa y no un porcentaje.
  bool extraEsTarifa;
  final List<CasoEditable> casos;
  ValorEditable? otro;

  /// Un valor vacío del primer modo que permite [base].
  factory ValorEditable.vacio(BaseSimple base, {bool enCaso = false}) =>
      ValorEditable(modo: modosPara(base, enCaso: enCaso).first);

  factory ValorEditable.de(ValorSimple v) => switch (v) {
    NumeroSimple(:final valor) => ValorEditable(numero: valor),
    PorcentajeSimple(:final porcentaje) => ValorEditable(
      modo: ModoValor.porcentaje,
      numero: porcentaje,
    ),
    TarifaSimple(:final clave) => ValorEditable(
      modo: ModoValor.tarifa,
      tarifa: clave,
    ),
    MasPorcentaje(:final extra) => ValorEditable(
      modo: ModoValor.masPorcentaje,
      numero: extra is PorcentajeSimple ? extra.porcentaje : null,
      tarifa: extra is TarifaSimple ? extra.clave : null,
      extraEsTarifa: extra is TarifaSimple,
    ),
    PorTipo(:final casos, :final otro) => ValorEditable(
      modo: ModoValor.porTipo,
      casos: [
        for (final e in casos.entries)
          CasoEditable(tipo: e.key, valor: ValorEditable.de(e.value)),
      ],
      otro: ValorEditable.de(otro),
    ),
  };

  /// `null` mientras falte algo.
  ValorSimple? aSimple() {
    switch (modo) {
      case ModoValor.numero:
        return numero == null ? null : NumeroSimple(numero!);
      case ModoValor.porcentaje:
        return numero == null ? null : PorcentajeSimple(numero!);
      case ModoValor.tarifa:
        return tarifa == null ? null : TarifaSimple(tarifa!);
      case ModoValor.masPorcentaje:
        if (extraEsTarifa) {
          return tarifa == null ? null : MasPorcentaje(TarifaSimple(tarifa!));
        }
        return numero == null ? null : MasPorcentaje(PorcentajeSimple(numero!));
      case ModoValor.porTipo:
        final mapa = <String, ValorSimple>{};
        for (final c in casos) {
          final v = c.valor.aSimple();
          if (c.tipo == null || v == null || mapa.containsKey(c.tipo)) {
            return null;
          }
          mapa[c.tipo!] = v;
        }
        final resto = otro?.aSimple();
        return resto == null ? null : PorTipo(casos: mapa, otro: resto);
    }
  }
}

class TerminoEditable {
  TerminoEditable({required this.base, required this.valor, this.dato});

  BaseSimple base;
  ValorEditable valor;
  String? dato;

  factory TerminoEditable.de(TerminoSimple t) => TerminoEditable(
    base: t.base,
    valor: ValorEditable.de(t.valor),
    dato: t.dato,
  );

  TerminoSimple? aSimple() {
    final v = valor.aSimple();
    return v == null ? null : TerminoSimple(base: base, valor: v, dato: dato);
  }
}
