import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/catalogo/calibres.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/catalogo/derivados.dart';
import 'package:linforge/motor/catalogo/pulgadas.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/motor/recetas/validacion_receta.dart';

import 'soporte/fixtures.dart';

const String _catalogoSemilla = 'assets/semillas/catalogo.json';
const String _calibresSemilla = 'assets/semillas/calibres.json';
const String _parametrosSemilla = 'assets/semillas/parametros.json';
const String _recetasSemilla = 'assets/semillas/recetas.json';

final RegExp _formatoClave = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

Map<String, Object?> _leer(String ruta) {
  final archivo = File(ruta);
  // Se lee fuera de los test(): aquí no sirve expect, así que se lanza error.
  if (!archivo.existsSync()) throw StateError('falta $ruta');
  return (jsonDecode(archivo.readAsStringSync()) as Map)
      .cast<String, Object?>();
}

/// Familia que corresponde a cada prefijo del nombre comercial.
const Map<String, String> _familiaPorPrefijo = {
  'Ángulo ': 'angulo',
  'Solera ': 'solera',
  'Cuadrado macizo ': 'cuadrado',
  'Redondo macizo ': 'redondo',
  'PTR ': 'tubular',
  'Tubular ': 'tubular',
  'Tubo redondo ': 'tubo',
  'Lámina lisa ': 'lamina',
};

/// Lo que dice el nombre de un perfil o lámina: pulgadas y calibre.
class _DatosDeNombre {
  _DatosDeNombre(this.familia, this.medidasMm, this.calibre);
  final String familia;
  final List<double> medidasMm;
  final int? calibre;
}

_DatosDeNombre _leerNombre(String nombre) {
  final prefijo = _familiaPorPrefijo.keys.firstWhere(
    nombre.startsWith,
    orElse: () => throw StateError('nombre sin familia conocida: $nombre'),
  );
  final resto = nombre.substring(prefijo.length);
  final cal = RegExp(r'cal\. (\d+)').firstMatch(resto);
  final calibre = cal == null ? null : int.parse(cal.group(1)!);
  if (_familiaPorPrefijo[prefijo] == 'lamina') {
    return _DatosDeNombre('lamina', const [], calibre);
  }
  final medidas = resto
      .replaceAll(RegExp(r' cal\..*$'), '')
      .replaceAll('"', '')
      .split(' x ')
      .map(pulgadasAMm)
      .toList();
  return _DatosDeNombre(_familiaPorPrefijo[prefijo]!, medidas, calibre);
}

/// Geometría esperada según el nombre (MOTOR_MEDICION §2.1 y §2.2).
Map<String, double> _geometriaEsperada(_DatosDeNombre d) {
  final m = d.medidasMm;
  double espesor() {
    final c = d.calibre;
    expect(c, isNotNull, reason: 'el nombre debe traer calibre');
    final e = espesorCalibreMm(c!);
    expect(e, isNotNull, reason: 'calibre $c fuera de la tabla');
    return e!;
  }

  switch (d.familia) {
    case 'angulo':
    case 'solera':
      expect(m.length, 2);
      return {'a': m[0], 'e': m[1]};
    case 'cuadrado':
    case 'redondo':
      expect(m.length, 1);
      return d.familia == 'cuadrado' ? {'a': m[0]} : {'d': m[0]};
    case 'tubular':
      expect(m.length, 2);
      return {'a': m[0], 'b': m[1], 'e': espesor()};
    case 'tubo':
      expect(m.length, 1);
      return {'d': m[0], 'e': espesor()};
    case 'lamina':
      return {'e': espesor()};
  }
  throw StateError('familia sin regla: ${d.familia}');
}

