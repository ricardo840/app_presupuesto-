import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/visual/plano/armado.dart';
import 'package:linforge/visual/plano/disposicion.dart';
import 'package:linforge/visual/plano/pintor_plano.dart';
import 'package:linforge/visual/plano/plano.dart';

import '../../soporte/fixtures.dart';

Size _medir(String t) => Size(8.0 * t.length, 14);

bool _tocaRect(Offset c, double r, Rect q) {
  final x = c.dx.clamp(q.left, q.right);
  final y = c.dy.clamp(q.top, q.bottom);
  return (c - Offset(x, y)).distance < r;
}

double _aSegmento(Offset c, Segmento s) {
  final d = s.$2 - s.$1;
  final l2 = d.dx * d.dx + d.dy * d.dy;
  final t = l2 == 0
      ? 0.0
      : (((c.dx - s.$1.dx) * d.dx + (c.dy - s.$1.dy) * d.dy) / l2).clamp(
          0.0,
          1.0,
        );
  return (c - (s.$1 + d * t)).distance;
}

Rect _caja(FormaDispuesta f) {
  var r = Rect.fromPoints(f.puntos.first, f.puntos.first);
  for (final q in f.puntos) {
    r = r.expandToInclude(Rect.fromPoints(q, q));
  }
  return r;
}

bool _seCruzan((Offset, Offset) a, (Offset, Offset) b) {
  double o(Offset p, Offset q, Offset r) =>
      (q.dx - p.dx) * (r.dy - p.dy) - (q.dy - p.dy) * (r.dx - p.dx);
  final d1 = o(a.$1, a.$2, b.$1), d2 = o(a.$1, a.$2, b.$2);
  final d3 = o(b.$1, b.$2, a.$1), d4 = o(b.$1, b.$2, a.$2);
  return d1 * d2 < 0 && d3 * d4 < 0;
}

