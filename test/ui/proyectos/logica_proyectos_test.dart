import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/ui/proyectos/logica_proyectos.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/textos.dart';

ResumenProyecto _r(
  TipoRegistro tipo,
  EstadoTrabajo? estado, {
  int opciones = 1,
}) => ResumenProyecto(
  proyecto: Proyecto(
    id: 1,
    folio: '2026-0001',
    titulo: 'X',
    tipo: tipo,
    estado: estado,
    creadoEn: DateTime.utc(2026),
    actualizadoEn: DateTime.utc(2026),
  ),
  opciones: opciones,
);

List<VistaProyectos> _vistasDe(ResumenProyecto r) => [
  for (final v in VistaProyectos.values)
    if (perteneceAVista(r, v)) v,
];

Proyecto _p(
  EstadoTrabajo? estado, {
  int? elegida,
  TipoRegistro tipo = TipoRegistro.trabajo,
}) => Proyecto(
  id: 1,
  folio: '2026-0001',
  titulo: 'Reja',
  tipo: tipo,
  estado: estado,
  opcionElegidaId: elegida,
  creadoEn: DateTime.utc(2026),
  actualizadoEn: DateTime.utc(2026),
);

Opcion _o(int id, {bool congelada = false}) => Opcion(
  id: id,
  proyectoId: 1,
  orden: id,
  congelada: congelada,
  actualizadoEn: DateTime.utc(2026),
  datos: DatosOpcion(
    nombre: 'Opción $id',
    plantilla: 'reja_ventana',
    parametros: const {},
    datosTrabajo: const {},
    ajustes: const Ajustes(),
    recetaClave: 'despiece',
    recetaVersion: 1,
  ),
);

