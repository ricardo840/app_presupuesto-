import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import '../../app/proveedores.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/repositorios/ajustes.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import 'apoyo_ajustes.dart';
import 'proveedores_ajustes.dart';
import 'textos_ajustes.dart';

/// Condiciones con que se cotiza: anticipo, vigencia, entrega, garantía.
class PantallaCondiciones extends StatelessWidget {
  const PantallaCondiciones({super.key});

  @override
  Widget build(BuildContext context) => MarcoAjustes<Condiciones>(
    titulo: TextosAjustes.condiciones,
    proveedor: condicionesInicialesProvider,
    construir: (_, datos) => _FormularioCondiciones(inicial: datos),
  );
}

class _FormularioCondiciones extends ConsumerStatefulWidget {
  const _FormularioCondiciones({required this.inicial});

  final Condiciones inicial;

  @override
  ConsumerState<_FormularioCondiciones> createState() =>
      _FormularioCondicionesState();
}

class _FormularioCondicionesState extends ConsumerState<_FormularioCondiciones>
    with WidgetsBindingObserver, GuardadoAlSalir {
  // Lo último válido, que es lo que se guarda; los números se llevan tal como
  // se escribieron para no pelear con el campo.
  late Condiciones _c = widget.inicial;
  late double _anticipoPct = _c.anticipo * 100;
  late double _vigencia = _c.vigenciaDias.toDouble();
  bool _anticipoMal = false;
  bool _vigenciaMal = false;
  late final RepositorioAjustes _repo;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(ajustesProvider);
  }

  void _guardar() {
    final c = _c.copyWith(
      tiempoEntrega: _c.tiempoEntrega.trim(),
      garantia: _c.garantia.trim(),
      notas: _c.notas.trim(),
    );
    guardador.programar(
      'condiciones',
      () => _repo.guardar(ClaveAjuste.condiciones, c.toJson()),
    );
  }

  void _anticipo(double? v) {
    if (v == null || v < 0 || v > 100) {
      setState(() => _anticipoMal = true);
      return;
    }
    setState(() {
      _anticipoMal = false;
      _anticipoPct = v;
      _c = _c.copyWith(anticipo: double.parse((v / 100).toStringAsFixed(4)));
    });
    _guardar();
  }

  void _dias(double? v) {
    if (v == null || v < 1 || v > 365 || v != v.truncateToDouble()) {
      setState(() => _vigenciaMal = true);
      return;
    }
    setState(() {
      _vigenciaMal = false;
      _vigencia = v;
      _c = _c.copyWith(vigenciaDias: v.toInt());
    });
    _guardar();
  }

  void _texto(Condiciones nuevas) {
    setState(() => _c = nuevas);
    _guardar();
  }

  @override
  Widget build(BuildContext context) => PantallaInterna(
    titulo: TextosAjustes.condiciones,
    accion: IndicadorGuardado(guardador: guardador),
    hijos: [
      AvisoGuardado(guardador: guardador),
      Text(TextosAjustes.condicionesAyuda, style: Estilo.suave(context)),
      CampoNumero(
        etiqueta: TextosAjustes.anticipo,
        valor: _anticipoPct,
        unidad: '%',
        ayuda: TextosAjustes.anticipoAyuda,
        error: _anticipoMal ? TextosAjustes.anticipoFuera : null,
        alCambiar: _anticipo,
      ),
      CampoNumero(
        etiqueta: TextosAjustes.vigencia,
        valor: _vigencia,
        unidad: TextosAjustes.dias,
        ayuda: TextosAjustes.vigenciaAyuda,
        error: _vigenciaMal ? TextosAjustes.vigenciaFuera : null,
        alCambiar: _dias,
      ),
      CampoTexto(
        etiqueta: TextosAjustes.tiempoEntrega,
        valor: _c.tiempoEntrega,
        alCambiar: (v) => _texto(_c.copyWith(tiempoEntrega: v)),
      ),
      CampoTexto(
        etiqueta: TextosAjustes.garantia,
        lineas: 3,
        valor: _c.garantia,
        alCambiar: (v) => _texto(_c.copyWith(garantia: v)),
      ),
      CampoTexto(
        etiqueta: TextosAjustes.notas,
        lineas: 3,
        valor: _c.notas,
        alCambiar: (v) => _texto(_c.copyWith(notas: v)),
      ),
      Tarjeta(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(TextosAjustes.ivaTexto, style: Estilo.base(context)),
            const SizedBox(height: Espacio.m),
            BotonSecundario(
              texto: TextosAjustes.irATarifas,
              alTocar: () => GoRouter.of(context).go('${Rutas.cobro}/tarifas'),
            ),
          ],
        ),
      ),
    ],
  );
}
