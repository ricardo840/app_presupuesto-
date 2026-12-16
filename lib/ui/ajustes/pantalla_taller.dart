import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/capacidades/selector_de_fotos.dart';
import '../../app/proveedores.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/repositorios/ajustes.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import 'apoyo_ajustes.dart';
import 'logica_logo.dart';
import 'proveedores_ajustes.dart';
import 'textos_ajustes.dart';

/// Mi taller: los datos que aparecen en el presupuesto del cliente.
class PantallaTaller extends StatelessWidget {
  const PantallaTaller({super.key});

  @override
  Widget build(BuildContext context) => MarcoAjustes<DatosNegocio>(
    titulo: TextosAjustes.miTaller,
    proveedor: negocioInicialProvider,
    construir: (_, datos) => _FormularioTaller(inicial: datos),
  );
}

class _FormularioTaller extends ConsumerStatefulWidget {
  const _FormularioTaller({required this.inicial});

  final DatosNegocio inicial;

  @override
  ConsumerState<_FormularioTaller> createState() => _FormularioTallerState();
}

class _FormularioTallerState extends ConsumerState<_FormularioTaller>
    with WidgetsBindingObserver, GuardadoAlSalir {
  late DatosNegocio _datos = widget.inicial;
  late final RepositorioAjustes _repo;
  String? _avisoLogo;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(ajustesProvider);
  }

  void _cambiar(DatosNegocio nuevos) {
    setState(() => _datos = nuevos);
    final limpio = nuevos.copyWith(
      nombre: nuevos.nombre.trim(),
      responsable: nuevos.responsable.trim(),
      telefono: nuevos.telefono.trim(),
      correo: nuevos.correo.trim(),
      direccion: nuevos.direccion.trim(),
    );
    guardador.programar(
      'negocio',
      () => _repo.guardar(ClaveAjuste.negocio, limpio.toJson()),
    );
  }

  Future<void> _elegirLogo() async {
    final selector = ref.read(selectorDeFotosProvider);
    if (!selector.disponible) {
      setState(() => _avisoLogo = TextosAjustes.logoSinGaleria);
      return;
    }
    final foto = await selector.elegir(OrigenFoto.galeria);
    if (foto == null || !mounted) return;
    try {
      final logo = await logoDesdeFoto(foto);
      if (!mounted) return;
      setState(() => _avisoLogo = null);
      _cambiar(_datos.copyWith(logo: logo));
    } on FormatException {
      if (!mounted) return;
      setState(() => _avisoLogo = TextosAjustes.logoIlegible);
    }
  }

  void _quitarLogo() {
    setState(() => _avisoLogo = null);
    _cambiar(_datos.copyWith(logo: null));
  }

  Widget _seccionLogo(BuildContext context) {
    final png = _datos.logoPng;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(TextosAjustes.logo, style: Estilo.negrita(context)),
        const SizedBox(height: 8),
        if (png != null)
          Semantics(
            label: TextosAjustes.logoSemantica,
            image: true,
            child: Image.memory(
              png,
              height: 64,
              alignment: Alignment.centerLeft,
            ),
          )
        else
          const Text(TextosAjustes.sinLogo),
        const SizedBox(height: 8),
        BotonSecundario(texto: TextosAjustes.elegirLogo, alTocar: _elegirLogo),
        if (png != null) ...[
          const SizedBox(height: 8),
          BotonSecundario(
            texto: TextosAjustes.quitarLogo,
            alTocar: _quitarLogo,
          ),
        ],
        if (_avisoLogo != null) ...[
          const SizedBox(height: 8),
          AvisoLinea(texto: _avisoLogo!, esError: true),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) => PantallaInterna(
    titulo: TextosAjustes.miTaller,
    accion: IndicadorGuardado(guardador: guardador),
    hijos: [
      AvisoGuardado(guardador: guardador),
      Text(TextosAjustes.tallerAyuda, style: Estilo.suave(context)),
      CampoTexto(
        etiqueta: TextosAjustes.nombre,
        valor: _datos.nombre,
        alCambiar: (v) => _cambiar(_datos.copyWith(nombre: v)),
      ),
      CampoTexto(
        etiqueta: TextosAjustes.responsable,
        valor: _datos.responsable,
        alCambiar: (v) => _cambiar(_datos.copyWith(responsable: v)),
      ),
      CampoTexto(
        etiqueta: TextosAjustes.telefono,
        valor: _datos.telefono,
        teclado: TextInputType.phone,
        alCambiar: (v) => _cambiar(_datos.copyWith(telefono: v)),
      ),
      CampoTexto(
        etiqueta: TextosAjustes.correo,
        valor: _datos.correo,
        teclado: TextInputType.emailAddress,
        alCambiar: (v) => _cambiar(_datos.copyWith(correo: v)),
      ),
      CampoTexto(
        etiqueta: TextosAjustes.direccion,
        lineas: 3,
        valor: _datos.direccion,
        alCambiar: (v) => _cambiar(_datos.copyWith(direccion: v)),
      ),
      _seccionLogo(context),
    ],
  );
}
