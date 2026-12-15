/// Hoja para elegir un cliente de la lista (con buscador) o crear uno nuevo.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/repositorios/clientes.dart' show normalizarBusqueda;
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../textos.dart';
import 'controlador_proyectos.dart';
import 'textos_proyectos.dart';

/// Devuelve el id del cliente elegido o creado; `null` si se cierra.
Future<int?> elegirClienteEnHoja(BuildContext context) =>
    showCupertinoModalPopup<int>(
      context: context,
      builder: (_) => const _HojaCliente(),
    );

class _HojaCliente extends ConsumerStatefulWidget {
  const _HojaCliente();

  @override
  ConsumerState<_HojaCliente> createState() => _HojaClienteState();
}

class _HojaClienteState extends ConsumerState<_HojaCliente> {
  String _consulta = '';
  bool _nuevo = false;
  String _nombre = '';
  String _telefono = '';
  String _direccion = '';
  String? _error;
  bool _guardando = false;

  Future<void> _crear() async {
    if (_nombre.trim().isEmpty) {
      setState(() => _error = TextosProyectos.nombreClienteVacio);
      return;
    }
    setState(() {
      _error = null;
      _guardando = true;
    });
    try {
      final c = await ref
          .read(accionesProyectosProvider)
          .crearCliente(
            nombre: _nombre,
            telefono: _telefono,
            direccion: _direccion,
          );
      if (mounted) Navigator.of(context).pop(c.id);
    } catch (e) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = mensajeDeError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    final media = MediaQuery.of(context);
    final clientes = ref.watch(clientesListaProvider);
    final q = normalizarBusqueda(_consulta.trim());

    final List<Widget> hijos;
    if (_nuevo) {
      hijos = [
        CampoTexto(
          etiqueta: TextosProyectos.campoNombreCliente,
          valor: _nombre,
          alCambiar: (v) => setState(() => _nombre = v),
        ),
        CampoTexto(
          etiqueta: TextosProyectos.campoTelefono,
          valor: _telefono,
          teclado: TextInputType.phone,
          alCambiar: (v) => setState(() => _telefono = v),
        ),
        CampoTexto(
          etiqueta: TextosProyectos.campoDireccionCliente,
          valor: _direccion,
          lineas: 2,
          alCambiar: (v) => setState(() => _direccion = v),
        ),
        if (_error != null) AvisoLinea(texto: _error!, esError: true),
        BotonPrincipal(
          texto: TextosProyectos.guardarCliente,
          ocupado: _guardando,
          alTocar: _crear,
        ),
      ];
    } else {
      if (clientes.hasError) {
        hijos = [
          VistaError(
            mensaje: mensajeDeError(clientes.error!),
            etiquetaAccion: Textos.reintentar,
            alAccion: () => ref.invalidate(clientesListaProvider),
          ),
        ];
      } else if (!clientes.hasValue) {
        hijos = const [VistaCargando()];
      } else {
        final todos = clientes.requireValue;
        final visibles = [
          for (final c in todos)
            if (q.isEmpty ||
                normalizarBusqueda(c.nombre).contains(q) ||
                normalizarBusqueda(c.telefono ?? '').contains(q))
              c,
        ];
        hijos = [
          Buscador(
            sugerencia: TextosProyectos.buscarCliente,
            alCambiar: (v) => setState(() => _consulta = v),
          ),
          BotonSecundario(
            texto: TextosProyectos.clienteNuevo,
            alTocar: () => setState(() => _nuevo = true),
          ),
          if (todos.isEmpty)
            Text(TextosProyectos.ningunCliente, style: Estilo.suave(context))
          else
            Seccion(
              filas: [
                for (final c in visibles)
                  FilaLista(
                    titulo: c.nombre,
                    subtitulo: c.telefono,
                    alTocar: () => Navigator.of(context).pop(c.id),
                  ),
              ],
            ),
        ];
      }
    }

    return Padding(
      padding: EdgeInsets.only(top: media.padding.top + Espacio.xl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.fondo,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: Espacio.l),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      _nuevo
                          ? TextosProyectos.clienteNuevo
                          : TextosProyectos.elegirCliente,
                      style: Estilo.negrita(context),
                    ),
                  ),
                ),
                BotonSecundario(
                  texto: TextosProyectos.cerrar,
                  anchoCompleto: false,
                  alTocar: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  Espacio.l,
                  Espacio.s,
                  Espacio.l,
                  Espacio.l + media.viewInsets.bottom,
                ),
                itemCount: hijos.length,
                itemBuilder: (_, i) => hijos[i],
                separatorBuilder: (_, _) => const SizedBox(height: Espacio.l),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
