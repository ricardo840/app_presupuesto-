/// Piezas comunes de las pantallas de ajustes: el marco que resuelve cargando
/// y error. El guardado sin botón está en `componentes/guardado.dart`.
library;

export '../componentes/guardado.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';

/// Lee lo guardado y, si ya está, arma la pantalla; antes, cargando o error
/// (con "Reintentar").
class MarcoAjustes<T> extends ConsumerWidget {
  const MarcoAjustes({
    super.key,
    required this.titulo,
    required this.proveedor,
    required this.construir,
  });

  final String titulo;
  final FutureProvider<T> proveedor;
  final Widget Function(BuildContext context, T datos) construir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valor = ref.watch(proveedor);
    if (valor.hasValue) return construir(context, valor.requireValue);
    final p = Paleta.de(context);
    return CupertinoPageScaffold(
      backgroundColor: p.fondo,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: p.superficie,
        border: Border(bottom: BorderSide(color: p.borde)),
        previousPageTitle: Textos.atras,
        middle: Text(titulo, style: Estilo.negrita(context)),
      ),
      child: SafeArea(
        child: VistaDeAsync<T>(
          valor: valor,
          construir: (_, _) => const SizedBox.shrink(),
          alReintentar: () => ref.invalidate(proveedor),
        ),
      ),
    );
  }
}

/// Pantalla interna como `PantallaInterna`, pero con el botón de regreso
/// etiquetado para los lectores de pantalla.
