import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/claves.dart';
import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'proveedores_cobro.dart';
import 'rutas_cobro.dart';
import 'textos_cobro.dart';
import 'vistas_cobro.dart';

/// El tipo de un dato del trabajo, como se lo diría el herrero.
String nombreDeTipoDato(TipoCampo tipo) => switch (tipo) {
  TipoCampo.booleano => TextosCobro.datoSiONo,
  TipoCampo.numero => TextosCobro.datoNumero,
  TipoCampo.opcion => TextosCobro.datoLista,
};

/// El valor con que empieza, en texto.
String textoValorInicial(CampoTrabajo c) {
  final v = c.valorInicial;
  return switch (v) {
    final bool b => b ? TextosCobro.activada : TextosCobro.desactivada,
    final num n => numero(n.toDouble(), decimales: 4),
    _ => '$v',
  };
}

String _resumen(CampoTrabajo c) {
  final tipo = c.tipo == TipoCampo.opcion
      ? TextosCobro.cuantasOpciones(c.opciones.length)
      : nombreDeTipoDato(c.tipo);
  return '$tipo · ${TextosCobro.empiezaDato(textoValorInicial(c))}';
}

class PantallaDatos extends ConsumerWidget {
  const PantallaDatos({super.key});

  Future<void> _mover(
    BuildContext context,
    WidgetRef ref,
    List<CampoTrabajo> lista,
    int de,
    int a,
  ) async {
    final ids = [for (final c in lista) c.id];
    ids.insert(a, ids.removeAt(de));
    try {
      await ref.read(camposProvider).reordenar(ids);
    } on Object catch (e) {
      if (context.mounted) await avisar(context, mensajeDeError(e));
    }
  }

  void _agregar(BuildContext context) =>
      context.push('${Rutas.cobro}/${RutasCobro.datos}/${RutasCobro.nueva}');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campos = ref.watch(camposVivosProvider);
    final List<Widget> hijos;
    if (campos.hasValue && campos.requireValue.isNotEmpty) {
      final lista = campos.requireValue;
      hijos = [
        Text(TextosCobro.datosExplicacion, style: Estilo.suave(context)),
        Seccion(
          filas: [
            for (var i = 0; i < lista.length; i++)
              Row(
                children: [
                  Expanded(
                    child: FilaLista(
                      titulo: lista[i].nombre,
                      subtitulo: _resumen(lista[i]),
                      alTocar: () => context.push(
                        '${Rutas.cobro}/${RutasCobro.datos}/${lista[i].id}',
                      ),
                    ),
                  ),
                  BotonIcono(
                    icono: CupertinoIcons.arrow_up,
                    etiqueta: TextosCobro.subir(lista[i].nombre),
                    alTocar: i == 0
                        ? null
                        : () => _mover(context, ref, lista, i, i - 1),
                  ),
                  BotonIcono(
                    icono: CupertinoIcons.arrow_down,
                    etiqueta: TextosCobro.bajar(lista[i].nombre),
                    alTocar: i == lista.length - 1
                        ? null
                        : () => _mover(context, ref, lista, i, i + 1),
                  ),
                ],
              ),
          ],
        ),
      ];
    } else {
      hijos = hijosSegun<List<CampoTrabajo>>(
        campos,
        reintentar: () => ref.invalidate(camposVivosProvider),
        estaVacio: (l) => l.isEmpty,
        vacio: VistaVacia(
          icono: CupertinoIcons.list_bullet,
          texto: TextosCobro.datosVacioTexto,
          detalle: TextosCobro.datosVacioDetalle,
          etiquetaAccion: TextosCobro.agregarDato,
          alAccion: () => _agregar(context),
        ),
        datos: (_) => const [],
      );
    }
    return PantallaInterna(
      titulo: TextosCobro.datosDelTrabajo,
      accion: BotonIcono(
        icono: CupertinoIcons.add,
        etiqueta: TextosCobro.agregarDato,
        alTocar: () => _agregar(context),
      ),
      hijos: hijos,
    );
  }
}
