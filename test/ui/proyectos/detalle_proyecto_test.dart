import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';

import '../presupuesto/soporte_presupuesto.dart';
import '../soporte_ui.dart';
import 'ayudas_proyectos.dart';

const alto = Size(400, 2400);

Future<(EntornoApp, Banco, Proyecto)> _abrir(
  WidgetTester t,
  String titulo, {
  List<String> opciones = const ['Reja'],
  EstadoTrabajo estado = EstadoTrabajo.borrador,
  TipoRegistro tipo = TipoRegistro.trabajo,
  int? clienteId,
  double ancho = 1200,
  Future<void> Function(Banco b)? antes,
}) async {
  late Proyecto y;
  final (env, banco) = await abrirProyectos(
    t,
    tamano: alto,
    preparar: (b) async {
      await antes?.call(b);
      y = await b.trabajo(
        titulo,
        opciones: opciones,
        estado: estado,
        tipo: tipo,
        clienteId: clienteId,
        ancho: ancho,
      );
    },
  );
  if (tipo == TipoRegistro.modelo) await tocarTexto(t, 'Opciones');
  if (estado.esFinal && tipo == TipoRegistro.trabajo) {
    await tocarTexto(t, 'Anteriores');
  }
  await abrirDetalle(t, titulo);
  return (env, banco, y);
}

Future<EstadoTrabajo?> _estado(Banco b, int id) async =>
    (await b.repo.porId(id))!.estado;

