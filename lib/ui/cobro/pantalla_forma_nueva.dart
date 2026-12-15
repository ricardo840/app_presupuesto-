import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../motor/recetas/nombres.dart';
import '../../motor/recetas/receta.dart';
import '../componentes/componentes.dart';
import '../textos.dart';
import 'nombres_cobro.dart';
import 'proveedores_cobro.dart';
import 'rutas_cobro.dart';
import 'textos_cobro.dart';
import 'vistas_cobro.dart';

/// Crear una forma de cobrar, en blanco o como copia de otra.
class PantallaFormaNueva extends ConsumerStatefulWidget {
  const PantallaFormaNueva({super.key});

  @override
  ConsumerState<PantallaFormaNueva> createState() => _PantallaFormaNuevaState();
}

class _PantallaFormaNuevaState extends ConsumerState<PantallaFormaNueva> {
  String _nombre = '';
  String _copiaDe = '';
  bool _intento = false;
  bool _creando = false;

  Future<void> _crear() async {
    final formas = ref.read(formasConArchivadasProvider).value ?? const [];
    final problema = _problema(formas);
    if (problema != null) {
      setState(() => _intento = true);
      return;
    }
    setState(() => _creando = true);
    try {
      final tarifas = await ref.read(tarifasProvider).listar();
      final campos = await ref.read(camposProvider).listar();
      final ocupadas = {
        ...clavesOcupadas(tarifas: tarifas, campos: campos, formas: formas),
        for (final f in formas) f.receta.clave,
      };
      final clave = clavePara(_nombre.trim(), ocupadas);
      final origen = formas
          .where((f) => f.receta.clave == _copiaDe)
          .map((f) => f.receta)
          .firstOrNull;
      final nueva = Receta(
        clave: clave,
        nombre: _nombre.trim(),
        descripcion: origen?.descripcion ?? '',
        redondeoTotal: origen?.redondeoTotal ?? const RedondeoTotal(),
        conceptos: origen?.conceptos ?? const [],
      );
      await ref.read(recetasProvider).guardar(nueva);
      if (!mounted) return;
      context.pushReplacement('${Rutas.cobro}/${RutasCobro.formas}/$clave');
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _creando = false);
      await avisar(context, mensajeDeError(e));
    }
  }

  String? _problema(List<RecetaGuardada> formas) {
    if (_nombre.trim().isEmpty) return TextosCobro.faltaNombreForma;
    final t = _nombre.trim().toLowerCase();
    if (formas.any((f) => f.receta.nombre.trim().toLowerCase() == t)) {
      return TextosCobro.nombreFormaRepetido;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final formas = ref.watch(formasConArchivadasProvider);
    final lista = formas.value ?? const [];
    return SalidaProtegida(
      hayCambios: _nombre.isNotEmpty,
      construir: (context, salir) => PantallaInterna(
        titulo: TextosCobro.formaNueva,
        pie: BotonPrincipal(
          texto: TextosCobro.crear,
          ocupado: _creando,
          alTocar: formas.hasValue ? _crear : null,
        ),
        hijos: [
          CampoTexto(
            key: const Key('campo_nombre'),
            etiqueta: TextosCobro.nombre,
            valor: _nombre,
            error: _intento ? _problema(lista) : null,
            alCambiar: (v) => setState(() => _nombre = v),
          ),
          CampoOpciones<String>(
            key: const Key('campo_copia'),
            etiqueta: TextosCobro.comoEmpezar,
            opciones: [
              const OpcionCampo('', TextosCobro.enBlanco),
              for (final f in lista)
                OpcionCampo(
                  f.receta.clave,
                  TextosCobro.copiaDe(f.receta.nombre),
                ),
            ],
            valor: _copiaDe,
            maximoVisibles: 3,
            alCambiar: (v) => setState(() => _copiaDe = v),
          ),
        ],
      ),
    );
  }
}
