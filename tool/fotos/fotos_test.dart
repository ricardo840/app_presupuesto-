/// Fotografía las pantallas sin teléfono, para revisarlas a simple vista.
///
///     flutter test tool/fotos/fotos_test.dart
///
/// Deja un PNG por pantalla en `build/fotos/`. No compara nada: no es parte de
/// la verificación.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:linforge/app/app.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/ui/presupuesto/logica_resultado.dart';
import 'package:linforge/ui/presupuesto/vista_cortes.dart';
import 'package:linforge/visual/cortes/dibujo_cortes.dart';

import 'package:linforge/ui/navegacion/andamio_pestanas.dart';

import 'package:linforge/datos/estados.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/visual/plano/pintor_plano.dart';
import 'package:linforge/visual/plano/plano.dart';
import 'package:linforge/ui/presupuesto/rutas_presupuesto.dart';
import 'package:linforge/ui/proyectos/rutas_proyectos.dart';

import '../../test/soporte/fixtures.dart';
import '../../test/ui/proyectos/ayudas_proyectos.dart';
import '../../test/ui/soporte_ui.dart';

const Size _telefono = Size(393, 852);
const String _destino = 'build/fotos';

/// Pantallas internas que se fotografían, además de las cinco pestañas.
const List<String> _internas = [
  '/ajustes/taller',
  '/ajustes/condiciones',
  '/ajustes/medidas',
  '/cobro/tarifas',
  '/cobro/tarifas/nueva',
  '/cobro/datos',
  '/cobro/datos/nuevo',
  '/cobro/formas/despiece',
  '/cobro/formas/despiece/renglon/4',
  '/cobro/formas/nueva',
  '/cobro/comparar',
  '/presupuesto/nuevo',
  '/presupuesto/nuevo/reja_ventana',
  '/presupuesto/nuevo/porton_abatible',
];

