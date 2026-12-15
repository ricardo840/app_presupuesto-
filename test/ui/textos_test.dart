import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/motor/error_motor.dart';
import 'package:linforge/motor/problema.dart';
import 'package:linforge/ui/textos.dart';

/// Códigos que el código fuente de `lib/motor`, `lib/datos` y `lib/visual`
/// pone en un `ErrorMotor`, `ErrorDatos`, `ErrorVisual`, `Problema` o
/// `Advertencia`, o pasa a los ayudantes que los lanzan.
Set<String> _codigosDelCodigoFuente() {
  final constructores = RegExp(
    r"\b(?:ErrorMotor|ErrorDatos|ErrorVisual|Problema|Advertencia|_fallar|_fallo)\(\s*(?:codigo:\s*)?'([a-z][a-z_0-9]*)'",
  );
  // Los que devuelve la validación de plantillas: (valor, 'codigo', texto).
  final tuplas = RegExp(r"\([a-z]+,\s*'([a-z_]+)',\s*texto\)");
  final ternarios = RegExp(r"\?\s*null\s*:\s*'([a-z_]+)'");
  final codigos = <String>{};
  for (final carpeta in ['lib/motor', 'lib/datos', 'lib/visual']) {
    for (final f in Directory(carpeta).listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('.g.dart')) continue;
      final t = f.readAsStringSync();
      for (final r in [constructores, tuplas, ternarios]) {
        for (final m in r.allMatches(t)) {
          codigos.add(m.group(1)!);
        }
      }
    }
  }
  return codigos;
}

void main() {
  test('el recorrido del código fuente encuentra los códigos conocidos', () {
    final codigos = _codigosDelCodigoFuente();
    expect(
      codigos,
      containsAll(['sintaxis', 'no_encontrado', 'fuera_de_rango']),
    );
    expect(codigos.length, greaterThan(40));
  });

  test('cada código de lib/motor y lib/datos tiene su mensaje', () {
    final sin = [
      for (final c in _codigosDelCodigoFuente())
        if (!mensajesPorCodigo.containsKey(c)) c,
    ];
    expect(sin, isEmpty, reason: 'Falta el mensaje de: $sin');
  });

  test('cada mensaje es claro: sin jerga, sin código crudo ni null', () {
    final prohibidas = RegExp(
      r'receta|par[aá]metro|\bnull\b|exception|error:',
      caseSensitive: false,
    );
    for (final e in mensajesPorCodigo.entries) {
      expect(e.value, isNotEmpty, reason: e.key);
      expect(prohibidas.hasMatch(e.value), isFalse, reason: e.key);
      expect(e.value.contains(e.key), isFalse, reason: 'muestra ${e.key}');
      expect(e.value.trim().endsWith('.'), isTrue, reason: e.key);
    }
  });

  test('ningún texto de Textos usa palabras de programador', () {
    final fuente = File('lib/ui/textos.dart').readAsStringSync();
    final prohibidas = RegExp(
      r'receta|par[aá]metro|\bnull\b',
      caseSensitive: false,
    );
    final literal = RegExp(r"'([^'\n]*)'");
    // Solo los textos de la clase Textos (antes de los mensajes por código).
    final clase = fuente.substring(0, fuente.indexOf('String mensajeDeError'));
    for (final m in literal.allMatches(clase)) {
      expect(prohibidas.hasMatch(m.group(1)!), isFalse, reason: m.group(1));
    }
  });

  group('mensajeDeError y mensajeDeCodigo', () {
    test('traducen cada tipo de error por su código', () {
      final esperado = mensajesPorCodigo['sintaxis'];
      expect(mensajeDeError(const ErrorMotor('sintaxis')), esperado);
      expect(mensajeDeCodigo('sintaxis', detalle: 'x'), esperado);
      expect(
        mensajeDeError(
          const ErrorDatos('no_encontrado', detalle: 'proyecto 3'),
        ),
        mensajesPorCodigo['no_encontrado'],
      );
      expect(
        mensajeDeError(const Problema('parametro_faltante')),
        mensajesPorCodigo['parametro_faltante'],
      );
    });

    test('un error desconocido da el mensaje general, sin texto técnico', () {
      expect(mensajeDeError(StateError('boom')), Textos.errorGenerico);
      expect(mensajeDeError('texto'), Textos.errorGenerico);
      expect(mensajeDeCodigo('no_existe'), Textos.errorGenerico);
      expect(mensajeDeError(StateError('boom')), isNot(contains('boom')));
    });
  });

  test('los conteos concuerdan en singular y plural', () {
    expect(Textos.materiales(1), '1 material');
    expect(Textos.materiales(59), '59 materiales');
    expect(Textos.formasDeCobrar(1), '1 forma de cobrar');
    expect(Textos.formasDeCobrar(3), '3 formas de cobrar');
  });
}
