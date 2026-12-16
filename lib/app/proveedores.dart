/// Proveedores globales: base, reloj, carpetas, repositorios y servicios.
/// Las pruebas los sustituyen con `overrides`.
library;

import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../datos/base.dart';
import '../datos/conexion.dart';
import '../datos/presupuestos.dart';
import '../datos/reloj.dart';
import '../datos/repositorios/ajustes.dart';
import '../datos/repositorios/catalogo.dart';
import '../datos/repositorios/clientes.dart';
import '../datos/repositorios/cobro.dart';
import '../datos/repositorios/proyectos.dart';
import '../datos/respaldo/servicio_respaldo.dart';
import '../datos/semillas.dart';
import 'capacidades/selector_de_fotos.dart';
import 'capacidades/servidor_visor.dart';
import 'version.dart';

/// Cámara y galería. Las pruebas lo sustituyen con `overrides`.
final selectorDeFotosProvider = Provider<SelectorDeFotos>(
  (ref) => const SelectorDeFotosReal(),
);

/// El visor 3D usa un WebView, que solo existe en Android e iOS. Las pruebas
/// lo cambian con `overrides`.
final visor3dDisponibleProvider = Provider<bool>(
  (ref) => Platform.isAndroid || Platform.isIOS,
);

/// Servidor local de la página del visor 3D: se queda vivo y se cierra al
/// descartarse el proveedor.
final servidorVisorProvider = FutureProvider<ServidorVisor>((ref) async {
  final servidor = await ServidorVisor.iniciar(rootBundle);
  ref.onDispose(servidor.cerrar);
  return servidor;
});

final relojProvider = Provider<Reloj>((ref) => relojDelSistema);

/// Abre la base real y la cierra cuando se descarta el proveedor.
final baseProvider = Provider<BaseDatos>((ref) {
  final base = BaseDatos(abrirConexion());
  ref.onDispose(base.close);
  return base;
});

/// Dónde viven las fotos y los respaldos.
class Carpetas {
  const Carpetas({required this.fotos, required this.respaldos});

  final Directory fotos;
  final Directory respaldos;
}

final carpetasProvider = FutureProvider<Carpetas>((ref) async {
  final raiz = await getApplicationSupportDirectory();
  return Carpetas(
    fotos: Directory('${raiz.path}/fotos'),
    respaldos: Directory('${raiz.path}/respaldos'),
  );
});

final lectorRecursosProvider = Provider<LectorDeRecursos>(
  (ref) =>
      (ruta) => rootBundle.loadString(ruta),
);

final catalogoProvider = Provider<RepositorioCatalogo>(
  (ref) => RepositorioCatalogo(
    ref.watch(baseProvider),
    ahora: ref.watch(relojProvider),
  ),
);

final tarifasProvider = Provider<RepositorioTarifas>(
  (ref) => RepositorioTarifas(ref.watch(baseProvider)),
);

final camposProvider = Provider<RepositorioCampos>(
  (ref) => RepositorioCampos(ref.watch(baseProvider)),
);

final recetasProvider = Provider<RepositorioRecetas>(
  (ref) => RepositorioRecetas(
    ref.watch(baseProvider),
    ahora: ref.watch(relojProvider),
  ),
);

final ajustesProvider = Provider<RepositorioAjustes>(
  (ref) => RepositorioAjustes(ref.watch(baseProvider)),
);

final clientesProvider = Provider<RepositorioClientes>(
  (ref) => RepositorioClientes(ref.watch(baseProvider)),
);

final proyectosProvider = Provider<RepositorioProyectos>(
  (ref) => RepositorioProyectos(
    ref.watch(baseProvider),
    ahora: ref.watch(relojProvider),
  ),
);

final presupuestosProvider = Provider<ServicioPresupuestos>(
  (ref) => ServicioPresupuestos(
    ref.watch(baseProvider),
    ahora: ref.watch(relojProvider),
  ),
);

final respaldoProvider = FutureProvider<ServicioRespaldo>((ref) async {
  final carpetas = await ref.watch(carpetasProvider.future);
  return ServicioRespaldo(
    base: ref.watch(baseProvider),
    carpetaFotos: carpetas.fotos,
    carpetaRespaldos: carpetas.respaldos,
    versionApp: versionApp,
    ahora: ref.watch(relojProvider),
  );
});

final cargadorSemillasProvider = Provider<CargadorSemillas>(
  (ref) => CargadorSemillas(
    ref.watch(baseProvider),
    leer: ref.watch(lectorRecursosProvider),
    ahora: ref.watch(relojProvider),
  ),
);

/// Cómo se elige el tema: el del teléfono o uno fijo.
enum ModoTema { sistema, claro, oscuro }

/// Lo guardado en el ajuste `tema`; lo ausente o raro cuenta como sistema.
ModoTema modoTemaDe(Object? valor) => switch (valor) {
  'claro' => ModoTema.claro,
  'oscuro' => ModoTema.oscuro,
  _ => ModoTema.sistema,
};

final temaProvider = StreamProvider<ModoTema>(
  (ref) =>
      ref.watch(ajustesProvider).observar(ClaveAjuste.tema).map(modoTemaDe),
);
