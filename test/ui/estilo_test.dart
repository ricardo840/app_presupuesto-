import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/ui/estilo.dart';

void main() {
  group('contraste de cada texto con su fondo', () {
    for (final (nombre, paleta) in [
      ('clara', Paleta.clara),
      ('oscura', Paleta.oscura),
    ]) {
      test('paleta $nombre: al menos 4.5:1', () {
        for (final par in paleta.pares) {
          expect(
            par.contraste,
            greaterThanOrEqualTo(4.5),
            reason: '$nombre · ${par.nombre}: ${par.contraste}',
          );
        }
      });
    }
  });

  test('contrasteEntre da 21 para negro sobre blanco y 1 para iguales', () {
    expect(
      contrasteEntre(const Color(0xFF000000), const Color(0xFFFFFFFF)),
      closeTo(21, 0.001),
    );
    expect(
      contrasteEntre(const Color(0xFF123456), const Color(0xFF123456)),
      closeTo(1, 0.001),
    );
  });

  test('tamaños: letra base 18, títulos 28, números 44, toque 48', () {
    expect(Estilo.letraBase, 18);
    expect(Estilo.letraTitulo, 28);
    expect(Estilo.letraNumero, 44);
    expect(Espacio.toque, 48);
  });

  testWidgets('el estilo de números usa cifras tabulares', (tester) async {
    late TextStyle e;
    await tester.pumpWidget(
      CupertinoApp(
        home: Builder(
          builder: (c) {
            e = Estilo.numero(c);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(e.fontSize, 44);
    expect(e.fontFeatures, contains(const FontFeature.tabularFigures()));
  });
}
