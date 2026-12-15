import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/estados.dart';

import '../presupuesto/soporte_presupuesto.dart';
import '../soporte_ui.dart';
import 'ayudas_proyectos.dart';

Future<void> _preparar(Banco b) async {
  final jose = await b.clientes.crear(nombre: 'José Pérez', telefono: '5551');
  await b.trabajo('Reja de la cocina', clienteId: jose.id);
  await b.trabajo(
    'Portón dos opciones',
    opciones: ['Con lámina', 'Con barrotes'],
    estado: EstadoTrabajo.enviado,
  );
  await b.trabajo('Reja vieja', estado: EstadoTrabajo.terminado);
  await b.trabajo('Reja que no', estado: EstadoTrabajo.rechazado);
  await b.trabajo('Modelo de reja', tipo: TipoRegistro.modelo);
}

const alto = Size(400, 2400);

void main() {
  testWidgets('cada vista muestra lo que le toca', (t) async {
    await abrirProyectos(t, preparar: _preparar, tamano: alto);
    // Pendientes
    expect(find.text('Reja de la cocina'), findsOneWidget);
    expect(find.text('Portón dos opciones'), findsOneWidget);
    expect(find.text('Reja vieja'), findsNothing);
    expect(find.text('Modelo de reja'), findsNothing);

    await tocarTexto(t, 'Opciones');
    expect(find.text('Modelo de reja'), findsOneWidget);
    expect(find.text('Portón dos opciones'), findsOneWidget);
    expect(find.text('Reja de la cocina'), findsNothing);

    await tocarTexto(t, 'Anteriores');
    expect(find.text('Reja vieja'), findsOneWidget);
    expect(find.text('Reja que no'), findsOneWidget);
    expect(find.text('Reja de la cocina'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('la fila trae cliente, folio, total, estado y antigüedad', (
    t,
  ) async {
    final dos = ahoraDePrueba.subtract(const Duration(days: 2));
    await abrirProyectos(
      t,
      preparar: (b) async {
        final jose = await b.clientes.crear(nombre: 'José Pérez');
        await Banco(
          b.db,
          ahora: dos,
        ).trabajo('Reja antigua', clienteId: jose.id);
      },
    );
    expect(find.text('Reja antigua'), findsOneWidget);
    expect(find.text('José Pérez'), findsOneWidget);
    expect(find.textContaining('2026-0001'), findsOneWidget);
    expect(find.text(totalRejaDorada), findsOneWidget);
    expect(find.text('Borrador'), findsOneWidget);
    expect(find.text('Movido hace 2 días'), findsOneWidget);
  });

  testWidgets('un trabajo sin cliente ni total lo dice', (t) async {
    await abrirProyectos(
      t,
      preparar: (b) => b.trabajo('Reja torcida', ancho: 100),
    );
    expect(find.text('Sin cliente'), findsOneWidget);
    expect(find.text('Sin total'), findsOneWidget);
  });

  testWidgets('cada vista vacía tiene su mensaje y su acción', (t) async {
    await abrirProyectos(t);
    expect(find.text('No tienes trabajos pendientes'), findsOneWidget);
    await tocarTexto(t, 'Opciones');
    expect(find.text('Aún no tienes opciones guardadas'), findsOneWidget);
    await tocarTexto(t, 'Anteriores');
    expect(find.text('Aún no hay trabajos anteriores'), findsOneWidget);
    // La acción lleva a cotizar.
    final accion = find.widgetWithText(CupertinoButton, 'Nuevo presupuesto');
    await tocar(t, accion);
    expect(find.text('¿Qué vas a cotizar?'), findsOneWidget);
  });

  testWidgets('busca sin acentos por título, cliente y folio', (t) async {
    await abrirProyectos(t, preparar: _preparar, tamano: alto);
    final campo = find.byType(CupertinoTextField).first;
    await t.enterText(campo, 'jose perez');
    await asentar(t);
    expect(find.text('Reja de la cocina'), findsOneWidget);
    expect(find.text('Portón dos opciones'), findsNothing);

    await t.enterText(campo, 'PORTON');
    await asentar(t);
    expect(find.text('Portón dos opciones'), findsOneWidget);
    expect(find.text('Reja de la cocina'), findsNothing);

    await t.enterText(campo, '2026-0002');
    await asentar(t);
    expect(find.text('Portón dos opciones'), findsOneWidget);

    await t.enterText(campo, 'zzz');
    await asentar(t);
    expect(find.text('Nada coincide con tu búsqueda'), findsOneWidget);
    await tocarTexto(t, 'Borrar búsqueda');
    expect(find.text('Reja de la cocina'), findsOneWidget);
  });

  testWidgets('tocar una fila abre el detalle', (t) async {
    await abrirProyectos(t, preparar: _preparar, tamano: alto);
    await abrirDetalle(t, 'Reja de la cocina');
    expect(find.text('Datos del trabajo'), findsOneWidget);
    expect(find.text('Folio 2026-0001'), findsOneWidget);
  });
}
