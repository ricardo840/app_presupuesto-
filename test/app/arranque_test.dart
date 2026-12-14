import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/respaldo/servicio_respaldo.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/ui/navegacion/andamio_pestanas.dart';

import '../ui/soporte_ui.dart';

/// Respaldo real que cuenta cuántas veces se llamó a `recuperar()`.
class _RespaldoContador extends ServicioRespaldo {
  _RespaldoContador(BaseDatos base, Carpetas c)
    : super(
        base: base,
        carpetaFotos: c.fotos,
        carpetaRespaldos: c.respaldos,
        versionApp: '1.0.0',
      );

  int llamadas = 0;

  @override
  Future<bool> recuperar() {
    llamadas++;
    return super.recuperar();
  }
}

void main() {
  testWidgets('mientras arranca muestra la carga y no las pestañas', (
    tester,
  ) async {
    final nunca = Completer<String>();
    await montarApp(
      tester,
      lector: (_) => nunca.future,
      esperarArranque: false,
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(VistaCargando), findsOneWidget);
    expect(find.byType(AndamioPestanas), findsNothing);
  });

  testWidgets('si falla muestra el mensaje, el código chico y Reintentar', (
    tester,
  ) async {
    final recursos = leerSemillasDelDisco();
    var fallos = 1;
    late _RespaldoContador respaldo;
    await montarApp(
      tester,
      lector: (ruta) async {
        if (fallos > 0) {
          fallos--;
          throw StateError('sin disco');
        }
        return recursos[ruta]!;
      },
      crearRespaldo: (base, carpetas) =>
          respaldo = _RespaldoContador(base, carpetas),
      esperarArranque: false,
    );
    await esperarHasta(tester, find.text('Reintentar'));

    expect(find.byType(VistaError), findsOneWidget);
    expect(find.textContaining('No se pudo abrir la app'), findsOneWidget);
    expect(find.textContaining('No se pudieron cargar'), findsOneWidget);
    expect(find.text('semilla_invalida'), findsOneWidget);
    expect(find.byType(AndamioPestanas), findsNothing);
    expect(respaldo.llamadas, 1);

    await tester.tap(find.text('Reintentar'));
    await esperarHasta(tester, find.byType(AndamioPestanas));

    expect(respaldo.llamadas, 2);
    expect(find.text('Reintentar'), findsNothing);
    expect(find.text('59 materiales'), findsNothing); // aún en Inicio
  });

  testWidgets('al arrancar bien se llamó a recuperar() una vez', (
    tester,
  ) async {
    late _RespaldoContador respaldo;
    await montarApp(
      tester,
      crearRespaldo: (base, carpetas) =>
          respaldo = _RespaldoContador(base, carpetas),
    );
    expect(respaldo.llamadas, 1);
  });
}
