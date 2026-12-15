import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/plantillas/libre.dart';
import 'package:linforge/motor/plantillas/porton_abatible.dart';
import 'package:linforge/motor/plantillas/registro.dart';
import 'package:linforge/motor/plantillas/reja_ventana.dart';
import 'package:linforge/motor/plantillas/validacion.dart';
import 'package:linforge/motor/recetas/ayuda.dart';
import 'package:linforge/motor/recetas/evaluador.dart' show funcionesFormula;
import 'package:linforge/motor/recetas/evaluar_receta.dart';
import 'package:linforge/motor/recetas/nombres.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../../soporte/fixtures.dart';

final Catalogo _catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
final RegistroPlantillas _registro = RegistroPlantillas([
  const PlantillaRejaVentana(),
  const PlantillaPortonAbatible(),
  const PlantillaLibre(),
]);

Map<String, Object?> _parametros() {
  final p = cargarEntrada('parametros')['parametros']! as Map<String, Object?>;
  return {
    for (final e in p.entries)
      e.key: (e.value! as Map<String, Object?>)['valor'],
  };
}

/// Un ejemplo evaluable por función, con los nombres de una reja (`docs/MOTOR_RECETAS.md` §2.4).
const Map<String, String> _ejemplos = {
  'si': 'si(ancho_m > 1, 1, 2)',
  'min': 'min(ancho_m, alto_m, 3)',
  'max': 'max(ancho_m, alto_m)',
  'abs': 'abs(-ancho_m)',
  'redondear': 'redondear(ancho_m, 2)',
  'techo': 'techo(ancho_m)',
  'piso': 'piso(ancho_m)',
  'multiplo_arriba': 'multiplo_arriba(ancho_m, 0.5)',
  'multiplo_abajo': 'multiplo_abajo(ancho_m, 0.5)',
  'multiplo_cercano': 'multiplo_cercano(ancho_m, 0.5)',
  'art_kg': 'art_kg("ptr-2x2-c14")',
  'art_metros': 'art_metros("ptr-2x2-c14")',
  'art_tramos': 'art_tramos("ptr-2x2-c14")',
  'art_m2': 'art_m2("lamina-c18")',
  'art_hojas': 'art_hojas("lamina-c18")',
  'art_cantidad': 'art_cantidad("bisagra-tejuelo")',
  'art_precio': 'art_precio("ptr-2x2-c14")',
};

List<AyudaNombre> _de(TipoAyuda t) => [
  for (final a in ayudaNombres)
    if (a.tipo == t) a,
];

