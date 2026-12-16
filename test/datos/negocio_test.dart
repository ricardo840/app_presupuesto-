import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/modelos/negocio.dart';

void main() {
  final basura = <Object?>[
    null,
    3,
    'texto',
    true,
    <Object?>[],
    [1, 2],
    <String, Object?>{},
    {'nombre': 5, 'logo': 3, 'anticipo': 'x', 'vigencia_dias': null},
    {'anticipo': double.nan, 'vigencia_dias': double.infinity},
    {'anticipo': -1, 'vigencia_dias': 0},
    {'anticipo': 7, 'vigencia_dias': 4000},
    {'anticipo': 0.5, 'vigencia_dias': 12.5},
    {'tiempo_entrega': <int>[], 'garantia': <int, int>{}, 'notas': 1.5},
    {1: 'a', 2: 'b'},
  ];

  group('DatosNegocio', () {
    test('logoPng lee el base64 y da null si no hay o está dañado', () {
      expect(const DatosNegocio(logo: 'iVBORw0K').logoPng, [
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
      ]);
      expect(const DatosNegocio().logoPng, isNull);
      expect(const DatosNegocio(logo: 'no es base64!').logoPng, isNull);
    });

    test('por defecto está vacío y sin logo', () {
      const d = DatosNegocio();
      expect(d.nombre, '');
      expect(d.logo, isNull);
    });

    test('ida y vuelta por JSON conserva todo', () {
      const d = DatosNegocio(
        nombre: 'Herrería Hugo',
        responsable: 'Hugo',
        telefono: '555 123',
        correo: 'h@x.mx',
        direccion: 'Calle 1',
        logo: 'logo/logo.png',
      );
      expect(DatosNegocio.fromJson(d.toJson()), d);
      expect(DatosNegocio.fromJson(d.toJson()).hashCode, d.hashCode);
    });

    test('fromJson con basura de todo tipo nunca lanza y da lo normal', () {
      for (final b in basura) {
        expect(() => DatosNegocio.fromJson(b), returnsNormally, reason: '$b');
      }
      expect(DatosNegocio.fromJson(5), const DatosNegocio());
      expect(
        DatosNegocio.fromJson({'nombre': 5, 'telefono': 'a', 'logo': 3}),
        const DatosNegocio(telefono: 'a'),
      );
    });

    test('copyWith cambia lo pedido y puede quitar el logo', () {
      const d = DatosNegocio(nombre: 'A', logo: 'l.png');
      expect(d.copyWith(nombre: 'B').logo, 'l.png');
      expect(d.copyWith(logo: null).logo, isNull);
      expect(d.copyWith(logo: 'o.png').logo, 'o.png');
      expect(d.copyWith(correo: 'c').nombre, 'A');
    });
  });

  group('Condiciones', () {
    test('por defecto: 50 %, 15 días y textos vacíos', () {
      const c = Condiciones();
      expect(c.anticipo, 0.5);
      expect(c.vigenciaDias, 15);
      expect(c.tiempoEntrega + c.garantia + c.notas, '');
    });

    test('ida y vuelta por JSON conserva todo', () {
      const c = Condiciones(
        anticipo: 0.3,
        vigenciaDias: 30,
        tiempoEntrega: '2 semanas',
        garantia: '1 año',
        notas: 'Sin pintura',
      );
      expect(Condiciones.fromJson(c.toJson()), c);
      expect(Condiciones.fromJson(c.toJson()).hashCode, c.hashCode);
    });

    test('fromJson con basura nunca lanza; lo malo toma su valor normal', () {
      for (final b in basura) {
        expect(() => Condiciones.fromJson(b), returnsNormally, reason: '$b');
      }
      expect(Condiciones.fromJson(null), const Condiciones());
      expect(
        Condiciones.fromJson({'anticipo': 7, 'vigencia_dias': 4000}),
        const Condiciones(),
      );
      expect(
        Condiciones.fromJson({'anticipo': 0.2, 'vigencia_dias': 30.0}),
        const Condiciones(anticipo: 0.2, vigenciaDias: 30),
      );
      expect(Condiciones.fromJson({'anticipo': 0}).anticipo, 0);
    });

    test('copyWith y desigualdad', () {
      const c = Condiciones();
      expect(c.copyWith(vigenciaDias: 20).vigenciaDias, 20);
      expect(c.copyWith(vigenciaDias: 20), isNot(c));
      expect(c.copyWith(), c);
    });
  });
}