void main() {
  group('vistas', () {
    test('pendientes: borrador, enviado, aprobado y en proceso', () {
      for (final e in [
        EstadoTrabajo.borrador,
        EstadoTrabajo.enviado,
        EstadoTrabajo.aprobado,
        EstadoTrabajo.enProceso,
      ]) {
        expect(_vistasDe(_r(TipoRegistro.trabajo, e)), [
          VistaProyectos.pendientes,
        ], reason: e.clave);
      }
    });

    test('anteriores: terminados y rechazados', () {
      for (final e in [EstadoTrabajo.terminado, EstadoTrabajo.rechazado]) {
        expect(_vistasDe(_r(TipoRegistro.trabajo, e)), [
          VistaProyectos.anteriores,
        ]);
      }
    });

    test('opciones: los modelos', () {
      expect(_vistasDe(_r(TipoRegistro.modelo, null)), [
        VistaProyectos.opciones,
      ]);
    });

    test(
      'un borrador o enviado con varias opciones está también en opciones',
      () {
        for (final e in [EstadoTrabajo.borrador, EstadoTrabajo.enviado]) {
          expect(_vistasDe(_r(TipoRegistro.trabajo, e, opciones: 2)), [
            VistaProyectos.pendientes,
            VistaProyectos.opciones,
          ]);
        }
        // Ya aprobado se decidió: no hay nada que comparar.
        expect(
          _vistasDe(
            _r(TipoRegistro.trabajo, EstadoTrabajo.aprobado, opciones: 3),
          ),
          [VistaProyectos.pendientes],
        );
      },
    );

    test('clasificar conserva el orden recibido', () {
      final a = _r(TipoRegistro.trabajo, EstadoTrabajo.borrador);
      final b = _r(TipoRegistro.trabajo, EstadoTrabajo.terminado);
      final c = _r(TipoRegistro.trabajo, EstadoTrabajo.enviado);
      expect(clasificar([a, b, c], VistaProyectos.pendientes), [a, c]);
    });
  });

  group('estado en palabras', () {
    test('cada estado tiene su texto y un modelo se llama Modelo', () {
      expect(textoEstado(EstadoTrabajo.enProceso), 'En proceso');
      expect(textoEstado(EstadoTrabajo.rechazado), 'Rechazado');
      expect(textoEstado(null), 'Modelo');
      for (final e in EstadoTrabajo.values) {
        expect(textoEstado(e), isNot(contains('_')));
      }
    });
  });

  group('pasos posibles', () {
    test('solo los que permite el modelo de datos', () {
      List<EstadoTrabajo?> destinos(EstadoTrabajo? e, {bool sin = false}) => [
        for (final p in pasosPosibles(e, hayOpcionesSinCongelar: sin))
          p.destino,
      ];
      expect(destinos(EstadoTrabajo.borrador), [EstadoTrabajo.enviado]);
      expect(destinos(EstadoTrabajo.enviado), [
        EstadoTrabajo.aprobado,
        EstadoTrabajo.rechazado,
      ]);
      expect(destinos(EstadoTrabajo.enviado, sin: true), [
        null,
        EstadoTrabajo.aprobado,
        EstadoTrabajo.rechazado,
      ]);
      expect(destinos(EstadoTrabajo.aprobado), [
        EstadoTrabajo.enProceso,
        EstadoTrabajo.rechazado,
      ]);
      expect(destinos(EstadoTrabajo.enProceso), [EstadoTrabajo.terminado]);
      expect(destinos(EstadoTrabajo.terminado), isEmpty);
      expect(destinos(EstadoTrabajo.rechazado), isEmpty);
      expect(destinos(null), isEmpty);
    });

    test('cada paso coincide con una transición válida', () {
      for (final e in EstadoTrabajo.values) {
        for (final p in pasosPosibles(e, hayOpcionesSinCongelar: true)) {
          final d = p.destino;
          if (d != null) expect(transicionValida(e, d), isTrue);
        }
      }
    });
  });

  group('reglas de las opciones', () {
    test('una congelada no se borra, pero sí se duplica', () {
      final y = _p(EstadoTrabajo.enviado);
      expect(puedeBorrarOpcion(y, _o(1, congelada: true), 2), isFalse);
      expect(puedeBorrarOpcion(y, _o(2), 2), isTrue);
      expect(puedeDuplicarOpcion(y), isTrue);
    });

    test('en un trabajo cerrado no se borra ni se duplica', () {
      for (final e in [EstadoTrabajo.terminado, EstadoTrabajo.rechazado]) {
        final y = _p(e);
        expect(puedeBorrarOpcion(y, _o(1), 3), isFalse, reason: e.clave);
        expect(puedeDuplicarOpcion(y), isFalse, reason: e.clave);
        expect(puedeAgregarOpcion(e), isFalse);
      }
    });

    test('desde aprobado no se borra la elegida, las demás sí', () {
      for (final e in [EstadoTrabajo.aprobado, EstadoTrabajo.enProceso]) {
        final y = _p(e, elegida: 1);
        expect(puedeBorrarOpcion(y, _o(1), 2), isFalse, reason: e.clave);
        expect(puedeBorrarOpcion(y, _o(2), 2), isTrue, reason: e.clave);
        expect(puedeDuplicarOpcion(y), isTrue);
      }
    });

    test('en borrador se borra aunque sea la elegida; la última nunca', () {
      final y = _p(EstadoTrabajo.borrador, elegida: 1);
      expect(puedeBorrarOpcion(y, _o(1), 2), isTrue);
      expect(puedeBorrarOpcion(y, _o(1), 1), isFalse);
    });

    test('elegir solo en modelo, borrador y enviado', () {
      expect(puedeElegirOpcion(null), isTrue);
      expect(puedeElegirOpcion(EstadoTrabajo.borrador), isTrue);
      expect(puedeElegirOpcion(EstadoTrabajo.enviado), isTrue);
      expect(puedeElegirOpcion(EstadoTrabajo.aprobado), isFalse);
      expect(puedeElegirOpcion(EstadoTrabajo.terminado), isFalse);
    });

    test('usar como base: modelos y trabajos cerrados', () {
      expect(ofreceUsarComoBase(_p(null, tipo: TipoRegistro.modelo)), isTrue);
      expect(ofreceUsarComoBase(_p(EstadoTrabajo.terminado)), isTrue);
      expect(ofreceUsarComoBase(_p(EstadoTrabajo.enviado)), isFalse);
    });
  });

  group('decidir al aprobar', () {
    test('con elegida se aprueba con ella', () {
      expect(
        decidirAprobacion(_p(EstadoTrabajo.enviado, elegida: 2), [
          _o(1),
          _o(2),
        ]),
        isA<AprobarConElegida>(),
      );
    });

    test('sin elegida y una opción, se elige sola', () {
      final d = decidirAprobacion(_p(EstadoTrabajo.enviado), [_o(7)]);
      expect(d, isA<AprobarEligiendo>());
      expect((d as AprobarEligiendo).opcionId, 7);
    });

    test('sin elegida y varias opciones, pregunta', () {
      expect(
        decidirAprobacion(_p(EstadoTrabajo.enviado), [_o(1), _o(2)]),
        isA<AprobarPreguntando>(),
      );
    });
  });

  group('errores del flujo', () {
    test('cada código tiene su mensaje propio, sin jerga', () {
      for (final c in [
        'sin_opciones_validas',
        'opcion_con_errores',
        'falta_elegir_opcion',
        'proyecto_cerrado',
        'opcion_congelada',
        'proyecto_sin_opciones',
        'transicion_invalida',
      ]) {
        final m = mensajeDeCodigo(c);
        expect(m, isNot(Textos.errorGenerico), reason: c);
        expect(m, isNot(contains('_')), reason: c);
      }
    });
  });
}
