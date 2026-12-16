/// Lo que se manda al cliente: datos del PDF y de la imagen para WhatsApp,
/// ya escritos. Solo lee lo que el cálculo produjo; el anticipo en dinero no
/// se calcula aquí porque el dinero solo lo calcula el motor.
library;

import 'dart:typed_data';

import '../../datos/estados.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/modelos/proyecto.dart';
import '../../datos/presupuestos.dart';
import '../../motor/plantillas/registro.dart';
import '../../visual/compartir/tarjeta.dart';
import '../../visual/cortes/dibujo_cortes.dart';
import '../../visual/pdf/datos_pdf.dart';
import '../formato.dart';
import 'logica_cliente.dart';
import 'logica_plano.dart';
import 'logica_resultado.dart';
import 'textos_presupuesto.dart';

/// Qué se comparte.
enum TipoDeEnvio { pdfCliente, imagen, pdfTaller }

/// Qué ofrecer después de compartir algo para el cliente.
enum AccionTrasEnviar { ninguna, marcarEnviado, reenviar }

/// Todo lo que hace falta leer para armar el envío de una opción.
class EntradaEnvio {
  const EntradaEnvio({
    required this.proyecto,
    required this.opcion,
    required this.totalOpciones,
    required this.presupuesto,
    required this.negocio,
    required this.condiciones,
    required this.registro,
    required this.unidad,
    required this.ahora,
    this.cliente = '',
    this.ejemplo = false,
    this.montaje,
  });

  final Proyecto proyecto;
  final Opcion opcion;
  final int totalOpciones;
  final PresupuestoDeOpcion presupuesto;
  final DatosNegocio negocio;
  final Condiciones condiciones;
  final RegistroPlantillas registro;
  final UnidadMedida unidad;

  /// Del reloj; solo se usa si la opción no está congelada.
  final DateTime ahora;
  final String cliente;
  final bool ejemplo;

  /// Bytes de la foto de montaje elegida con `elegirFotoDeMontaje`.
  final Uint8List? montaje;
}

/// Nombre del archivo a compartir: `Presupuesto <folio>.pdf`.
String nombreDeArchivo(String folio, String extension) {
  final limpio = folio.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-').trim();
  return 'Presupuesto ${limpio.isEmpty ? 'borrador' : limpio}.$extension';
}

String _titulo(EntradaEnvio e) => e.totalOpciones > 1
    ? '${e.proyecto.titulo} · ${e.opcion.datos.nombre}'
    : e.proyecto.titulo;

String _porcentaje(double fraccion) {
  final p = fraccion * 100;
  final entero = p.roundToDouble();
  return (p - entero).abs() < 1e-9
      ? '${entero.toInt()} %'
      : '${numero(p, decimales: 1)} %';
}

List<(String, String)> _condiciones(Condiciones c) => [
  (TextosPresupuesto.envioAnticipo, _porcentaje(c.anticipo)),
  (
    TextosPresupuesto.envioVigencia,
    c.vigenciaDias == 1 ? '1 día' : '${c.vigenciaDias} días',
  ),
  if (c.tiempoEntrega.trim().isNotEmpty)
    (TextosPresupuesto.envioEntrega, c.tiempoEntrega.trim()),
  if (c.garantia.trim().isNotEmpty)
    (TextosPresupuesto.envioGarantia, c.garantia.trim()),
  if (c.notas.trim().isNotEmpty) (TextosPresupuesto.envioNotas, c.notas.trim()),
];

