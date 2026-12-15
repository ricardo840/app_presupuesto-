import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/navegacion/andamio_pestanas.dart';

import '../../soporte/fixtures.dart';
import '../presupuesto/soporte_presupuesto.dart';
import '../soporte_ui.dart';

DatosOpcion _reja({double ancho = 1200}) => DatosOpcion(
  nombre: 'Reja',
  plantilla: 'reja_ventana',
  parametros: {
    'ancho': ancho,
    'alto': 1000.0,
    'marco': 'angulo-1x1-8',
    'barrote': 'cuadrado-1-2',
    'separacion_max': 120.0,
    'travesanos': 1,
    'travesano': 'solera-1x1-8',
    'anclas': 4,
    'ancla': 'solera-1x1-8',
    'largo_ancla': 100.0,
  },
  datosTrabajo: {'con_instalacion': true, 'distancia_km': 0.0},
  ajustes: const Ajustes(),
  recetaClave: 'despiece',
  recetaVersion: 1,
);

/// Repositorio con un reloj que avanza un minuto en cada uso.
RepositorioProyectos _repo(BaseDatos db) {
  var minuto = 0;
  return RepositorioProyectos(
    db,
    ahora: () => ahoraDePrueba.add(Duration(minutes: minuto++)),
  );
}

String _ruta(WidgetTester t) =>
    GoRouter.of(t.element(find.byType(AndamioPestanas)))
        .routerDelegate
        .currentConfiguration
        .uri
        .path;

Future<void> _tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first);
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('sin trabajos muestra la invitación y el botón grande', (
    t,
  ) async {
    await montarApp(t);
    expect(find.text('Nuevo presupuesto'), findsOneWidget);
    expect(find.text('Aún no hay cotizaciones'), findsOneWidget);
    expect(find.text('Pendientes recientes'), findsNothing);
    await _tocar(t, find.text('Nuevo presupuesto'));
    await esperarHasta(t, find.text('Reja de ventana'));
    expect(find.text('¿Qué vas a cotizar?'), findsOneWidget);
  });

  testWidgets(
    'los pendientes son los 5 más recientes, con su estado en palabras',
    (t) async {
      final db = await baseConDorados();
      final repo = _repo(db);
      final ids = <int>[];
      for (var i = 1; i <= 6; i++) {
        final p = await repo.crear(
          titulo: 'Trabajo $i',
          tipo: TipoRegistro.trabajo,
          opcion: _reja(ancho: 1000.0 + i * 100),
        );
        ids.add(p.id);
      }
      // 1 terminado (no sale), 2 enviado, 3 en proceso, 4 con cliente.
      final o1 = (await repo.opciones(ids[0])).single;
      await repo.cambiarEstado(ids[0], EstadoTrabajo.enviado);
      await repo.elegirOpcion(ids[0], o1.id);
      await repo.cambiarEstado(ids[0], EstadoTrabajo.aprobado);
      await repo.cambiarEstado(ids[0], EstadoTrabajo.enProceso);
      await repo.cambiarEstado(ids[0], EstadoTrabajo.terminado);
      await repo.cambiarEstado(ids[1], EstadoTrabajo.enviado);
      final o2 = (await repo.opciones(ids[2])).single;
      await repo.cambiarEstado(ids[2], EstadoTrabajo.enviado);
      await repo.elegirOpcion(ids[2], o2.id);
      await repo.cambiarEstado(ids[2], EstadoTrabajo.aprobado);
      await repo.cambiarEstado(ids[2], EstadoTrabajo.enProceso);
      // Un modelo tampoco es pendiente.
      await repo.crear(
        titulo: 'Modelo de reja',
        tipo: TipoRegistro.modelo,
        opcion: _reja(),
      );

      await montarApp(t, base: db);
      await esperarHasta(t, find.text('Pendientes recientes'));
      expect(find.text('Trabajo 1'), findsNothing);
      expect(find.text('Modelo de reja'), findsNothing);
      for (final n in [2, 3, 4, 5, 6]) {
        await t.ensureVisible(find.text('Trabajo $n'));
        expect(find.text('Trabajo $n'), findsOneWidget);
      }
      expect(find.text('En proceso'), findsOneWidget);
      expect(find.text('Enviado'), findsOneWidget);
      expect(find.text('Borrador'), findsNWidgets(3));
      expect(find.textContaining(r'$'), findsWidgets);
      // El más reciente va arriba.
      expect(
        t.getTopLeft(find.text('Trabajo 6')).dy,
        lessThan(t.getTopLeft(find.text('Trabajo 5')).dy),
      );
    },
  );

  testWidgets('tocar un pendiente abre su formulario con lo guardado', (
    t,
  ) async {
    final db = await baseConDorados();
    final repo = _repo(db);
    await repo.crear(
      titulo: 'Reja del taller',
      tipo: TipoRegistro.trabajo,
      opcion: _reja(ancho: 1800),
    );
    await montarApp(t, base: db);
    await esperarHasta(t, find.text('Reja del taller'));
    await _tocar(t, find.text('Reja del taller'));
    await esperarHasta(t, find.text('Medidas y materiales'));
    // 1800 mm en pulgadas, la unidad por defecto.
    expect(find.widgetWithText(CupertinoTextField, '70 7/8'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 600));
  });

  testWidgets('el aviso cuenta los precios de ejemplo y lleva al catálogo', (
    t,
  ) async {
    final db = await baseConDorados();
    await montarApp(t, base: db);
    await esperarHasta(t, find.text('11 precios por revisar'));
    await _tocar(t, find.text('11 precios por revisar'));
    expect(_ruta(t), '/catalogo');
  });

  testWidgets(
    'cuenta también los precios de más de 60 días y no los recientes',
    (t) async {
      final db = baseEnMemoria();
      final viejo = RepositorioCatalogo(
        db,
        ahora: () => ahoraDePrueba.subtract(const Duration(days: 70)),
      );
      final articulos =
          (cargarEntrada('catalogo')['articulos']! as List<Object?>)
              .cast<Map<String, Object?>>();
      for (final a in articulos.take(3)) {
        await viejo.crear(Articulo.fromJson(a));
      }
      final reciente = RepositorioCatalogo(db, ahora: () => ahoraDePrueba);
      await reciente.crear(Articulo.fromJson(articulos[3]));
      await montarApp(t, base: db);
      await esperarHasta(t, find.text('3 precios por revisar'));
    },
  );

  testWidgets('sin precios por revisar no hay aviso', (t) async {
    final db = baseEnMemoria();
    final repo = RepositorioCatalogo(db, ahora: () => ahoraDePrueba);
    final articulos = (cargarEntrada('catalogo')['articulos']! as List<Object?>)
        .cast<Map<String, Object?>>();
    await repo.crear(Articulo.fromJson(articulos.first));
    await montarApp(t, base: db);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('por revisar'), findsNothing);
  });
}
