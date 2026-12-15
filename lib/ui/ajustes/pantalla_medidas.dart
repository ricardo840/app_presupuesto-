import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../datos/repositorios/ajustes.dart';
import '../../motor/catalogo/calibres.dart';
import '../../motor/catalogo/catalogo.dart';
import '../componentes/componentes.dart';
import '../estilo.dart';
import '../formato.dart';
import '../textos.dart';
import 'apoyo_ajustes.dart';
import 'proveedores_ajustes.dart';
import 'textos_ajustes.dart';

// Rangos aceptados (los mismos que valida el motor).
const double _kerfMin = 0, _kerfMax = 50;
const double _holguraMin = 0, _holguraMax = 100;
const double _densidadMin = 1000, _densidadMax = 25000;
const double _grosorMin = 0.1, _grosorMax = 50;

bool _entre(double? v, double min, double max) =>
    v != null && v >= min && v <= max;

/// Medidas y cálculo: unidad, valores avanzados y tabla de calibres.
class PantallaMedidas extends StatelessWidget {
  const PantallaMedidas({super.key});

  @override
  Widget build(BuildContext context) => MarcoAjustes<AjustesMedidas>(
    titulo: TextosAjustes.medidasYCalculo,
    proveedor: medidasInicialesProvider,
    construir: (_, datos) => _FormularioMedidas(inicial: datos),
  );
}

class _FormularioMedidas extends ConsumerStatefulWidget {
  const _FormularioMedidas({required this.inicial});

  final AjustesMedidas inicial;

  @override
  ConsumerState<_FormularioMedidas> createState() => _FormularioMedidasState();
}

