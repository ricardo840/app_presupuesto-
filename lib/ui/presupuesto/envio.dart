/// Enviar el presupuesto: arma el PDF o la imagen, lo escribe en la carpeta
/// temporal y abre la hoja de compartir. La lógica de qué lleva cada cosa
/// está en `logica_envio.dart`.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/capacidades/compartidor.dart';
import '../../app/proveedores.dart';
import '../../visual/compartir/tarjeta.dart';
import '../../visual/pdf/construir_pdf.dart';
import '../../visual/plano/pintor_plano.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/repositorios/ajustes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'estado_edicion.dart';
import 'logica_cliente.dart';
import 'logica_envio.dart';
import 'proveedores_presupuesto.dart';
import 'proveedores_resultado.dart';
import 'textos_presupuesto.dart';

/// Plano de la tarjeta: la paleta clara del PDF con letra para 1080 px.
const EstiloPlano _estiloTarjeta = EstiloPlano(
  perfil: Color(0xFF475467),
  lamina: Color(0xFFB9C2CF),
  contorno: Color(0xFF1B2430),
  cota: Color(0xFFB5430A),
  texto: Color(0xFF1B2430),
  fondo: Color(0xFFF2F4F7),
  familiaLetra: Estilo.familia,
  tamanoTexto: 24,
);

/// La hoja con las tres maneras de enviar; `null` si se cancela.
Future<TipoDeEnvio?> elegirTipoDeEnvio(BuildContext context) =>
    showCupertinoModalPopup<TipoDeEnvio>(
      context: context,
      builder: (c) => CupertinoActionSheet(
        title: const Text(TextosPresupuesto.enviarAlCliente),
        actions: [
          for (final (tipo, texto) in const [
            (TipoDeEnvio.pdfCliente, TextosPresupuesto.enviarPdfCliente),
            (TipoDeEnvio.imagen, TextosPresupuesto.enviarImagen),
            (TipoDeEnvio.pdfTaller, TextosPresupuesto.enviarPdfTaller),
          ])
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(c).pop(tipo),
              child: Text(texto),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(c).pop(),
          child: const Text(Textos.cancelar),
        ),
      ),
    );

/// Lee lo que hace falta de la base y de Ajustes.
Future<EntradaEnvio> _leerEntrada(WidgetRef ref, EstadoEdicion e) async {
  final proyectos = ref.read(proyectosProvider);
  final proyecto = (await proyectos.porId(e.proyectoId!))!;
  final opciones = await proyectos.opciones(proyecto.id);
  final opcion = opciones.firstWhere((o) => o.id == e.opcionId);
  final fotos = await proyectos.fotos(proyecto.id);
  final foto = elegirFotoDeMontaje(fotos, opcion.id);
  Uint8List? montaje;
  if (foto != null) {
    final carpetas = await ref.read(carpetasProvider.future);
    final archivo = File('${carpetas.fotos.path}/${foto.ruta}');
    if (archivo.existsSync()) montaje = await archivo.readAsBytes();
  }
  final clienteId = proyecto.clienteId;
  final cliente = clienteId == null
      ? null
      : await ref.read(clientesProvider).porId(clienteId);
  final presupuesto = e.presupuesto!;
  final ajustes = ref.read(ajustesProvider);
  final unidad = unidadMedidaDe(await ajustes.leer(ClaveAjuste.unidades));
  final materiales = await ref.read(catalogoProvider).listar();
  final tarifas = await ref.read(tarifasProvider).listar();
  final formas = await ref.read(recetasProvider).listar();
  return EntradaEnvio(
    proyecto: proyecto,
    opcion: opcion,
    totalOpciones: opciones.length,
    presupuesto: presupuesto,
    negocio: DatosNegocio.fromJson(await ajustes.leer(ClaveAjuste.negocio)),
    condiciones: Condiciones.fromJson(
      await ajustes.leer(ClaveAjuste.condiciones),
    ),
    registro: ref.read(registroPlantillasProvider),
    unidad: unidad,
    ahora: ref.read(relojProvider)(),
    cliente: cliente?.nombre ?? '',
    ejemplo: usaDatosDeEjemplo(
      presupuesto,
      materiales: materiales,
      tarifas: tarifas,
      formas: formas,
    ),
    montaje: montaje,
  );
}

/// Arma el archivo, lo escribe y abre la hoja de compartir. Lanza si algo
/// falla; quien llama avisa.
Future<void> compartirPresupuesto(
  WidgetRef ref,
  TipoDeEnvio tipo,
  EstadoEdicion e,
) async {
  final entrada = await _leerEntrada(ref, e);
  final folio = entrada.proyecto.folio;
  final List<int> bytes;
  final String extension;
  if (tipo == TipoDeEnvio.imagen) {
    bytes = await construirTarjeta(armarDatosTarjeta(entrada), _estiloTarjeta);
    extension = 'png';
  } else {
    final fuentes = await ref.read(fuentesPdfProvider.future);
    bytes = await construirPdf(
      armarDatosPdf(entrada, conHojaTaller: tipo == TipoDeEnvio.pdfTaller),
      fuentes,
    );
    extension = 'pdf';
  }
  final carpeta = await ref.read(carpetaTemporalProvider.future);
  await carpeta.create(recursive: true);
  final archivo = File('${carpeta.path}/${nombreDeArchivo(folio, extension)}');
  await archivo.writeAsBytes(bytes, flush: true);
  await ref
      .read(compartidorProvider)
      .compartirArchivo(
        archivo,
        titulo: TextosPresupuesto.envioTituloCompartir,
      );
}

/// Pregunta si se marca como enviado; `true` si la persona acepta.
Future<bool> preguntarSiMarcaEnviado(BuildContext context) async {
  final r = await showCupertinoDialog<bool>(
    context: context,
    builder: (c) => CupertinoAlertDialog(
      title: const Text(TextosPresupuesto.envioPreguntaTitulo),
      content: const Text(TextosPresupuesto.envioPreguntaMensaje),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(c).pop(false),
          child: const Text(TextosPresupuesto.envioTodaviaNo),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(c).pop(true),
          child: const Text(TextosPresupuesto.envioMarcar),
        ),
      ],
    ),
  );
  return r ?? false;
}
