/// Campo de un parámetro `lista` (piezas, paneles, herrajes del trabajo
/// libre): un renglón por elemento, con los campos que dice el esquema, y
/// los botones para agregar, duplicar y quitar.
library;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../motor/plantillas/plantilla.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import 'logica_formulario.dart';
import 'textos_presupuesto.dart';

/// Construye el campo de un parámetro de un elemento: la definición, su
/// valor, su error y quién recibe el cambio.
typedef ConstructorDeCampo = Widget Function(
  ParametroDef campo,
  Object? valor,
  String? error,
  ValueChanged<Object?> alCambiar,
);

class CampoLista extends StatefulWidget {
  const CampoLista({
    super.key,
    required this.definicion,
    required this.elementos,
    required this.errores,
    required this.alCambiar,
    required this.construirCampo,
  });

  final ParametroDef definicion;
  final List<Map<String, Object?>> elementos;

  /// Errores del formulario; los de un elemento se llaman `clave[i].campo`.
  final Map<String, String> errores;
  final ValueChanged<List<Map<String, Object?>>> alCambiar;
  final ConstructorDeCampo construirCampo;

  @override
  State<CampoLista> createState() => _CampoListaState();
}

class _CampoListaState extends State<CampoLista> {
  // Identidad estable de cada renglón: al quitar uno, los demás conservan lo
  // que se está escribiendo en sus campos.
  final List<int> _ids = [];
  int _siguiente = 0;

  void _ajustarIds() {
    while (_ids.length < widget.elementos.length) {
      _ids.add(_siguiente++);
    }
    while (_ids.length > widget.elementos.length) {
      _ids.removeLast();
    }
  }

  String _nombre(int i) => TextosPresupuesto.elementoLista(
    widget.definicion.clave,
    widget.definicion.etiqueta,
    i + 1,
  );

  void _agregar() {
    _ids.add(_siguiente++);
    widget.alCambiar([...widget.elementos, elementoNuevo(widget.definicion)]);
  }

  void _duplicar(int i) {
    _ids.insert(i + 1, _siguiente++);
    final copia = [...widget.elementos];
    copia.insert(i + 1, {...copia[i]});
    widget.alCambiar(copia);
  }

  Future<void> _quitar(int i) async {
    final el = widget.elementos[i];
    if (elementoConDatos(widget.definicion, el)) {
      final ok = await confirmar(
        context,
        TextosPresupuesto.quitarTitulo,
        TextosPresupuesto.quitarMensaje(_nombre(i)),
        TextosPresupuesto.quitar,
        destructiva: true,
      );
      if (!ok || !mounted) return;
    }
    if (i >= widget.elementos.length) return;
    _ids.removeAt(i);
    widget.alCambiar([
      for (var j = 0; j < widget.elementos.length; j++)
        if (j != i) widget.elementos[j],
    ]);
  }

  void _cambiar(int i, String clave, Object? valor) {
    widget.alCambiar([
      for (var j = 0; j < widget.elementos.length; j++)
        if (j == i)
          {...widget.elementos[j], clave: valor}
        else
          widget.elementos[j],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    _ajustarIds();
    final d = widget.definicion;
    final p = Paleta.de(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(d.etiqueta, style: Estilo.negrita(context)),
        ),
        if (d.ayuda.isNotEmpty) Text(d.ayuda, style: Estilo.chica(context)),
        const SizedBox(height: Espacio.s),
        if (widget.elementos.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: Espacio.s),
            child: Text(
              TextosPresupuesto.listaVacia,
              style: Estilo.suave(context),
            ),
          ),
        for (var i = 0; i < widget.elementos.length; i++) ...[
          KeyedSubtree(
            key: ValueKey('${d.clave}#${_ids[i]}'),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: p.borde),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Espacio.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              _nombre(i),
                              style: Estilo.negrita(context, color: p.acento),
                            ),
                          ),
                        ),
                        BotonIcono(
                          icono: CupertinoIcons.doc_on_doc,
                          etiqueta: TextosPresupuesto.duplicarElemento(
                            _nombre(i),
                          ),
                          alTocar: () => _duplicar(i),
                        ),
                        BotonIcono(
                          icono: CupertinoIcons.delete,
                          etiqueta: TextosPresupuesto.quitarElemento(
                            _nombre(i),
                          ),
                          alTocar: () => _quitar(i),
                        ),
                      ],
                    ),
                    for (final c in d.campos) ...[
                      const SizedBox(height: Espacio.m),
                      KeyedSubtree(
                        key: ValueKey('${d.clave}[$i].${c.clave}'),
                        child: widget.construirCampo(
                          c,
                          widget.elementos[i][c.clave],
                          widget.errores['${d.clave}[$i].${c.clave}'],
                          (v) => _cambiar(i, c.clave, v),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: Espacio.s),
        ],
        BotonSecundario(
          texto: TextosPresupuesto.agregarElemento(d.clave, d.etiqueta),
          alTocar: _agregar,
        ),
        if (widget.errores[d.clave] != null) ...[
          const SizedBox(height: Espacio.xs),
          Text(
            widget.errores[d.clave]!,
            style: Estilo.chica(context, color: p.error),
          ),
        ],
      ],
    );
  }
}
