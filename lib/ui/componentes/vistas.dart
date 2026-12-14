import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../estilo.dart';
import '../textos.dart';
import 'botones.dart';

/// Marca de datos de muestra: nada inventado se muestra como real.
class EtiquetaEjemplo extends StatelessWidget {
  const EtiquetaEjemplo({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: p.aviso, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Espacio.s,
          vertical: Espacio.xs,
        ),
        child: Text(
          Textos.ejemplo,
          style: Estilo.chica(
            context,
            color: p.aviso,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// Advertencia o error en una línea, con icono.
class AvisoLinea extends StatelessWidget {
  const AvisoLinea({super.key, required this.texto, this.esError = false});

  final String texto;
  final bool esError;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final color = esError ? p.error : p.aviso;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          esError
              ? CupertinoIcons.exclamationmark_circle_fill
              : CupertinoIcons.exclamationmark_triangle_fill,
          size: 22,
          color: color,
        ),
        const SizedBox(width: Espacio.s),
        Expanded(
          child: Text(texto, style: Estilo.base(context, color: color)),
        ),
      ],
    );
  }
}

class VistaCargando extends StatelessWidget {
  const VistaCargando({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: Textos.cargando,
    child: const Center(
      child: Padding(
        padding: EdgeInsets.all(Espacio.xl),
        child: CupertinoActivityIndicator(radius: 16),
      ),
    ),
  );
}

/// Sin datos todavía: icono, qué pasa y, si hay, la acción para empezar.
class VistaVacia extends StatelessWidget {
  const VistaVacia({
    super.key,
    required this.icono,
    required this.texto,
    this.detalle,
    this.etiquetaAccion,
    this.alAccion,
  });

  final IconData icono;
  final String texto;
  final String? detalle;
  final String? etiquetaAccion;
  final VoidCallback? alAccion;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Espacio.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 56, color: p.textoSuave),
            const SizedBox(height: Espacio.l),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: Estilo.negrita(context),
            ),
            if (detalle != null) ...[
              const SizedBox(height: Espacio.s),
              Text(
                detalle!,
                textAlign: TextAlign.center,
                style: Estilo.suave(context),
              ),
            ],
            if (etiquetaAccion != null && alAccion != null) ...[
              const SizedBox(height: Espacio.xl),
              BotonPrincipal(texto: etiquetaAccion!, alTocar: alAccion),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error con su mensaje, el código técnico en letra chica (si se da) y la
/// acción para salir del paso.
class VistaError extends StatelessWidget {
  const VistaError({
    super.key,
    required this.mensaje,
    this.codigo,
    this.etiquetaAccion,
    this.alAccion,
  });

  final String mensaje;

  /// Dato técnico para quien da soporte; va en letra chica.
  final String? codigo;
  final String? etiquetaAccion;
  final VoidCallback? alAccion;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Espacio.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CupertinoIcons.exclamationmark_circle,
              size: 56,
              color: p.error,
            ),
            const SizedBox(height: Espacio.l),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: Estilo.base(context),
            ),
            if (codigo != null) ...[
              const SizedBox(height: Espacio.s),
              Text(
                codigo!,
                textAlign: TextAlign.center,
                style: Estilo.chica(context),
              ),
            ],
            if (etiquetaAccion != null && alAccion != null) ...[
              const SizedBox(height: Espacio.xl),
              BotonPrincipal(texto: etiquetaAccion!, alTocar: alAccion),
            ],
          ],
        ),
      ),
    );
  }
}

/// Resuelve un `AsyncValue` con las tres vistas: cargando, vacío y error.
class VistaDeAsync<T> extends StatelessWidget {
  const VistaDeAsync({
    super.key,
    required this.valor,
    required this.construir,
    this.estaVacio,
    this.vacio,
    this.alReintentar,
  });

  final AsyncValue<T> valor;
  final Widget Function(BuildContext context, T datos) construir;

  /// Cuándo los datos cuentan como vacíos (por omisión, nunca).
  final bool Function(T datos)? estaVacio;
  final Widget? vacio;
  final VoidCallback? alReintentar;

  @override
  Widget build(BuildContext context) {
    if (valor.hasValue) {
      final datos = valor.requireValue;
      if (vacio != null && (estaVacio?.call(datos) ?? false)) return vacio!;
      return construir(context, datos);
    }
    if (valor.hasError) {
      return VistaError(
        mensaje: mensajeDeError(valor.error!),
        etiquetaAccion: alReintentar == null ? null : Textos.reintentar,
        alAccion: alReintentar,
      );
    }
    return const VistaCargando();
  }
}
