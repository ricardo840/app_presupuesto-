/// Pestaña "Armado" del resultado: el plano con las piezas marcadas y, debajo,
/// la lista de marcas en filas grandes.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../visual/plano/armado.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import 'logica_plano.dart';
import 'textos_presupuesto.dart';
import 'vista_plano.dart';

/// Lo que dice cada fila de la lista, ya en palabras del taller.
({String titulo, String? material, String detalle}) textosDeMarca(
  MarcaArmado m,
) {
  final partes = [
    TextosPresupuesto.armadoPiezas(m.cantidad),
    if (m.largo != null) m.largo!,
    if (m.corte != null) m.corte!,
  ];
  return (
    titulo: m.marca == null ? m.nombre : '${m.marca} · ${m.nombre}',
    material: m.material,
    detalle: partes.join(' · '),
  );
}

/// Plano de armado con zoom y la lista de marcas.
class VistaArmado extends StatelessWidget {
  const VistaArmado({super.key, required this.dibujo});

  final PlanoDelTrabajo dibujo;

  @override
  Widget build(BuildContext context) {
    final marcas = dibujo.plano.marcas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlanoGrande(dibujo: dibujo),
        const SizedBox(height: Espacio.l),
        Seccion(
          titulo: TextosPresupuesto.armadoTitulo,
          filas: [for (final m in marcas) _FilaMarca(marca: m)],
        ),
      ],
    );
  }
}

class _FilaMarca extends StatelessWidget {
  const _FilaMarca({required this.marca});

  final MarcaArmado marca;

  @override
  Widget build(BuildContext context) {
    final t = textosDeMarca(marca);
    return Semantics(
      container: true,
      label: '${t.titulo}. ${t.material}. ${t.detalle}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Espacio.l,
          vertical: Espacio.m,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.titulo, style: Estilo.negrita(context)),
            if (t.material != null)
              Text(t.material!, style: Estilo.base(context)),
            Text(t.detalle, style: Estilo.chica(context)),
          ],
        ),
      ),
    );
  }
}