void main() {
  final json = _leer(_catalogoSemilla);
  final catalogo = Catalogo.fromJson(json);
  final articulos = catalogo.articulos;

  group('catálogo de semillas', () {
    test('Catalogo.fromJson lee el catálogo y trae al menos 45 artículos', () {
      expect(json['version'], 1);
      expect(articulos.length, greaterThanOrEqualTo(45));
    });

    test('la nota dice EJEMPLO y que los precios no son reales', () {
      expect(json['nota'] as String, contains('EJEMPLO'));
      expect(json['nota'] as String, contains('no son precios reales'));
    });

    test('las constantes son las de por defecto del motor', () {
      expect(catalogo.constantes, const Constantes());
    });

    test('las claves son únicas y tienen el formato pedido', () {
      final claves = [for (final a in articulos) a.clave];
      expect(claves.toSet().length, claves.length);
      for (final c in claves) {
        expect(_formatoClave.hasMatch(c), isTrue, reason: c);
      }
    });

    test('cada tipo tiene la cantidad de artículos esperada', () {
      final porTipo = <TipoArticulo, int>{};
      for (final a in articulos) {
        porTipo[a.tipo] = (porTipo[a.tipo] ?? 0) + 1;
      }
      expect(porTipo[TipoArticulo.perfil], 41);
      expect(porTipo[TipoArticulo.lamina], 5);
      expect(porTipo[TipoArticulo.herraje], 7);
      expect(porTipo[TipoArticulo.consumible], 6);
    });

    test('cada familia de perfil tiene la cantidad esperada', () {
      final porFamilia = <String, int>{};
      for (final a in articulos.where((a) => a.tipo == TipoArticulo.perfil)) {
        porFamilia[a.familia!.name] = (porFamilia[a.familia!.name] ?? 0) + 1;
      }
      expect(porFamilia, {
        'angulo': 7,
        'solera': 8,
        'cuadrado': 3,
        'redondo': 3,
        'tubular': 16,
        'tubo': 4,
      });
    });

    test('están presentes los herrajes, consumibles y láminas comunes', () {
      const claves = [
        'bisagra-tejuelo',
        'bisagra-libro',
        'pasador-portacandado',
        'picaporte-piso',
        'chapa-sobreponer',
        'jaladera',
        'rodaja-porton-corredizo',
        'soldadura-6013',
        'disco-corte',
        'disco-desbaste',
        'primario-anticorrosivo',
        'esmalte',
        'thinner',
        'lamina-c14',
        'lamina-c16',
        'lamina-c18',
        'lamina-c20',
        'lamina-c22',
      ];
      for (final c in claves) {
        expect(catalogo.contiene(c), isTrue, reason: c);
      }
    });

    test('para cada perfil y lámina, las medidas coinciden con su nombre', () {
      var revisados = 0;
      for (final a in articulos) {
        if (a.tipo != TipoArticulo.perfil && a.tipo != TipoArticulo.lamina) {
          continue;
        }
        final d = _leerNombre(a.nombre);
        expect(a.familia!.name, d.familia, reason: a.clave);
        final esperada = _geometriaEsperada(d);
        expect(
          a.geometria.keys.toSet(),
          esperada.keys.toSet(),
          reason: a.clave,
        );
        for (final e in esperada.entries) {
          expect(
            a.geometria[e.key],
            closeTo(e.value, 1e-5),
            reason: '${a.clave} medida ${e.key}',
          );
        }
        if (a.tipo == TipoArticulo.lamina) {
          expect(a.hojaMm!.ancho, 1219, reason: a.clave);
          expect(a.hojaMm!.largo, 3048, reason: a.clave);
        } else {
          expect(a.largoTramoMm, 6000, reason: a.clave);
        }
        revisados++;
      }
      expect(revisados, 46);
    });

    test('la clave de cada perfil y lámina corresponde a su nombre', () {
      const prefijos = {
        'Ángulo ': 'angulo',
        'Solera ': 'solera',
        'Cuadrado macizo ': 'cuadrado',
        'Redondo macizo ': 'redondo',
        'PTR ': 'ptr',
        'Tubular ': 'tubular',
        'Tubo redondo ': 'tubo',
        'Lámina lisa ': 'lamina',
      };
      for (final a in articulos) {
        if (a.tipo != TipoArticulo.perfil && a.tipo != TipoArticulo.lamina) {
          continue;
        }
        final p = prefijos.entries.firstWhere(
          (e) => a.nombre.startsWith(e.key),
        );
        // `1 1/4" x 1/8"` → `1-1-4x1-8`; `cal. 14` → `c14`.
        final resto = a.nombre
            .substring(p.key.length)
            .replaceAll(" (4' x 10')", '')
            .replaceAll('"', '')
            .replaceAll(' x ', 'x')
            .replaceAll('cal. ', 'c')
            .replaceAll(RegExp('[ /]'), '-');
        expect(a.clave, '${p.value}-$resto');
      }
    });

    test('los artículos que también están en el catálogo de prueba coinciden en geometría, familia, unidad y largo', () {
      final prueba = Catalogo.fromJson(cargarEntrada('catalogo'));
      var comunes = 0;
      for (final p in prueba.articulos) {
        if (!catalogo.contiene(p.clave)) continue;
        final s = catalogo.articulo(p.clave);
        comunes++;
        expect(s.familia, p.familia, reason: p.clave);
        expect(s.unidadCompra, p.unidadCompra, reason: p.clave);
        expect(s.largoTramoMm, p.largoTramoMm, reason: p.clave);
        expect(
          s.geometria.keys.toSet(),
          p.geometria.keys.toSet(),
          reason: p.clave,
        );
        for (final e in p.geometria.entries) {
          expect(
            s.geometria[e.key],
            closeTo(e.value, 1e-5),
            reason: '${p.clave} ${e.key}',
          );
        }
      }
      expect(comunes, 11);
    });

    test('todo perfil y lámina tiene peso por metro mayor que cero', () {
      for (final a in articulos) {
        final d = catalogo.derivados(a.clave);
        if (a.tipo == TipoArticulo.perfil) {
          expect(d, isA<DerivadosPerfil>(), reason: a.clave);
          expect(
            (d as DerivadosPerfil).pesoKgM,
            greaterThan(0),
            reason: a.clave,
          );
        } else if (a.tipo == TipoArticulo.lamina) {
          expect(d, isA<DerivadosLamina>(), reason: a.clave);
          expect(
            (d as DerivadosLamina).pesoKgM2,
            greaterThan(0),
            reason: a.clave,
          );
        }
      }
    });

    test(
      'dentro de cada familia y calibre, el precio no baja al subir el peso',
      () {
        final grupos =
            <String, List<({double peso, double precio, String clave})>>{};
        for (final a in articulos.where((a) => a.tipo == TipoArticulo.perfil)) {
          final d = catalogo.derivados(a.clave) as DerivadosPerfil;
          final cal = _leerNombre(a.nombre).calibre ?? 0;
          grupos.putIfAbsent('${a.familia!.name}|$cal', () => []).add((
            peso: d.pesoKgM,
            precio: a.precio,
            clave: a.clave,
          ));
        }
        expect(grupos, isNotEmpty);
        for (final g in grupos.entries) {
          for (final x in g.value) {
            for (final y in g.value) {
              if (x.peso < y.peso) {
                expect(
                  x.precio,
                  lessThanOrEqualTo(y.precio),
                  reason: '${g.key}: ${x.clave} pesa menos que ${y.clave}',
                );
              }
            }
          }
        }
      },
    );
  });

  group('calibres de semillas', () {
    test(
      'calibres.json es igual a la tabla por defecto del motor y dice EJEMPLO',
      () {
        final doc = _leer(_calibresSemilla);
        expect(doc['nota'] as String, contains('EJEMPLO'));
        final leido = {
          for (final e
              in (doc['calibres']! as Map).cast<String, Object?>().entries)
            int.parse(e.key): (e.value! as num).toDouble(),
        };
        expect(leido, calibresMm);
      },
    );
  });

  group('parámetros de semillas', () {
    final semilla = _leer(_parametrosSemilla);
    final prueba = cargarEntrada('parametros');
    final pSemilla = (semilla['parametros']! as Map).cast<String, Object?>();
    final pPrueba = (prueba['parametros']! as Map).cast<String, Object?>();

    test('la nota dice EJEMPLO', () {
      expect(semilla['nota'] as String, contains('EJEMPLO'));
    });

    test('mismas claves, valores, tipos y unidades que el de prueba', () {
      expect(pSemilla.keys.toList(), pPrueba.keys.toList());
      for (final k in pPrueba.keys) {
        final s = (pSemilla[k]! as Map).cast<String, Object?>();
        final p = (pPrueba[k]! as Map).cast<String, Object?>();
        expect(s['valor'], p['valor'], reason: k);
        expect(s['tipo'], p['tipo'], reason: k);
        expect(s['unidad'], p['unidad'], reason: k);
      }
    });

    test(
      'cada parámetro trae nombre y descripción; la unidad está presente',
      () {
        for (final e in pSemilla.entries) {
          final m = (e.value! as Map).cast<String, Object?>();
          expect(m['nombre'], isA<String>(), reason: e.key);
          expect(m['nombre'] as String, isNotEmpty, reason: e.key);
          expect(m['descripcion'] as String, isNotEmpty, reason: e.key);
          expect(m.containsKey('unidad'), isTrue, reason: e.key);
        }
      },
    );

    test(
      'campos del trabajo: mismas claves, tipos y defectos que el de prueba',
      () {
        final cs = (semilla['campos_trabajo']! as Map).cast<String, Object?>();
        final cp = (prueba['campos_trabajo']! as Map).cast<String, Object?>();
        expect(cs.keys.toList(), cp.keys.toList());
        for (final k in cp.keys) {
          final s = (cs[k]! as Map).cast<String, Object?>();
          final p = (cp[k]! as Map).cast<String, Object?>();
          expect(s['tipo'], p['tipo'], reason: k);
          expect(s['defecto'], p['defecto'], reason: k);
          expect(s['nombre'] as String, isNotEmpty, reason: k);
        }
      },
    );

    test('las cuatro recetas semilla validan con estos parámetros y con los defectos de los campos', () {
      final parametros = {
        for (final e in pSemilla.entries)
          e.key: (e.value! as Map<String, Object?>)['valor'],
      };
      final campos = (semilla['campos_trabajo']! as Map)
          .cast<String, Object?>();
      final datos = {
        for (final e in campos.entries)
          e.key: (e.value! as Map<String, Object?>)['defecto'],
      };
      final recetas = (_leer(_recetasSemilla)['recetas']! as List)
          .cast<Map<String, Object?>>();
      expect(recetas.length, 4);
      for (final r in recetas) {
        expect(
          () => validarReceta(
            Receta.fromJson(r),
            parametros: parametros,
            datosTrabajo: datos,
            ajustes: const Ajustes(),
          ),
          returnsNormally,
          reason: r['clave'] as String,
        );
      }
    });
  });
}
