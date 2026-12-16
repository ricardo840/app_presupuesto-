/// Escena 3D en JSON (`docs/VISUAL.md` §3). Función pura: convierte el modelo
/// de piezas en elementos; no mide ni calcula precios. Longitudes en mm,
/// redondeadas a 0.1 para que dos llamadas den el mismo texto.
library;

import 'dart:math' as math;

import '../../motor/catalogo/articulo.dart';
import '../../motor/catalogo/catalogo.dart';
import '../../motor/catalogo/derivados.dart';
import '../../motor/medicion/modelo.dart';
import '../error_visual.dart';
import 'acabados.dart';

double _r(num v) => ((v * 10).roundToDouble() / 10) + 0.0;

List<double> _p(Punto3 p) => [_r(p.x), _r(p.y), _r(p.z)];

double _n(Object? v) => (v as num).toDouble();

/// Elemento de la escena: una barra o un panel.
sealed class ElementoEscena {
  const ElementoEscena({required this.id, this.hoja});

  final String id;

  /// Índice de la hoja, o null si no pertenece a ninguna.
  final int? hoja;

  Map<String, Object?> toJson();

  factory ElementoEscena.fromJson(Map<String, Object?> json) {
    final hoja = (json['hoja'] as num?)?.toInt();
    List<double> punto(String k) => [for (final v in json[k]! as List) _n(v)];
    return switch (json['tipo']) {
      'barra' => BarraEscena(
        id: json['id']! as String,
        seccion: json['seccion']! as String,
        p0: punto('p0'),
        p1: punto('p1'),
        cara: _n(json['cara']),
        fondo: _n(json['fondo']),
        hoja: hoja,
      ),
      'panel' => PanelEscena(
        id: json['id']! as String,
        origen: punto('origen'),
        ancho: _n(json['ancho']),
        alto: _n(json['alto']),
        espesor: _n(json['espesor']),
        hoja: hoja,
      ),
      final t => throw ErrorVisual('escena_invalida', detalle: '$t'),
    };
  }
}

/// Perfil con eje de [p0] a [p1] (`[x, y, z]` en mm).
class BarraEscena extends ElementoEscena {
  const BarraEscena({
    required super.id,
    required this.seccion,
    required this.p0,
    required this.p1,
    required this.cara,
    required this.fondo,
    super.hoja,
  });

  /// `redonda` o `rectangular`.
  final String seccion;
  final List<double> p0;
  final List<double> p1;
  final double cara;
  final double fondo;

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'tipo': 'barra',
    'seccion': seccion,
    'p0': p0,
    'p1': p1,
    'cara': cara,
    'fondo': fondo,
    if (hoja != null) 'hoja': hoja,
  };
}

/// Lámina rectangular paralela a XY; [origen] es su esquina inferior izquierda
/// y su z es el centro del espesor.
class PanelEscena extends ElementoEscena {
  const PanelEscena({
    required super.id,
    required this.origen,
    required this.ancho,
    required this.alto,
    required this.espesor,
    super.hoja,
  });

  final List<double> origen;
  final double ancho;
  final double alto;
  final double espesor;

  @override
  Map<String, Object?> toJson() => {
    'id': id,
    'tipo': 'panel',
    'origen': origen,
    'ancho': ancho,
    'alto': alto,
    'espesor': espesor,
    if (hoja != null) 'hoja': hoja,
  };
}

/// Eje de giro de una hoja.
class HojaEscena {
  const HojaEscena({
    required this.indice,
    required this.bisagraX,
    required this.abreHacia,
    required this.giro,
  });

  factory HojaEscena.fromJson(Map<String, Object?> json) => HojaEscena(
    indice: (json['indice']! as num).toInt(),
    bisagraX: _n(json['bisagra_x']),
    abreHacia: json['abre_hacia']! as String,
    giro: json['giro']! as String,
  );

  final int indice;
  final double bisagraX;

  /// `adentro`.
  final String abreHacia;

  /// Lado de la bisagra: `izquierda` o `derecha`.
  final String giro;

  Map<String, Object?> toJson() => {
    'indice': indice,
    'bisagra_x': bisagraX,
    'abre_hacia': abreHacia,
    'giro': giro,
  };
}

/// Escena completa, versión 1.
class Escena {
  const Escena({
    required this.ancho,
    required this.alto,
    required this.fondo,
    required this.acabado,
    required this.elementos,
    required this.hojas,
  });

