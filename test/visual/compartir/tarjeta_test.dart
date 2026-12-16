import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/visual/compartir/tarjeta.dart';
import 'package:linforge/visual/plano/pintor_plano.dart';
import 'package:linforge/visual/plano/plano.dart';

import '../../soporte/fixtures.dart';

const EstiloPlano _estilo = EstiloPlano(
  perfil: Color(0xFF475467),
  lamina: Color(0xFFB9C2CF),
  contorno: Color(0xFF1B2430),
  cota: Color(0xFFB5430A),
  texto: Color(0xFF1B2430),
  fondo: Color(0xFFFFFFFF),
  tamanoTexto: 24,
);

// PNG de 1 × 1 píxel.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// Ancho y alto que declara la cabecera de un PNG.
(int, int) _dimensiones(Uint8List png) {
  final d = ByteData.sublistView(png);
  return (d.getUint32(16), d.getUint32(20));
}

void main() {
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
  final modelo = ModeloPiezas.fromJson(
    (cargarDorado('reja_1200x1000')['esperado']!
            as Map<String, Object?>)['modelo']!
        as Map<String, Object?>,
  );
  final plano = construirPlano(
    modelo,
    OpcionesPlano(
      catalogo: catalogo,
      escribirMedida: (mm) => '${mm.round()} mm',
      modoCliente: true,
    ),
  );

  group('construirTarjeta', () {
    testWidgets('con plano da un PNG de 1080 × 1350', (t) async {
      final png = await t.runAsync(
        () => construirTarjeta(
          DatosTarjeta(
            negocio: 'Herrería Hugo',
            titulo: 'Reja de ventana de 1.20 × 1.00 m',
            total: r'$2,800.00',
            plano: plano,
            ejemplo: true,
          ),
          _estilo,
        ),
      );
      expect(png!.sublist(1, 4), 'PNG'.codeUnits);
      expect(_dimensiones(png), (1080, 1350));
    });

    testWidgets('con montaje y sin plano también', (t) async {
      final png = await t.runAsync(
        () => construirTarjeta(
          DatosTarjeta(
            negocio: 'Herrería Hugo',
            titulo: 'Portón',
            total: r'$10.00',
            montaje: _png,
          ),
          _estilo,
        ),
      );
      expect(_dimensiones(png!), (1080, 1350));
    });

    testWidgets('sin imagen del trabajo todavía da la tarjeta', (t) async {
      final png = await t.runAsync(
        () => construirTarjeta(
          const DatosTarjeta(
            negocio: '',
            titulo: 'Trabajo libre',
            total: r'$1.00',
          ),
          _estilo,
        ),
      );
      expect(_dimensiones(png!), (1080, 1350));
    });
  });
}
