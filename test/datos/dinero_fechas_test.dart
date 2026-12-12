import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';

import 'soporte_base.dart';

void main() {
  late BaseDatos db;
  setUp(() => db = abrirEnMemoria());
  tearDown(() => db.close());

  test(
    'un importe de 9 007 199 254 740 991 centavos va y vuelve exacto',
    () async {
      const grande = 9007199254740991;
      await db
          .into(db.articulos)
          .insert(
            ArticulosCompanion.insert(
              clave: 'oro',
              nombre: 'Oro',
              tipo: 'herraje',
              geometriaJson: null,
              unidadCompra: 'pieza',
              precioCentavos: grande,
              precioActualizadoEn: instanteBase,
            ),
          );
      final f = await db.select(db.articulos).getSingle();
      expect(f.precioCentavos, grande);
      final crudo = await db
          .customSelect(
            'SELECT precio_centavos AS p, typeof(precio_centavos) AS t '
            'FROM articulos',
          )
          .getSingle();
      expect(crudo.read<int>('p'), grande);
      expect(crudo.read<String>('t'), 'integer');
    },
  );

  Future<List<DateTime>> leerFechas() async =>
      (await (db.select(
            db.casosCalibracion,
          )..orderBy([(t) => OrderingTerm.asc(t.fecha)])).get())
          .map((f) => f.fecha)
          .toList();

  Future<void> guardarFecha(String nombre, DateTime fecha) => db
      .into(db.casosCalibracion)
      .insert(
        CasosCalibracionCompanion.insert(
          nombre: nombre,
          plantilla: 'p',
          parametrosJson: const <String, Object?>{},
          datosTrabajoJson: const <String, Object?>{},
          precioCobradoCentavos: 0,
          fecha: fecha,
        ),
      );

  test('una fecha UTC regresa en UTC y en el mismo instante', () async {
    final f = DateTime.utc(2026, 11, 13, 18, 0, 0, 456);
    await guardarFecha('a', f);
    final leida = (await leerFechas()).single;
    expect(leida.isUtc, isTrue);
    expect(leida, f);
  });

  test('una fecha local regresa en UTC y en el mismo instante', () async {
    final local = DateTime(2026, 11, 13, 18, 0, 0, 456);
    await guardarFecha('a', local);
    final leida = (await leerFechas()).single;
    expect(leida.isUtc, isTrue);
    expect(leida.millisecondsSinceEpoch, local.millisecondsSinceEpoch);
  });

  test('se guarda como texto ISO con tres decimales y Z', () async {
    await guardarFecha('a', DateTime.utc(2026, 11, 13, 18));
    final r = await db
        .customSelect('SELECT fecha FROM casos_calibracion')
        .getSingle();
    expect(r.read<String>('fecha'), '2026-11-13T18:00:00.000Z');
  });

  test('los microsegundos se truncan a milisegundos', () async {
    await guardarFecha('a', DateTime.utc(2026, 1, 2, 3, 4, 5, 6, 789));
    expect((await leerFechas()).single, DateTime.utc(2026, 1, 2, 3, 4, 5, 6));
  });

  test('ordenar por la columna ordena en el tiempo, con 0 y 999 ms', () async {
    final fechas = [
      DateTime.utc(2026, 11, 13, 18, 0, 1, 0),
      DateTime.utc(2026, 11, 13, 18, 0, 0, 999),
      DateTime.utc(2026, 11, 13, 18, 0, 0, 0),
      DateTime.utc(2026, 11, 13, 18, 0, 0, 1),
      DateTime.utc(2025, 12, 31, 23, 59, 59, 999),
      DateTime.utc(2026, 11, 13, 18, 0, 0, 100),
    ];
    for (var i = 0; i < fechas.length; i++) {
      await guardarFecha('f$i', fechas[i]);
    }
    final esperado = [...fechas]..sort();
    expect(await leerFechas(), esperado);
  });
}