void main() {
  group('ayuda de nombres', () {
    test('cada cantidad estándar, agregado y función tiene una ayuda', () {
      final nombres = {for (final a in ayudaNombres) a.nombre};
      for (final c in cantidadesEstandar) {
        expect(nombres, contains(c), reason: 'falta la ayuda de $c');
      }
      for (final g in agregados) {
        expect(nombres, contains(g), reason: 'falta la ayuda de $g');
      }
      for (final f in funcionesFormula) {
        expect(nombres, contains(f), reason: 'falta la ayuda de $f');
      }
    });

    test('solo hay ayuda para esos nombres y para tipo', () {
      final permitidos = {
        ...cantidadesEstandar,
        ...agregados,
        ...funcionesFormula,
        'tipo',
      };
      for (final a in ayudaNombres) {
        expect(permitidos, contains(a.nombre), reason: 'sobra ${a.nombre}');
      }
      expect(ayudaNombres.length, permitidos.length);
    });

    test('no hay nombres repetidos', () {
      final nombres = [for (final a in ayudaNombres) a.nombre];
      expect(nombres.toSet().length, nombres.length);
    });

    test('están en el orden del contrato', () {
      final esperado = [
        ...cantidadesEstandar,
        'tipo',
        ...agregados,
        ...funcionesFormula,
      ];
      expect([for (final a in ayudaNombres) a.nombre], esperado);
    });

    test('cada tipo cae donde debe', () {
      expect([
        for (final a in _de(TipoAyuda.cantidad)) a.nombre,
      ], cantidadesEstandar.toList());
      expect([for (final a in _de(TipoAyuda.dato)) a.nombre], ['tipo']);
      expect([for (final a in _de(TipoAyuda.agregado)) a.nombre], agregados);
      expect([
        for (final a in _de(TipoAyuda.funcion)) a.nombre,
      ], funcionesFormula.toList());
    });

    test('cada descripción tiene mayúscula, punto final y como mucho 120 caracteres', () {
      for (final a in ayudaNombres) {
        final d = a.descripcion;
        expect(d, isNotEmpty, reason: a.nombre);
        expect(d[0], d[0].toUpperCase(), reason: '${a.nombre}: mayúscula');
        expect(d.endsWith('.'), isTrue, reason: '${a.nombre}: punto final');
        expect(d.length, lessThanOrEqualTo(120), reason: a.nombre);
      }
    });

    test(
      'solo las funciones traen uso, y empieza con su nombre y paréntesis',
      () {
        for (final a in ayudaNombres) {
          if (a.tipo == TipoAyuda.funcion) {
            expect(a.uso, isNotNull, reason: a.nombre);
            expect(a.uso!.startsWith('${a.nombre}('), isTrue, reason: a.nombre);
          } else {
            expect(a.uso, isNull, reason: a.nombre);
          }
        }
      },
    );

    test('ayudaDe encuentra un nombre y da null con uno que no existe', () {
      expect(ayudaDe('kg_acero')?.unidad, 'kg');
      expect(ayudaDe('tipo')?.tipo, TipoAyuda.dato);
      expect(ayudaDe('total_material')?.tipo, TipoAyuda.agregado);
      expect(ayudaDe('no_existe'), isNull);
    });

    test('la descripción de costo compra y usado distingue lo que se paga', () {
      final compra = ayudaDe('costo_material_compra')!.descripcion;
      final usado = ayudaDe('costo_material_usado')!.descripcion;
      expect(compra, contains('tienda'));
      expect(usado, contains('lleva el trabajo'));
    });

    test(
      'cada nombre trae una etiqueta corta, en minúsculas y sin repetir',
      () {
        final vistas = <String>{};
        for (final a in ayudaNombres) {
          final e = a.etiqueta;
          expect(e, isNotEmpty, reason: a.nombre);
          expect(e, e.toLowerCase(), reason: '${a.nombre}: minúsculas');
          expect(e.contains('_'), isFalse, reason: '${a.nombre}: sin claves');
          expect(e.length, lessThanOrEqualTo(40), reason: a.nombre);
          expect(vistas.add(e), isTrue, reason: 'repetida: $e');
        }
        expect(ayudaDe('kg_acero')!.etiqueta, 'kilos de acero');
        expect(ayudaDe('costo_material_compra')!.etiqueta, 'material comprado');
        expect(ayudaDe('costo_directo')!.etiqueta, 'costo directo');
        expect(ayudaDe('suma')!.etiqueta, 'suma');
        expect(ayudaDe('si')!.toJson()['etiqueta'], 'si');
      },
    );

    test('toJson deja uso solo en funciones', () {
      expect(ayudaDe('si')!.toJson()['uso'], 'si(condición, a, b)');
      expect(ayudaDe('kg_acero')!.toJson().containsKey('uso'), isFalse);
    });
  });

  group('ejemplos de uso', () {
    test('hay un ejemplo por función y ninguno de más', () {
      expect(_ejemplos.keys.toSet(), funcionesFormula);
    });

    test('cada ejemplo se evalúa sin error como fórmula de una receta', () {
      final medicion = _trabajoReja();
      for (final f in funcionesFormula) {
        final receta = Receta(
          clave: 'ejemplo',
          nombre: 'Ejemplo',
          conceptos: [
            Concepto(
              clave: 'valor',
              nombre: 'Valor',
              categoria: 'auxiliar',
              formula: _ejemplos[f]!,
            ),
          ],
        );
        expect(
          () => evaluarReceta(
            receta: receta,
            medicion: medicion.$1,
            catalogo: _catalogo,
            parametros: _parametros(),
            datosTrabajo: medicion.$2,
            tipo: 'reja_ventana',
          ),
          returnsNormally,
          reason: f,
        );
      }
    });
  });
}

/// Medición y datos de la reja dorada, para evaluar los ejemplos.
(Medicion, Map<String, Object?>) _trabajoReja() {
  final entrada =
      cargarDorado('reja_1200x1000')['entrada']! as Map<String, Object?>;
  final r = aplicarPlantilla(
    _registro.porId('reja_ventana'),
    entrada['parametros']! as Map<String, Object?>,
    _catalogo,
  );
  return (
    medir(r.modelo!, _catalogo),
    entrada['datos_trabajo']! as Map<String, Object?>,
  );
}
