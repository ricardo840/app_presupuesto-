/// Lo guardado en ajustes, listo para la pantalla (y para quien lo necesite).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/repositorios/ajustes.dart';
import '../../motor/catalogo/catalogo.dart';
import '../formato.dart';

/// Lo guardado en el ajuste `unidades`; lo ausente o raro cuenta como metros.
UnidadMedida unidadMedidaDe(Object? valor) => switch (valor) {
  'centimetros' => UnidadMedida.centimetros,
  'milimetros' => UnidadMedida.milimetros,
  _ => UnidadMedida.metros,
};

/// Unidad en que se ven y escriben las medidas grandes.
final unidadMedidaProvider = StreamProvider<UnidadMedida>(
  (ref) => ref
      .watch(ajustesProvider)
      .observar(ClaveAjuste.unidades)
      .map(unidadMedidaDe),
);

final negocioProvider = StreamProvider<DatosNegocio>(
  (ref) => ref
      .watch(ajustesProvider)
      .observar(ClaveAjuste.negocio)
      .map(DatosNegocio.fromJson),
);

final condicionesProvider = StreamProvider<Condiciones>(
  (ref) => ref
      .watch(ajustesProvider)
      .observar(ClaveAjuste.condiciones)
      .map(Condiciones.fromJson),
);

// Lecturas únicas al abrir cada pantalla: después manda lo que se escribe.
final negocioInicialProvider = FutureProvider.autoDispose<DatosNegocio>(
  (ref) async => DatosNegocio.fromJson(
    await ref.watch(ajustesProvider).leer(ClaveAjuste.negocio),
  ),
);

final condicionesInicialesProvider = FutureProvider.autoDispose<Condiciones>(
  (ref) async => Condiciones.fromJson(
    await ref.watch(ajustesProvider).leer(ClaveAjuste.condiciones),
  ),
);

/// Todo lo de la pantalla de medidas, leído de una vez.
class AjustesMedidas {
  const AjustesMedidas({
    required this.unidad,
    required this.constantes,
    required this.calibres,
  });

  final UnidadMedida unidad;
  final Constantes constantes;
  final Map<int, double> calibres;
}

final medidasInicialesProvider = FutureProvider.autoDispose<AjustesMedidas>((
  ref,
) async {
  final repo = ref.watch(ajustesProvider);
  return AjustesMedidas(
    unidad: unidadMedidaDe(await repo.leer(ClaveAjuste.unidades)),
    constantes: await repo.constantes(),
    calibres: await repo.calibres(),
  );
});
