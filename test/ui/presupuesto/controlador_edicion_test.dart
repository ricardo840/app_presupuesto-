import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/motor/plantillas/plantilla.dart';
import 'package:linforge/motor/plantillas/registro.dart';
import 'package:linforge/motor/problema.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/presupuesto/controlador_edicion.dart';
import 'package:linforge/ui/presupuesto/estado_edicion.dart';
import 'package:linforge/ui/presupuesto/proveedores_presupuesto.dart';

import '../soporte_ui.dart';
import 'soporte_presupuesto.dart';

const ArgsEdicion _reja = (
  plantilla: 'reja_ventana',
  proyecto: null,
  opcion: null,
);

/// Repositorio que cuenta, retrasa o hace fallar los guardados.
class _RepoEspia extends RepositorioProyectos {
  _RepoEspia(super.base) : super(ahora: () => ahoraDePrueba);

  int creados = 0;
  final List<Object?> anchosGuardados = [];
  int enVuelo = 0;
  int maxEnVuelo = 0;
  int fallosPendientes = 0;

  /// Si no es `null`, cada guardado espera a que se complete.
  Completer<void>? compuerta;

  @override
  Future<Proyecto> crear({
    required String titulo,
    required TipoRegistro tipo,
    required DatosOpcion opcion,
    int? clienteId,
    String? direccionObra,
    String? notas,
  }) {
    creados++;
    return super.crear(titulo: titulo, tipo: tipo, opcion: opcion);
  }

  @override
  Future<void> guardarOpcion(int id, DatosOpcion d) async {
    enVuelo++;
    if (enVuelo > maxEnVuelo) maxEnVuelo = enVuelo;
    anchosGuardados.add(d.parametros['ancho']);
    try {
      final c = compuerta;
      if (c != null) await c.future;
      if (fallosPendientes > 0) {
        fallosPendientes--;
        throw StateError('disco lleno');
      }
      await super.guardarOpcion(id, d);
    } finally {
      enVuelo--;
    }
  }
}

Future<void> _pump(WidgetTester t, [int ms = 50, int veces = 1]) async {
  for (var i = 0; i < veces; i++) {
    await t.pump(Duration(milliseconds: ms));
  }
}

Future<void> _hasta(WidgetTester t, bool Function() cond) async {
  for (var i = 0; i < 200; i++) {
    await t.pump(const Duration(milliseconds: 50));
    if (cond()) return;
  }
  fail('No se cumplió la condición a tiempo');
}

/// Escribe lo pendiente para que no quede un temporizador al terminar.
Future<void> _vaciar(
  WidgetTester t,
  _Banco b, [
  ArgsEdicion args = _reja,
]) async {
  unawaited(b.c(args).forzarGuardado());
  await _hasta(t, () => b.estado(args).guardado != EstadoGuardado.pendiente);
}

/// Una plantilla inventada, con un campo opcional que tiene defecto.
class _PlantillaInventada implements Plantilla {
  const _PlantillaInventada();

  @override
  String get id => 'inventada';

  @override
  String get nombre => 'Trabajo inventado';

  @override
  List<ParametroDef> get esquema => const [
    ParametroDef(
      clave: 'ancho',
      etiqueta: 'Ancho',
      tipo: TipoParametro.longitud,
      defecto: 1000,
      min: 100,
      max: 5000,
    ),
    ParametroDef(
      clave: 'holgura',
      etiqueta: 'Holgura',
      tipo: TipoParametro.longitud,
      defecto: 20,
      min: 0,
      max: 50,
      requerido: false,
    ),
    ParametroDef(
      clave: 'adorno',
      etiqueta: 'Adorno',
      tipo: TipoParametro.articulo,
      requerido: false,
    ),
  ];

  @override
  List<Problema> validarReglas(Map<String, Object?> p, Catalogo c) => const [];

  @override
  ModeloPiezas generar(Map<String, Object?> p, Catalogo c) =>
      throw UnimplementedError();
}

class _Banco {
  _Banco(this.db, this.container, this.repo);

  final BaseDatos db;
  final ProviderContainer container;
  final _RepoEspia repo;

  EstadoEdicion estado([ArgsEdicion args = _reja]) =>
      container.read(controladorEdicionProvider(args));
  ControladorEdicion c([ArgsEdicion args = _reja]) =>
      container.read(controladorEdicionProvider(args).notifier);
  Future<List<FilaProyecto>> proyectos() => db.select(db.proyectos).get();
}

