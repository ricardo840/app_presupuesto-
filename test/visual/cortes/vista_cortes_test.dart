import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/medir.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/ui/presupuesto/logica_resultado.dart';
import 'package:linforge/ui/presupuesto/vista_cortes.dart';
import 'package:linforge/visual/cortes/dibujo_cortes.dart';
import 'package:linforge/visual/cortes/pintor_cortes.dart';

import '../../soporte/fixtures.dart';

void main() {
  final catalogo = Catalogo.fromJson(cargarEntrada('catalogo'));
  String pulgadas(double mm) => medida(mm, unidad: UnidadMedida.pulgadas);

  testWidgets(
    'la pestaña Cortes de la reja muestra esquinas, orilla larga y dibujos',
    (t) async {
      final modelo = ModeloPiezas.fromJson(
        (cargarDorado('reja_1200x1000')['esperado']!
                as Map<String, Object?>)['modelo']!
            as Map<String, Object?>,
      );
      final m = medir(modelo, catalogo);
      final perfiles = armarCortes(m, catalogo, UnidadMedida.pulgadas);
      final tramos = dibujarTramos(modelo, m, catalogo);
      await t.pumpWidget(
        CupertinoApp(
          home: CupertinoPageScaffold(
            child: SingleChildScrollView(
              child: VistaCortes(
                perfiles: perfiles,
                tramos: tramos,
                esquinas: esquinasInglete(modelo, catalogo),
                escribirMedida: pulgadas,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Esquinas'), findsOneWidget);
      expect(find.textContaining('A con B'), findsOneWidget);
      expect(
        find.textContaining('Mide por la orilla larga: A '),
        findsOneWidget,
      );
      expect(find.textContaining('Corta a 45°'), findsOneWidget);
      expect(find.textContaining('45°, por la orilla larga.'), findsWidgets);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is PintorTramo,
        ),
        findsNWidgets(tramos.length),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is PintorEsquina,
        ),
        findsOneWidget,
      );
      // El texto de antes sigue igual.
      for (final p in perfiles) {
        for (final tr in p.tramos) {
          expect(find.text(tr.titulo), findsWidgets);
          expect(find.text(tr.piezas), findsWidgets);
          expect(find.text(tr.sobrante), findsWidgets);
        }
      }
    },
  );
}
