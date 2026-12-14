import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

export 'app/app.dart' show LinForgeApp;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Sin reintentos automáticos: un error se muestra con su acción.
  runApp(ProviderScope(retry: (_, _) => null, child: const LinForgeApp()));
}
