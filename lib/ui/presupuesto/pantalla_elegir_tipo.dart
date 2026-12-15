/// Elegir el tipo de trabajo: una tarjeta grande por plantilla, con un dibujo
/// sencillo.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../motor/plantillas/plantilla.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import 'proveedores_presupuesto.dart';
import 'rutas_presupuesto.dart';
import 'textos_presupuesto.dart';

class PantallaElegirTipo extends ConsumerWidget {
  const PantallaElegirTipo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plantillas = ref.watch(registroPlantillasProvider).todas;
    return PantallaInterna(
      titulo: TextosPresupuesto.tituloNuevo,
      hijos: [
        Text(TextosPresupuesto.elegirTipo, style: Estilo.suave(context)),
        for (final p in plantillas) _TarjetaTipo(plantilla: p),
      ],
    );
  }
}

/// El trabajo libre se captura en otra pantalla que aún no existe.
// TODO(F4-T6): abrir el formulario del trabajo libre.
bool _estaDisponible(Plantilla p) =>
    p.esquema.every((d) => d.tipo != TipoParametro.lista);

class _TarjetaTipo extends StatelessWidget {
  const _TarjetaTipo({required this.plantilla});

  final Plantilla plantilla;

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final disponible = _estaDisponible(plantilla);
    final contenido = DecoratedBox(
      decoration: BoxDecoration(
        color: p.superficie,
        border: Border.all(color: p.borde),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 112),
        child: Padding(
          padding: const EdgeInsets.all(Espacio.l),
          child: Row(
            children: [
              SizedBox(
                width: 88,
                height: 72,
                child: CustomPaint(
                  painter: _Dibujo(plantilla.id, p.acento, p.texto),
                ),
              ),
              const SizedBox(width: Espacio.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plantilla.nombre, style: Estilo.negrita(context)),
                    if (!disponible)
                      Text(
                        TextosPresupuesto.muyPronto,
                        style: Estilo.suave(context),
                      ),
                  ],
                ),
              ),
              if (disponible)
                Icon(
                  CupertinoIcons.chevron_forward,
                  size: 20,
                  color: p.textoSuave,
                ),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: disponible,
      enabled: disponible,
      label: disponible
          ? plantilla.nombre
          : '${plantilla.nombre}, ${TextosPresupuesto.muyPronto}',
      excludeSemantics: true,
      child: disponible
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  context.push(RutasPresupuesto.formularioNuevo(plantilla.id)),
              child: contenido,
            )
          : contenido,
    );
  }
}

/// Dibujo esquemático de cada tipo: reja, portón de dos hojas, piezas sueltas
/// y uno genérico para lo que no tenga el suyo.
class _Dibujo extends CustomPainter {
  _Dibujo(this.id, this.acento, this.trazo);

  final String id;
  final Color acento;
  final Color trazo;

  @override
  void paint(Canvas canvas, Size size) {
    final linea = Paint()
      ..color = trazo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final relleno = Paint()
      ..color = acento
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final w = size.width;
    final h = size.height;
    switch (id) {
      case 'reja_ventana':
        canvas.drawRect(Rect.fromLTWH(2, 2, w - 4, h - 4), linea);
        for (var i = 1; i < 6; i++) {
          final x = 2 + (w - 4) * i / 6;
          canvas.drawLine(Offset(x, 2), Offset(x, h - 2), relleno);
        }
        canvas.drawLine(Offset(2, h / 2), Offset(w - 2, h / 2), linea);
      case 'porton_abatible':
        for (final x0 in [2.0, w / 2 + 2]) {
          final ancho = w / 2 - 4;
          canvas.drawRect(Rect.fromLTWH(x0, 2, ancho, h - 4), linea);
          canvas.drawRect(
            Rect.fromLTWH(x0, h * 0.55, ancho, h * 0.45 - 2),
            relleno,
          );
          for (var i = 1; i < 3; i++) {
            final x = x0 + ancho * i / 3;
            canvas.drawLine(Offset(x, 2), Offset(x, h * 0.55), relleno);
          }
        }
      case 'libre':
        // Piezas sueltas: barras de distinto largo.
        const largos = [0.9, 0.6, 0.75, 0.45];
        for (var i = 0; i < largos.length; i++) {
          final y = h * (i + 0.5) / largos.length;
          canvas.drawLine(
            Offset(4, y),
            Offset(4 + (w - 8) * largos[i], y),
            i.isEven ? linea : relleno,
          );
        }
      default:
        // Un tipo nuevo sin dibujo propio: un marco con una cruz.
        canvas.drawRect(Rect.fromLTWH(2, 2, w - 4, h - 4), linea);
        canvas.drawLine(const Offset(2, 2), Offset(w - 2, h - 2), relleno);
        canvas.drawLine(Offset(w - 2, 2), Offset(2, h - 2), relleno);
    }
  }

  @override
  bool shouldRepaint(_Dibujo viejo) =>
      viejo.id != id || viejo.acento != acento || viejo.trazo != trazo;
}
