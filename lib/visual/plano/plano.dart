/// Plano 2D de frente con cotas (`docs/VISUAL.md` §1 y §2). Función pura: toma
/// el modelo de piezas y devuelve primitivas; no mide ni calcula precios.
library;

import 'dart:math' as math;

import '../../motor/catalogo/catalogo.dart';
import '../../motor/catalogo/derivados.dart';
import '../../motor/medicion/modelo.dart';
import 'armado.dart';

/// Punto del plano, en mm. X crece a la derecha y Y hacia arriba, igual que el
/// modelo; el pintor voltea Y al dibujar.
typedef Punto2 = ({double x, double y});

/// Rectángulo del plano, en mm (esquina inferior izquierda, ancho y alto).
typedef Caja2 = ({double x, double y, double ancho, double alto});

/// Qué es una forma del plano.
enum TipoForma { perfil, lamina }

/// Qué mide una cota.
enum TipoCota {
  anchoTotal,
  altoTotal,
  anchoHoja,
  huecoBarrotes,
  altoZoclo,
  holguraPiso,
}

/// Polígono ya proyectado. [capa] es su orden de pintado (0 se pinta primero);
/// [z] es la profundidad del centro de la pieza, solo informativa.
class FormaPlano {
  const FormaPlano({
    required this.id,
    required this.grupo,
    required this.tipo,
    required this.capa,
    required this.z,
    required this.puntos,
    this.marca,
  });

  final String id;

  /// Grupo de la pieza o panel en el modelo (`barrotes`, `zoclo`…).
  final String grupo;
  final TipoForma tipo;
  final int capa;
  final double z;
  final List<Punto2> puntos;

  /// Letra del plano de armado (`A`, `B`…); `null` fuera de ese plano.
  final String? marca;

  FormaPlano _conMarca(String? m) => FormaPlano(
    id: id,
    grupo: grupo,
    tipo: tipo,
    capa: capa,
    z: z,
    puntos: puntos,
    marca: m,
  );
}

/// Lado del dibujo donde va una cota.
enum LadoCota { abajo, arriba, izquierda, derecha }

/// Una cota. [p0] y [p1] son los puntos medidos, en mm. Dónde se dibuja la
/// línea no se decide aquí: lo hacen [lado] y [nivel] (0 es el más cercano al
/// dibujo) y la distancia en píxeles la da `disponerPlano`.
class CotaPlano {
  const CotaPlano({
    required this.tipo,
    required this.p0,
    required this.p1,
    required this.lado,
    required this.nivel,
    required this.texto,
  });

  final TipoCota tipo;
  final Punto2 p0;
  final Punto2 p1;
  final LadoCota lado;
  final int nivel;
  final String texto;

  /// Las cotas secundarias se quitan en modo cliente.
  bool get secundaria =>
      tipo != TipoCota.anchoTotal && tipo != TipoCota.altoTotal;

  CotaPlano _conNivel(int n) =>
      CotaPlano(tipo: tipo, p0: p0, p1: p1, lado: lado, nivel: n, texto: texto);
}

/// Plano listo para pintar.
class Plano {
  const Plano({
    required this.caja,
    required this.formas,
    required this.cotas,
    this.marcas = const [],
  });

  /// Contiene todas las formas y los puntos que miden las cotas, sin margen:
  /// el espacio para las cotas lo reserva `disponerPlano`.
  final Caja2 caja;
  final List<FormaPlano> formas;
  final List<CotaPlano> cotas;

  /// Lista de armado: vacía fuera del plano de armado.
  final List<MarcaArmado> marcas;
}

String _metros(double mm) => '${(mm / 1000).toStringAsFixed(2)} m';

String _corteEscrito(TipoCorte c) => switch (c) {
  TipoCorte.recto => 'recto',
  TipoCorte.inglete => '45°',
};

/// Opciones del plano.
class OpcionesPlano {
  const OpcionesPlano({
    required this.catalogo,
    this.escribirMedida = _metros,
    this.modoCliente = false,
    this.armado = false,
    this.escribirCorte = _corteEscrito,
  });

  /// De aquí sale la cara de cada perfil.
  final Catalogo catalogo;

  /// Cómo se escribe una medida en mm; la unidad la elige la interfaz.
  final String Function(double mm) escribirMedida;

  /// Sin cotas secundarias.
  final bool modoCliente;

