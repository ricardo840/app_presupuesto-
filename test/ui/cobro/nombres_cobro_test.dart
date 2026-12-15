import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/cobro/nombres_cobro.dart';

RecetaGuardada _forma(String clave, String nombre, List<Concepto> cs) =>
    RecetaGuardada(
      id: 1,
      receta: Receta(clave: clave, nombre: nombre, version: 1, conceptos: cs),
      creadaEn: DateTime.utc(2026),
    );

Concepto _c(String clave, String formula, {String? condicion}) => Concepto(
  clave: clave,
  nombre: clave,
  categoria: 'extra',
  formula: formula,
  condicion: condicion,
);

void main() {
  group('revisar un nombre nuevo', () {
    const ocupados = {'tarifa_hora', 'material', 'con_instalacion'};

    test('vacío o sin letras', () {
      expect(revisarNombre('   ', ocupados), ProblemaNombre.vacio);
      expect(revisarNombre('???', ocupados), ProblemaNombre.sinLetras);
    });

    test('repetido aunque cambien mayúsculas y acentos', () {
      expect(revisarNombre('Tarifa hora', ocupados), ProblemaNombre.repetido);
      expect(revisarNombre('MATERIAL', ocupados), ProblemaNombre.repetido);
      expect(
        revisarNombre('Con instalación', ocupados),
        ProblemaNombre.repetido,
      );
    });

    test('reservado', () {
      expect(revisarNombre('Total', ocupados), ProblemaNombre.reservado);
      expect(revisarNombre('Subtotal', ocupados), ProblemaNombre.reservado);
      expect(revisarNombre('Area m2', ocupados), ProblemaNombre.reservado);
    });

    test('un nombre libre pasa', () {
      expect(revisarNombre('Costo del flete', ocupados), isNull);
    });
  });

  test('nombres ocupados: tarifas, datos y conceptos de las formas', () {
    final ocupados = clavesOcupadas(
      tarifas: [
        const Tarifa(
          id: 1,
          clave: 'merma',
          nombre: 'Merma',
          tipo: TipoTarifa.numero,
          valor: 0.05,
        ),
      ],
      campos: [
        CampoTrabajo(
          id: 1,
          clave: 'distancia_km',
          nombre: 'Distancia',
          tipo: TipoCampo.numero,
        ),
      ],
      formas: [
        _forma('a', 'A', [_c('horas', '1')]),
      ],
    );
    expect(ocupados, containsAll(['merma', 'distancia_km', 'horas']));
    // Y lo que se lee igual que el nombre de uno ya existente.
    expect(ocupados, contains('distancia'));
  });

  group('formas de cobrar que usan un nombre', () {
    final formas = [
      _forma('b', 'Por metro cuadrado', [_c('mano', 'area_m2 * tarifa_hora')]),
      _forma('a', 'Despiece', [_c('x', '1', condicion: 'tarifa_hora > 0')]),
      _forma('c', 'Otra', [_c('y', 'merma * 2')]),
    ];

    test('en fórmulas y condiciones, por nombre y ordenadas', () {
      expect(formasQueUsan('tarifa_hora', formas), [
        'Despiece',
        'Por metro cuadrado',
      ]);
      expect(formasQueUsan('merma', formas), ['Otra']);
    });

    test('sin uso devuelve lista vacía', () {
      expect(formasQueUsan('personas', formas), isEmpty);
    });
  });

  group('opciones de una lista', () {
    test('al menos una', () {
      expect(revisarOpciones([]), ProblemaOpciones.sinOpciones);
    });
    test('ninguna vacía', () {
      expect(revisarOpciones(['a', '  ']), ProblemaOpciones.vacia);
    });
    test('sin repetir, sin importar mayúsculas', () {
      expect(revisarOpciones(['Sí', 'sí']), ProblemaOpciones.repetida);
    });
    test('válidas', () {
      expect(revisarOpciones(['Chica', 'Grande']), isNull);
    });
  });
}
