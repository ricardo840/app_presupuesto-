import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../ui/estilo.dart';
import '../ui/textos.dart';
import 'arranque.dart';
import 'proveedores.dart';
import 'rutas.dart';

/// La app: tema claro u oscuro, español de México y las cinco pestañas.
class LinForgeApp extends ConsumerStatefulWidget {
  const LinForgeApp({super.key, this.router});

  /// Para pruebas que quieren su propio router; si no, la app crea el suyo.
  final GoRouter? router;

  @override
  ConsumerState<LinForgeApp> createState() => _LinForgeAppState();
}

class _LinForgeAppState extends ConsumerState<LinForgeApp> {
  late final GoRouter _router = widget.router ?? crearRouter();

  @override
  void dispose() {
    if (widget.router == null) _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modo = ref.watch(temaProvider).value ?? ModoTema.sistema;
    final brillo = switch (modo) {
      ModoTema.sistema => null,
      ModoTema.claro => Brightness.light,
      ModoTema.oscuro => Brightness.dark,
    };
    return CupertinoApp.router(
      title: Textos.nombreApp,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: Estilo.tema(brillo),
      localizationsDelegates: GlobalCupertinoLocalizations.delegates,
      supportedLocales: const [Locale('es', 'MX')],
      locale: const Locale('es', 'MX'),
      builder: (context, child) => PuertaDeArranque(hijo: child!),
    );
  }
}
