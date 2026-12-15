/// Ayudas de las pruebas de Proyectos: trabajos reales en la base de pruebas
/// y la app abierta en la pestaña Proyectos.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/presupuestos.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/clientes.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/componentes/componentes.dart';

import '../presupuesto/soporte_presupuesto.dart';
import '../soporte_ui.dart';

DatosOpcion datosReja({String nombre = 'Reja', double ancho = 1200}) =>
    DatosOpcion(
      nombre: nombre,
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

/// Todo lo que las pruebas necesitan para crear datos.
class Banco {
  Banco(this.db, {DateTime? ahora})
    : repo = RepositorioProyectos(db, ahora: () => ahora ?? ahoraDePrueba),
      servicio = ServicioPresupuestos(db, ahora: () => ahoraDePrueba),
      clientes = RepositorioClientes(db),
      catalogo = RepositorioCatalogo(db, ahora: () => ahoraDePrueba);

  final BaseDatos db;
  final RepositorioProyectos repo;
  final ServicioPresupuestos servicio;
  final RepositorioClientes clientes;
  final RepositorioCatalogo catalogo;

  /// La opción con su total de hoy, como la guardaría el formulario.
  Future<DatosOpcion> conTotal(DatosOpcion d) async {
    final p = await servicio.calcular(d);
    final t = p.resultado.hayErrores ? null : p.resultado.evaluacion?.total;
    return t == null ? d : d.copyWith(totalCentavos: t);
  }

  /// Un proyecto con una opción por cada nombre; llega a [estado].
  Future<Proyecto> trabajo(
    String titulo, {
    List<String> opciones = const ['Reja'],
    EstadoTrabajo estado = EstadoTrabajo.borrador,
    TipoRegistro tipo = TipoRegistro.trabajo,
    int? clienteId,
    double ancho = 1200,
  }) async {
    final y = await repo.crear(
      titulo: titulo,
      tipo: tipo,
      clienteId: clienteId,
      opcion: await conTotal(datosReja(nombre: opciones.first, ancho: ancho)),
    );
    for (final n in opciones.skip(1)) {
      await repo.agregarOpcion(y.id, await conTotal(datosReja(nombre: n)));
    }
    const camino = [
      EstadoTrabajo.enviado,
      EstadoTrabajo.aprobado,
      EstadoTrabajo.enProceso,
      EstadoTrabajo.terminado,
    ];
    if (estado == EstadoTrabajo.rechazado) {
      await repo.cambiarEstado(y.id, EstadoTrabajo.enviado);
      await repo.cambiarEstado(y.id, EstadoTrabajo.rechazado);
    } else if (estado != EstadoTrabajo.borrador) {
      for (final e in camino) {
        if (e == EstadoTrabajo.aprobado) {
          final os = await repo.opciones(y.id);
          await repo.elegirOpcion(y.id, os.first.id);
        }
        await repo.cambiarEstado(y.id, e);
        if (e == estado) break;
      }
    }
    return (await repo.porId(y.id))!;
  }
}

/// Base con dorados y la app abierta en la pestaña Proyectos. [preparar]
/// crea los datos antes de abrir.
Future<(EntornoApp, Banco)> abrirProyectos(
  WidgetTester tester, {
  Future<void> Function(Banco b)? preparar,
  Size tamano = const Size(360, 640),
  double escalaLetra = 1.0,
  Brightness brillo = Brightness.light,
}) async {
  final db = await baseConDorados();
  final banco = Banco(db);
  await preparar?.call(banco);
  final env = await montarApp(
    tester,
    base: db,
    tamano: tamano,
    escalaLetra: escalaLetra,
    brillo: brillo,
  );
  await tocarPestana(tester, 'Proyectos');
  await asentar(tester);
  return (env, banco);
}

Future<void> asentar(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tocar(WidgetTester tester, Finder f) async {
  // Las listas son perezosas: con letra grande lo de abajo aún no existe.
  if (f.evaluate().isEmpty) {
    await tester.dragUntilVisible(
      f,
      find.byType(Scrollable).first,
      const Offset(0, -100),
    );
  }
  await tester.ensureVisible(f.first);
  await tester.pump();
  await tester.tap(f.first);
  await asentar(tester);
}

Future<void> tocarTexto(WidgetTester tester, String texto) =>
    tocar(tester, find.text(texto));

/// Abre un proyecto desde la lista por su título.
Future<void> abrirDetalle(WidgetTester tester, String titulo) =>
    tocarTexto(tester, titulo);

/// Campo de texto bajo la [etiqueta].
Finder campoDe(String etiqueta) => find.descendant(
  of: find
      .ancestor(of: find.text(etiqueta), matching: find.byType(Column))
      .first,
  matching: find.byType(CupertinoTextField),
);

Future<void> escribirEn(
  WidgetTester tester,
  String etiqueta,
  String texto,
) async {
  await tester.ensureVisible(campoDe(etiqueta));
  await tester.pump();
  await tester.enterText(campoDe(etiqueta), texto);
  await tester.pump();
}

/// La tarjeta de una opción, por su nombre.
Finder tarjetaDe(String nombre) =>
    find.ancestor(of: find.text(nombre), matching: find.byType(Tarjeta)).first;

Finder botonEn(Finder tarjeta, String texto) =>
    find.descendant(of: tarjeta, matching: find.text(texto));

/// Confirma un diálogo con el texto de su acción.
Future<void> confirmarCon(WidgetTester tester, String accion) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CupertinoAlertDialog),
      matching: find.text(accion),
    ),
  );
  await asentar(tester);
}

Future<void> entendido(WidgetTester tester) async {
  await tester.tap(find.text('Entendido'));
  await asentar(tester);
}
