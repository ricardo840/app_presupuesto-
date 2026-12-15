/// "Cambiar precio": una hoja con un solo campo grande ya enfocado.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/modelos/configuracion.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'controlador_catalogo.dart';
import 'logica_catalogo.dart';
import 'textos_catalogo.dart';

/// Abre la hoja y, si el usuario confirma, guarda el precio. Un error se
/// muestra con su mensaje; nada se queda cargando.
Future<void> flujoCambiarPrecio(
  BuildContext context,
  WidgetRef ref,
  ArticuloGuardado g,
) async {
  final centavos = await showCupertinoModalPopup<int>(
    context: context,
    builder: (_) => _HojaPrecio(material: g),
  );
  if (centavos == null) return;
  try {
    await ref.read(accionesCatalogoProvider).cambiarPrecio(g.id, centavos);
  } catch (e) {
    if (context.mounted) await avisar(context, mensajeDeError(e));
  }
}

class _HojaPrecio extends StatefulWidget {
  const _HojaPrecio({required this.material});

  final ArticuloGuardado material;

  @override
  State<_HojaPrecio> createState() => _HojaPrecioState();
}

class _HojaPrecioState extends State<_HojaPrecio> {
  final TextEditingController _c = TextEditingController();
  int? _nuevo;
  bool _invalido = false;
  bool _intento = false;

  int get _actual => centavosDePrecio(widget.material.articulo.precio);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _cambio(String texto) {
    final v = leerDinero(texto);
    setState(() {
      _nuevo = v;
      _invalido = v == null && texto.trim().isNotEmpty;
    });
  }

  void _guardar() {
    if (_nuevo != null && _nuevo! > 0) {
      Navigator.of(context).pop(_nuevo);
    } else {
      setState(() => _intento = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final a = widget.material.articulo;
    final diferencia = textoDiferencia(_actual, _nuevo);
    final sinValor = _nuevo != null && _nuevo! <= 0;
    final error = _invalido
        ? Textos.dineroInvalido
        : ((sinValor || (_intento && _nuevo == null))
              ? TextosCatalogo.precioMayorQueCero
              : null);
    return Align(
      alignment: Alignment.bottomCenter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.superficie,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.95,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Espacio.l,
                Espacio.l,
                Espacio.l,
                Espacio.l + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      TextosCatalogo.cambiarPrecio,
                      style: Estilo.titulo(context),
                    ),
                  ),
                  const SizedBox(height: Espacio.xs),
                  Text(a.nombre, style: Estilo.suave(context)),
                  const SizedBox(height: Espacio.s),
                  Text(
                    TextosCatalogo.precioActual(textoPrecio(a)),
                    style: Estilo.negrita(context),
                  ),
                  const SizedBox(height: Espacio.l),
                  Semantics(
                    label: TextosCatalogo.precioNuevo,
                    textField: true,
                    child: CupertinoTextField(
                      controller: _c,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: _cambio,
                      style: Estilo.titulo(context),
                      cursorColor: p.acento,
                      placeholder: '0.00',
                      placeholderStyle: Estilo.titulo(context)
                          .copyWith(color: p.textoSuave),
                      padding: const EdgeInsets.all(Espacio.l),
                      prefix: Padding(
                        padding: const EdgeInsets.only(left: Espacio.l),
                        child: Text('\$', style: Estilo.titulo(context)),
                      ),
                      decoration: BoxDecoration(
                        color: p.fondo,
                        border: Border.all(
                          color: error != null ? p.error : p.acento,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: Espacio.s),
                    Text(error, style: Estilo.chica(context, color: p.error)),
                  ] else if (diferencia != null) ...[
                    const SizedBox(height: Espacio.s),
                    Text(diferencia, style: Estilo.negrita(context)),
                  ],
                  const SizedBox(height: Espacio.l),
                  BotonPrincipal(texto: Textos.guardar, alTocar: _guardar),
                  const SizedBox(height: Espacio.s),
                  BotonSecundario(
                    texto: TextosCatalogo.sigueIgual,
                    alTocar: () => Navigator.of(context).pop(_actual),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: Espacio.xs),
                    child: Text(
                      TextosCatalogo.sigueIgualAyuda,
                      textAlign: TextAlign.center,
                      style: Estilo.chica(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
