import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import '../../datos/modelos/configuracion.dart';
import '../componentes/componentes.dart';
import 'proveedores_cobro.dart';
import 'rutas_cobro.dart';
import 'textos_cobro.dart';
import 'unidades_cobro.dart';
import 'vistas_cobro.dart';

/// Pasar de las tarifas a más de esto muestra el buscador.
const int _tarifasParaBuscar = 10;

class PantallaTarifas extends ConsumerStatefulWidget {
  const PantallaTarifas({super.key});

  @override
  ConsumerState<PantallaTarifas> createState() => _PantallaTarifasState();
}

class _PantallaTarifasState extends ConsumerState<PantallaTarifas> {
  String _busqueda = '';

  void _agregar() =>
      context.push('${Rutas.cobro}/${RutasCobro.tarifas}/${RutasCobro.nueva}');

  List<Widget> _lista(List<Tarifa> todas) {
    final q = _busqueda.trim().toLowerCase();
    final vistas = [
      for (final t in todas)
        if (q.isEmpty || t.nombre.toLowerCase().contains(q)) t,
    ];
    return [
      if (todas.any((t) => t.esEjemplo))
        const AvisoLinea(texto: TextosCobro.avisoTarifasEjemplo),
      if (todas.length > _tarifasParaBuscar)
        Buscador(
          sugerencia: TextosCobro.buscarTarifa,
          alCambiar: (v) => setState(() => _busqueda = v),
        ),
      if (vistas.isEmpty)
        const VistaVacia(
          icono: CupertinoIcons.search,
          texto: TextosCobro.sinCoincidencias,
        )
      else
        Seccion(
          filas: [
            for (final t in vistas)
              FilaLista(
                titulo: t.nombre,
                valor: textoValorTarifa(t),
                ejemplo: t.esEjemplo,
                alTocar: () => context.push(
                  '${Rutas.cobro}/${RutasCobro.tarifas}/${t.id}',
                ),
              ),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tarifas = ref.watch(tarifasVivasProvider);
    return PantallaInterna(
      titulo: TextosCobro.tarifas,
      accion: BotonIcono(
        icono: CupertinoIcons.add,
        etiqueta: TextosCobro.agregarTarifa,
        alTocar: _agregar,
      ),
      hijos: hijosSegun(
        tarifas,
        reintentar: () => ref.invalidate(tarifasVivasProvider),
        estaVacio: (l) => l.isEmpty,
        vacio: VistaVacia(
          icono: CupertinoIcons.money_dollar_circle,
          texto: TextosCobro.tarifasVacioTexto,
          detalle: TextosCobro.tarifasVacioDetalle,
          etiquetaAccion: TextosCobro.agregarTarifa,
          alAccion: _agregar,
        ),
        datos: _lista,
      ),
    );
  }
}