  /// Plano de armado para el taller: marcas en las formas, la lista de
  /// marcas y sin la cota del hueco entre barrotes.
  final bool armado;

  /// Cómo se escribe un corte en la lista de armado.
  final String Function(TipoCorte corte) escribirCorte;
}

const double _eps = 1e-6;

/// Arma el plano de frente del [modelo].
Plano construirPlano(ModeloPiezas modelo, OpcionesPlano opciones) {
  var formas = _formas(modelo, opciones.catalogo);
  var cotas = _cotas(modelo, formas, opciones.escribirMedida);
  var marcas = const <MarcaArmado>[];
  if (opciones.armado) {
    final a = armarMarcas(
      modelo,
      catalogo: opciones.catalogo,
      dibujados: {for (final f in formas) f.id},
      escribirMedida: opciones.escribirMedida,
      escribirCorte: opciones.escribirCorte,
    );
    marcas = a.lista;
    formas = [for (final f in formas) f._conMarca(a.marcaDeId[f.id])];
    cotas = [
      for (final c in cotas)
        if (c.tipo != TipoCota.huecoBarrotes) c,
    ];
  }
  if (opciones.modoCliente) {
    cotas = [
      for (final c in cotas)
        if (!c.secundaria) c,
    ];
  }
  cotas = _compactar(cotas);
  var minX = 0.0, minY = 0.0;
  var maxX = modelo.caja.ancho, maxY = modelo.caja.alto;
  for (final f in formas) {
    for (final p in f.puntos) {
      minX = math.min(minX, p.x);
      maxX = math.max(maxX, p.x);
      minY = math.min(minY, p.y);
      maxY = math.max(maxY, p.y);
    }
  }
  return Plano(
    caja: (x: minX, y: minY, ancho: maxX - minX, alto: maxY - minY),
    formas: formas,
    cotas: cotas,
    marcas: marcas,
  );
}

/// Renumera los niveles de cada lado sin huecos (0, 1, 2…), en su orden.
List<CotaPlano> _compactar(List<CotaPlano> cotas) => [
  for (final c in cotas)
    c._conNivel(
      {
        for (final o in cotas)
          if (o.lado == c.lado && o.nivel < c.nivel) o.nivel,
      }.length,
    ),
];

List<FormaPlano> _formas(ModeloPiezas modelo, Catalogo catalogo) {
  final lista =
      <
        ({String id, String grupo, TipoForma tipo, double z, List<Punto2> pts})
      >[];
  for (final p in modelo.piezas) {
    final a = p.p0, b = p.p1;
    if (a == null || b == null) continue;
    final d = catalogo.derivados(p.articulo);
    // Lo que no es perfil (cara 0) no se puede dibujar como barra.
    if (d is! DerivadosPerfil || !(d.caraMm > 0)) continue;
    final cara = d.caraMm;
    final dx = b.x - a.x, dy = b.y - a.y;
    final largo = math.sqrt(dx * dx + dy * dy);
    // Normal unitaria al eje; si el eje es un punto, se toma la vertical.
    final nx = largo < _eps ? 0.0 : -dy / largo;
    final ny = largo < _eps ? 1.0 : dx / largo;
    final h = cara / 2;
    lista.add((
      id: p.id,
      grupo: p.grupo,
      tipo: TipoForma.perfil,
      z: (a.z + b.z) / 2,
      pts: [
        (x: a.x + nx * h, y: a.y + ny * h),
        (x: b.x + nx * h, y: b.y + ny * h),
        (x: b.x - nx * h, y: b.y - ny * h),
        (x: a.x - nx * h, y: a.y - ny * h),
      ],
    ));
  }
  for (final p in modelo.paneles) {
    final o = p.origen;
    if (o == null) continue;
    lista.add((
      id: p.id,
      grupo: p.grupo,
      tipo: TipoForma.lamina,
      z: o.z,
      pts: [
        (x: o.x, y: o.y),
        (x: o.x + p.ancho, y: o.y),
        (x: o.x + p.ancho, y: o.y + p.alto),
        (x: o.x, y: o.y + p.alto),
      ],
    ));
  }
  // Orden estable: menor Z primero; a igual Z, el orden del modelo.
  final orden = List<int>.generate(lista.length, (i) => i)
    ..sort((i, j) {
      final c = lista[i].z.compareTo(lista[j].z);
      return c != 0 ? c : i.compareTo(j);
    });
  return [
    for (var k = 0; k < orden.length; k++)
      FormaPlano(
        id: lista[orden[k]].id,
        grupo: lista[orden[k]].grupo,
        tipo: lista[orden[k]].tipo,
        capa: k,
        z: lista[orden[k]].z,
        puntos: lista[orden[k]].pts,
      ),
  ];
}

