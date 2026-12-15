import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../presupuesto/proveedores_presupuesto.dart'
    show registroPlantillasProvider;
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';
import 'muestras_cobro.dart' show tiposDeTrabajoProvider;
import 'proveedores_cobro.dart';
import 'rutas_cobro.dart';
import 'textos_cobro.dart';

class PantallaCobro extends ConsumerWidget {
  const PantallaCobro({super.key});

  Future<void> _asignar(
    BuildContext context,
    WidgetRef ref,
    String plantilla,
    RecetaGuardada forma,
  ) async {
    try {
      await ref.read(recetasProvider).asignar(plantilla, forma.receta.clave);
      ref.invalidate(asignacionesProvider);
      ref.invalidate(tiposPorFormaProvider);
      if (!context.mounted) return;
      final tipos = ref.read(tiposDeTrabajoProvider);
      await avisar(
        context,
        TextosCobro.asignada(
          tipos[plantilla] ?? plantilla,
          forma.receta.nombre,
        ),
      );
    } on Object catch (e) {
      if (context.mounted) await avisar(context, mensajeDeError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formas = ref.watch(formasVivasProvider);
    final todasAv = ref.watch(formasConArchivadasProvider);
    final tiposAv = ref.watch(tiposPorFormaProvider);
    final asignadasAv = ref.watch(asignacionesProvider);
    final tipos = tiposAv.value ?? const {};
    final asignadas = asignadasAv.value ?? const {};
    final nTarifas = ref.watch(tarifasVivasProvider).value?.length;
    final nDatos = ref.watch(camposVivosProvider).value?.length;
    final archivadas = [
      for (final f in todasAv.value ?? const <RecetaGuardada>[])
        if (f.archivada) f,
    ];
    void abrir(RecetaGuardada f) =>
        context.push('${Rutas.cobro}/${RutasCobro.formas}/${f.receta.clave}');
    return Pantalla(
      titulo: Textos.tituloCobro,
      accion: BotonIcono(
        icono: CupertinoIcons.add,
        etiqueta: TextosCobro.nuevaForma,
        alTocar: () => context.push(
          '${Rutas.cobro}/${RutasCobro.formas}/${RutasCobro.nueva}',
        ),
      ),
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
                FilaLista(
                  titulo: f.receta.nombre,
                  // Mientras no se sabe dónde se usa, no se dice nada.
                  subtitulo: !tiposAv.hasValue
                      ? null
                      : (tipos[f.receta.clave] == null
                            ? TextosCobro.sinTipoDeTrabajo
                            : TextosCobro.seUsaEn(tipos[f.receta.clave]!)),
                  ejemplo: f.esEjemplo,
                  alTocar: () => abrir(f),
                ),
            ],
          ),
        ),
        if (formas.hasValue && formas.requireValue.isNotEmpty)
          if (asignadasAv.hasError)
            VistaError(
              mensaje: mensajeDeError(asignadasAv.error!),
              etiquetaAccion: Textos.reintentar,
              alAccion: () => ref.invalidate(asignacionesProvider),
            )
          else if (!asignadasAv.hasValue)
            const VistaCargando()
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      TextosCobro.seccionAsignacion,
                      style: Estilo.negrita(context),
                    ),
                  ),
                ),
                for (final p
                    in ref.watch(registroPlantillasProvider).todas) ...[
                  CampoOpciones<String>(
                    key: Key('asignar_${p.id}'),
                    etiqueta: p.nombre,
                    opciones: [
                      for (final f in formas.requireValue)
                        OpcionCampo(f.receta.clave, f.receta.nombre),
                    ],
                    valor: asignadas[p.id],
                    maximoVisibles: 3,
                    alCambiar: (v) => _asignar(
                      context,
                      ref,
                      p.id,
                      formas.requireValue.firstWhere(
                        (f) => f.receta.clave == v,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
        if (todasAv.hasError)
          VistaError(
            mensaje: mensajeDeError(todasAv.error!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () => ref.invalidate(formasConArchivadasProvider),
          ),
        if (archivadas.isNotEmpty)
          Seccion(
            titulo: TextosCobro.seccionArchivadas,
            filas: [
              for (final f in archivadas)
                FilaLista(titulo: f.receta.nombre, alTocar: () => abrir(f)),
            ],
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
            FilaLista(
              titulo: TextosCobro.compararFormas,
              alTocar: () =>
                  context.push('${Rutas.cobro}/${RutasCobro.comparar}'),
            ),
          ],
        ),
      ],
    );
  }
}
