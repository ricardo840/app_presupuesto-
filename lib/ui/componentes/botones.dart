import 'package:cupertino_ui/cupertino_ui.dart';

import '../estilo.dart';

/// Botón de acción principal: ocupa todo el ancho. Con [ocupado] muestra un
/// indicador y no responde al toque.
class BotonPrincipal extends StatelessWidget {
  const BotonPrincipal({
    super.key,
    required this.texto,
    required this.alTocar,
    this.ocupado = false,
  });

  final String texto;
  final VoidCallback? alTocar;
  final bool ocupado;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final activo = alTocar != null && !ocupado;
    return Semantics(
      button: true,
      enabled: activo,
      label: texto,
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        child: CupertinoButton(
          color: p.acento,
          disabledColor: p.borde,
          minimumSize: const Size(Espacio.toque, Espacio.toque),
          padding: const EdgeInsets.symmetric(
            horizontal: Espacio.l,
            vertical: Espacio.m,
          ),
          onPressed: activo ? alTocar : null,
          child: ocupado
              ? CupertinoActivityIndicator(color: p.textoSobreAcento)
              : Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: Estilo.negrita(context, color: p.textoSobreAcento),
                ),
        ),
      ),
    );
  }
}

/// Botón de acción de apoyo: borde y texto en el acento.
class BotonSecundario extends StatelessWidget {
  const BotonSecundario({
    super.key,
    required this.texto,
    required this.alTocar,
    this.anchoCompleto = true,
  });

  final String texto;
  final VoidCallback? alTocar;
  final bool anchoCompleto;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final boton = CupertinoButton(
      minimumSize: const Size(Espacio.toque, Espacio.toque),
      padding: const EdgeInsets.symmetric(
        horizontal: Espacio.l,
        vertical: Espacio.m,
      ),
      onPressed: alTocar,
      child: DecoratedBox(
        decoration: const BoxDecoration(),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: Estilo.negrita(context, color: p.acento),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: alTocar != null,
      label: texto,
      excludeSemantics: true,
      child: anchoCompleto
          ? SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: p.acento, width: 1.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: boton,
              ),
            )
          : boton,
    );
  }
}

/// Botón de solo icono. La [etiqueta] es obligatoria: la leen los lectores
/// de pantalla.
class BotonIcono extends StatelessWidget {
  const BotonIcono({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.alTocar,
  });

  final IconData icono;
  final String etiqueta;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    return Semantics(
      button: true,
      enabled: alTocar != null,
      label: etiqueta,
      excludeSemantics: true,
      child: CupertinoButton(
        minimumSize: const Size(Espacio.toque, Espacio.toque),
        padding: EdgeInsets.zero,
        onPressed: alTocar,
        child: Icon(icono, size: 28, color: p.acento),
      ),
    );
  }
}
