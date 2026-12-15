/// Campos propios del catálogo: medidas en pulgadas como en la tienda y el
/// precio grande de la hoja "Cambiar precio".
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../motor/catalogo/pulgadas.dart';
import '../estilo.dart';
import '../formato.dart';
import 'logica_catalogo.dart';
import 'textos_catalogo.dart';

/// Medida que se escribe en pulgadas (`1 1/2`, `3/16`, `1.5`) o en mm y se
/// entrega en mm. Conserva lo que el usuario escribe; para cambiar de unidad
/// el que lo usa le pone otra `key`.
class CampoMedidaTaller extends StatefulWidget {
  const CampoMedidaTaller({
    super.key,
    required this.etiqueta,
    required this.mm,
    required this.unidad,
    required this.alCambiar,
    this.error,
  });

  final String etiqueta;
  final double? mm;
  final UnidadMedidas unidad;
  final ValueChanged<double?> alCambiar;

  /// Lo que falta o no cuadra; lo escrito que no se entiende se avisa solo.
  final String? error;

  @override
  State<CampoMedidaTaller> createState() => _CampoMedidaTallerState();
}

class _CampoMedidaTallerState extends State<CampoMedidaTaller> {
  late final TextEditingController _c = TextEditingController(
    text: _escribir(widget.mm),
  );
  bool _invalido = false;
  double? _leido;

  @override
  void initState() {
    super.initState();
    _leido = widget.mm;
  }

  String _escribir(double? mm) {
    if (mm == null) return '';
    return widget.unidad == UnidadMedidas.pulgadas
        ? (mmATextoPulgadas(mm) ?? numero(mm / mmPorPulgada, decimales: 4))
        : numero(mm, decimales: 3);
  }

  double? _leer(String t) => widget.unidad == UnidadMedidas.pulgadas
      ? leerPulgadas(t)
      : leerMilimetros(t);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _cambio(String texto) {
    final v = _leer(texto);
    setState(() {
      _leido = v;
      _invalido = v == null && texto.trim().isNotEmpty;
    });
    widget.alCambiar(v);
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final enPulgadas = widget.unidad == UnidadMedidas.pulgadas;
    final error = _invalido
        ? (enPulgadas
              ? TextosCatalogo.medidaPulgadasInvalida
              : TextosCatalogo.medidaMmInvalida)
        : widget.error;
    final ayuda = (enPulgadas && _leido != null && !_invalido)
        ? 'Son ${numero(_leido!, decimales: 2)} mm'
        : (enPulgadas ? TextosCatalogo.ayudaPulgadas : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.etiqueta, style: Estilo.negrita(context)),
        const SizedBox(height: Espacio.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Espacio.toque),
          child: CupertinoTextField(
            controller: _c,
            keyboardType: enPulgadas
                ? TextInputType.text
                : const TextInputType.numberWithOptions(decimal: true),
            onChanged: _cambio,
            style: Estilo.base(context),
            cursorColor: p.acento,
            padding: const EdgeInsets.all(Espacio.m),
            decoration: BoxDecoration(
              color: p.superficie,
              border: Border.all(
                color: error != null ? p.error : p.borde,
                width: error != null ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            suffix: Padding(
              padding: const EdgeInsets.only(right: Espacio.m),
              child: Text(
                enPulgadas ? '"' : 'mm',
                style: Estilo.suave(context),
              ),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: Espacio.xs),
          Text(error, style: Estilo.chica(context, color: p.error)),
        ] else if (ayuda != null) ...[
          const SizedBox(height: Espacio.xs),
          Text(ayuda, style: Estilo.chica(context)),
        ],
      ],
    );
  }
}
