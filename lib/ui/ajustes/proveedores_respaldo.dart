/// Cuándo se hizo el último respaldo guardado por la persona.
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';

// Solo los que hizo la persona (`linforge-AAAA-MM-DD-HHMMSS.zip`); los
// automáticos de antes de importar llevan otro prefijo y no cuentan.
final _patron = RegExp(
  r'^linforge-(\d{4})-(\d{2})-(\d{2})-(\d{2})(\d{2})(\d{2})(?:-\d+)?\.zip$',
);

/// La fecha del respaldo más reciente de la carpeta, o `null` si no hay.
final ultimoRespaldoProvider = FutureProvider.autoDispose<DateTime?>((
  ref,
) async {
  final carpeta = (await ref.watch(carpetasProvider.future)).respaldos;
  if (!carpeta.existsSync()) return null;
  DateTime? ultimo;
  await for (final e in carpeta.list()) {
    if (e is! File) continue;
    final m = _patron.firstMatch(e.uri.pathSegments.last);
    if (m == null) continue;
    final n = [for (var i = 1; i <= 6; i++) int.parse(m.group(i)!)];
    final f = DateTime(n[0], n[1], n[2], n[3], n[4], n[5]);
    if (ultimo == null || f.isAfter(ultimo)) ultimo = f;
  }
  return ultimo;
});
