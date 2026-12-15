import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import '../componentes/componentes.dart';
import '../textos.dart';
import 'proveedores_cobro.dart';
import 'rutas_cobro.dart';
import 'textos_cobro.dart';

class PantallaCobro extends ConsumerWidget {
  const PantallaCobro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formas = ref.watch(formasVivasProvider);
    final tipos = ref.watch(tiposPorFormaProvider).value ?? const {};
    final nTarifas = ref.watch(tarifasVivasProvider).value?.length;
    final nDatos = ref.watch(camposVivosProvider).value?.length;
    return Pantalla(
      titulo: Textos.tituloCobro,
      hijos: [
        VistaDeAsync(
          valor: formas,
          alReintentar: () => ref.invalidate(formasVivasProvider),
          estaVacio: (l) => l.isEmpty,
          vacio: const VistaVacia(
            icono: CupertinoIcons.money_dollar_circle,
            texto: Textos.cobroVacioTexto,
            detalle: Textos.cobroVacioDetalle,
          ),
          construir: (_, l) => Seccion(
            titulo: Textos.formasDeCobrar(l.length),
            filas: [
              for (final f in l)
                // TODO(F4-T7): editor
                FilaLista(
                  titulo: f.receta.nombre,
                  subtitulo: tipos[f.receta.clave] == null
                      ? TextosCobro.sinTipoDeTrabajo
                      : TextosCobro.seUsaEn(tipos[f.receta.clave]!),
                  ejemplo: f.esEjemplo,
                ),
            ],
          ),
        ),
        Seccion(
          titulo: TextosCobro.seccionPrecios,
          filas: [
            FilaLista(
              titulo: TextosCobro.tarifas,
              valor: nTarifas == null
                  ? null
                  : TextosCobro.cuantasTarifas(nTarifas),
              alTocar: () =>
                  context.push('${Rutas.cobro}/${RutasCobro.tarifas}'),
            ),
            FilaLista(
              titulo: TextosCobro.datosDelTrabajo,
              valor: nDatos == null ? null : TextosCobro.cuantosDatos(nDatos),
              alTocar: () => context.push('${Rutas.cobro}/${RutasCobro.datos}'),
            ),
          ],
        ),
      ],
    );
  }
}
