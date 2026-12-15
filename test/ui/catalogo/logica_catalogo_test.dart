import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/catalogo/calibres.dart';
import 'package:linforge/ui/catalogo/logica_catalogo.dart';

ArticuloGuardado _g(String nombre, TipoArticulo tipo, {String? clave}) =>
    ArticuloGuardado(
      id: 1,
      articulo: Articulo(
        clave: clave ?? 'x',
        nombre: nombre,
        tipo: tipo,
        unidadCompra: UnidadCompra.pieza,
        precio: 1,
      ),
      precioActualizadoEn: DateTime.utc(2026, 12, 1),
    );

BorradorMaterial _ptr({
  double a = 50.8,
  double b = 50.8,
  ModoEspesor modo = ModoEspesor.calibre,
  int? calibre = 14,
  double? espesor,
}) => BorradorMaterial(
  familia: Familia.tubular,
  medidas: {'a': a, 'b': b},
  modoEspesor: modo,
  calibre: calibre,
  espesorMm: espesor,
  precioCentavos: 74000,
);

void main() {
  group('búsqueda', () {
    test('ignora acentos, mayúsculas y comillas', () {
      expect(normalizar('Ángulo 1 1/2"'), 'angulo 1 1 2');
      expect(coincideBusqueda('Ángulo 1" x 1/8"', 'ANGULO'), isTrue);
      expect(coincideBusqueda('Lámina lisa', 'lamina'), isTrue);
    });

    test('todas las palabras deben aparecer, en cualquier orden', () {
      const nombre = 'PTR 2" x 2" cal. 14';
      expect(coincideBusqueda(nombre, '2 14'), isTrue);
      expect(coincideBusqueda(nombre, '14 ptr'), isTrue);
      expect(coincideBusqueda(nombre, '2 18'), isFalse);
      expect(coincideBusqueda(nombre, ''), isTrue);
    });

    test(
      'el filtro por tipo y la búsqueda se combinan y no cambian el orden',
      () {
        final lista = [
          _g('PTR 2" x 2" cal. 14', TipoArticulo.perfil),
          _g('Lámina cal. 14', TipoArticulo.lamina),
          _g('Esmalte', TipoArticulo.consumible),
        ];
        expect(filtrarMateriales(lista, consulta: '14').length, 2);
        final soloLaminas = filtrarMateriales(
          lista,
          consulta: '14',
          filtro: FiltroTipo.laminas,
        );
        expect(soloLaminas.single.articulo.nombre, 'Lámina cal. 14');
        expect(filtrarMateriales(lista, filtro: FiltroTipo.herrajes), isEmpty);
      },
    );
  });

  group('precio', () {
    test('más de 60 días es viejo; 60 todavía no', () {
      final ahora = DateTime.utc(2026, 12, 14);
      expect(
        precioViejo(ahora.subtract(const Duration(days: 60)), ahora),
        isFalse,
      );
      expect(
        precioViejo(ahora.subtract(const Duration(days: 61)), ahora),
        isTrue,
      );
    });

    test('la diferencia en porcentaje', () {
      expect(textoDiferencia(10000, 10500), 'Sube 5 %');
      expect(textoDiferencia(10000, 9750), 'Baja 2.5 %');
      expect(textoDiferencia(10000, 10000), 'Es el mismo precio.');
      expect(textoDiferencia(0, 500), isNull);
      expect(textoDiferencia(10000, null), isNull);
    });
  });

  group('nombre y clave propuestos', () {
    test('un PTR con calibre', () {
      final b = _ptr();
      expect(nombrePropuesto(b, calibresMm), 'PTR 2" x 2" cal. 14');
      expect(claveSugerida(b, '', calibresMm, {}), 'ptr-2x2-c14');
    });

    test('con fracciones y sin calibre', () {
      final b = BorradorMaterial(
        familia: Familia.angulo,
        medidas: const {'a': 38.1},
        modoEspesor: ModoEspesor.pulgadas,
        espesorMm: 4.7625,
      );
      expect(nombrePropuesto(b, calibresMm), 'Ángulo 1 1/2" x 3/16"');
      expect(claveSugerida(b, '', calibresMm, {}), 'angulo-1-1-2x3-16');
    });

    test('lámina con hoja de pies', () {
      final b = const BorradorMaterial(
        tipo: TipoArticulo.lamina,
        familia: Familia.lamina,
        calibre: 14,
        unidadCompra: UnidadCompra.hoja,
      );
      expect(nombrePropuesto(b, calibresMm), "Lámina lisa cal. 14 (4' x 10')");
      expect(claveSugerida(b, '', calibresMm, {}), 'lamina-c14');
    });

    test('una medida fuera de la tienda se nombra en mm', () {
      final b = _ptr(a: 50.3, b: 50.3);
      expect(nombrePropuesto(b, calibresMm), 'PTR 50.3 mm x 50.3 mm cal. 14');
      expect(claveSugerida(b, '', calibresMm, {}), 'ptr-50-3mmx50-3mm-c14');
    });

    test('sin repetir: agrega un número al nombre y a la clave', () {
      final b = _ptr();
      expect(
        nombrePropuesto(b, calibresMm, ocupados: {'PTR 2" x 2" cal. 14'}),
        'PTR 2" x 2" cal. 14 (2)',
      );
      expect(
        claveSugerida(b, '', calibresMm, {'ptr-2x2-c14', 'ptr-2x2-c14-2'}),
        'ptr-2x2-c14-3',
      );
    });

    test('herraje: la clave sale del nombre, con guiones', () {
      const b = BorradorMaterial(
        tipo: TipoArticulo.herraje,
        unidadCompra: UnidadCompra.pieza,
      );
      expect(nombrePropuesto(b, calibresMm), '');
      expect(
        claveSugerida(b, 'Bisagra de Cañón', calibresMm, {}),
        'bisagra-de-canon',
      );
    });

    test('sin medidas completas no hay nombre', () {
      expect(nombrePropuesto(const BorradorMaterial(), calibresMm), '');
      expect(
        nombrePropuesto(
          const BorradorMaterial(familia: Familia.tubular),
          calibresMm,
        ),
        '',
      );
    });
  });

  group('validación y conversión', () {
    test('un PTR completo da el artículo con medidas en mm y precio', () {
      final b = _ptr();
      expect(validarBorrador(b, calibresMm, nombre: 'PTR'), isEmpty);
      final a = construirArticulo(
        b,
        clave: 'ptr-2x2-c14',
        nombre: 'PTR',
        calibres: calibresMm,
      );
      expect(a.geometria, {'a': 50.8, 'b': 50.8, 'e': 1.905});
      expect(a.precio, 740);
      expect(a.largoTramoMm, 6000);
      expect(a.familia, Familia.tubular);
    });

    test('lo que falta se marca por campo', () {
      final e = validarBorrador(
        const BorradorMaterial(familia: Familia.tubular),
        calibresMm,
        nombre: '',
      );
      expect(e.keys, containsAll(['a', 'b', 'espesor', 'precio', 'nombre']));
    });

    test('sin clase de perfil solo pide la clase', () {
      final e = validarBorrador(
        const BorradorMaterial(),
        calibresMm,
        nombre: 'x',
      );
      expect(e['familia'], isNotNull);
      expect(e.containsKey('a'), isFalse);
    });

    test('un espesor demasiado grueso se rechaza', () {
      final e = validarBorrador(
        _ptr(
          a: 25.4,
          b: 25.4,
          modo: ModoEspesor.mm,
          calibre: null,
          espesor: 13,
        ),
        calibresMm,
        nombre: 'x',
      );
      expect(e['espesor'], contains('grueso'));
    });

    test('perfil "otro" exige el peso del proveedor', () {
      final b = BorradorMaterial(
        familia: Familia.otro,
        medidas: const {'cara': 40, 'fondo': 20},
        precioCentavos: 100,
      );
      expect(validarBorrador(b, calibresMm, nombre: 'x')['peso'], isNotNull);
      expect(
        validarBorrador(
          b.copyWith(pesoManualKgM: 1.2),
          calibresMm,
          nombre: 'x',
        ),
        isEmpty,
      );
    });

    test('precio en cero no pasa', () {
      expect(
        validarBorrador(
          _ptr().copyWith(precioCentavos: 0),
          calibresMm,
          nombre: 'x',
        )['precio'],
        isNotNull,
      );
    });

    test('las unidades de compra salen del tipo', () {
      expect(unidadesValidas(TipoArticulo.herraje), [UnidadCompra.pieza]);
      expect(unidadesValidas(TipoArticulo.lamina), contains(UnidadCompra.hoja));
      expect(
        unidadesValidas(TipoArticulo.perfil),
        isNot(contains(UnidadCompra.pieza)),
      );
    });

    test('cambiar de tipo reinicia lo que no aplica', () {
      final b = _ptr().conTipo(TipoArticulo.herraje);
      expect(b.familia, isNull);
      expect(b.medidas, isEmpty);
      expect(b.unidadCompra, UnidadCompra.pieza);
      expect(b.largoTramoMm, isNull);
      expect(b.precioCentavos, 74000);
    });

    test('lee pulgadas y milímetros', () {
      expect(leerPulgadas('1 1/2'), 38.1);
      expect(leerPulgadas('3/16'), closeTo(4.7625, 1e-9));
      expect(leerPulgadas('1.5'), 38.1);
      expect(leerPulgadas('abc'), isNull);
      expect(leerPulgadas('0'), isNull);
      expect(leerMilimetros('12,7'), 12.7);
      expect(leerMilimetros('0'), isNull);
    });
  });
}
