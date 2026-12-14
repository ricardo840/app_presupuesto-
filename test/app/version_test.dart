import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/version.dart';

void main() {
  test('versionApp es la de pubspec.yaml sin el número de compilación', () {
    final linea = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    final version = linea.substring('version:'.length).trim().split('+').first;
    expect(versionApp, version);
  });
}
