import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/ui/componentes/componentes.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/ui/textos.dart';

import '../soporte_ui.dart';

Future<void> _escribir(WidgetTester tester, String texto) async {
  await tester.enterText(find.byType(CupertinoTextField), texto);
  await tester.pump();
}

String _textoDelCampo(WidgetTester tester) => tester
    .widget<CupertinoTextField>(find.byType(CupertinoTextField))
    .controller!
    .text;

void main() {
  group('CampoEntero', () {
    Future<List<int>> montar(WidgetTester t, {int? valor = 4}) async {
      final cambios = <int>[];
      await montarComponente(
        t,
        CampoEntero(
          etiqueta: 'Uniones',
          valor: valor,
          inicial: 0,
          minimo: 0,
          maximo: 500,
          alCambiar: cambios.add,
        ),
      );
      return cambios;
    }

    testWidgets('los botones suben y bajan de uno en uno', (t) async {
      final cambios = await montar(t);
      await t.tap(find.bySemanticsLabel('Agregar uno: Uniones'));
      await t.tap(find.bySemanticsLabel('Quitar uno: Uniones'));
      expect(cambios, [5, 3]);
    });

    testWidgets('tocar el número deja escribirlo', (t) async {
      final cambios = await montar(t);
      await t.tap(find.text('4'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(CupertinoTextField), '92');
      await t.pump();
      await t.tap(find.text(Textos.listo));
      await t.pumpAndSettle();
      expect(cambios, [92]);
    });

    testWidgets('fuera del rango no se acepta y lo dice', (t) async {
      final cambios = await montar(t);
      await t.tap(find.text('4'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(CupertinoTextField), '900');
      await t.pump();
      expect(find.text(Textos.enteroEntre(0, 500)), findsOneWidget);
      await t.tap(find.text(Textos.listo));
      await t.pumpAndSettle();
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      await t.tap(find.text(Textos.cancelar));
      await t.pumpAndSettle();
      expect(cambios, isEmpty);
    });
  });

  group('CampoMedida', () {
    testWidgets('muestra la unidad, la ayuda y el valor inicial', (t) async {
      await montarComponente(
        t,
        CampoMedida(
          etiqueta: 'Ancho',
          ayuda: 'Del claro libre',
          mm: 1200,
          alCambiar: (_) {},
        ),
      );
      expect(find.text('Ancho'), findsOneWidget);
      expect(find.text('Del claro libre'), findsOneWidget);
      expect(find.text('m'), findsOneWidget);
      expect(_textoDelCampo(t), '1.20');
    });

    testWidgets('valor bueno: entrega milímetros', (t) async {
      double? ultimo = -1;
      await montarComponente(
        t,
        CampoMedida(etiqueta: 'Ancho', mm: null, alCambiar: (v) => ultimo = v),
      );
      await _escribir(t, '1,5');
      expect(ultimo, 1500);
      expect(find.text(Textos.medidaInvalida), findsNothing);
    });

    testWidgets('valor malo: null, mensaje y conserva lo escrito', (t) async {
      double? ultimo = -1;
      await montarComponente(
        t,
        CampoMedida(etiqueta: 'Ancho', mm: null, alCambiar: (v) => ultimo = v),
      );
      await _escribir(t, '1.2x');
      expect(ultimo, isNull);
      expect(find.text(Textos.medidaInvalida), findsOneWidget);
      expect(_textoDelCampo(t), '1.2x');
    });

    testWidgets('vacío: null y sin mensaje de error', (t) async {
      double? ultimo = -1;
      await montarComponente(
        t,
        CampoMedida(etiqueta: 'Ancho', mm: 1200, alCambiar: (v) => ultimo = v),
      );
      await _escribir(t, '');
      expect(ultimo, isNull);
      expect(find.text(Textos.medidaInvalida), findsNothing);
    });

    testWidgets('respeta la unidad elegida', (t) async {
      double? ultimo;
      await montarComponente(
        t,
        CampoMedida(
          etiqueta: 'Largo',
          mm: null,
          unidad: UnidadMedida.centimetros,
          alCambiar: (v) => ultimo = v,
        ),
      );
      expect(find.text('cm'), findsOneWidget);
      await _escribir(t, '120');
      expect(ultimo, 1200);
    });

    testWidgets('en pulgadas: fracciones, al mm y teclado con diagonal', (
      t,
    ) async {
      double? ultimo;
      await montarComponente(
        t,
        CampoMedida(
          etiqueta: 'Ancho',
          mm: 1219.2,
          unidad: UnidadMedida.pulgadas,
          alCambiar: (v) => ultimo = v,
        ),
      );
      expect(find.text('"'), findsOneWidget);
      expect(_textoDelCampo(t), '48');
      final campo = t.widget<CupertinoTextField>(
        find.byType(CupertinoTextField),
      );
      expect(campo.keyboardType, TextInputType.datetime);
      await _escribir(t, '47 1/2');
      expect(ultimo, 1207);
      await _escribir(t, '47-1/2');
      expect(ultimo, 1207);
      await _escribir(t, '47 1/');
      expect(ultimo, isNull);
      expect(find.text(Textos.pulgadasInvalidas), findsOneWidget);
    });

    testWidgets('un error de afuera se muestra debajo', (t) async {
      await montarComponente(
        t,
        CampoMedida(
          etiqueta: 'Ancho',
          mm: 5000,
          error: 'Máximo 4 m',
          alCambiar: (_) {},
        ),
      );
      expect(find.text('Máximo 4 m'), findsOneWidget);
    });
  });

  group('CampoDinero', () {
    testWidgets('bueno, malo y vacío', (t) async {
      int? ultimo = -1;
      await montarComponente(
        t,
        CampoDinero(
          etiqueta: 'Precio',
          centavos: null,
          alCambiar: (v) => ultimo = v,
        ),
      );
      await _escribir(t, '1,250.5');
      expect(ultimo, 125050);
      expect(find.text(Textos.dineroInvalido), findsNothing);

      await _escribir(t, '12 pesos');
      expect(ultimo, isNull);
      expect(find.text(Textos.dineroInvalido), findsOneWidget);
      expect(_textoDelCampo(t), '12 pesos');

      await _escribir(t, '1.999');
      expect(ultimo, isNull);
      expect(find.text(Textos.dineroInvalido), findsOneWidget);

      await _escribir(t, '');
      expect(ultimo, isNull);
      expect(find.text(Textos.dineroInvalido), findsNothing);
    });

    testWidgets('muestra el valor inicial con formato', (t) async {
      await montarComponente(
        t,
        CampoDinero(etiqueta: 'Precio', centavos: 1234500, alCambiar: (_) {}),
      );
      expect(_textoDelCampo(t), '12,345.00');
    });
  });

  group('CampoNumero y CampoTexto', () {
    testWidgets('CampoNumero: bueno, malo y vacío', (t) async {
      double? ultimo = -1;
      await montarComponente(
        t,
        CampoNumero(
          etiqueta: 'Desperdicio',
          unidad: '%',
          valor: null,
          alCambiar: (v) => ultimo = v,
        ),
      );
      expect(find.text('%'), findsOneWidget);
      await _escribir(t, '2,5');
      expect(ultimo, 2.5);
      await _escribir(t, 'dos');
      expect(ultimo, isNull);
      expect(find.text(Textos.numeroInvalido), findsOneWidget);
      await _escribir(t, '');
      expect(ultimo, isNull);
      expect(find.text(Textos.numeroInvalido), findsNothing);
    });

    testWidgets('CampoTexto entrega el texto tal cual', (t) async {
      String? ultimo;
      await montarComponente(
        t,
        CampoTexto(etiqueta: 'Nombre', valor: '', alCambiar: (v) => ultimo = v),
      );
      await _escribir(t, 'Portón de Juan');
      expect(ultimo, 'Portón de Juan');
      await _escribir(t, '');
      expect(ultimo, '');
    });
  });

  group('CampoInterruptor y CampoOpciones', () {
    testWidgets('el interruptor cambia al tocar la fila', (t) async {
      bool? ultimo;
      await montarComponente(
        t,
        CampoInterruptor(
          etiqueta: 'Incluir pintura',
          valor: false,
          alCambiar: (v) => ultimo = v,
        ),
      );
      await t.tap(find.text('Incluir pintura'));
      expect(ultimo, isTrue);
    });

    testWidgets('pocas opciones quedan a la vista', (t) async {
      String? ultimo;
      await montarComponente(
        t,
        CampoOpciones<String>(
          etiqueta: 'Acabado',
          valor: 'a',
          opciones: const [
            OpcionCampo('a', 'Natural'),
            OpcionCampo('b', 'Pintura'),
          ],
          alCambiar: (v) => ultimo = v,
        ),
      );
      expect(find.text('Natural'), findsOneWidget);
      expect(find.text('Pintura'), findsOneWidget);
      await t.tap(find.text('Pintura'));
      expect(ultimo, 'b');
    });

    testWidgets('muchas opciones se eligen de una lista en una hoja', (
      t,
    ) async {
      int? ultimo;
      await montarComponente(
        t,
        CampoOpciones<int>(
          etiqueta: 'Calibre',
          valor: 14,
          opciones: [
            for (final c in [10, 12, 14, 16, 18, 20])
              OpcionCampo(c, 'Calibre $c'),
          ],
          alCambiar: (v) => ultimo = v,
        ),
      );
      // Solo se ve la elegida.
      expect(find.text('Calibre 14'), findsOneWidget);
      expect(find.text('Calibre 18'), findsNothing);

      await t.tap(find.text('Calibre 14'));
      await t.pumpAndSettle();
      expect(find.text('Calibre 18'), findsOneWidget);
      await t.tap(find.text('Calibre 18'));
      await t.pumpAndSettle();
      expect(ultimo, 18);
      expect(find.text('Calibre 20'), findsNothing);
    });
  });

  testWidgets('Buscador avisa cada cambio', (t) async {
    final textos = <String>[];
    await montarComponente(t, Buscador(alCambiar: textos.add));
    expect(find.text(Textos.buscar), findsOneWidget);
    await _escribir(t, 'ptr');
    expect(textos.last, 'ptr');
  });

  group('botones', () {
    testWidgets('BotonPrincipal responde al toque', (t) async {
      var toques = 0;
      await montarComponente(
        t,
        BotonPrincipal(texto: 'Guardar', alTocar: () => toques++),
      );
      await t.tap(find.text('Guardar'));
      expect(toques, 1);
    });

    testWidgets('BotonPrincipal ocupado no responde y muestra progreso', (
      t,
    ) async {
      var toques = 0;
      await montarComponente(
        t,
        BotonPrincipal(
          texto: 'Guardar',
          ocupado: true,
          alTocar: () => toques++,
        ),
      );
      await t.tap(find.byType(BotonPrincipal), warnIfMissed: false);
      expect(toques, 0);
      expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
      expect(find.text('Guardar'), findsNothing);
    });

    testWidgets('BotonSecundario y BotonIcono responden; el icono se lee', (
      t,
    ) async {
      var a = 0, b = 0;
      await montarComponente(
        t,
        Column(
          children: [
            BotonSecundario(texto: 'Cancelar', alTocar: () => a++),
            BotonIcono(
              icono: CupertinoIcons.trash,
              etiqueta: 'Borrar material',
              alTocar: () => b++,
            ),
          ],
        ),
      );
      await t.tap(find.text('Cancelar'));
      await t.tap(find.byType(BotonIcono));
      expect((a, b), (1, 1));
      expect(find.bySemanticsLabel('Borrar material'), findsOneWidget);
    });
  });

  group('tarjetas y listas', () {
    testWidgets('FilaLista muestra título, subtítulo y valor, y se toca', (
      t,
    ) async {
      var toques = 0;
      await montarComponente(
        t,
        Seccion(
          titulo: 'Materiales',
          filas: [
            FilaLista(
              titulo: 'PTR 2x2',
              subtitulo: 'Perfil',
              valor: r'$450.00',
              alTocar: () => toques++,
            ),
            const FilaLista(titulo: 'Solo lectura'),
          ],
        ),
      );
      expect(find.text('Materiales'), findsOneWidget);
      expect(find.text('Perfil'), findsOneWidget);
      expect(find.text(r'$450.00'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.chevron_forward), findsOneWidget);
      await t.tap(find.text('PTR 2x2'));
      expect(toques, 1);
    });

    testWidgets(
      'el valor queda pegado a la derecha y lo demás a la izquierda',
      (t) async {
        await montarComponente(
          t,
          Seccion(
            filas: [
              const FilaLista(titulo: 'Versión', valor: '1.0.0'),
              const FilaLista(titulo: 'PTR', valor: r'$1.00', ejemplo: true),
              Padding(
                padding: const EdgeInsets.all(16),
                child: CampoOpciones<int>(
                  etiqueta: 'Tema',
                  valor: 1,
                  opciones: const [OpcionCampo(1, 'Uno')],
                  alCambiar: (_) {},
                ),
              ),
            ],
          ),
        );
        final seccion = t.getRect(find.byType(Seccion));
        expect(t.getRect(find.text('1.0.0')).right, seccion.right - 16);
        expect(t.getRect(find.text('Versión')).left, seccion.left + 16);
        expect(t.getRect(find.text('Tema')).left, seccion.left + 16);
        expect(find.byType(EtiquetaEjemplo), findsOneWidget);
      },
    );

    testWidgets('un valor larguísimo no desborda ni tapa el título', (t) async {
      await montarComponente(
        t,
        FilaLista(titulo: 'Perfil del marco', valor: 'PTR ' * 30),
        escalaLetra: 2,
      );
      expect(t.takeException(), isNull);
      expect(t.getSize(find.text('Perfil del marco')).width, greaterThan(60));
    });

    testWidgets('EtiquetaEjemplo y AvisoLinea', (t) async {
      await montarComponente(
        t,
        const Column(
          children: [
            EtiquetaEjemplo(),
            AvisoLinea(texto: 'Precio viejo'),
            AvisoLinea(texto: 'No se pudo calcular', esError: true),
          ],
        ),
      );
      expect(find.text('EJEMPLO'), findsOneWidget);
      expect(find.text('Precio viejo'), findsOneWidget);
      expect(find.text('No se pudo calcular'), findsOneWidget);
    });
  });

  group('VistaDeAsync', () {
    Future<void> montar(
      WidgetTester t,
      AsyncValue<List<int>> valor, {
      VoidCallback? alReintentar,
    }) => montarComponente(
      t,
      VistaDeAsync<List<int>>(
        valor: valor,
        alReintentar: alReintentar,
        estaVacio: (l) => l.isEmpty,
        vacio: const VistaVacia(icono: CupertinoIcons.tray, texto: 'Nada aún'),
        construir: (_, l) => Text('Hay ${l.length}'),
      ),
    );

    testWidgets('cargando', (t) async {
      await montar(t, const AsyncLoading());
      expect(find.byType(VistaCargando), findsOneWidget);
    });

    testWidgets('con datos y vacío', (t) async {
      await montar(t, const AsyncData([1, 2]));
      expect(find.text('Hay 2'), findsOneWidget);
      await montar(t, const AsyncData(<int>[]));
      expect(find.text('Nada aún'), findsOneWidget);
    });

    testWidgets('error con su mensaje y Reintentar', (t) async {
      var n = 0;
      await montar(
        t,
        AsyncError(const ErrorDatos('no_encontrado'), StackTrace.empty),
        alReintentar: () => n++,
      );
      expect(find.text(mensajesPorCodigo['no_encontrado']!), findsOneWidget);
      await t.tap(find.text(Textos.reintentar));
      expect(n, 1);
    });
  });

  group('diálogos', () {
    Future<void> montarBoton(
      WidgetTester t,
      Future<void> Function(BuildContext) alTocar,
    ) => montarComponente(
      t,
      Builder(
        builder: (context) =>
            BotonPrincipal(texto: 'Abrir', alTocar: () => alTocar(context)),
      ),
    );

    testWidgets('confirmar devuelve lo elegido', (t) async {
      bool? r;
      await montarBoton(t, (c) async {
        r = await confirmar(
          c,
          'Borrar',
          '¿Seguro?',
          'Borrar',
          destructiva: true,
        );
      });
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(find.text('¿Seguro?'), findsOneWidget);
      await t.tap(find.text('Cancelar'));
      await t.pumpAndSettle();
      expect(r, isFalse);

      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(CupertinoDialogAction, 'Borrar'));
      await t.pumpAndSettle();
      expect(r, isTrue);
    });

    testWidgets('avisar muestra el mensaje y se cierra', (t) async {
      var cerro = false;
      await montarBoton(t, (c) async {
        await avisar(c, 'Guardado');
        cerro = true;
      });
      await t.tap(find.text('Abrir'));
      await t.pumpAndSettle();
      expect(find.text('Guardado'), findsOneWidget);
      await t.tap(find.text(Textos.entendido));
      await t.pumpAndSettle();
      expect(cerro, isTrue);
    });
  });
}