Future<_Banco> _montar(
  WidgetTester t, {
  Map<String, Map<String, String>>? materiales = materialesDorados,
  ArgsEdicion args = _reja,
  BaseDatos? base,
  RegistroPlantillas? registro,
}) async {
  final db = base ?? await baseConDorados(materiales: materiales);
  final repo = _RepoEspia(db);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      baseProvider.overrideWithValue(db),
      relojProvider.overrideWithValue(() => ahoraDePrueba),
      proyectosProvider.overrideWithValue(repo),
      if (registro != null)
        registroPlantillasProvider.overrideWithValue(registro),
    ],
  );
  addTearDown(() async {
    container.dispose();
    await t.pump(const Duration(milliseconds: 100));
    await db.close();
  });
  container.listen(controladorEdicionProvider(args), (_, _) {});
  final banco = _Banco(db, container, repo);
  await _hasta(t, () => !banco.estado(args).cargando);
  return banco;
}

DatosOpcion _datosReja() => DatosOpcion(
  nombre: 'Reja',
  plantilla: 'reja_ventana',
  parametros: {
    'ancho': 1200.0,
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

void main() {
  testWidgets('con la reja dorada el total es el del dorado', (t) async {
    final b = await _montar(t);
    expect(b.estado().totalCentavos, 280000);
    expect(b.estado().titulo, 'Reja de ventana 47 1/4 × 39 3/8"');
    expect(b.estado().guardado, EstadoGuardado.sinCambios);
  });

  testWidgets('entrar y salir sin tocar nada no crea nada', (t) async {
    final b = await _montar(t);
    await _pump(t, 500, 4);
    b.container.dispose();
    await _pump(t, 100, 3);
    expect(await b.proyectos(), isEmpty);
  });

  testWidgets('cambiar una medida recalcula al momento', (t) async {
    final b = await _montar(t);
    final antes = b.estado().totalCentavos!;
    b.c().cambiarParametro('ancho', 1500.0);
    expect(b.estado().totalCentavos, isNot(antes));
    expect(b.estado().titulo, 'Reja de ventana 59 1/16 × 39 3/8"');
    await _vaciar(t, b);
  });

  testWidgets('junta los cambios en un solo guardado a los 400 ms', (t) async {
    final b = await _montar(t);
    b.c().cambiarParametro('ancho', 1300.0);
    await _pump(t, 100);
    b.c().cambiarParametro('ancho', 1400.0);
    await _pump(t, 100);
    b.c().cambiarParametro('ancho', 1500.0);
    await _pump(t, 300);
    // Aún no pasan 400 ms desde el último cambio.
    expect(b.repo.creados, 0);
    await _pump(t, 200);
    await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
    expect(b.repo.creados, 1);
    final filas = await b.proyectos();
    expect(filas, hasLength(1));
    final o = (await b.repo.opciones(filas.single.id)).single;
    expect(o.datos.parametros['ancho'], 1500);
    expect(o.datos.totalCentavos, b.estado().totalCentavos);
  });

  testWidgets('un guardado lento no se pisa con uno nuevo: van en orden', (
    t,
  ) async {
    final b = await _montar(t);
    b.c().cambiarParametro('ancho', 1300.0);
    await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
    b.repo.compuerta = Completer<void>();
    b.c().cambiarParametro('ancho', 1400.0);
    await _pump(t, 450);
    expect(b.repo.anchosGuardados, [1400.0]);
    b.c().cambiarParametro('ancho', 1500.0);
    await _pump(t, 450);
    // El segundo espera: sigue habiendo un solo guardado en vuelo.
    expect(b.repo.anchosGuardados, [1400.0]);
    final c1 = b.repo.compuerta!;
    b.repo.compuerta = null;
    c1.complete();
    await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
    expect(b.repo.anchosGuardados, [1400.0, 1500.0]);
    expect(b.repo.maxEnVuelo, 1);
    final o = (await b.repo.opciones(b.estado().proyectoId!)).single;
    expect(o.datos.parametros['ancho'], 1500);
  });

  testWidgets(
    'si guardar falla se avisa y se reintenta con el siguiente cambio',
    (t) async {
      final b = await _montar(t);
      b.c().cambiarParametro('ancho', 1300.0);
      await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
      b.repo.fallosPendientes = 1;
      b.c().cambiarParametro('ancho', 1400.0);
      await _hasta(t, () => b.estado().guardado == EstadoGuardado.error);
      b.c().cambiarParametro('ancho', 1450.0);
      await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
      final o = (await b.repo.opciones(b.estado().proyectoId!)).single;
      expect(o.datos.parametros['ancho'], 1450);
    },
  );

  testWidgets('al pasar la app al fondo se guarda lo pendiente', (t) async {
    final b = await _montar(t);
    b.c().cambiarParametro('ancho', 1300.0);
    await _pump(t, 50);
    expect(b.repo.creados, 0);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await _hasta(t, () => b.repo.creados == 1);
    await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
    expect(await b.proyectos(), hasLength(1));
  });

  testWidgets('un texto que no se entiende deja el presupuesto sin total', (
    t,
  ) async {
    final b = await _montar(t);
    b.c().cambiarParametro('ancho', null);
    final e = b.estado();
    expect(e.totalCentavos, isNull);
    expect(e.presupuesto, isNull);
    expect(e.vacios, {'ancho'});
    expect(e.hayErrores, isTrue);
    b.c().cambiarParametro('ancho', 1200.0);
    expect(b.estado().totalCentavos, 280000);
    expect(b.estado().vacios, isEmpty);
    await _vaciar(t, b);
  });

  testWidgets('un dato del trabajo sin valor tampoco calcula', (t) async {
    final b = await _montar(t);
    b.c().cambiarDato('distancia_km', null);
    expect(b.estado().totalCentavos, isNull);
    expect(b.estado().datosVacios, {'distancia_km'});
    await _vaciar(t, b);
  });

  testWidgets('un valor fuera de rango da su error y no hay total', (t) async {
    final b = await _montar(t);
    b.c().cambiarParametro('ancho', 100.0);
    expect(b.estado().totalCentavos, isNull);
    expect(
      b.estado().problemas.map((p) => p.codigo),
      contains('fuera_de_rango'),
    );
    await _vaciar(t, b);
  });

  testWidgets('el contexto se renueva cuando cambia un precio', (t) async {
    final b = await _montar(t);
    expect(b.estado().totalCentavos, 280000);
    final catalogo = RepositorioCatalogo(b.db, ahora: () => ahoraDePrueba);
    final a = (await catalogo.porClave('cuadrado-1-2'))!;
    await catalogo.cambiarPrecio(a.id, 200000);
    await _hasta(t, () => b.estado().totalCentavos != 280000);
    expect(b.estado().totalCentavos, greaterThan(280000));
  });

  testWidgets('un material inicial desactivado deja el campo vacío', (t) async {
    final db = await baseConDorados();
    final catalogo = RepositorioCatalogo(db, ahora: () => ahoraDePrueba);
    await catalogo.activar(
      (await catalogo.porClave('angulo-1x1-8'))!.id,
      activo: false,
    );
    final b = await _montar(t, base: db);
    expect(b.estado().parametros['marco'], isNull);
    expect(b.estado().parametros['barrote'], 'cuadrado-1-2');
    expect(b.estado().totalCentavos, isNull);
    expect(b.estado().problemas.map((p) => p.parametro), contains('marco'));
  });

  testWidgets('sin materiales guardados los campos empiezan vacíos', (t) async {
    final b = await _montar(t, materiales: null);
    expect(b.estado().parametros['marco'], isNull);
    expect(b.estado().totalCentavos, isNull);
  });

  testWidgets('el título es automático hasta que el usuario escribe el suyo', (
    t,
  ) async {
    final b = await _montar(t);
    b.c().cambiarParametro('ancho', 1500.0);
    expect(b.estado().titulo, 'Reja de ventana 59 1/16 × 39 3/8"');
    b.c().cambiarTitulo('Reja de la señora Pérez');
    b.c().cambiarParametro('ancho', 1600.0);
    expect(b.estado().titulo, 'Reja de la señora Pérez');
    expect(b.estado().tituloManual, isTrue);
    await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
    final p = (await b.proyectos()).single;
    expect(p.titulo, 'Reja de la señora Pérez');
    // Vaciarlo devuelve el automático.
    b.c().cambiarTitulo('');
    expect(b.estado().titulo, 'Reja de ventana 63 × 39 3/8"');
    expect(b.estado().tituloManual, isFalse);
    await _vaciar(t, b);
  });

  testWidgets('con metros elegidos en Ajustes el título va en metros', (
    t,
  ) async {
    final db = await baseConDorados();
    await RepositorioAjustes(db).guardar(ClaveAjuste.unidades, 'metros');
    final b = await _montar(t, base: db);
    expect(b.estado().titulo, 'Reja de ventana 1.20 × 1.00 m');
    b.c().cambiarParametro('ancho', 1500.0);
    expect(b.estado().titulo, 'Reja de ventana 1.50 × 1.00 m');
    expect(b.estado().tituloManual, isFalse);
    await _vaciar(t, b);
  });

  testWidgets('al salir con un resultado válido guarda los materiales usados', (
    t,
  ) async {
    final b = await _montar(t);
    b.c().cambiarParametro('marco', 'solera-1x1-8');
    expect(b.estado().totalCentavos, isNotNull);
    b.container.dispose();
    await _pump(t, 100, 10);
    final guardado =
        (await RepositorioAjustes(b.db).leer(ClaveAjuste.ultimosMateriales))!
            as Map;
    expect((guardado['reja_ventana'] as Map)['marco'], 'solera-1x1-8');
    // Lo de otros tipos de trabajo no se pierde.
    expect(guardado['porton_abatible'], isNotNull);
  });

  testWidgets('una opción congelada se abre en solo lectura', (t) async {
    final db = await baseConDorados();
    final repo = RepositorioProyectos(db, ahora: () => ahoraDePrueba);
    final p = await repo.crear(
      titulo: 'Reja enviada',
      tipo: TipoRegistro.trabajo,
      opcion: _datosReja(),
    );
    await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
    final o = (await repo.opciones(p.id)).single;
    expect(o.congelada, isTrue);
    final args = (plantilla: null, proyecto: p.id, opcion: o.id);
    final b = await _montar(t, args: args, base: db);
    expect(b.estado(args).soloLectura, isTrue);
    expect(b.estado(args).totalCentavos, 280000);
    b.c(args).cambiarParametro('ancho', 2000.0);
    expect(b.estado(args).parametros['ancho'], 1200.0);
    await _pump(t, 500, 3);
    expect(b.estado(args).guardado, EstadoGuardado.sinCambios);
  });

  testWidgets('abrir una opción guardada recupera sus valores y su título', (
    t,
  ) async {
    final db = await baseConDorados();
    final repo = RepositorioProyectos(db, ahora: () => ahoraDePrueba);
    final p = await repo.crear(
      titulo: 'Reja del taller',
      tipo: TipoRegistro.trabajo,
      opcion: _datosReja().copyWith(
        parametros: {..._datosReja().parametros, 'ancho': 1800.0},
      ),
    );
    final o = (await repo.opciones(p.id)).single;
    final args = (plantilla: null, proyecto: p.id, opcion: o.id);
    final b = await _montar(t, args: args, base: db);
    expect(b.estado(args).parametros['ancho'], 1800.0);
    expect(b.estado(args).titulo, 'Reja del taller');
    expect(b.estado(args).tituloManual, isTrue);
    expect(b.estado(args).soloLectura, isFalse);
  });

  testWidgets('un guardado fallido se reintenta solo con esperas crecientes', (
    t,
  ) async {
    final b = await _montar(t);
    b.c().cambiarParametro('ancho', 1300.0);
    await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
    b.repo.fallosPendientes = 2;
    b.c().cambiarParametro('ancho', 1400.0);
    await _hasta(t, () => b.estado().guardado == EstadoGuardado.error);
    final intentos = b.repo.anchosGuardados.length;
    // Antes de 2 s no hay nuevo intento.
    await _pump(t, 1000);
    expect(b.repo.anchosGuardados.length, intentos);
    await _pump(t, 1100);
    expect(b.repo.anchosGuardados.length, intentos + 1);
    expect(b.estado().guardado, EstadoGuardado.error);
    // El segundo intento espera 5 s.
    await _pump(t, 4000);
    expect(b.repo.anchosGuardados.length, intentos + 1);
    await _pump(t, 1100);
    await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
    final o = (await b.repo.opciones(b.estado().proyectoId!)).single;
    expect(o.datos.parametros['ancho'], 1400);
  });

  testWidgets(
    'si el trabajo ya no existe deja de reintentar y se guarda como nuevo',
    (t) async {
      final b = await _montar(t);
      b.c().cambiarParametro('ancho', 1300.0);
      await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
      await b.repo.borrar(b.estado().proyectoId!);
      b.c().cambiarParametro('ancho', 1400.0);
      await _hasta(t, () => b.estado().trabajoPerdido);
      final intentos = b.repo.anchosGuardados.length;
      await _pump(t, 5000, 8);
      expect(b.repo.anchosGuardados.length, intentos);
      unawaited(b.c().guardarComoNuevo());
      await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
      expect(b.estado().trabajoPerdido, isFalse);
      final filas = await b.proyectos();
      expect(filas, hasLength(1));
      final o = (await b.repo.opciones(filas.single.id)).single;
      expect(o.datos.parametros['ancho'], 1400);
    },
  );

  testWidgets(
    'si cambia un precio, el total guardado de un trabajo no queda viejo',
    (t) async {
      final b = await _montar(t);
      b.c().cambiarParametro('ancho', 1300.0);
      await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
      final id = b.estado().opcionId!;
      final viejo = (await b.repo.opcion(id))!.datos.totalCentavos;
      final catalogo = RepositorioCatalogo(b.db, ahora: () => ahoraDePrueba);
      final a = (await catalogo.porClave('cuadrado-1-2'))!;
      await catalogo.cambiarPrecio(a.id, 200000);
      await _hasta(t, () => b.estado().guardado == EstadoGuardado.pendiente);
      await _hasta(t, () => b.estado().guardado == EstadoGuardado.guardado);
      final nuevo = (await b.repo.opcion(id))!.datos.totalCentavos;
      expect(nuevo, isNot(viejo));
      expect(nuevo, b.estado().totalCentavos);
    },
  );

  testWidgets('un dato del trabajo nuevo aparece con su valor inicial', (
    t,
  ) async {
    final b = await _montar(t);
    expect(b.estado().datosTrabajo.containsKey('rejas_extra'), isFalse);
    await RepositorioCampos(b.db).crear(
      clave: 'rejas_extra',
      nombre: 'Rejas extra',
      tipo: TipoCampo.numero,
      defecto: 5.0,
    );
    await _hasta(t, () => b.estado().datosTrabajo.containsKey('rejas_extra'));
    expect(b.estado().datosTrabajo['rejas_extra'], 5.0);
    // Sin cambios del usuario, no se creó nada.
    expect(await b.proyectos(), isEmpty);
  });

  testWidgets(
    'un campo visible vacío cuenta aunque no sea requerido y tenga defecto',
    (t) async {
      final b = await _montar(
        t,
        args: (plantilla: 'inventada', proyecto: null, opcion: null),
        registro: RegistroPlantillas(const [_PlantillaInventada()]),
      );
      const a = (plantilla: 'inventada', proyecto: null, opcion: null);
      expect(b.estado(a).vacios, isEmpty);
      b.c(a).cambiarParametro('holgura', null);
      expect(b.estado(a).vacios, {'holgura'});
      expect(b.estado(a).presupuesto, isNull);
      // Un material opcional sin elegir no es un campo vacío.
      b.c(a).cambiarParametro('holgura', 20.0);
      b.c(a).cambiarParametro('adorno', null);
      expect(b.estado(a).vacios, isEmpty);
      await _vaciar(t, b, a);
    },
  );

  testWidgets('un pasador elegido como «Sin pasador» no es un campo vacío', (
    t,
  ) async {
    const a = (plantilla: 'porton_abatible', proyecto: null, opcion: null);
    final b = await _montar(t, args: a);
    expect(b.estado(a).totalCentavos, isNotNull);
    b.c(a).cambiarParametro('pasador', null);
    expect(b.estado(a).vacios, isEmpty);
    expect(b.estado(a).totalCentavos, isNotNull);
    await _vaciar(t, b, a);
  });

  testWidgets('una plantilla desconocida da error de carga, no se cae', (
    t,
  ) async {
    final db = await baseConDorados();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [baseProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      container.dispose();
      await t.pump(const Duration(milliseconds: 100));
      await db.close();
    });
    const args = (plantilla: 'no_existe', proyecto: null, opcion: null);
    container.listen(controladorEdicionProvider(args), (_, _) {});
    await _hasta(
      t,
      () => container.read(controladorEdicionProvider(args)).errorCarga != null,
    );
    expect(container.read(controladorEdicionProvider(args)).cargando, isFalse);
  });
}