  factory Escena.fromJson(Map<String, Object?> json) {
    final caja = json['caja']! as Map;
    final a = (json['acabado']! as Map).cast<String, Object?>();
    final id = a['id']! as String;
    return Escena(
      ancho: _n(caja['ancho']),
      alto: _n(caja['alto']),
      fondo: _n(caja['fondo']),
      acabado: Acabado(
        id: id,
        nombre: acabadoPorId(id)?.nombre ?? id,
        color: a['color']! as String,
        rugosidad: _n(a['rugosidad']),
        metalico: _n(a['metalico']),
      ),
      elementos: [
        for (final e in json['elementos']! as List)
          ElementoEscena.fromJson((e as Map).cast<String, Object?>()),
      ],
      hojas: [
        for (final h in json['hojas']! as List)
          HojaEscena.fromJson((h as Map).cast<String, Object?>()),
      ],
    );
  }

  /// Caja envolvente, en mm.
  final double ancho;
  final double alto;
  final double fondo;
  final Acabado acabado;
  final List<ElementoEscena> elementos;
  final List<HojaEscena> hojas;

  Map<String, Object?> toJson() => {
    'version': 1,
    'unidades': 'mm',
    'caja': {'ancho': ancho, 'alto': alto, 'fondo': fondo},
    'acabado': {
      'id': acabado.id,
      'color': acabado.color,
      'rugosidad': acabado.rugosidad,
      'metalico': acabado.metalico,
    },
    'elementos': [for (final e in elementos) e.toJson()],
    'hojas': [for (final h in hojas) h.toJson()],
  };
}

/// Arma la escena 3D del [modelo] con el [acabado] dado.
Escena construirEscena(
  ModeloPiezas modelo,
  Catalogo catalogo,
  Acabado acabado,
) {
  final elementos = <ElementoEscena>[];
  // Bordes en x de cada elemento, por hoja, para ubicar las bisagras.
  final bordes = <int, List<double>>{};
  var fondoMax = 0.0;
  var espesorMax = 0.0;

  for (final p in modelo.piezas) {
    final a = p.p0, b = p.p1;
    if (a == null || b == null) continue;
    if (!catalogo.contiene(p.articulo)) {
      throw ErrorVisual('articulo_desconocido', detalle: p.articulo);
    }
    final d = catalogo.derivados(p.articulo);
    if (d is! DerivadosPerfil || !(d.caraMm > 0)) continue;
    final familia = catalogo.articulo(p.articulo).familia;
    final fondo = d.fondoMm > 0 ? d.fondoMm : d.caraMm;
    fondoMax = math.max(fondoMax, fondo);
    elementos.add(
      BarraEscena(
        id: p.id,
        seccion: familia == Familia.redondo || familia == Familia.tubo
            ? 'redonda'
            : 'rectangular',
        p0: _p(a),
        p1: _p(b),
        cara: _r(d.caraMm),
        fondo: _r(fondo),
        hoja: p.hoja,
      ),
    );
    if (p.hoja != null) {
      bordes.putIfAbsent(p.hoja!, () => []).addAll([
        math.min(a.x, b.x) - d.caraMm / 2,
        math.max(a.x, b.x) + d.caraMm / 2,
      ]);
    }
  }

  for (final p in modelo.paneles) {
    final o = p.origen;
    if (o == null) continue;
    if (!catalogo.contiene(p.articulo)) {
      throw ErrorVisual('articulo_desconocido', detalle: p.articulo);
    }
    final d = catalogo.derivados(p.articulo);
    if (d is! DerivadosLamina) {
      throw ErrorVisual('articulo_desconocido', detalle: p.articulo);
    }
    espesorMax = math.max(espesorMax, d.espesorMm);
    elementos.add(
      PanelEscena(
        id: p.id,
        origen: _p(o),
        ancho: _r(p.ancho),
        alto: _r(p.alto),
        espesor: _r(d.espesorMm),
        hoja: p.hoja,
      ),
    );
    if (p.hoja != null) {
      bordes.putIfAbsent(p.hoja!, () => []).addAll([o.x, o.x + p.ancho]);
    }
  }

  final hojas = <HojaEscena>[];
  final n = modelo.numHojas;
  if (n >= 2 || (n == 1 && modelo.plantilla.startsWith('porton'))) {
    for (var i = 0; i < n; i++) {
      final giraDerecha = n >= 2 && i == n - 1;
      final xs = bordes[i] ?? const <double>[];
      final x = xs.isEmpty
          ? (giraDerecha ? modelo.caja.ancho : 0.0)
          : giraDerecha
          ? xs.reduce(math.max)
          : xs.reduce(math.min);
      hojas.add(
        HojaEscena(
          indice: i,
          bisagraX: _r(x),
          abreHacia: 'adentro',
          giro: giraDerecha ? 'derecha' : 'izquierda',
        ),
      );
    }
  }

  return Escena(
    ancho: _r(modelo.caja.ancho),
    alto: _r(modelo.caja.alto),
    fondo: _r(fondoMax > 0 ? fondoMax : espesorMax),
    acabado: acabado,
    elementos: elementos,
    hojas: hojas,
  );
}
