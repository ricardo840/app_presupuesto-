import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/modelos/configuracion.dart';
import '../../visual/plano/pintor_plano.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'logica_cliente.dart';
import 'proveedores_presupuesto.dart';
import 'proveedores_resultado.dart';
import 'textos_presupuesto.dart';
import 'vista_plano.dart';
import 'vistas_resultado.dart' show SelectorPestanas;

/// Modo cliente: pantalla completa y limpia con el plano, la descripción y el
/// precio de cada opción. Solo se sale con un gesto deliberado: mantener
/// presionado "Salir". El botón atrás no saca.
class PantallaCliente extends ConsumerStatefulWidget {
  const PantallaCliente({
    super.key,
    required this.proyecto,
    this.opcionInicial,
  });

  final int proyecto;
  final int? opcionInicial;

  @override
  ConsumerState<PantallaCliente> createState() => _EstadoCliente();
}

class _EstadoCliente extends ConsumerState<PantallaCliente> {
  PageController? _controlador;
  Timer? _temporizador;
  bool _aviso = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    _controlador?.dispose();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  void _mostrarAviso() {
    _temporizador?.cancel();
    setState(() => _aviso = true);
    _temporizador = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _aviso = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final datos = ref.watch(opcionesParaClienteProvider(widget.proyecto));
    final unidad = ref.watch(unidadMedidaProvider).value ?? unidadPorDefecto;
    final registro = ref.watch(registroPlantillasProvider);
    final materiales =
        ref.watch(materialesActivosProvider).value ??
        const <ArticuloGuardado>[];
    final tarifas =
        ref.watch(tarifasDelResultadoProvider).value ?? const <Tarifa>[];
    final formas =
        ref.watch(formasDeCobrarDisponiblesProvider).value ??
        const <RecetaGuardada>[];

    Widget cuerpo;
    if (datos.hasError) {
      cuerpo = VistaError(mensaje: mensajeDeError(datos.error!));
    } else if (!datos.hasValue) {
      cuerpo = const VistaCargando();
    } else {
      final paginas = armarPaginasCliente(
        tituloTrabajo: datos.requireValue.titulo,
        opciones: datos.requireValue.opciones,
        fotos: datos.requireValue.fotos,
        registro: registro,
        unidad: unidad,
        esEjemplo: (x) => usaDatosDeEjemplo(
          x,
          materiales: materiales,
          tarifas: tarifas,
          formas: formas,
        ),
      );
      if (paginas.isEmpty) {
        cuerpo = Center(
          child: Text(
            TextosPresupuesto.clienteSinNada,
            style: Estilo.suave(context),
          ),
        );
      } else {
        _controlador ??= PageController(
          initialPage: paginaInicial(paginas, widget.opcionInicial),
        );
        cuerpo = PageView(
          controller: _controlador,
          children: [
            for (final x in paginas)
              _Pagina(
                pagina: x,
                carpetaFotos: ref.watch(carpetasProvider).value?.fotos,
              ),
          ],
        );
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _mostrarAviso();
      },
      child: CupertinoPageScaffold(
        backgroundColor: p.fondo,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: cuerpo),
              Positioned(
                top: 0,
                right: 0,
                child: _BotonSalir(
                  alTocar: _mostrarAviso,
                  alMantener: () => Navigator.of(context).pop(),
                ),
              ),
              if (_aviso)
                Positioned(
                  left: Espacio.l,
                  right: Espacio.l,
                  bottom: Espacio.l,
                  child: Semantics(
                    liveRegion: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.texto,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(Espacio.m),
                        child: Text(
                          TextosPresupuesto.clienteAvisoSalir,
                          textAlign: TextAlign.center,
                          style: Estilo.base(context, color: p.fondo),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pequeño y discreto, pero con zona de toque de 48 px.
class _BotonSalir extends StatelessWidget {
  const _BotonSalir({required this.alTocar, required this.alMantener});

  final VoidCallback alTocar;
  final VoidCallback alMantener;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: TextosPresupuesto.clienteSalir,
    hint: TextosPresupuesto.clienteAvisoSalir,
    excludeSemantics: true,
    onLongPress: alMantener,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: alTocar,
      onLongPress: alMantener,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: Espacio.toque,
          minHeight: Espacio.toque,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espacio.m),
            child: Text(
              TextosPresupuesto.clienteSalir,
              style: Estilo.chica(
                context,
                color: Paleta.de(context).textoSuave,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Pagina extends StatefulWidget {
  const _Pagina({required this.pagina, this.carpetaFotos});

  final PaginaCliente pagina;
  final Directory? carpetaFotos;

  @override
  State<_Pagina> createState() => _EstadoPagina();
}

class _EstadoPagina extends State<_Pagina> {
  /// Con montaje, la página arranca en la foto.
  bool _foto = true;

  @override
  Widget build(BuildContext context) {
    final pagina = widget.pagina;
    final alto = MediaQuery.sizeOf(context).height;
    final plano = pagina.plano;
    final ruta = pagina.rutaMontaje;
    final carpeta = widget.carpetaFotos;
    final hayFoto = ruta != null && carpeta != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Espacio.l,
        Espacio.s,
        Espacio.l,
        Espacio.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Deja libre la esquina del botón "Salir".
          Padding(
            padding: const EdgeInsets.only(right: Espacio.toque + Espacio.s),
            child: Row(
              children: [
                if (pagina.etiquetaOpcion != null)
                  Flexible(
                    child: Text(
                      '${pagina.etiquetaOpcion} · ${pagina.nombreOpcion}',
                      style: Estilo.suave(context),
                    ),
                  ),
                if (pagina.esEjemplo) ...[
                  const SizedBox(width: Espacio.s),
                  const EtiquetaEjemplo(),
                ],
              ],
            ),
          ),
          const SizedBox(height: Espacio.s),
          if (hayFoto && plano != null) ...[
            SelectorPestanas(
              etiquetas: const [
                TextosPresupuesto.clienteFoto,
                TextosPresupuesto.clientePlano,
              ],
              elegida: _foto ? 0 : 1,
              alElegir: (i) => setState(() => _foto = i == 0),
            ),
            const SizedBox(height: Espacio.s),
          ],
          Expanded(
            child: hayFoto && (_foto || plano == null)
                ? Image.file(
                    File('${carpeta.path}/$ruta'),
                    key: const Key('montaje_cliente'),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  )
                : plano == null
                ? const SizedBox.shrink()
                : Semantics(
                    label: plano.descripcion,
                    image: true,
                    excludeSemantics: true,
                    // Sobre una tarjeta, como en el resultado: el fondo de
                    // los textos de las cotas es el de la tarjeta.
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Paleta.de(context).superficie,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(Espacio.m),
                        child: CustomPaint(
                          key: const Key('plano_cliente'),
                          painter: PintorPlano(
                            plano: plano.plano,
                            estilo: estiloDelPlano(context),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: Espacio.m),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: alto * 0.45),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(pagina.titulo, style: Estilo.titulo(context)),
                  if (pagina.descripcion != null) ...[
                    const SizedBox(height: Espacio.xs),
                    Text(pagina.descripcion!, style: Estilo.suave(context)),
                  ],
                  const SizedBox(height: Espacio.s),
                  Semantics(
                    label:
                        '${TextosPresupuesto.resultadoTotal}: ${pagina.total}',
                    excludeSemantics: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(pagina.total, style: Estilo.numero(context)),
                    ),
                  ),
                  for (final r in pagina.renglones)
                    Padding(
                      padding: const EdgeInsets.only(top: Espacio.xs),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(r.nombre, style: Estilo.base(context)),
                          ),
                          Text(r.monto, style: Estilo.base(context)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