List<CotaPlano> _cotas(
  ModeloPiezas modelo,
  List<FormaPlano> formas,
  String Function(double mm) escribir,
) {
  final ancho = modelo.caja.ancho, alto = modelo.caja.alto;
  final cotas = <CotaPlano>[];

  CotaPlano cota(
    TipoCota t,
    Punto2 p0,
    Punto2 p1,
    LadoCota lado,
    int nivel,
    double medida,
  ) => CotaPlano(
    tipo: t,
    p0: p0,
    p1: p1,
    lado: lado,
    nivel: nivel,
    texto: escribir(medida),
  );

  // Los totales van al final de cada lado, más lejos que las cotas parciales.
  // Los niveles se compactan después (`_compactar`).
  cotas.add(
    cota(
      TipoCota.anchoTotal,
      (x: 0, y: 0),
      (x: ancho, y: 0),
      LadoCota.abajo,
      1,
      ancho,
    ),
  );
  cotas.add(
    cota(
      TipoCota.altoTotal,
      (x: 0, y: 0),
      (x: 0, y: alto),
      LadoCota.izquierda,
      1,
      alto,
    ),
  );

  // Ancho de cada hoja, abajo.
  final anchoHoja = modelo.detalle['ancho_hoja_mm'];
  if (modelo.numHojas == 2 && anchoHoja is num) {
    for (var h = 0; h < 2; h++) {
      final ids = {
        for (final p in modelo.piezas)
          if (p.hoja == h) p.id,
        for (final p in modelo.paneles)
          if (p.hoja == h) p.id,
      };
      final xs = [
        for (final f in formas)
          if (ids.contains(f.id))
            for (final p in f.puntos) p.x,
      ];
      if (xs.isEmpty) continue;
      cotas.add(
        cota(
          TipoCota.anchoHoja,
          (x: xs.reduce(math.min), y: 0),
          (x: xs.reduce(math.max), y: 0),
          LadoCota.abajo,
          0,
          anchoHoja.toDouble(),
        ),
      );
    }
  }

  // Hueco libre: una vez, en el primer hueco de la primera hoja con barrotes.
  final hueco = modelo.detalle['hueco_libre_mm'];
  if (hueco is num && hueco > 0) {
    final barrotes = [
      for (final f in formas)
        if (f.tipo == TipoForma.perfil && f.grupo == 'barrotes') f,
    ];
    if (barrotes.isNotEmpty) {
      double izqDe(FormaPlano f) => f.puntos.map((p) => p.x).reduce(math.min);
      final izq = izqDe(
        barrotes.reduce((a, b) => izqDe(a) <= izqDe(b) ? a : b),
      );
      cotas.add(
        cota(
          TipoCota.huecoBarrotes,
          (x: izq - hueco, y: alto),
          (x: izq, y: alto),
          LadoCota.arriba,
          0,
          hueco.toDouble(),
        ),
      );
    }
  }

  // Zoclo (relleno mixto): alto de la lámina del zoclo, a la izquierda.
  for (final p in modelo.paneles) {
    final o = p.origen;
    if (p.grupo == 'zoclo' && o != null) {
      cotas.add(
        cota(
          TipoCota.altoZoclo,
          (x: o.x, y: o.y),
          (x: o.x, y: o.y + p.alto),
          LadoCota.izquierda,
          0,
          p.alto,
        ),
      );
      break;
    }
  }

  // Holgura al piso, solo del portón abatible: ahí el motor arma el modelo con
  // el piso en y=0, así que el punto más bajo es la holgura. No se lee de
  // `detalle` porque agregarla al motor cambiaría el modelo de los dorados.
  if (modelo.plantilla == 'porton_abatible' && formas.isNotEmpty) {
    final minY = formas
        .expand((f) => f.puntos.map((p) => p.y))
        .reduce(math.min);
    if (minY > _eps) {
      cotas.add(
        cota(
          TipoCota.holguraPiso,
          (x: ancho, y: 0),
          (x: ancho, y: minY),
          LadoCota.derecha,
          0,
          minY,
        ),
      );
    }
  }
  return cotas;
}