void main() {
  group('estados', () {
    testWidgets('un trabajo recorre todo el camino hasta terminado', (t) async {
      final (_, b, y) = await _abrir(t, 'Reja larga');
      expect(find.text('Marcar como enviado'), findsOneWidget);
      expect(find.text('Aprobó el cliente'), findsNothing);

      await tocarTexto(t, 'Marcar como enviado');
      // Explica que los precios quedan fijos.
      expect(find.textContaining('Los precios quedan fijos'), findsOneWidget);
      await confirmarCon(t, 'Enviar');
      expect(await _estado(b, y.id), EstadoTrabajo.enviado);
      expect(find.text('Marcar como enviado'), findsNothing);
      expect(find.text('Aprobó el cliente'), findsOneWidget);
      expect(find.text('Rechazado'), findsWidgets);

      await tocarTexto(t, 'Aprobó el cliente');
      expect(await _estado(b, y.id), EstadoTrabajo.aprobado);
      expect(find.text('Empezar el trabajo'), findsOneWidget);

      await tocarTexto(t, 'Empezar el trabajo');
      expect(await _estado(b, y.id), EstadoTrabajo.enProceso);
      expect(find.text('Terminado'), findsWidgets);

      await tocar(t, find.widgetWithText(CupertinoButton, 'Terminado'));
      expect(find.text('¿Marcar como terminado?'), findsOneWidget);
      await cancelarDialogo(t);
      expect(await _estado(b, y.id), EstadoTrabajo.enProceso);
      await tocar(t, find.widgetWithText(CupertinoButton, 'Terminado'));
      await confirmarCon(t, 'Sí, terminado');
      expect(await _estado(b, y.id), EstadoTrabajo.terminado);
      expect(find.text('Empezar el trabajo'), findsNothing);
      expect(find.text('Marcar como enviado'), findsNothing);
      expect(t.takeException(), isNull);
    });

    testWidgets('otro llega hasta rechazado, con confirmación', (t) async {
      final (_, b, y) = await _abrir(t, 'Reja corta');
      await tocarTexto(t, 'Marcar como enviado');
      await confirmarCon(t, 'Enviar');
      await tocar(t, find.widgetWithText(CupertinoButton, 'Rechazado'));
      // Cancelar no cambia nada.
      await cancelarDialogo(t);
      expect(await _estado(b, y.id), EstadoTrabajo.enviado);
      await tocar(t, find.widgetWithText(CupertinoButton, 'Rechazado'));
      await confirmarCon(t, 'Sí, rechazado');
      expect(await _estado(b, y.id), EstadoTrabajo.rechazado);
      expect(find.text('Aprobó el cliente'), findsNothing);
    });

    testWidgets('al enviar queda congelado aunque cambie un precio', (t) async {
      final (_, b, _) = await _abrir(t, 'Reja fija', opciones: ['Enviada']);
      expect(find.text(totalRejaDorada), findsOneWidget);
      await tocarTexto(t, 'Marcar como enviado');
      await confirmarCon(t, 'Enviar');
      expect(find.text('Enviada, no cambia'), findsOneWidget);

      // Un borrador nuevo en la misma obra sí sigue al precio.
      await tocarTexto(t, 'Agregar otra opción');
      expect(find.text('Enviada, no cambia'), findsOneWidget);

      final g = (await b.catalogo.porClave('cuadrado-1-2'))!;
      await b.catalogo.cambiarPrecio(
        g.id,
        (g.articulo.precio * 100).round() * 2,
      );
      await asentar(t);
      await asentar(t);

      // La enviada conserva su total; la copia (borrador) cambió.
      final nuevo = find.descendant(
        of: tarjetaDe('Enviada (copia)'),
        matching: find.textContaining(r'$'),
      );
      expect(
        find.descendant(
          of: tarjetaDe('Enviada'),
          matching: find.text(totalRejaDorada),
        ),
        findsOneWidget,
      );
      expect(nuevo, findsOneWidget);
      expect(
        find.descendant(
          of: tarjetaDe('Enviada (copia)'),
          matching: find.text(totalRejaDorada),
        ),
        findsNothing,
      );
    });

    testWidgets('un borrador muestra el total de hoy', (t) async {
      final (_, b, _) = await _abrir(t, 'Reja viva');
      expect(find.text(totalRejaDorada), findsOneWidget);
      final g = (await b.catalogo.porClave('cuadrado-1-2'))!;
      await b.catalogo.cambiarPrecio(
        g.id,
        (g.articulo.precio * 100).round() * 2,
      );
      await asentar(t);
      await asentar(t);
      expect(find.text(totalRejaDorada), findsNothing);
      expect(find.text('Enviada, no cambia'), findsNothing);
    });

    testWidgets('aprobar con varias opciones pide elegir una', (t) async {
      final (_, b, y) = await _abrir(
        t,
        'Dos rejas',
        opciones: ['Chica', 'Grande'],
        estado: EstadoTrabajo.enviado,
      );
      await tocarTexto(t, 'Aprobó el cliente');
      expect(find.text('¿Cuál opción aprobó el cliente?'), findsOneWidget);
      await t.tap(find.widgetWithText(CupertinoActionSheetAction, 'Grande'));
      await asentar(t);
      final p = (await b.repo.porId(y.id))!;
      expect(p.estado, EstadoTrabajo.aprobado);
      final op = await b.repo.opciones(y.id);
      expect(p.opcionElegidaId, op.last.id);
    });

    testWidgets('si aprobar falla, la elegida queda como estaba', (t) async {
      late Proyecto y;
      final (_, b, _) =
          await _abrir(
            t,
            'Reja dudosa',
            opciones: ['Buena'],
            estado: EstadoTrabajo.enviado,
          ).then((r) {
            y = r.$3;
            return r;
          });
      // Una opción nueva con medidas malas: se puede elegir, no aprobar.
      await b.repo.agregarOpcion(y.id, datosReja(nombre: 'Mala', ancho: 100));
      await asentar(t);
      await tocarTexto(t, 'Aprobó el cliente');
      await t.tap(find.widgetWithText(CupertinoActionSheetAction, 'Mala'));
      await asentar(t);
      expect(
        find.text(
          'La opción tiene medidas con errores. Corrígelas antes de continuar.',
        ),
        findsOneWidget,
      );
      await entendido(t);
      final p = (await b.repo.porId(y.id))!;
      expect(p.estado, EstadoTrabajo.enviado);
      expect(p.opcionElegidaId, isNull);
    });

    testWidgets('un enviado con opciones nuevas se puede volver a enviar', (
      t,
    ) async {
      final (_, b, y) = await _abrir(
        t,
        'Reja reenviada',
        estado: EstadoTrabajo.enviado,
      );
      expect(find.text('Volver a enviar'), findsNothing);
      await tocarTexto(t, 'Agregar otra opción');
      expect(find.text('Volver a enviar'), findsOneWidget);
      await tocarTexto(t, 'Volver a enviar');
      await confirmarCon(t, 'Enviar');
      expect(find.text('Volver a enviar'), findsNothing);
      expect((await b.repo.opciones(y.id)).every((o) => o.congelada), isTrue);
    });

    testWidgets('sin opciones válidas, enviar explica qué pasa', (t) async {
      await _abrir(t, 'Reja mala', ancho: 100);
      await tocarTexto(t, 'Marcar como enviado');
      await confirmarCon(t, 'Enviar');
      expect(
        find.text(
          'Ninguna opción se puede calcular todavía. Corrige sus medidas.',
        ),
        findsOneWidget,
      );
      await entendido(t);
    });
  });

  group('opciones', () {
    testWidgets('elegir marca la opción', (t) async {
      final (_, b, y) = await _abrir(
        t,
        'Dos rejas',
        opciones: ['Chica', 'Grande'],
      );
      expect(find.text('Elegida'), findsNothing);
      await tocar(t, botonEn(tarjetaDe('Grande'), 'Elegir esta opción'));
      expect(find.text('Elegida'), findsOneWidget);
      final op = await b.repo.opciones(y.id);
      expect((await b.repo.porId(y.id))!.opcionElegidaId, op.last.id);
    });

    testWidgets('duplicar para modificar agrega una copia', (t) async {
      final (_, b, y) = await _abrir(t, 'Una reja');
      await tocarTexto(t, 'Duplicar para modificar');
      expect(find.text('Reja (copia)'), findsOneWidget);
      expect((await b.repo.opciones(y.id)).length, 2);
    });

    testWidgets('agregar otra opción usa los datos de la elegida', (t) async {
      final (_, b, y) = await _abrir(
        t,
        'Dos rejas',
        opciones: ['Chica', 'Grande'],
      );
      await tocar(t, botonEn(tarjetaDe('Grande'), 'Elegir esta opción'));
      await tocarTexto(t, 'Agregar otra opción');
      expect(find.text('Grande (copia)'), findsOneWidget);
      expect((await b.repo.opciones(y.id)).length, 3);
    });

    testWidgets('borrar pide confirmación y respeta las reglas', (t) async {
      final (_, b, y) = await _abrir(
        t,
        'Dos rejas',
        opciones: ['Chica', 'Grande'],
      );
      await tocar(t, botonEn(tarjetaDe('Chica'), 'Borrar opción'));
      expect(find.text('¿Borrar esta opción?'), findsOneWidget);
      await cancelarDialogo(t);
      expect((await b.repo.opciones(y.id)).length, 2);
      await tocar(t, botonEn(tarjetaDe('Chica'), 'Borrar opción'));
      await confirmarCon(t, 'Borrar');
      expect((await b.repo.opciones(y.id)).length, 1);
      expect(find.text('Chica'), findsNothing);

      // La última ya no ofrece borrar.
      expect(find.text('Borrar opción'), findsNothing);
      expect(find.text('Duplicar para modificar'), findsOneWidget);
    });

    testWidgets('una opción ya enviada solo se puede duplicar', (t) async {
      await _abrir(
        t,
        'Dos rejas',
        opciones: ['Chica', 'Grande'],
        estado: EstadoTrabajo.enviado,
      );
      expect(find.text('Enviada, no cambia'), findsNWidgets(2));
      expect(find.text('Borrar opción'), findsNothing);
      expect(find.text('Duplicar para modificar'), findsNWidgets(2));
    });

    testWidgets('en un trabajo cerrado no hay duplicar ni borrar', (t) async {
      await _abrir(t, 'Reja vieja', estado: EstadoTrabajo.terminado);
      expect(find.text('Borrar opción'), findsNothing);
      expect(find.text('Duplicar para modificar'), findsNothing);
      expect(find.text('Agregar otra opción'), findsNothing);
    });

    testWidgets('tocar una opción abre su formulario', (t) async {
      await _abrir(t, 'Una reja');
      await tocarTexto(t, 'Reja');
      expect(find.text('Medidas y materiales'), findsOneWidget);
    });
  });

  group('cliente', () {
    testWidgets('se crea uno nuevo desde el detalle', (t) async {
      final (_, b, y) = await _abrir(t, 'Sin dueño');
      expect(find.text('Todavía no tiene cliente.'), findsOneWidget);
      await tocarTexto(t, 'Elegir cliente');
      await tocarTexto(t, 'Cliente nuevo');
      await escribirEn(t, 'Nombre del cliente', 'Ana Ruiz');
      await escribirEn(t, 'Teléfono', '5559');
      await escribirEn(t, 'Dirección del cliente', 'Calle 5');
      await tocarTexto(t, 'Guardar cliente');
      expect(find.text('Ana Ruiz'), findsOneWidget);
      final c = (await b.clientes.listar()).single;
      expect(c.telefono, '5559');
      expect(c.direccion, 'Calle 5');
      expect((await b.repo.porId(y.id))!.clienteId, c.id);
    });

    testWidgets('un cliente nuevo sin nombre pide el nombre', (t) async {
      await _abrir(t, 'Sin dueño');
      await tocarTexto(t, 'Elegir cliente');
      await tocarTexto(t, 'Cliente nuevo');
      await tocarTexto(t, 'Guardar cliente');
      expect(find.text('Escribe el nombre del cliente.'), findsOneWidget);
    });

    testWidgets('se elige de la lista con buscador y se quita', (t) async {
      final (_, b, y) = await _abrir(
        t,
        'Sin dueño',
        antes: (b) async {
          await b.clientes.crear(nombre: 'José Pérez');
          await b.clientes.crear(nombre: 'Lucía Gómez');
        },
      );
      await tocarTexto(t, 'Elegir cliente');
      await t.enterText(find.byType(CupertinoTextField).last, 'jose');
      await asentar(t);
      expect(find.text('Lucía Gómez'), findsNothing);
      await tocarTexto(t, 'José Pérez');
      expect(find.text('José Pérez'), findsOneWidget);
      expect((await b.repo.porId(y.id))!.clienteId, isNotNull);

      await tocarTexto(t, 'Quitar cliente');
      expect(find.text('Todavía no tiene cliente.'), findsOneWidget);
      expect((await b.repo.porId(y.id))!.clienteId, isNull);
    });
  });

  group('datos', () {
    testWidgets('título, dirección y notas se guardan solos tras una pausa', (
      t,
    ) async {
      final (_, b, y) = await _abrir(t, 'Reja uno');
      expect(find.text('Guardar datos'), findsNothing);
      await escribirEn(t, 'Nombre del trabajo', 'Reja dos');
      await escribirEn(t, 'Dirección de la obra', 'Av. Juárez 10');
      await escribirEn(t, 'Notas', 'Tocar antes\nde las 9');
      await t.pump(const Duration(seconds: 1));
      await asentar(t);
      final p = (await b.repo.porId(y.id))!;
      expect(p.titulo, 'Reja dos');
      expect(p.direccionObra, 'Av. Juárez 10');
      expect(p.notas, 'Tocar antes\nde las 9');
    });

    testWidgets('lo escrito sobrevive a salir con Atrás sin esperar', (
      t,
    ) async {
      final (_, b, y) = await _abrir(t, 'Reja uno');
      await escribirEn(t, 'Dirección de la obra', 'Av. Juárez 10');
      // Sin dejar pasar la pausa del guardado.
      await t.tap(find.byKey(const Key('atras')));
      await t.pump(const Duration(milliseconds: 50));
      await asentar(t);
      expect(find.text('Datos del trabajo'), findsNothing);
      expect((await b.repo.porId(y.id))!.direccionObra, 'Av. Juárez 10');
    });

    testWidgets('un nombre vacío se avisa junto al campo y no se guarda', (
      t,
    ) async {
      final (_, b, y) = await _abrir(t, 'Reja uno');
      await escribirEn(t, 'Dirección de la obra', 'Calle 3');
      await escribirEn(t, 'Nombre del trabajo', '');
      expect(find.text('Escribe el nombre del trabajo.'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      await asentar(t);
      final p = (await b.repo.porId(y.id))!;
      expect(p.titulo, 'Reja uno');
      // Lo demás sí se guardó.
      expect(p.direccionObra, 'Calle 3');
    });
  });

  group('orden', () {
    testWidgets('estado y primera opción con su total se ven sin desplazar', (
      t,
    ) async {
      final _ = await abrirProyectos(
        t,
        tamano: const Size(393, 852),
        preparar: (b) => b.trabajo(
          'Reja del frente',
          opciones: ['Chica', 'Grande'],
          estado: EstadoTrabajo.enviado,
        ),
      );
      await abrirDetalle(t, 'Reja del frente');
      expect(find.text('Ahora está:'), findsOneWidget);
      final total = find.text(totalRejaDorada).first;
      expect(total, findsOneWidget);
      final alturaPantalla = t.view.physicalSize.height;
      expect(t.getBottomLeft(total).dy, lessThan(alturaPantalla));
      // Los datos quedan al final: aún no se ven.
      final datos = find.text('Datos del trabajo');
      expect(
        datos.evaluate().isEmpty || t.getTopLeft(datos).dy >= alturaPantalla,
        isTrue,
      );
    });
  });

  group('usar como base y modelo', () {
    testWidgets('un modelo se usa como base de un trabajo nuevo', (t) async {
      final (_, b, y) = await _abrir(
        t,
        'Modelo de reja',
        tipo: TipoRegistro.modelo,
      );
      expect(find.text('Guardar como modelo'), findsNothing);
      await tocarTexto(t, 'Usar como base');
      await t.tap(find.text('Un trabajo nuevo'));
      await asentar(t);
      final todos = await b.repo.observarLista().first;
      final nuevo = todos.firstWhere((r) => r.proyecto.id != y.id).proyecto;
      expect(nuevo.tipo, TipoRegistro.trabajo);
      expect(nuevo.estado, EstadoTrabajo.borrador);
      // Quedó abierto el proyecto nuevo.
      expect(find.text('Folio ${nuevo.folio}'), findsOneWidget);
    });

    testWidgets('un anterior se usa como base de un modelo', (t) async {
      final (_, b, y) = await _abrir(
        t,
        'Reja vieja',
        estado: EstadoTrabajo.terminado,
      );
      expect(find.text('Agregar otra opción'), findsNothing);
      await tocarTexto(t, 'Usar como base');
      await t.tap(find.text('Un modelo nuevo'));
      await asentar(t);
      final todos = await b.repo.observarLista().first;
      final nuevo = todos.firstWhere((r) => r.proyecto.id != y.id).proyecto;
      expect(nuevo.tipo, TipoRegistro.modelo);
      expect(nuevo.estado, isNull);
    });

    testWidgets('si usar como base falla, lo explica y no crea nada', (
      t,
    ) async {
      final (_, b, y) = await _abrir(
        t,
        'Modelo de reja',
        tipo: TipoRegistro.modelo,
      );
      await tocarTexto(t, 'Usar como base');
      // El proyecto desaparece mientras se decide.
      await b.repo.borrar(y.id);
      await asentar(t);
      await t.tap(find.text('Un trabajo nuevo'));
      await asentar(t);
      expect(
        find.text('Eso ya no existe. Regresa e inténtalo de nuevo.'),
        findsOneWidget,
      );
      await entendido(t);
      expect(await b.repo.observarLista().first, isEmpty);
    });

    testWidgets('guardar como modelo crea un modelo', (t) async {
      final (_, b, _) = await _abrir(t, 'Reja buena');
      await tocarTexto(t, 'Guardar como modelo');
      expect(find.text('Modelo guardado en Opciones'), findsOneWidget);
      await entendido(t);
      final todos = await b.repo.observarLista().first;
      expect(
        todos.where((r) => r.proyecto.tipo == TipoRegistro.modelo).length,
        1,
      );
    });
  });

  group('borrar proyecto', () {
    testWidgets('pide confirmación y borra las fotos del disco', (t) async {
      final (env, b, y) = await _abrir(t, 'Reja que se va');
      final archivo = File('${env.carpetas.fotos.path}/lugar.jpg');
      archivo.createSync(recursive: true);
      await b.repo.agregarFoto(y.id, tipo: TipoFoto.lugar, ruta: 'lugar.jpg');

      await tocarTexto(t, 'Borrar proyecto');
      expect(find.text('¿Borrar este proyecto?'), findsOneWidget);
      await cancelarDialogo(t);
      expect(await b.repo.porId(y.id), isNotNull);
      expect(archivo.existsSync(), isTrue);

      await tocarTexto(t, 'Borrar proyecto');
      await confirmarCon(t, 'Borrar');
      expect(await b.repo.porId(y.id), isNull);
      expect(archivo.existsSync(), isFalse);
      // Regresó a la lista, ahora vacía.
      expect(find.text('No tienes trabajos pendientes'), findsOneWidget);
    });
  });
}

Future<void> cancelarDialogo(WidgetTester t) async {
  await t.tap(
    find.descendant(
      of: find.byType(CupertinoAlertDialog),
      matching: find.text('Cancelar'),
    ),
  );
  await asentar(t);
}
