import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/ui/componentes/componentes.dart';

import '../ui/soporte_ui.dart';

Brightness _brillo(WidgetTester tester) =>
    CupertinoTheme.brightnessOf(tester.element(find.byType(Pantalla)));

void main() {
  test('modoTemaDe: lo raro o ausente cuenta como sistema', () {
    expect(modoTemaDe(null), ModoTema.sistema);
    expect(modoTemaDe('sistema'), ModoTema.sistema);
    expect(modoTemaDe('claro'), ModoTema.claro);
    expect(modoTemaDe('oscuro'), ModoTema.oscuro);
    expect(modoTemaDe('rosa'), ModoTema.sistema);
    expect(modoTemaDe(3), ModoTema.sistema);
  });

  testWidgets('por defecto sigue al sistema, claro y oscuro', (tester) async {
    await montarApp(tester);
    expect(_brillo(tester), Brightness.light);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    expect(_brillo(tester), Brightness.dark);
  });

  testWidgets('elegirlo en Ajustes cambia la app y se guarda en la base', (
    tester,
  ) async {
    final entorno = await montarApp(tester);
    final ajustes = RepositorioAjustes(entorno.base);
    await tocarPestana(tester, 'Ajustes');

    // Claro el sistema, oscuro forzado.
    await tester.tap(find.text('Oscuro'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_brillo(tester), Brightness.dark);
    expect(await ajustes.leer(ClaveAjuste.tema), 'oscuro');

    // Oscuro el sistema, claro forzado.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.tap(find.text('Claro'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_brillo(tester), Brightness.light);
    expect(await ajustes.leer(ClaveAjuste.tema), 'claro');

    // Vuelve a seguir al teléfono (oscuro).
    await tester.tap(find.text('Como el teléfono'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_brillo(tester), Brightness.dark);
    expect(await ajustes.leer(ClaveAjuste.tema), 'sistema');
  });

  testWidgets('un valor raro guardado se muestra como sistema', (tester) async {
    final entorno = await montarApp(tester);
    await RepositorioAjustes(entorno.base).guardar(ClaveAjuste.tema, 'rosa');
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_brillo(tester), Brightness.dark);
  });
}
