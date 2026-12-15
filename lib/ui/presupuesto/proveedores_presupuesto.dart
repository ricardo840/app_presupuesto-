/// Proveedores de las pantallas para cotizar.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../datos/repositorios/ajustes.dart';
import '../../motor/plantillas/registro.dart';
import '../../motor/plantillas/registro_estandar.dart';
import '../formato.dart';
import 'controlador_edicion.dart';
import 'estado_edicion.dart';
import 'logica_formulario.dart';

/// Las plantillas que ofrece la app; las pruebas pueden cambiarlas.
final registroPlantillasProvider = Provider<RegistroPlantillas>(
  (ref) => plantillasEstandar,
);

/// Cuánto se juntan los cambios antes de escribirlos.
final retardoGuardadoProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 400),
);

/// Esperas entre reintentos de un guardado fallido; la última se repite.
final esperasReintentoProvider = Provider<List<Duration>>(
  (ref) => const [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 30),
  ],
);

/// Unidad en que se capturan las medidas grandes (ajuste `unidades`).
final unidadMedidaProvider = StreamProvider<UnidadMedida>(
  (ref) => ref
      .watch(ajustesProvider)
      .observar(ClaveAjuste.unidades)
      .map(unidadDeAjuste),
);

/// Materiales activos, para elegir.
final materialesActivosProvider = StreamProvider<List<ArticuloGuardado>>(
  (ref) => ref.watch(catalogoProvider).observar(),
);

/// Campos del trabajo que definió el usuario.
final camposDelTrabajoProvider = StreamProvider<List<CampoTrabajo>>(
  (ref) => ref.watch(camposProvider).observar(),
);

/// Formas de cobrar que se pueden elegir.
final formasDeCobrarDisponiblesProvider = StreamProvider<List<RecetaGuardada>>(
  (ref) => ref.watch(recetasProvider).observar(),
);

/// El presupuesto en edición; uno por cada [ArgsEdicion] y solo mientras
/// alguna pantalla lo usa.
final controladorEdicionProvider = NotifierProvider.autoDispose
    .family<ControladorEdicion, EstadoEdicion, ArgsEdicion>(
      ControladorEdicion.new,
    );
