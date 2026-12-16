import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/visual/cortes/dibujo_cortes.dart';
import 'package:linforge/visual/plano/armado.dart';

import '../../soporte/fixtures.dart';

void main() {
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));

  ModeloPiezas dorado(String n) => ModeloPiezas.fromJson(
    (cargarDorado(n)['esperado']! as Map<String, Object?>)['modelo']!
        as Map<String, Object?>,
  );

  for (final nombre in ['reja_1200x1000', 'porton_3000x2200']) {
    group(nombre, () {
      final modelo = dorado(nombre);
      final medicion = medir(modelo, catalogo);
      final tramos = dibujarTramos(modelo, medicion, catalogo);
      final grupos = gruposDeArmado(modelo, catalogo);

      test('un dibujo por barra, con sus largos, orden y sobrante', () {
        for (final e in medicion.cortes.entries) {
          final de = tramos.where((t) => t.articulo == e.key).toList();
          expect(de, hasLength(e.value.barras.length));
          for (var i = 0; i < de.length; i++) {
            expect(de[i].numero, i + 1);
            expect([for (final p in de[i].piezas) p.largo], e.value.barras[i]);
            expect(de[i].sobrante, e.value.sobrantesMm[i]);
          }
        }
        // El orden global es el de Medicion.cortes.
        expect([
          ...{for (final t in tramos) t.articulo},
        ], medicion.cortes.keys.toList());
      });

      test('la letra de cada pieza es la del armado', () {
        for (final t in tramos) {
          for (final p in t.piezas) {
            final g = grupos.where(
              (g) =>
                  g.articulo == t.articulo &&
                  (g.largo - p.largo).abs() < 0.05 &&
                  (g.corte == TipoCorte.inglete) == p.esInglete,
            );
            expect(g, isNotEmpty);
            expect(p.letra, g.first.marca);
          }
        }
      });

      test('la suma de piezas por letra coincide con el armado', () {
        final cuenta = <String, int>{};
        for (final t in tramos) {
          for (final p in t.piezas) {
            if (p.letra != null) cuenta[p.letra!] = (cuenta[p.letra!] ?? 0) + 1;
          }
        }
        for (final g in grupos.where((g) => g.marca != null)) {
          expect(cuenta[g.marca], g.cantidad, reason: g.marca);
        }
      });

      test(
        'los cortes se numeran de 1 sin saltos y de izquierda a derecha',
        () {
          for (final t in tramos) {
            expect(
              [for (final c in t.cortes) c.numero],
              [for (var i = 1; i <= t.cortes.length; i++) i],
            );
            for (var i = 1; i < t.cortes.length; i++) {
              expect(
                t.cortes[i].posicion,
                greaterThan(t.cortes[i - 1].posicion),
              );
            }
          }
        },
      );

      test('las posiciones avanzan largo + kerf', () {
        final kerf = catalogo.constantes.kerfMm;
        for (final t in tramos) {
          expect(t.piezas.first.inicio, 0);
          for (var i = 1; i < t.piezas.length; i++) {
            expect(
              t.piezas[i].inicio,
              closeTo(t.piezas[i - 1].fin + kerf, 1e-9),
            );
          }
        }
      });
    });
  }

  test(
    'una pieza a inglete da dos cortes inclinados en sentidos contrarios',
    () {
      final modelo = dorado('reja_1200x1000');
      final t = dibujarTramos(
        modelo,
        medir(modelo, catalogo),
        catalogo,
      ).firstWhere((t) => t.articulo == 'angulo-1x1-8');
      expect(t.piezas.every((p) => p.esInglete), isTrue);
      for (final p in t.piezas) {
        final izq = t.cortes.firstWhere((c) => c.numero == p.corteIzquierdo);
        final der = t.cortes.firstWhere((c) => c.numero == p.corteDerecho);
        expect(izq.anguloGrados, 45);
        expect(der.anguloGrados, -45);
      }
      // 4 piezas a inglete: 8 cortes, ninguno compartido.
      expect(t.cortes, hasLength(8));
      expect(t.cortesInclinados, hasLength(8));
    },
  );

  test('dos piezas rectas seguidas comparten un corte', () {
    final modelo = dorado('reja_1200x1000');
    final t = dibujarTramos(
      modelo,
      medir(modelo, catalogo),
      catalogo,
    ).firstWhere((t) => t.articulo == 'cuadrado-1-2' && t.numero == 2);
    expect(t.piezas, hasLength(2));
    // La primera no corta a la izquierda; la segunda tampoco.
    expect(t.piezas[0].corteIzquierdo, isNull);
    expect(t.piezas[1].corteIzquierdo, isNull);
    expect(t.cortes, hasLength(2));
    expect(t.cortes.every((c) => !c.esInclinado), isTrue);
  });

  test('la reja da una sola esquina, con las dos letras del marco', () {
    final modelo = dorado('reja_1200x1000');
    final e = esquinasInglete(modelo, catalogo);
    expect(e, hasLength(1));
    expect(e.first.letraHorizontal, 'A');
    expect(e.first.letraVertical, 'B');
    expect(e.first.largoHorizontal, 1200);
    expect(e.first.largoVertical, 1000);
    expect(e.first.material, catalogo.articulo('angulo-1x1-8').nombre);
  });

  test('el portón da la esquina del bastidor una vez', () {
    final modelo = dorado('porton_3000x2200');
    final e = esquinasInglete(modelo, catalogo);
    expect(e, hasLength(1));
    final inglete = [
      for (final p in modelo.piezas)
        if (p.corte == TipoCorte.inglete) p.grupo,
    ];
    expect(inglete.toSet(), {'bastidor'});
  });

  test('una pieza más larga que el tramo sale como empalme', () {
    final modelo = ModeloPiezas(
      plantilla: 'x',
      caja: (ancho: 7000, alto: 100),
      numHojas: 1,
      piezas: const [
        Pieza(
          id: 'l',
          grupo: 'marco',
          articulo: 'cuadrado-1-2',
          largo: 7000,
          cantidad: 1,
          corte: TipoCorte.recto,
          p0: (x: 0, y: 0, z: 0),
          p1: (x: 7000, y: 0, z: 0),
        ),
        Pieza(
          id: 'c',
          grupo: 'barrotes',
          articulo: 'cuadrado-1-2',
          largo: 500,
          cantidad: 1,
          corte: TipoCorte.recto,
          p0: (x: 0, y: 0, z: 0),
          p1: (x: 500, y: 0, z: 0),
        ),
      ],
    );
    final tramos = dibujarTramos(modelo, medir(modelo, catalogo), catalogo);
    final piezas = [for (final t in tramos) ...t.piezas];
    expect(piezas.where((p) => p.esEmpalme), isNotEmpty);
    expect(
      piezas.where((p) => p.esEmpalme).every((p) => p.letra == null),
      isTrue,
    );
    // La pieza de 500 sale una sola vez con letra.
    expect(piezas.where((p) => !p.esEmpalme), hasLength(1));
    expect(piezas.where((p) => p.letra != null), hasLength(1));
  });

  test('disponerTramo y disponerEsquina dan formas dentro del dibujo', () {
    final modelo = dorado('reja_1200x1000');
    final t = dibujarTramos(
      modelo,
      medir(modelo, catalogo),
      catalogo,
    ).firstWhere((t) => t.articulo == 'angulo-1x1-8');
    final d = disponerTramo(
      t,
      300,
      (mm) => '${mm.round()}',
      (s) => s.length * 6,
    );
    expect(d.piezas, hasLength(4));
    expect(d.cortes, hasLength(8));
    for (final p in d.piezas) {
      for (final q in p.puntos) {
        expect(q.x, inInclusiveRange(0, 300));
      }
    }
    expect(d.alto, altoTramoDibujo);
    final e = disponerEsquina(
      esquinasInglete(modelo, catalogo).first,
      200,
      110,
      (mm) => '${mm.round()}',
    );
    expect(e.textoHorizontal, startsWith('A'));
  });
}
