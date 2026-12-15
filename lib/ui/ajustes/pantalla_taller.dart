import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/repositorios/ajustes.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import 'apoyo_ajustes.dart';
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
    ],
  );
}