/// En las pruebas la letra es de cuadritos; aquí se carga una de verdad.
Future<void> _cargarLetras() async {
  final flutter = Directory(Platform.resolvedExecutable).path
      .replaceAll(r'\', '/')
      .split('/bin/cache/')
      .first;
  Future<ByteData> leer(String ruta) async =>
      ByteData.sublistView(File(ruta).readAsBytesSync());
  final material = '$flutter/bin/cache/artifacts/material_fonts';
  for (final familia in ['FlutterTest', 'Ahem', 'CupertinoSystemText']) {
    final letra = FontLoader(familia);
    for (final peso in ['regular', 'medium', 'bold']) {
      letra.addFont(leer('$material/roboto-$peso.ttf'));
    }
    await letra.load();
  }
  final paquetes = File('.dart_tool/package_config.json').readAsStringSync();
  final iconos = RegExp(r'"rootUri": "file:///([^"]*cupertino_icons[^"]*)"')
      .firstMatch(paquetes)!
      .group(1)!;
  await (FontLoader(
    'packages/cupertino_icons/CupertinoIcons',
  )..addFont(leer('$iconos/assets/CupertinoIcons.ttf'))).load();
}

Future<void> _foto(WidgetTester tester, String nombre) async {
  final capa = tester.renderObject<RenderObject>(find.byType(LinForgeApp));
  RenderObject? nodo = capa;
  while (nodo != null && !nodo.isRepaintBoundary) {
    nodo = nodo.parent;
  }
  await tester.runAsync(() async {
    final capaPintada = nodo!.debugLayer! as OffsetLayer;
    final imagen = await capaPintada.toImage(
      Offset.zero & _telefono,
      pixelRatio: 2,
    );
    final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
    File('$_destino/$nombre.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(_cargarLetras);

  testWidgets('plano de la reja y del portón dorados', (tester) async {
    final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
    for (final (nombre, armado) in [
      ('reja_1200x1000', false),
      ('porton_3000x2200', false),
      ('porton_3000x2200', true),
    ]) {
      final modelo = ModeloPiezas.fromJson(
        (cargarDorado(nombre)['esperado']! as Map<String, Object?>)['modelo']!
            as Map<String, Object?>,
      );
      final plano = construirPlano(
        modelo,
        OpcionesPlano(
          catalogo: catalogo,
          escribirMedida: (mm) => medida(mm, unidad: UnidadMedida.pulgadas),
          armado: armado,
        ),
      );
      final clave = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: clave,
              child: Container(
                color: const Color(0xFFFFFFFF),
                width: 393,
                height: 420,
                child: CustomPaint(
                  painter: PintorPlano(
                    plano: plano,
                    estilo: const EstiloPlano(
                      familiaLetra: 'CupertinoSystemText',
                      perfil: Color(0xFF475467),
                      lamina: Color(0xFFB9C2CF),
                      contorno: Color(0xFF1B2430),
                      cota: Color(0xFFB5430A),
                      texto: Color(0xFF1B2430),
                      fondo: Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final borde =
            clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagen = await borde.toImage(pixelRatio: 2);
        final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
        File('$_destino/plano_${armado ? 'armado_' : ''}$nombre.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });

  testWidgets('dibujo de los cortes de la reja y del portón dorados', (
    tester,
  ) async {
    final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
    for (final nombre in ['reja_1200x1000', 'porton_3000x2200']) {
      final modelo = ModeloPiezas.fromJson(
        (cargarDorado(nombre)['esperado']! as Map<String, Object?>)['modelo']!
            as Map<String, Object?>,
      );
      final m = medir(modelo, catalogo);
      String pulgadas(double mm) => medida(mm, unidad: UnidadMedida.pulgadas);
      final clave = GlobalKey();
      await tester.binding.setSurfaceSize(const Size(393, 1800));
      await tester.pumpWidget(
        CupertinoApp(
          debugShowCheckedModeBanner: false,
          home: Center(
            child: RepaintBoundary(
              key: clave,
              child: Container(
                color: const Color(0xFFFFFFFF),
                width: 393,
                padding: const EdgeInsets.all(12),
                child: VistaCortes(
                  perfiles: armarCortes(m, catalogo, UnidadMedida.pulgadas),
                  tramos: dibujarTramos(modelo, m, catalogo),
                  esquinas: esquinasInglete(modelo, catalogo),
                  escribirMedida: pulgadas,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final borde =
            clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final imagen = await borde.toImage(pixelRatio: 2);
        final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
        File('$_destino/cortes_$nombre.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    await tester.binding.setSurfaceSize(null);
  });

  for (final (tema, brillo) in [
    ('claro', Brightness.light),
    ('oscuro', Brightness.dark),
  ]) {
    testWidgets('pestañas en $tema', (tester) async {
      await montarApp(tester, tamano: _telefono, brillo: brillo);
      for (final pestana in [
        'Inicio',
        'Proyectos',
        'Catálogo',
        'Cobro',
        'Ajustes',
      ]) {
        await tocarPestana(tester, pestana);
        await tester.pump(const Duration(milliseconds: 300));
        await _foto(tester, '${pestana.toLowerCase()}_$tema');
      }
      // Pantallas internas: cada sección agrega las suyas aquí.
      final router = GoRouter.of(tester.element(find.byType(AndamioPestanas)));
      for (final ruta in _internas) {
        unawaited(router.push<void>(ruta));
        await asentar(tester);
        await _foto(tester, '${ruta.substring(1).replaceAll('/', '_')}_$tema');
        router.pop();
        await tester.pump(const Duration(milliseconds: 600));
      }
    });

    testWidgets('proyectos con trabajos en $tema', (tester) async {
      final ids = <int>[];
      final (_, banco) = await abrirProyectos(
        tester,
        tamano: _telefono,
        brillo: brillo,
        preparar: (b) async {
          final c = await b.clientes.crear(nombre: 'Señora Pérez');
          ids.add(
            (await b.trabajo(
              'Reja de la cocina',
              opciones: ['Con travesaño', 'Sin travesaño'],
              clienteId: c.id,
            )).id,
          );
          ids.add(
            (await b.trabajo(
              'Portón de la cochera',
              estado: EstadoTrabajo.enviado,
              clienteId: c.id,
              ancho: 1500,
            )).id,
          );
          await b.trabajo('Reja del baño', estado: EstadoTrabajo.terminado);
        },
      );
      await _foto(tester, 'proyectos_con_datos_$tema');
      final router = GoRouter.of(tester.element(find.byType(AndamioPestanas)));
      for (final (i, id) in ids.indexed) {
        unawaited(router.push<void>(RutasProyectos.detalle(id)));
        await asentar(tester);
        await _foto(tester, 'proyecto_${i + 1}_$tema');
        router.pop();
        await asentar(tester);
      }
      final opcion = (await banco.repo.opciones(ids.first)).first.id;
      // El formulario de la reja ya guardada, con su plano arriba.
      unawaited(router.push<void>(RutasPresupuesto.opcion(ids.first, opcion)));
      await asentar(tester);
      await _foto(tester, 'formulario_reja_$tema');
      router.pop();
      await asentar(tester);
      // El resultado de la primera opción, con sus pestañas.
      unawaited(
        router.push<void>(RutasPresupuesto.resultado(ids.first, opcion)),
      );
      await asentar(tester);
      await _foto(tester, 'resultado_$tema');
      for (final pestana in ['Plano', 'Armado', 'Materiales', 'Cortes']) {
        await tocar(tester, find.text(pestana));
        await asentar(tester);
        await _foto(tester, 'resultado_${pestana.toLowerCase()}_$tema');
      }
      router.pop();
      await asentar(tester);
      // El modo cliente de la reja, con sus dos opciones.
      unawaited(router.push<void>(RutasPresupuesto.cliente(ids.first)));
      await asentar(tester);
      await _foto(tester, 'cliente_$tema');
      await tocar(tester, find.text('Salir'));
      await asentar(tester);
      await _foto(tester, 'cliente_aviso_$tema');
    });
  }
}
