import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/visual/plano/disposicion.dart';
import 'package:linforge/visual/plano/plano.dart';

import '../../soporte/fixtures.dart';

/// Texto falso: ancho fijo por carácter.
Size _medir(String t) => Size(8.0 * t.length, 14);

/// ¿El segmento atraviesa el rectángulo? Se muestrea; basta para líneas
/// horizontales y verticales.
bool _cruza(Segmento s, Rect r) {
  for (var i = 0; i <= 200; i++) {
    final p = Offset.lerp(s.$1, s.$2, i / 200)!;
    if (r.deflate(0.01).contains(p)) return true;
  }
  return false;
}

void main() {
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));

  ModeloPiezas dorado(String n) => ModeloPiezas.fromJson(
    (cargarDorado(n)['esperado']! as Map<String, Object?>)['modelo']!
        as Map<String, Object?>,
  );

  for (final nombre in ['reja_1200x1000', 'porton_3000x2200']) {
    for (final unidad in [UnidadMedida.metros, UnidadMedida.pulgadas]) {
      for (final espacio in [const Size(393, 420), const Size(900, 700)]) {
        test('$nombre en $unidad y $espacio: textos sin cruces', () {
          final plano = construirPlano(
            dorado(nombre),
            OpcionesPlano(
              catalogo: catalogo,
              escribirMedida: (mm) => medida(mm, unidad: unidad),
            ),
          );
          final d = disponerPlano(plano, espacio, _medir);
          expect(d.cotas, isNotEmpty);
          final todo = Offset.zero & espacio;
          for (var i = 0; i < d.cotas.length; i++) {
            final a = d.cotas[i];
            expect(
              todo.inflate(0.01).contains(a.rectTexto.topLeft) &&
                  todo.inflate(0.01).contains(a.rectTexto.bottomRight),
              isTrue,
              reason: 'texto ${a.cota.texto} fuera: ${a.rectTexto}',
            );
            for (final p in [a.linea.$1, a.linea.$2]) {
              expect(todo.inflate(0.01).contains(p), isTrue);
            }
            for (var j = 0; j < d.cotas.length; j++) {
              if (i == j) continue;
              final b = d.cotas[j];
              expect(
                a.rectTexto.overlaps(b.rectTexto),
                isFalse,
                reason: '${a.cota.texto} se cruza con ${b.cota.texto}',
              );
              expect(
                _cruza(b.linea, a.rectTexto),
                isFalse,
                reason: '${a.cota.texto} cruza la línea de ${b.cota.texto}',
              );
            }
          }
        });
      }
    }
  }

  test('cada texto queda del lado de afuera de su línea', () {
    final plano = construirPlano(
      dorado('porton_3000x2200'),
      OpcionesPlano(catalogo: catalogo),
    );
    final d = disponerPlano(plano, const Size(900, 700), _medir);
    for (final k in d.cotas) {
      final c = k.linea.$1;
      switch (k.cota.lado) {
        case LadoCota.abajo:
          expect(k.rectTexto.top, greaterThanOrEqualTo(c.dy));
        case LadoCota.arriba:
          expect(k.rectTexto.bottom, lessThanOrEqualTo(c.dy));
        case LadoCota.izquierda:
          expect(k.rectTexto.right, lessThanOrEqualTo(c.dx));
          expect(k.giro, isNot(0));
        case LadoCota.derecha:
          expect(k.rectTexto.left, greaterThanOrEqualTo(c.dx));
          expect(k.giro, isNot(0));
      }
    }
  });

  test('las formas caen dentro del espacio disponible', () {
    final plano = construirPlano(
      dorado('porton_3000x2200'),
      OpcionesPlano(catalogo: catalogo),
    );
    final d = disponerPlano(plano, const Size(393, 420), _medir);
    for (final f in d.formas) {
      for (final p in f.puntos) {
        expect(d.disponible.inflate(0.01).contains(p), isTrue);
      }
    }
  });

  test('los niveles se reservan: sin cotas el dibujo ocupa más', () {
    final m = dorado('porton_3000x2200');
    final con = disponerPlano(
      construirPlano(m, OpcionesPlano(catalogo: catalogo)),
      const Size(393, 420),
      _medir,
    );
    final cliente = disponerPlano(
      construirPlano(m, OpcionesPlano(catalogo: catalogo, modoCliente: true)),
      const Size(393, 420),
      _medir,
    );
    expect(cliente.escala, greaterThan(con.escala));
    expect(cliente.cotas, hasLength(2));
  });

  test('espacio vacío da una disposición vacía', () {
    final plano = construirPlano(
      dorado('reja_1200x1000'),
      OpcionesPlano(catalogo: catalogo),
    );
    final d = disponerPlano(plano, Size.zero, _medir);
    expect(d.formas, isEmpty);
    expect(d.cotas, isEmpty);
  });
}
