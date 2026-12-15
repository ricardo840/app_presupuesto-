import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/visual/plano/disposicion.dart';
import 'package:linforge/visual/plano/pintor_plano.dart';
import 'package:linforge/visual/plano/plano.dart';

import '../../soporte/fixtures.dart';

void main() {
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));

  ModeloPiezas dorado(String n) => ModeloPiezas.fromJson(
    (cargarDorado(n)['esperado']! as Map<String, Object?>)['modelo']!
        as Map<String, Object?>,
  );

  Plano plano(ModeloPiezas m, [OpcionesPlano? o]) =>
      construirPlano(m, o ?? OpcionesPlano(catalogo: catalogo));

  List<String> textos(Plano p) => [for (final c in p.cotas) c.texto];

  group('reja dorada', () {
    final m = dorado('reja_1200x1000');
    final p = plano(m);

    test('13 formas: 17 piezas menos 4 anclas sin posición', () {
      expect(p.formas, hasLength(13));
    });

    test('la caja contiene todas las formas', () {
      final c = p.caja;
      for (final f in p.formas) {
        for (final q in f.puntos) {
          expect(q.x, inInclusiveRange(c.x, c.x + c.ancho));
          expect(q.y, inInclusiveRange(c.y, c.y + c.alto));
        }
      }
      for (final k in p.cotas) {
        for (final q in [k.p0, k.p1]) {
          expect(q.x, inInclusiveRange(c.x, c.x + c.ancho));
          expect(q.y, inInclusiveRange(c.y, c.y + c.alto));
        }
      }
    });

    test('tiene las cotas 1.20 m y 1.00 m', () {
      expect(textos(p), containsAll(['1.20 m', '1.00 m']));
      expect(
        p.cotas.where((k) => k.tipo == TipoCota.huecoBarrotes),
        hasLength(1),
      );
    });

    test('una pieza vertical y una horizontal dan el rectángulo correcto', () {
      List<Punto2> de(String id) =>
          p.formas.firstWhere((f) => f.id == id).puntos;
      Set<double> xs(List<Punto2> l) => {for (final q in l) q.x};
      Set<double> ys(List<Punto2> l) => {for (final q in l) q.y};
      // Barrote vertical en x=148.15, cara 12.7.
      final v = de('barrote-1');
      expect(xs(v).map((e) => double.parse(e.toStringAsFixed(3))), {
        141.8,
        154.5,
      });
      expect(ys(v).map((e) => double.parse(e.toStringAsFixed(3))), {
        25.4,
        974.6,
      });
      // Marco inferior horizontal en y=12.7, cara 25.4.
      final h = de('marco-inf');
      expect(xs(h), {0.0, 1200.0});
      expect(ys(h).map((e) => double.parse(e.toStringAsFixed(3))), {0.0, 25.4});
    });

    test('modo cliente deja solo ancho y alto totales', () {
      final c = plano(m, OpcionesPlano(catalogo: catalogo, modoCliente: true));
      expect(c.cotas.map((k) => k.tipo), [
        TipoCota.anchoTotal,
        TipoCota.altoTotal,
      ]);
      expect(c.formas, hasLength(13));
    });

    test('las cotas salen en la unidad pedida', () {
      final q = plano(
        m,
        OpcionesPlano(
          catalogo: catalogo,
          escribirMedida: (mm) => medida(mm, unidad: UnidadMedida.pulgadas),
        ),
      );
      expect(textos(q), contains('47\u00A01/4"'));
    });
  });

  group('portón dorado', () {
    final m = dorado('porton_3000x2200');
    final p = plano(m);

    test('30 barras, 2 láminas y la cota del zoclo', () {
      expect(p.formas.where((f) => f.tipo == TipoForma.perfil), hasLength(30));
      expect(p.formas.where((f) => f.tipo == TipoForma.lamina), hasLength(2));
      final z = p.cotas.where((k) => k.tipo == TipoCota.altoZoclo);
      expect(z, hasLength(1));
      expect(z.single.texto, '0.90 m');
    });

    test('cota del ancho de cada hoja y holgura al piso', () {
      final hojas = p.cotas.where((k) => k.tipo == TipoCota.anchoHoja).toList();
      expect(hojas, hasLength(2));
      expect(hojas.map((k) => k.texto), everyElement('1.49 m'));
      expect(
        p.cotas.where((k) => k.tipo == TipoCota.holguraPiso),
        hasLength(1),
      );
    });

    test('pinta de menor a mayor Z, y a igual Z en orden del modelo', () {
      for (var i = 1; i < p.formas.length; i++) {
        expect(p.formas[i].z, greaterThanOrEqualTo(p.formas[i - 1].z));
        expect(p.formas[i].capa, i);
      }
      // Las láminas (z positivo) quedan después de las barras del bastidor.
      final iLamina = p.formas.indexWhere((f) => f.tipo == TipoForma.lamina);
      final iBastidor = p.formas.indexWhere((f) => f.id == 'h1-bastidor-izq');
      expect(iLamina, greaterThan(iBastidor));
      final ids = [for (final f in p.formas.where((f) => f.z == 0)) f.id];
      final orden = [
        for (final x in m.piezas)
          if (ids.contains(x.id)) x.id,
      ];
      expect(ids, orden);
    });
  });

  group('casos límite del plano', () {
    test('holgura al piso solo en el portón abatible', () {
      final reja = dorado('reja_1200x1000');
      // Misma reja desplazada hacia arriba: piezas en y>0 de otra plantilla.
      final alta = ModeloPiezas(
        plantilla: reja.plantilla,
        caja: reja.caja,
        numHojas: reja.numHojas,
        piezas: [
          for (final x in reja.piezas)
            if (x.p0 != null)
              Pieza(
                id: x.id,
                grupo: x.grupo,
                articulo: x.articulo,
                largo: x.largo,
                cantidad: x.cantidad,
                corte: x.corte,
                p0: (x: x.p0!.x, y: x.p0!.y + 50, z: x.p0!.z),
                p1: (x: x.p1!.x, y: x.p1!.y + 50, z: x.p1!.z),
              ),
        ],
        detalle: reja.detalle,
      );
      expect(
        plano(alta).cotas.where((k) => k.tipo == TipoCota.holguraPiso),
        isEmpty,
      );
    });

    test('una pieza sin cara de perfil no da polígono', () {
      final m = ModeloPiezas(
        plantilla: 'libre',
        caja: (ancho: 1000, alto: 1000),
        numHojas: 1,
        piezas: [
          Pieza(
            id: 'a',
            grupo: 'g',
            articulo: 'lamina-c18',
            largo: 500,
            cantidad: 1,
            corte: TipoCorte.recto,
            p0: (x: 0, y: 0, z: 0),
            p1: (x: 500, y: 0, z: 0),
          ),
        ],
      );
      expect(plano(m).formas, isEmpty);
    });

    test('el hueco se ubica por el grupo de la pieza', () {
      final hueco = plano(dorado('reja_1200x1000')).cotas
          .singleWhere((k) => k.tipo == TipoCota.huecoBarrotes);
      // Primer barrote: borde izquierdo 141.8; hueco 116.4.
      expect(hueco.p1.x, closeTo(141.8, 1e-6));
      expect(hueco.p0.x, closeTo(141.8 - 116.4, 1e-6));
    });
  });

  group('PintorPlano', () {
    const estilo = EstiloPlano(
      perfil: Color(0xFF475467),
      lamina: Color(0xFFB9C2CF),
      contorno: Color(0xFF1B2430),
      cota: Color(0xFFB5430A),
      texto: Color(0xFF1B2430),
      fondo: Color(0xFFFFFFFF),
      familiaLetra: 'CupertinoSystemText',
    );
    final p = plano(dorado('reja_1200x1000'));

    Widget caja(Plano pl, Size tam) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox.fromSize(
          size: tam,
          child: CustomPaint(
            painter: PintorPlano(plano: pl, estilo: estilo),
          ),
        ),
      ),
    );

    test('el texto de las cotas es de 14 por omisión', () {
      expect(estilo.tamanoTexto, 14);
    });

    for (final tam in [const Size(120, 90), const Size(900, 700)]) {
      testWidgets('pinta la reja en $tam sin errores', (t) async {
        await t.pumpWidget(caja(p, tam));
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('tamaño cero no falla', (t) async {
      await t.pumpWidget(caja(p, Size.zero));
      expect(t.takeException(), isNull);
    });

    testWidgets('un plano sin formas ni cotas no falla', (t) async {
      final vacio = construirPlano(
        ModeloPiezas(
          plantilla: 'libre',
          caja: (ancho: 0, alto: 0),
          numHojas: 1,
        ),
        OpcionesPlano(catalogo: catalogo),
      );
      await t.pumpWidget(caja(vacio, const Size(300, 200)));
      expect(t.takeException(), isNull);
    });

    testWidgets('el portón en modo cliente pinta sin errores', (t) async {
      final pc = plano(
        dorado('porton_3000x2200'),
        OpcionesPlano(catalogo: catalogo, modoCliente: true),
      );
      await t.pumpWidget(caja(pc, const Size(400, 300)));
      expect(t.takeException(), isNull);
    });

    test('la escala es la misma en X y en Y y el plano queda centrado', () {
      final d = disponerPlano(p, const Size(2000, 200), _medirFalso);
      // Manda el alto disponible; sobra a los lados, repartido por igual.
      expect(d.cajaPx.height, closeTo(d.disponible.height, 1e-9));
      expect(d.cajaPx.center.dx, closeTo(d.disponible.center.dx, 1e-9));
      expect(d.cajaPx.center.dy, closeTo(d.disponible.center.dy, 1e-9));
      expect(d.cajaPx.width / p.caja.ancho, closeTo(d.escala, 1e-9));
      expect(d.cajaPx.height / p.caja.alto, closeTo(d.escala, 1e-9));
    });
  });
}

Size _medirFalso(String t) => Size(8.0 * t.length, 14);