class _FormularioMedidasState extends ConsumerState<_FormularioMedidas>
    with WidgetsBindingObserver, GuardadoAlSalir {
  late final RepositorioAjustes _repo;
  late UnidadMedida _unidad = widget.inicial.unidad;

  // Lo último válido de cada valor, tal como se escribió.
  late double _kerf = widget.inicial.constantes.kerfMm;
  late double _holgura = widget.inicial.constantes.desperdicioLamina * 100;
  late double _densidad = widget.inicial.constantes.densidadKgM3;
  bool _kerfMal = false, _holguraMal = false, _densidadMal = false;

  late Map<int, double> _calibres = Map.of(widget.inicial.calibres);
  final Set<int> _grosoresMalos = {};
  bool _sinUltimo = false;

  double? _nuevoCalibre, _nuevoGrosor;
  String? _errorNuevoCalibre, _errorNuevoGrosor;

  // Cambia cuando un valor se repone desde fuera del campo.
  int _version = 0;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(ajustesProvider);
  }

  // Unidad

  void _elegirUnidad(UnidadMedida u) {
    setState(() => _unidad = u);
    guardador.ahora(() => _repo.guardar(ClaveAjuste.unidades, u.name));
  }

  // Valores avanzados

  Constantes get _constantes => Constantes(
    kerfMm: _kerf,
    desperdicioLamina: double.parse((_holgura / 100).toStringAsFixed(4)),
    densidadKgM3: _densidad,
  );

  void _guardarConstantes() {
    final c = _constantes;
    guardador.programar('constantes', () => _repo.guardarConstantes(c));
  }

  void _kerfCambio(double? v) {
    if (!_entre(v, _kerfMin, _kerfMax)) return setState(() => _kerfMal = true);
    setState(() {
      _kerfMal = false;
      _kerf = v!;
    });
    _guardarConstantes();
  }

  void _holguraCambio(double? v) {
    if (!_entre(v, _holguraMin, _holguraMax)) {
      return setState(() => _holguraMal = true);
    }
    setState(() {
      _holguraMal = false;
      _holgura = v!;
    });
    _guardarConstantes();
  }

  void _densidadCambio(double? v) {
    if (!_entre(v, _densidadMin, _densidadMax)) {
      return setState(() => _densidadMal = true);
    }
    setState(() {
      _densidadMal = false;
      _densidad = v!;
    });
    _guardarConstantes();
  }

  Future<void> _volverANormales() async {
    final si = await confirmar(
      context,
      TextosAjustes.volverNormalesTitulo,
      TextosAjustes.volverNormalesMensaje,
      TextosAjustes.volver,
    );
    if (!si || !mounted) return;
    const normal = Constantes();
    setState(() {
      _kerf = normal.kerfMm;
      _holgura = normal.desperdicioLamina * 100;
      _densidad = normal.densidadKgM3;
      _kerfMal = _holguraMal = _densidadMal = false;
      _version++;
    });
    final c = _constantes;
    await guardador.ahora(() => _repo.guardarConstantes(c));
  }

  // Calibres

  void _guardarCalibres({bool ya = false}) {
    final copia = Map.of(_calibres);
    Future<void> guardar() => _repo.guardarCalibres(copia);
    if (ya) {
      guardador.ahora(guardar);
    } else {
      guardador.programar('calibres', guardar);
    }
  }

  void _grosorCambio(int calibre, double? v) {
    if (!_entre(v, _grosorMin, _grosorMax)) {
      return setState(() => _grosoresMalos.add(calibre));
    }
    setState(() {
      _grosoresMalos.remove(calibre);
      _calibres[calibre] = v!;
    });
    _guardarCalibres();
  }

  Future<void> _quitar(int calibre) async {
    if (_calibres.length <= 1) return setState(() => _sinUltimo = true);
    final si = await confirmar(
      context,
      TextosAjustes.quitarCalibreTitulo(calibre),
      TextosAjustes.quitarCalibreMensaje,
      TextosAjustes.quitar,
      destructiva: true,
    );
    if (!si || !mounted) return;
    setState(() {
      _sinUltimo = false;
      _calibres.remove(calibre);
      _grosoresMalos.remove(calibre);
      _version++;
    });
    _guardarCalibres(ya: true);
  }

  void _agregar() {
    final n = _nuevoCalibre;
    final g = _nuevoGrosor;
    final nOk = n != null && n == n.truncateToDouble() && n >= 1 && n <= 99;
    final gOk = _entre(g, _grosorMin, _grosorMax);
    String? errN;
    if (!nOk) {
      errN = TextosAjustes.calibreFuera;
    } else if (_calibres.containsKey(n.toInt())) {
      errN = TextosAjustes.calibreRepetido;
    }
    setState(() {
      _errorNuevoCalibre = errN;
      _errorNuevoGrosor = gOk ? null : TextosAjustes.grosorFuera;
    });
    if (errN != null || !gOk) return;
    setState(() {
      _calibres[n!.toInt()] = g!;
      _nuevoCalibre = _nuevoGrosor = null;
      _version++;
    });
    _guardarCalibres(ya: true);
  }

  Future<void> _tablaNormal() async {
    final si = await confirmar(
      context,
      TextosAjustes.volverTablaTitulo,
      TextosAjustes.volverTablaMensaje,
      TextosAjustes.volver,
    );
    if (!si || !mounted) return;
    setState(() {
      _calibres = Map.of(calibresMm);
      _grosoresMalos.clear();
      _sinUltimo = false;
      _errorNuevoCalibre = _errorNuevoGrosor = null;
      _version++;
    });
    _guardarCalibres(ya: true);
  }

  @override
  Widget build(BuildContext context) {
    final orden = _calibres.keys.toList()..sort();
    return PantallaInterna(
      titulo: TextosAjustes.medidasYCalculo,
      accion: IndicadorGuardado(guardador: guardador),
      hijos: [
        AvisoGuardado(guardador: guardador),
        Seccion(
          titulo: TextosAjustes.medidas,
          filas: [
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CampoOpciones<UnidadMedida>(
                    etiqueta: TextosAjustes.unidadMedidas,
                    ayuda: TextosAjustes.unidadAyuda,
                    valor: _unidad,
                    opciones: const [
                      OpcionCampo(
                        UnidadMedida.pulgadas,
                        TextosAjustes.pulgadas,
                      ),
                      OpcionCampo(UnidadMedida.metros, TextosAjustes.metros),
                      OpcionCampo(
                        UnidadMedida.centimetros,
                        TextosAjustes.centimetros,
                      ),
                      OpcionCampo(
                        UnidadMedida.milimetros,
                        TextosAjustes.milimetros,
                      ),
                    ],
                    alCambiar: _elegirUnidad,
                  ),
                  const SizedBox(height: Espacio.m),
                  Text(
                    TextosAjustes.ejemploUnidad(medida(2100, unidad: _unidad)),
                    style: Estilo.base(context),
                  ),
                ],
              ),
            ),
          ],
        ),
        Seccion(
          titulo: TextosAjustes.avanzado,
          filas: [
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: Text(
                TextosAjustes.avanzadoAyuda,
                style: Estilo.suave(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: CampoNumero(
                key: ValueKey('kerf$_version'),
                etiqueta: TextosAjustes.corte,
                valor: _kerf,
                unidad: TextosAjustes.mm,
                ayuda: TextosAjustes.corteAyuda,
                error: _kerfMal ? TextosAjustes.corteFuera : null,
                alCambiar: _kerfCambio,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: CampoNumero(
                key: ValueKey('holgura$_version'),
                etiqueta: TextosAjustes.holgura,
                valor: _holgura,
                unidad: '%',
                ayuda: TextosAjustes.holguraAyuda,
                error: _holguraMal ? TextosAjustes.holguraFuera : null,
                alCambiar: _holguraCambio,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: CampoNumero(
                key: ValueKey('densidad$_version'),
                etiqueta: TextosAjustes.densidad,
                valor: _densidad,
                unidad: 'kg/m³',
                ayuda: TextosAjustes.densidadAyuda,
                error: _densidadMal ? TextosAjustes.densidadFuera : null,
                alCambiar: _densidadCambio,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: BotonSecundario(
                texto: TextosAjustes.volverNormales,
                alTocar: _volverANormales,
              ),
            ),
          ],
        ),
        Seccion(
          titulo: TextosAjustes.calibres,
          filas: [
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: Text(
                TextosAjustes.calibresAyuda,
                style: Estilo.suave(context),
              ),
            ),
            for (final n in orden)
              Padding(
                padding: const EdgeInsets.all(Espacio.l),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: CampoNumero(
                        key: ValueKey('cal$n-$_version'),
                        etiqueta: TextosAjustes.calibre(n),
                        valor: _calibres[n],
                        unidad: TextosAjustes.mm,
                        error: _grosoresMalos.contains(n)
                            ? TextosAjustes.grosorFuera
                            : null,
                        alCambiar: (v) => _grosorCambio(n, v),
                      ),
                    ),
                    BotonIcono(
                      icono: CupertinoIcons.delete,
                      etiqueta:
                          '${TextosAjustes.quitarCalibre} ${TextosAjustes.calibre(n)}',
                      alTocar: () => _quitar(n),
                    ),
                  ],
                ),
              ),
            if (_sinUltimo)
              const Padding(
                padding: EdgeInsets.all(Espacio.l),
                child: AvisoLinea(texto: TextosAjustes.ultimoCalibre),
              ),
          ],
        ),
        Seccion(
          titulo: TextosAjustes.agregarCalibre,
          filas: [
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: CampoNumero(
                key: ValueKey('nuevoN$_version'),
                etiqueta: TextosAjustes.numeroCalibre,
                valor: _nuevoCalibre,
                error: _errorNuevoCalibre,
                alCambiar: (v) => _nuevoCalibre = v,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: CampoNumero(
                key: ValueKey('nuevoG$_version'),
                etiqueta: TextosAjustes.grosor,
                valor: _nuevoGrosor,
                unidad: TextosAjustes.mm,
                error: _errorNuevoGrosor,
                alCambiar: (v) => _nuevoGrosor = v,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Espacio.l),
              child: BotonPrincipal(texto: Textos.agregar, alTocar: _agregar),
            ),
          ],
        ),
        BotonSecundario(
          texto: TextosAjustes.volverTablaNormal,
          alTocar: _tablaNormal,
        ),
      ],
    );
  }
}
