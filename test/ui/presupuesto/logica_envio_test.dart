import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/negocio.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/ui/presupuesto/logica_cliente.dart';
import 'package:linforge/ui/presupuesto/logica_envio.dart';
import 'package:linforge/visual/pdf/construir_pdf.dart';
import 'package:linforge/visual/pdf/datos_pdf.dart';

import '../proyectos/ayudas_proyectos.dart';
import 'soporte_presupuesto.dart';

final DateTime _ahora = DateTime(2026, 12, 16, 12);
final Uint8List _bytes = base64Decode('iVBORw0KGgo=');

Foto _foto(int id, TipoFoto tipo, {int? opcion = 1}) => Foto(
  id: id,
  proyectoId: 1,
  opcionId: opcion,
  tipo: tipo,
  ruta: 'f$id.png',
  creadaEn: _ahora,
);

void main() {
  late Banco b;

  setUp(() async => b = Banco(await baseConDorados()));
  tearDown(() => b.db.close());

  Future<EntradaEnvio> entrada({
    DatosNegocio negocio = const DatosNegocio(nombre: 'Herrería Hugo'),
    Condiciones condiciones = const Condiciones(),
    List<String> opciones = const ['Reja'],
    EstadoTrabajo estado = EstadoTrabajo.borrador,
    Uint8List? montaje,
  }) async {
    final y = await b.trabajo('Reja', opciones: opciones, estado: estado);
    final os = await b.repo.opciones(y.id);
    return EntradaEnvio(
      proyecto: y,
      opcion: os.first,
      totalOpciones: os.length,
      presupuesto: await b.servicio.deOpcion(os.first),
      negocio: negocio,
      condiciones: condiciones,
      registro: plantillasEstandar,
      unidad: UnidadMedida.metros,
      ahora: _ahora,
      montaje: montaje,
    );
  }

  group('elegirFotoDeMontaje', () {
    test('toma el montaje más reciente de la opción', () {
      final fotos = [
        _foto(1, TipoFoto.montaje),
        _foto(5, TipoFoto.lugar),
        _foto(3, TipoFoto.montaje),
        _foto(9, TipoFoto.montaje, opcion: 2),
      ];
      expect(elegirFotoDeMontaje(fotos, 1)!.id, 3);
      expect(elegirFotoDeMontaje(fotos, 7), isNull);
      expect(elegirFotoDeMontaje([_foto(5, TipoFoto.lugar)], 1), isNull);
    });
  });

  group('armarDatosPdf', () {
    test(
      'llena folio, fecha larga, contacto y condiciones sin vacíos',
      () async {
        final e = await entrada(
          negocio: const DatosNegocio(
            nombre: 'Herrería Hugo',
            responsable: 'Hugo',
            telefono: '555 123',
            direccion: '  ',
          ),
          condiciones: const Condiciones(garantia: '1 año'),
        );
        final d = armarDatosPdf(e);
        expect(d.negocio, 'Herrería Hugo');
        expect(d.contacto, ['Hugo', '555 123']);
        expect(d.folio, e.proyecto.folio);
        expect(d.fecha, '16 de diciembre de 2026');
        expect(d.titulo, 'Reja');
        expect(d.descripcion, contains('Reja de ventana'));
        expect(d.plano, isNotNull);
        expect(d.montaje, isNull);
        expect(d.escribirDinero(280000), r'$2,800.00');
        expect(d.presentacion.total, 280000);
        expect(d.condiciones, [
          ('Anticipo', '50 %'),
          ('Vigencia', '15 días'),
          ('Garantía', '1 año'),
        ]);
        expect(d.interna, isNull);
      },
    );

    test('con todas las condiciones llenas salen en orden', () async {
      final e = await entrada(
        condiciones: const Condiciones(
          tiempoEntrega: '2 semanas',
          garantia: '1 año',
          notas: 'Pintura aparte',
        ),
      );
      expect(armarDatosPdf(e).condiciones.map((c) => c.$1), [
        'Anticipo',
        'Vigencia',
        'Tiempo de entrega',
        'Garantía',
        'Notas',
      ]);
    });

    test('un trabajo congelado lleva la fecha de su instantánea', () async {
      final e = await entrada(estado: EstadoTrabajo.enviado);
      final congelada = e.presupuesto.congeladoEn!;
      expect(armarDatosPdf(e).fecha, fechaLarga(congelada));
    });

    test(
      'con varias opciones el título lleva el nombre de la opción',
      () async {
        final e = await entrada(opciones: ['Sencilla', 'Reforzada']);
        expect(armarDatosPdf(e).titulo, 'Reja · Sencilla');
      },
    );

    test('el montaje va en lugar del plano', () async {
      final e = await entrada(montaje: _bytes);
      final d = armarDatosPdf(e);
      expect(d.montaje, _bytes);
      expect(d.plano, isNull);
      expect(armarDatosTarjeta(e).plano, isNull);
      expect(armarDatosTarjeta(e).montaje, _bytes);
    });

    test(
      'la hoja del taller solo va cuando se pide y trae las tablas',
      () async {
        final e = await entrada();
        expect(armarDatosPdf(e).interna, isNull);
        final interna = armarDatosPdf(e, conHojaTaller: true).interna!;
        expect(interna.armado, isNotNull);
        expect(interna.tablas.map((t) => t.titulo), [
          'Lista de compra',
          'Cortes por tramo',
        ]);
        expect(interna.tablas.every((t) => t.filas.isNotEmpty), isTrue);
        // Los dibujos de los cortes salen del mismo plan de la tabla.
        expect(interna.tramos, isNotEmpty);
        expect(interna.esquinas, isNotEmpty);
        expect(interna.tramos.length, interna.tablas.last.filas.length);
        expect(interna.escribirMedida, isNotNull);
      },
    );

    test(
      'la hoja del taller de la reja, con dibujos, es una sola hoja',
      () async {
        ByteData f(String n) =>
            ByteData.sublistView(File('assets/fuentes/$n').readAsBytesSync());
        final e = await entrada();
        final bytes = await construirPdf(
          armarDatosPdf(e, conHojaTaller: true),
          FuentesPdf(
            normal: f('Roboto-Regular.ttf'),
            negrita: f('Roboto-Bold.ttf'),
          ),
          comprimir: false,
        );
        final hojas = RegExp(r'/Type\s*/Page(?![a-z])')
            .allMatches(latin1.decode(bytes, allowInvalid: true))
            .length;
        expect(hojas, 2); // la del cliente y una del taller
      },
    );

    test('lo del cliente no lleva cifras internas', () async {
      final d = armarDatosPdf(await entrada());
      final texto = [
        d.descripcion,
        d.titulo,
        for (final c in d.condiciones) '${c.$1} ${c.$2}',
        for (final i in d.presentacion.items) i.nombre,
      ].join(' ').toLowerCase();
      for (final interno in ['utilidad', 'costo', 'consumible', 'corte']) {
        expect(texto, isNot(contains(interno)), reason: interno);
      }
      expect(d.interna, isNull);
    });
  });

  group('tarjeta y archivo', () {
    test('la tarjeta lleva título, total y negocio', () async {
      final t = armarDatosTarjeta(await entrada());
      expect(t.titulo, 'Reja');
      expect(t.total, r'$2,800.00');
      expect(t.negocio, 'Herrería Hugo');
      expect(t.plano, isNotNull);
    });

    test('nombre del archivo con el folio', () {
      expect(nombreDeArchivo('2026-0001', 'pdf'), 'Presupuesto 2026-0001.pdf');
      expect(nombreDeArchivo('a/b', 'png'), 'Presupuesto a-b.png');
      expect(nombreDeArchivo('', 'pdf'), 'Presupuesto borrador.pdf');
    });
  });

  group('accionTrasEnviar', () {
    test('borrador ofrece marcar; enviado con opción nueva, reenviar', () {
      expect(
        accionTrasEnviar(EstadoTrabajo.borrador, false),
        AccionTrasEnviar.marcarEnviado,
      );
      expect(
        accionTrasEnviar(EstadoTrabajo.enviado, false),
        AccionTrasEnviar.reenviar,
      );
      expect(
        accionTrasEnviar(EstadoTrabajo.enviado, true),
        AccionTrasEnviar.ninguna,
      );
      expect(
        accionTrasEnviar(EstadoTrabajo.aprobado, false),
        AccionTrasEnviar.ninguna,
      );
      expect(accionTrasEnviar(null, false), AccionTrasEnviar.ninguna);
    });
  });
}