/// Hoja del taller: plano de armado, lista de compra y cortes por tramo.
PaginaInternaPdf? _interna(EntradaEnvio e) {
  final entrada = e.presupuesto.entrada;
  final medicion = e.presupuesto.resultado.medicion;
  if (entrada == null || medicion == null) return null;
  final armado = planoDelTrabajo(
    presupuesto: e.presupuesto,
    hayErrores: false,
    catalogo: entrada.catalogo,
    unidad: e.unidad,
    armado: true,
  );
  final lista = armarListaDeCompra(medicion, entrada.catalogo);
  final cortes = armarCortes(medicion, entrada.catalogo, e.unidad);
  final modelo = e.presupuesto.resultado.modelo;
  return PaginaInternaPdf(
    armado: armado?.plano,
    tramos: modelo == null
        ? const []
        : dibujarTramos(modelo, medicion, entrada.catalogo),
    esquinas: modelo == null
        ? const []
        : esquinasInglete(modelo, entrada.catalogo),
    escribirMedida: (mm) => medida(mm, unidad: e.unidad),
    tablas: [
      TablaPdf(
        titulo: TextosPresupuesto.envioListaCompra,
        columnas: const ['Material', 'Comprar', 'Usado', 'Peso', 'Costo'],
        filas: [
          for (final f in lista.filas)
            [f.nombre, f.comprar, f.usado, f.kg, f.costo],
          ['Total', '', '', lista.pesoTotal, lista.totalMaterial],
        ],
      ),
      TablaPdf(
        titulo: TextosPresupuesto.envioCortes,
        columnas: const ['Perfil', 'Tramo', 'Piezas', 'Sobrante'],
        filas: [
          for (final p in cortes)
            for (final t in p.tramos)
              [p.nombre, t.titulo, t.piezas, t.sobrante],
        ],
      ),
    ],
  );
}

/// Los datos del PDF. La hoja del taller solo va con [conHojaTaller].
DatosPdf armarDatosPdf(EntradaEnvio e, {bool conHojaTaller = false}) {
  final pres = e.presupuesto.presentacion!;
  final n = e.negocio;
  final modelo = e.presupuesto.resultado.modelo;
  final entrada = e.presupuesto.entrada;
  final plano = e.montaje != null || modelo == null || entrada == null
      ? null
      : planoParaCliente(modelo, entrada.catalogo, e.unidad)?.plano;
  return DatosPdf(
    negocio: n.nombre,
    contacto: [
      for (final t in [n.responsable, n.telefono, n.correo, n.direccion])
        if (t.trim().isNotEmpty) t.trim(),
    ],
    logo: n.logoPng,
    folio: e.proyecto.folio,
    fecha: fechaLarga(e.presupuesto.congeladoEn ?? e.ahora),
    cliente: e.cliente,
    lugar: e.proyecto.direccionObra ?? '',
    titulo: _titulo(e),
    descripcion:
        descripcionDelTrabajo(e.presupuesto, e.registro, e.unidad) ?? '',
    plano: plano,
    montaje: e.montaje,
    presentacion: pres,
    escribirDinero: dinero,
    condiciones: _condiciones(e.condiciones),
    ejemplo: e.ejemplo,
    interna: conHojaTaller ? _interna(e) : null,
  );
}

/// Los datos de la imagen para WhatsApp.
DatosTarjeta armarDatosTarjeta(EntradaEnvio e) {
  final modelo = e.presupuesto.resultado.modelo;
  final entrada = e.presupuesto.entrada;
  return DatosTarjeta(
    negocio: e.negocio.nombre,
    titulo: _titulo(e),
    total: dinero(e.presupuesto.presentacion!.total),
    plano: e.montaje != null || modelo == null || entrada == null
        ? null
        : planoParaCliente(modelo, entrada.catalogo, e.unidad)?.plano,
    montaje: e.montaje,
    ejemplo: e.ejemplo,
  );
}

/// Después de compartir para el cliente: en borrador se ofrece marcar como
/// enviado; en un trabajo ya enviado, congelar la opción nueva.
AccionTrasEnviar accionTrasEnviar(
  EstadoTrabajo? estado,
  bool opcionCongelada,
) => switch (estado) {
  EstadoTrabajo.borrador => AccionTrasEnviar.marcarEnviado,
  EstadoTrabajo.enviado when !opcionCongelada => AccionTrasEnviar.reenviar,
  _ => AccionTrasEnviar.ninguna,
};
