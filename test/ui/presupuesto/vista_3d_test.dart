import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/app/proveedores.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/medicion/modelo.dart';
import 'package:linforge/ui/presupuesto/vista_3d.dart';
import 'package:linforge/visual/escena/acabados.dart';
import 'package:linforge/visual/escena/escena.dart';

import '../../soporte/fixtures.dart';

void main() {
  final escena = construirEscena(
    ModeloPiezas.fromJson(
      (cargarDorado('reja_1200x1000')['esperado']!
              as Map<String, Object?>)['modelo']!
          as Map<String, Object?>,
    ),
    Catalogo.fromJson(cargarEntrada('catalogo')),
    acabadoPorDefecto,
  );

  testWidgets('sin visor disponible avisa que el 3D se ve en el teléfono', (
    t,
  ) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [visor3dDisponibleProvider.overrideWithValue(false)],
        child: CupertinoApp(home: Vista3D(escena: escena)),
      ),
    );
    expect(find.text('El 3D se ve en el teléfono'), findsOneWidget);
    expect(find.text('Frente'), findsNothing);
  });
}
