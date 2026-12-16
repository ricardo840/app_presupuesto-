import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/visual/cortes/dibujo_cortes.dart';
import 'package:linforge/motor/recetas/presentacion.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/visual/pdf/construir_pdf.dart';
import 'package:linforge/visual/pdf/datos_pdf.dart';
import 'package:linforge/visual/pdf/textos_pdf.dart';
import 'package:linforge/visual/plano/plano.dart';

import '../../soporte/fixtures.dart';

// PNG de 1 × 1 píxel.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

ByteData _fuente(String n) =>
    ByteData.sublistView(File('assets/fuentes/$n').readAsBytesSync());

// Escribe centavos como pesos con separador de miles: 266800 → $2,668.00.
String _dinero(int c) {
  final enteros = (c ~/ 100).toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return '\$$enteros.${(c % 100).toString().padLeft(2, '0')}';
}

void main() {
  final fuentes = FuentesPdf(
    normal: _fuente('Roboto-Regular.ttf'),
    negrita: _fuente('Roboto-Bold.ttf'),
  );
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
  String pulgadas(double mm) => medida(mm, unidad: UnidadMedida.pulgadas);

  ModeloPiezas dorado(String n) => ModeloPiezas.fromJson(
    (cargarDorado(n)['esperado']! as Map<String, Object?>)['modelo']!
        as Map<String, Object?>,
  );
  Plano plano(String n, {bool armado = false}) => construirPlano(
    dorado(n),
    OpcionesPlano(
      catalogo: catalogo,
      escribirMedida: pulgadas,
      modoCliente: !armado,
      armado: armado,
    ),
  );

  final conceptos = Presentacion(
    modo: ModoPresentacion.conceptos,
    items: const [
      ItemPresentacion(nombre: 'Materiales', centavos: 150000),
      ItemPresentacion(nombre: 'Mano de obra', centavos: 80000),
    ],
    impuesto: 36800,
    total: 266800,
  );
  final soloTotal = Presentacion(
    modo: ModoPresentacion.total,
    items: const [],
    impuesto: 0,
    total: 266800,
  );

  DatosPdf datos({
    Presentacion? presentacion,
    String folio = 'P-0042',
    bool ejemplo = false,
    Plano? plano,
    Uint8List? montaje,
    PaginaInternaPdf? interna,
  }) => DatosPdf(
    negocio: 'Herrería Hugo',
    contacto: const ['Hugo Pérez', '555 123 4567'],
    logo: _png,
    folio: folio,
    fecha: '16 de diciembre de 2026',
    cliente: 'Doña Ñandú',
    lugar: 'Calle Hidalgo 12',
    titulo: 'Reja de ventana',
    descripcion: 'Reja de ventana de 1.20 × 1.00 m.',
    plano: plano,
    montaje: montaje,
    presentacion: presentacion ?? conceptos,
    escribirDinero: _dinero,
    condiciones: const [('Anticipo', '50 %'), ('Vigencia', '15 días')],
    ejemplo: ejemplo,
    interna: interna,
  );

  // Cuenta los objetos /Type /Page (no /Pages) del PDF sin comprimir.
  int hojas(Uint8List b) =>
      RegExp(r'/Type\s*/Page(?![a-z])')
          .allMatches(latin1.decode(b, allowInvalid: true))
          .length;

  Future<Uint8List> pdf(DatosPdf d) =>
      construirPdf(d, fuentes, comprimir: false);

  group('PDF', () {
    test('empieza con %PDF- y tiene una hoja sin interna', () async {
      final b = await pdf(datos(plano: plano('reja_1200x1000')));
      expect(latin1.decode(b.sublist(0, 5)), '%PDF-');
      expect(hojas(b), 1);
    });

    test('comprimido también abre', () async {
      final b = await construirPdf(
        datos(plano: plano('reja_1200x1000')),
        fuentes,
      );
      expect(latin1.decode(b.sublist(0, 5)), '%PDF-');
    });

    for (final n in ['reja_1200x1000', 'porton_3000x2200']) {
      test('$n con armado: 2 hojas', () async {
        final b = await pdf(
          datos(
            plano: plano(n),
            interna: PaginaInternaPdf(
              armado: plano(n, armado: true),
              tablas: const [
                TablaPdf(
                  titulo: 'Lista de compra',
                  columnas: ['Material', 'Cant.'],
                  filas: [
                    ['Tubular 1"', '3'],
                    ['PTR 2"', '2'],
                  ],
                ),
              ],
            ),
          ),
        );
        expect(hojas(b), 2);
      });
    }

    test('la hoja interna dibuja las formas del plano de armado', () async {
      // Sin ancho el dibujo salía vacío: cuenta los trazos de relleno y
      // contorno (operador B) de todo el PDF sin comprimir.
      int trazos(Uint8List b) =>
          RegExp(r'(?<![\w/])B(?!\w)')
              .allMatches(latin1.decode(b, allowInvalid: true))
              .length;
      for (final n in ['reja_1200x1000', 'porton_3000x2200']) {
        final armado = plano(n, armado: true);
        final sin = await pdf(datos(plano: plano(n)));
        final con = await pdf(
          datos(
            plano: plano(n),
            interna: PaginaInternaPdf(armado: armado),
          ),
        );
        expect(
          trazos(con) - trazos(sin),
          greaterThanOrEqualTo(armado.formas.length),
          reason: n,
        );
      }
    });

    test('la hoja del taller con tramos y esquinas sigue en 1 hoja', () async {
      final m = dorado('reja_1200x1000');
      final tramos = dibujarTramos(m, medir(m, catalogo), catalogo);
      final esquinas = esquinasInglete(m, catalogo);
      expect(tramos, isNotEmpty);
      expect(esquinas, isNotEmpty);
      PaginaInternaPdf interna(bool con) => PaginaInternaPdf(
        armado: plano('reja_1200x1000', armado: true),
        tablas: const [
          TablaPdf(
            titulo: 'Cortes por tramo',
            columnas: ['Perfil', 'Tramo'],
            filas: [
              ['Ángulo', 'Tramo 1'],
            ],
          ),
        ],
        tramos: con ? tramos : const [],
        esquinas: con ? esquinas : const [],
        escribirMedida: pulgadas,
      );
      final sin = await pdf(
        datos(plano: plano('reja_1200x1000'), interna: interna(false)),
      );
      final con = await pdf(
        datos(plano: plano('reja_1200x1000'), interna: interna(true)),
      );
      expect(latin1.decode(con.sublist(0, 5)), '%PDF-');
      expect(hojas(con), 2); // cliente + una del taller
      expect(con.length, greaterThan(sin.length));
    });

    test('el montaje reemplaza al plano y lleva la leyenda', () async {
      final d = datos(plano: plano('reja_1200x1000'), montaje: _png);
      final b = await pdf(d);
      expect(hojas(b), 1);
      expect(contenidoHoja(d).leyendas, contains('Imagen ilustrativa'));
      // Sin dibujar el plano pesa lo mismo que con el montaje solo, y menos
      // que el PDF que sí lo dibuja.
      final sinPlano = await pdf(datos(montaje: _png));
      final soloPlano = await pdf(datos(plano: plano('reja_1200x1000')));
      expect(b.length, sinPlano.length);
      expect(soloPlano.length, greaterThan(sinPlano.length));
    });
  });

  group('textos', () {
    test('folio, total con formato y leyenda ilustrativa', () {
      final t = contenidoHoja(datos(plano: plano('reja_1200x1000'))).textos
          .join('|');
      expect(t, contains('P-0042'));
      expect(t, contains('\$2,668.00'));
      expect(t, contains('Imagen ilustrativa'));
      expect(t, contains('Doña Ñandú'));
    });

    test('sin imagen no hay leyenda ilustrativa', () {
      expect(
        contenidoHoja(datos()).textos,
        isNot(contains('Imagen ilustrativa')),
      );
    });

    test('"Precios de EJEMPLO" solo con ejemplo', () {
      expect(
        contenidoHoja(datos()).textos,
        isNot(contains('Precios de EJEMPLO')),
      );
      expect(
        contenidoHoja(datos(ejemplo: true)).textos,
        contains('Precios de EJEMPLO'),
      );
    });

    test('conceptos traen renglones e IVA; modo total, ninguno', () {
      final c = contenidoHoja(datos());
      expect(c.renglones.map((r) => r.$1), [
        'Materiales',
        'Mano de obra',
        'IVA',
      ]);
      expect(c.renglones.last.$2, '\$368.00');
      final t = contenidoHoja(datos(presentacion: soloTotal));
      expect(t.renglones, isEmpty);
      expect(t.total, ('Total', '\$2,668.00'));
    });

    test('el espacio que no se parte se escribe como espacio normal', () {
      expect(limpiarEspacios('86\u00A05/8"'), '86 5/8"');
      expect(limpiarEspacios('1.20 m'), '1.20 m');
    });

    test('folio vacío da Borrador', () {
      final c = contenidoHoja(datos(folio: ''));
      expect(c.folio, 'Borrador');
      expect(c.textos.any((t) => t.contains('Folio')), isFalse);
    });

    test('misma entrada, mismos textos', () {
      final a = contenidoHoja(datos(plano: plano('reja_1200x1000'))).textos;
      final b = contenidoHoja(datos(plano: plano('reja_1200x1000'))).textos;
      expect(a, b);
    });
  });
}