void main() {
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
  String pulgadas(double mm) => medida(mm, unidad: UnidadMedida.pulgadas);

  ModeloPiezas dorado(String n) => ModeloPiezas.fromJson(
    (cargarDorado(n)['esperado']! as Map<String, Object?>)['modelo']!
        as Map<String, Object?>,
  );

  Plano armado(ModeloPiezas m) => construirPlano(
    m,
    OpcionesPlano(catalogo: catalogo, escribirMedida: pulgadas, armado: true),
  );

  for (final nombre in ['reja_1200x1000', 'porton_3000x2200']) {
    group(nombre, () {
      final m = dorado(nombre);
      final p = armado(m);
      final despiece =
          ((cargarDorado(nombre)['esperado']! as Map)['despiece']! as List)
              .cast<Map<String, Object?>>();

      test('cada forma tiene su letra en los datos; el plano común no', () {
        expect(p.formas, isNotEmpty);
        for (final f in p.formas) {
          expect(f.marca, isNotNull, reason: f.id);
        }
        final comun = construirPlano(m, OpcionesPlano(catalogo: catalogo));
        expect(comun.marcas, isEmpty);
        expect(comun.formas.every((f) => f.marca == null), isTrue);
      });

      test('las piezas iguales comparten marca y las distintas no', () {
        final porMarca = <String, Set<String>>{};
        for (final f in p.formas) {
          final pz = m.piezas.where((x) => x.id == f.id);
          final llave = pz.isEmpty
              ? 'panel|${f.id.substring(3)}'
              : '${pz.first.articulo}|${pz.first.largo}|${pz.first.corte}';
          porMarca.putIfAbsent(f.marca!, () => {}).add(llave);
        }
        // Una sola llave por marca, y una marca distinta por llave.
        for (final e in porMarca.entries) {
          expect(e.value, hasLength(1), reason: e.key);
        }
        final todas = porMarca.values.map((s) => s.single).toList();
        expect(todas.toSet(), hasLength(todas.length));
      });

      test('las marcas siguen el orden del despiece', () {
        final letras = [
          for (final x in p.marcas)
            if (x.marca != null) x.marca!,
        ];
        expect(letras, [
          for (var i = 0; i < letras.length; i++) String.fromCharCode(65 + i),
        ]);
        final piezas = [
          for (final x in p.marcas)
            if (!x.esHerraje && x.corte != null) x,
        ];
        expect(piezas, hasLength(despiece.length));
      });

      test('la lista coincide con el despiece: cantidad, largo y corte', () {
        final piezas = [
          for (final x in p.marcas)
            if (!x.esHerraje && x.corte != null) x,
        ];
        for (var i = 0; i < despiece.length; i++) {
          final d = despiece[i];
          expect(piezas[i].cantidad, d['cantidad'], reason: 'fila $i');
          expect(
            piezas[i].largo,
            pulgadas((d['largo']! as num).toDouble()),
            reason: 'fila $i',
          );
          expect(
            piezas[i].corte,
            d['corte'] == 'recto' ? 'recto' : '45°',
            reason: 'fila $i',
          );
          expect(
            piezas[i].material,
            catalogo.articulo(d['articulo']! as String).nombre,
          );
        }
        final suma = piezas.fold<int>(0, (a, x) => a + x.cantidad);
        expect(suma, m.piezas.fold<int>(0, (a, x) => a + x.cantidad));
      });

      test('el hueco entre barrotes no sale, las cotas generales sí', () {
        expect(p.cotas.any((c) => c.tipo == TipoCota.huecoBarrotes), isFalse);
        expect(p.cotas.any((c) => c.tipo == TipoCota.anchoTotal), isTrue);
        expect(p.cotas.any((c) => c.tipo == TipoCota.altoTotal), isTrue);
      });

      for (final espacio in [const Size(393, 420), const Size(900, 700)]) {
        group('$espacio', () {
          final d = disponerPlano(p, espacio, _medir);
          final letras = {for (final f in p.formas) f.marca!};

          test('cada letra aparece exactamente una vez en el dibujo', () {
            expect(
              d.marcas.map((x) => x.texto).toList()..sort(),
              (letras.toList()..sort()),
            );
          });

          test('cada guía termina sobre una pieza de su letra', () {
            for (final m in d.marcas) {
              if (m.ancla == null) continue;
              final sobre = d.formas.any(
                (f) =>
                    f.forma.marca == m.texto &&
                    _caja(f).inflate(0.01).contains(m.ancla!),
              );
              expect(sobre, isTrue, reason: 'guía de ${m.texto}');
            }
          });

          test(
            'círculos sin cruces con otros, con textos ni líneas de cota',
            () {
              final todo = Offset.zero & espacio;
              for (var i = 0; i < d.marcas.length; i++) {
                final a = d.marcas[i];
                expect(
                  todo.contains(a.centro - Offset(a.radio, a.radio)) &&
                      todo.contains(a.centro + Offset(a.radio, a.radio)),
                  isTrue,
                  reason: 'marca ${a.texto} fuera del espacio',
                );
                for (var j = i + 1; j < d.marcas.length; j++) {
                  final b = d.marcas[j];
                  expect(
                    (a.centro - b.centro).distance >= a.radio + b.radio,
                    isTrue,
                    reason: 'marcas ${a.texto} y ${b.texto} se cruzan',
                  );
                }
                for (final k in d.cotas) {
                  expect(
                    _tocaRect(a.centro, a.radio, k.rectTexto),
                    isFalse,
                    reason: 'marca ${a.texto} sobre el texto ${k.cota.texto}',
                  );
                  for (final s in [k.linea, ...k.referencias]) {
                    expect(
                      _aSegmento(a.centro, s) >= a.radio,
                      isTrue,
                      reason: 'marca ${a.texto} sobre la cota ${k.cota.texto}',
                    );
                  }
                }
              }
            },
          );

          test('las guías no se cruzan entre sí', () {
            final guias = [
              for (final m in d.marcas)
                if (m.ancla != null) (m.ancla!, m.centro),
            ];
            for (var i = 0; i < guias.length; i++) {
              for (var j = i + 1; j < guias.length; j++) {
                expect(
                  _seCruzan(guias[i], guias[j]),
                  isFalse,
                  reason: 'guías $i y $j',
                );
              }
            }
          });

          test('las guías no tocan el círculo de otra marca', () {
            for (final m in d.marcas) {
              if (m.ancla == null) continue;
              for (final o in d.marcas) {
                if (o == m) continue;
                expect(
                  _aSegmento(o.centro, (m.ancla!, m.centro)) >= o.radio,
                  isTrue,
                  reason: 'guía de ${m.texto} sobre ${o.texto}',
                );
              }
            }
          });
        });
      }
    });
  }

  test('el zoclo lleva su marca dentro y sin guía', () {
    final p = armado(dorado('porton_3000x2200'));
    final d = disponerPlano(p, const Size(900, 700), _medir);
    final m = d.marcas.firstWhere((x) => x.forma.grupo == 'zoclo');
    expect(m.ancla, isNull);
    final f = d.formas.firstWhere((f) => f.forma.id == m.forma.id);
    expect(_caja(f).contains(m.centro), isTrue);
  });

  test('las anclas van en la lista sin marca', () {
    final p = armado(dorado('reja_1200x1000'));
    final ancla = p.marcas.firstWhere((x) => x.nombre == 'Ancla');
    expect(ancla.marca, isNull);
    expect(ancla.cantidad, 4);
  });

  test('los herrajes del portón van en la lista sin marca ni largo', () {
    final p = armado(dorado('porton_3000x2200'));
    final h = p.marcas.where((x) => x.esHerraje).toList();
    expect(h, hasLength(3));
    expect(h.every((x) => x.marca == null && x.largo == null), isTrue);
    expect(h.map((x) => x.cantidad), [6, 1, 1]);
  });

  test('nombres del taller y letras después de la Z', () {
    expect(nombreDePieza('travesanos'), 'Travesaño');
    expect(nombreDePieza('barrotes'), 'Barrote');
    expect(nombreDePieza('refuerzo_central'), 'Refuerzo central');
  });

  testWidgets('el pintor dibuja el plano de armado sin errores', (t) async {
    final p = armado(dorado('porton_3000x2200'));
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 393,
            height: 420,
            child: CustomPaint(
              painter: PintorPlano(plano: p, estilo: _estilo),
            ),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
  });
}

const _estilo = EstiloPlano(
  perfil: Color(0xFF475467),
  lamina: Color(0xFFB9C2CF),
  contorno: Color(0xFF1B2430),
  cota: Color(0xFFB5430A),
  texto: Color(0xFF1B2430),
  fondo: Color(0xFFFFFFFF),
);
