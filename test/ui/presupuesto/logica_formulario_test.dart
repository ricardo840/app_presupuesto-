import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/plantillas/plantilla.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';
import 'package:linforge/motor/problema.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/ui/presupuesto/logica_formulario.dart';

const _ancho = ParametroDef(
  clave: 'ancho',
  etiqueta: 'Ancho',
  tipo: TipoParametro.longitud,
  defecto: 1200,
  min: 200,
  max: 6000,
);
const _sep = ParametroDef(
  clave: 'separacion_max',
  etiqueta: 'Separación máxima',
  tipo: TipoParametro.longitud,
  defecto: 120,
  min: 30,
  max: 300,
);
const _marco = ParametroDef(
  clave: 'marco',
  etiqueta: 'Perfil del marco',
  tipo: TipoParametro.articulo,
);

void main() {
  group('unidades', () {
    test('hasta un metro de máximo se captura en centímetros', () {
      expect(unidadDe(_sep, UnidadMedida.metros), UnidadMedida.centimetros);
      expect(unidadDe(_ancho, UnidadMedida.metros), UnidadMedida.metros);
      expect(
        unidadDe(_ancho, UnidadMedida.milimetros),
        UnidadMedida.milimetros,
      );
    });

    test('en pulgadas todo va en pulgadas, también lo chico', () {
      expect(unidadDe(_sep, UnidadMedida.pulgadas), UnidadMedida.pulgadas);
      expect(unidadDe(_ancho, UnidadMedida.pulgadas), UnidadMedida.pulgadas);
    });
  });

  group('mensajes por campo', () {
    test('fuera de rango dice el rango en la unidad que se ve', () {
      const p = Problema('fuera_de_rango', parametro: 'ancho');
      expect(
        mensajeDeCampo(p, _ancho, UnidadMedida.metros),
        'Debe medir entre 0.20 y 6.00 m',
      );
      expect(
        mensajeDeCampo(
          const Problema('fuera_de_rango', parametro: 'separacion_max'),
          _sep,
          UnidadMedida.centimetros,
        ),
        'Debe medir entre 3 y 30 cm',
      );
    });

    test('en pulgadas el rango queda dentro de lo permitido', () {
      const p = Problema('fuera_de_rango', parametro: 'ancho');
      // 200 mm son 7.87": el mínimo sube a 7 7/8; 6000 mm son 236.22": el
      // máximo baja a 236 3/16 (236 1/4 ya se pasa).
      expect(
        mensajeDeCampo(p, _ancho, UnidadMedida.pulgadas),
        'Debe medir entre 7\u00A07/8" y 236\u00A03/16"',
      );
      for (final t in ['7 7/8', '236 3/16']) {
        final mm = leerMedida(t, UnidadMedida.pulgadas, alMilimetro: true)!;
        expect(mm, inInclusiveRange(_ancho.min!, _ancho.max!), reason: t);
      }
      expect(
        mensajeDeCampo(
          const Problema('valor_invalido', parametro: 'ancho'),
          _ancho,
          UnidadMedida.pulgadas,
        ),
        'Escribe una medida válida, por ejemplo 47 1/2.',
      );
    });

    test('faltante pide elegir el material', () {
      expect(
        mensajeDeCampo(
          const Problema('parametro_faltante', parametro: 'marco'),
          _marco,
          UnidadMedida.metros,
        ),
        'Elige perfil del marco',
      );
    });

    test('claro insuficiente y material que ya no existe tienen su texto', () {
      expect(
        mensajeDeCampo(
          const Problema('claro_insuficiente', parametro: 'ancho'),
          _ancho,
          UnidadMedida.metros,
        ),
        contains('claro'),
      );
      expect(
        mensajeDeCampo(
          const Problema('articulo_desconocido', parametro: 'marco'),
          _marco,
          UnidadMedida.metros,
        ),
        contains('ya no existe'),
      );
    });

    test('ningún mensaje deja ver un código ni una clave', () {
      final codigos = [
        'fuera_de_rango',
        'valor_invalido',
        'parametro_faltante',
        'articulo_desconocido',
        'familia_no_permitida',
        'claro_insuficiente',
        'relleno_no_soportado',
      ];
      for (final d in plantillasEstandar.todas.expand((p) => p.esquema)) {
        for (final c in codigos) {
          final m = mensajeDeCampo(
            Problema(c, parametro: d.clave),
            d,
            UnidadMedida.metros,
          );
          expect(m, isNot(matches(RegExp(r'[a-z]+_[a-z_]+'))), reason: '$c $d');
          expect(m, isNot(contains(' mm')));
        }
      }
    });
  });

  group('resumen de errores', () {
    final esquema = plantillasEstandar.porId('reja_ventana').esquema;

    test('solo datos que faltan se resume como faltantes', () {
      final r = resumirErrores(
        esquema: esquema,
        problemas: const [
          Problema('parametro_faltante', parametro: 'marco'),
          Problema('parametro_faltante', parametro: 'barrote'),
        ],
        vacios: const {},
        datosVacios: const {},
        unidadPreferida: UnidadMedida.metros,
      );
      expect(r.cantidad, 2);
      expect(r.faltan, isTrue);
    });

    test('una medida fuera de rango es "revisa las medidas"', () {
      final r = resumirErrores(
        esquema: esquema,
        problemas: const [Problema('fuera_de_rango', parametro: 'ancho')],
        vacios: const {},
        datosVacios: const {},
        unidadPreferida: UnidadMedida.metros,
      );
      expect(r.faltan, isFalse);
      expect(r.porCampo['ancho'], 'Debe medir entre 0.20 y 6.00 m');
    });

    test('las advertencias no cuentan como errores', () {
      final r = resumirErrores(
        esquema: esquema,
        problemas: const [
          Problema('sin_barrotes', gravedad: Gravedad.advertencia),
        ],
        vacios: const {},
        datosVacios: const {},
        unidadPreferida: UnidadMedida.metros,
      );
      expect(r.hayErrores, isFalse);
      expect(r.avisos, hasLength(1));
    });

    test('un error sin campo va aparte', () {
      final r = resumirErrores(
        esquema: esquema,
        problemas: const [Problema('receta_desconocida', detalle: 'x')],
        vacios: const {},
        datosVacios: const {},
        unidadPreferida: UnidadMedida.metros,
      );
      expect(r.generales, hasLength(1));
      expect(r.porCampo, isEmpty);
    });
  });

  group('campos que dependen de otros', () {
    final esquema = plantillasEstandar.porId('reja_ventana').esquema;
    final travesano = esquema.firstWhere((d) => d.clave == 'travesano');

    test('el perfil del travesaño solo se ve con travesaños', () {
      expect(
        esVisible(travesano, completar(esquema, {'travesanos': 0})),
        isFalse,
      );
      expect(
        esVisible(travesano, completar(esquema, {'travesanos': 2})),
        isTrue,
      );
      // Sin valor se usa el defecto del esquema (1), igual que el motor.
      expect(esVisible(travesano, completar(esquema, {})), isTrue);
    });
  });

  group('título automático', () {
    const medidas = {'ancho': 1200.0, 'alto': 1000.0};

    test('lleva el nombre y las medidas en la unidad elegida', () {
      expect(
        tituloAutomatico(
          'Reja de ventana',
          medidas,
          unidad: UnidadMedida.metros,
        ),
        'Reja de ventana 1.20 × 1.00 m',
      );
      expect(
        tituloAutomatico(
          'Reja de ventana',
          medidas,
          unidad: UnidadMedida.pulgadas,
        ),
        'Reja de ventana 47 1/4 × 39 3/8"',
      );
      expect(
        tituloAutomatico('Reja de ventana', {
          'ancho': null,
        }, unidad: UnidadMedida.pulgadas),
        'Reja de ventana',
      );
    });

    test('el automático de otra unidad no cuenta como escrito a mano', () {
      expect(
        esTituloAutomatico(
          'Reja de ventana 1.20 × 1.00 m',
          'Reja de ventana',
          medidas,
        ),
        isTrue,
      );
      expect(
        esTituloAutomatico('Reja de la cocina', 'Reja de ventana', medidas),
        isFalse,
      );
    });
  });

  group('filtro de materiales', () {
    test('por tipo y familia', () {
      const d = ParametroDef(
        clave: 'm',
        etiqueta: 'M',
        tipo: TipoParametro.articulo,
        tiposArticulo: {TipoArticulo.perfil},
        familias: {Familia.angulo},
      );
      final angulo = Articulo(
        clave: 'a',
        nombre: 'A',
        tipo: TipoArticulo.perfil,
        familia: Familia.angulo,
        geometria: const {'a': 25.4, 'e': 3.2},
        unidadCompra: UnidadCompra.tramo,
        largoTramoMm: 6000,
        precio: 100,
      );
      expect(cumpleFiltro(d, angulo), isTrue);
    });
  });
}
