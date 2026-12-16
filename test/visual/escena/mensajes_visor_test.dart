import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/visual/escena/acabados.dart';
import 'package:linforge/visual/escena/escena.dart';
import 'package:linforge/visual/escena/mensajes_visor.dart';

import '../../soporte/fixtures.dart';

/// Lo que va entre los paréntesis de `visor.<nombre>(...)`.
Object? argumento(String llamada, String nombre) {
  final inicio = 'visor.$nombre(';
  expect(llamada, startsWith(inicio));
  expect(llamada, endsWith(')'));
  return jsonDecode(llamada.substring(inicio.length, llamada.length - 1));
}

void main() {
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
  Escena escena() => construirEscena(
    ModeloPiezas.fromJson(
      (cargarDorado('porton_3000x2200')['esperado']!
              as Map<String, Object?>)['modelo']!
          as Map<String, Object?>,
    ),
    catalogo,
    acabadoPorDefecto,
  );

  group('llamadas al visor', () {
    test('cargarEscena lleva el JSON de la escena', () {
      final e = escena();
      expect(argumento(llamadaCargarEscena(e), 'cargarEscena'), e.toJson());
    });

    test('la misma escena da la misma llamada', () {
      expect(llamadaCargarEscena(escena()), llamadaCargarEscena(escena()));
    });

    test('fijarAcabado lleva color, rugosidad y metalico', () {
      final a = acabadoPorId('galvanizado')!;
      expect(argumento(llamadaFijarAcabado(a), 'fijarAcabado'), {
        'id': 'galvanizado',
        'color': a.color,
        'rugosidad': a.rugosidad,
        'metalico': a.metalico,
      });
    });

    test('fijarVista lleva el nombre que entiende el visor', () {
      expect(
        llamadaFijarVista(VistaVisor.frente),
        'visor.fijarVista("frente")',
      );
      expect(
        llamadaFijarVista(VistaVisor.tresCuartos),
        'visor.fijarVista("tres_cuartos")',
      );
    });

    test('abrirHojas lleva los grados', () {
      expect(argumento(llamadaAbrirHojas(45), 'abrirHojas'), 45);
    });

    test('capturar lleva ancho, alto y transparencia', () {
      expect(
        argumento(
          llamadaCapturar(ancho: 800, alto: 600, transparente: true),
          'capturar',
        ),
        {'ancho': 800, 'alto': 600, 'transparente': true},
      );
      expect(
        (argumento(llamadaCapturar(ancho: 1, alto: 2), 'capturar')!
            as Map)['transparente'],
        false,
      );
    });
  });

  group('mensajes del visor', () {
    test('lee los cuatro tipos', () {
      expect(leerMensajeVisor('{"tipo":"listo"}'), isA<MensajeListo>());
      expect(
        (leerMensajeVisor('{"tipo":"escena_cargada","elementos":32}')!
                as MensajeEscenaCargada)
            .elementos,
        32,
      );
      expect(
        (leerMensajeVisor('{"tipo":"captura","png":"AAAA"}')! as MensajeCaptura)
            .png,
        'AAAA',
      );
      expect(
        (leerMensajeVisor('{"tipo":"error","mensaje":"falló"}')!
                as MensajeError)
            .mensaje,
        'falló',
      );
    });

    test('da null con basura o campos que faltan', () {
      for (final texto in [
        '',
        'hola',
        '[1,2]',
        '"listo"',
        '{}',
        '{"tipo":"otro"}',
        '{"tipo":"escena_cargada"}',
        '{"tipo":"escena_cargada","elementos":"3"}',
        '{"tipo":"captura"}',
        '{"tipo":"error","mensaje":5}',
      ]) {
        expect(leerMensajeVisor(texto), isNull, reason: texto);
      }
    });
  });
}
