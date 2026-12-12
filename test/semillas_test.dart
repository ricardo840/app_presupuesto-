import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/plantillas/libre.dart';
import 'package:linforge/motor/plantillas/porton_abatible.dart';
import 'package:linforge/motor/plantillas/registro.dart';
import 'package:linforge/motor/plantillas/reja_ventana.dart';
import 'package:linforge/motor/plantillas/validacion.dart';
import 'package:linforge/motor/recetas/evaluacion.dart';
import 'package:linforge/motor/recetas/evaluar_receta.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/motor/recetas/validacion_receta.dart';

import 'soporte/fixtures.dart';

const String _rutaSemillas = 'assets/semillas/recetas.json';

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

Map<String, Object?> _leerSemillas() {
  final archivo = File(_rutaSemillas);
  expect(archivo.existsSync(), isTrue, reason: 'falta $_rutaSemillas');
  final dato = jsonDecode(archivo.readAsStringSync());
  return (dato as Map).cast<String, Object?>();
}

List<Map<String, Object?>> _listaRecetas(Map<String, Object?> doc) =>
    (doc['recetas']! as List<Object?>).cast<Map<String, Object?>>();

Map<String, Receta> _recetasDePrueba() => {
  for (final r in _listaRecetas(cargarEntrada('recetas')))
    r['clave']! as String: Receta.fromJson(r),
};

Map<String, Receta> _recetasSemilla() => {
  for (final r in _listaRecetas(_leerSemillas()))
    r['clave']! as String: Receta.fromJson(r),
};

({String tipo, Medicion medicion, Map<String, Object?> datos}) _trabajo(
  String dorado,
) {
  final entrada = cargarDorado(dorado)['entrada']! as Map<String, Object?>;
  final tipo = entrada['plantilla']! as String;
  final r = aplicarPlantilla(
    _registro.porId(tipo),
    entrada['parametros']! as Map<String, Object?>,
    _catalogo,
  );
  return (
    tipo: tipo,
    medicion: medir(r.modelo!, _catalogo),
    datos: entrada['datos_trabajo']! as Map<String, Object?>,
  );
}

Evaluacion _evaluar(
  Receta receta,
  ({String tipo, Medicion medicion, Map<String, Object?> datos}) t, {
  Ajustes ajustes = const Ajustes(),
}) => evaluarReceta(
  receta: receta,
  medicion: t.medicion,
  catalogo: _catalogo,
  parametros: _parametros(),
  datosTrabajo: t.datos,
  tipo: t.tipo,
  ajustes: ajustes,
);

const DeepCollectionEquality _igual = DeepCollectionEquality();

/// Quita lo que el usuario ve (nombres y descripciones) y el marcador de ejemplo.
Map<String, Object?> _sinTextos(Map<String, Object?> receta) {
  final salida = Map<String, Object?>.from(receta)
    ..remove('nombre')
    ..remove('descripcion')
    ..remove('es_ejemplo');
  salida['conceptos'] = [
    for (final c
        in (receta['conceptos']! as List<Object?>).cast<Map<String, Object?>>())
      (Map<String, Object?>.from(c)..remove('nombre')),
  ];
  return salida;
}

void main() {
  group('semillas de recetas', () {
    test('pubspec declara assets/semillas/', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(
        RegExp(
          r'^\s*-\s*assets/semillas/\s*$',
          multiLine: true,
        ).hasMatch(pubspec),
        isTrue,
      );
    });

    test('las cuatro recetas se leen y validan', () {
      final semillas = _recetasSemilla();
      expect(semillas.keys.toList(), _recetasDePrueba().keys.toList());
      final parametros = _parametros();
      for (final entry in semillas.entries) {
        final t = _trabajo('reja_1200x1000');
        expect(
          () => validarReceta(
            entry.value,
            parametros: parametros,
            datosTrabajo: t.datos,
            ajustes: const Ajustes(),
          ),
          returnsNormally,
          reason: entry.key,
        );
      }
    });

    test('todas traen es_ejemplo en true y la nota dice EJEMPLO', () {
      final doc = _leerSemillas();
      expect(doc['nota'] as String, contains('EJEMPLO'));
      for (final r in _listaRecetas(doc)) {
        expect(r['es_ejemplo'], isTrue, reason: r['clave'] as String);
      }
    });

    test('lo que no es texto visible es idéntico al archivo de prueba', () {
      final semillas = _listaRecetas(_leerSemillas());
      final prueba = _listaRecetas(cargarEntrada('recetas'));
      expect(semillas.length, prueba.length);
      for (var i = 0; i < prueba.length; i++) {
        expect(
          _sinTextos(semillas[i]),
          _sinTextos(prueba[i]),
          reason: prueba[i]['clave'] as String,
        );
        expect(
          (semillas[i]['conceptos']! as List).length,
          (prueba[i]['conceptos']! as List).length,
        );
      }
      expect(
        _igual.equals(_sinTextos(semillas.first), _sinTextos(prueba.first)),
        isTrue,
      );
    });

    test('con los trabajos dorados, cada semilla da el mismo total que la de prueba', () {
      final semillas = _recetasSemilla();
      final prueba = _recetasDePrueba();
      final dorados = nombresTrabajosDorados();
      expect(dorados.length, 5);
      for (final dorado in dorados) {
        final t = _trabajo(dorado);
        for (final clave in semillas.keys) {
          final ajustes = [
            const Ajustes(),
            for (final e in _evaluacionesDe(dorado))
              if (e['receta'] == clave)
                Ajustes.fromJson((e['ajustes'] as Map<String, Object?>?) ?? {}),
          ];
          for (final a in ajustes) {
            final semilla = _evaluar(semillas[clave]!, t, ajustes: a);
            final ref = _evaluar(prueba[clave]!, t, ajustes: a);
            expect(semilla.total, ref.total, reason: '$dorado/$clave');
            expect(semilla.suma, ref.suma, reason: '$dorado/$clave');
          }
        }
      }
    });
  });
}

/// Las evaluaciones esperadas de un dorado de trabajo.
List<Map<String, Object?>> _evaluacionesDe(String dorado) {
  final esperado = cargarDorado(dorado)['esperado'];
  if (esperado is! Map<String, Object?>) return const [];
  final evs = esperado['evaluaciones'];
  if (evs is! Map<String, Object?>) return const [];
  return [for (final v in evs.values) v! as Map<String, Object?>];
}
