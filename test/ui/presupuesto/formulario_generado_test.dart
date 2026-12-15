import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/plantillas/plantilla.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/ui/presupuesto/formulario_generado.dart';
import 'package:linforge/ui/presupuesto/logica_formulario.dart';

import '../../soporte/fixtures.dart';
import '../soporte_ui.dart';

List<ArticuloGuardado> _materiales() => [
  for (final (i, a)
      in (cargarEntrada('catalogo')['articulos']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .indexed)
    ArticuloGuardado(
      id: i + 1,
      articulo: Articulo.fromJson(a),
      precioActualizadoEn: ahoraDePrueba,
    ),
];

/// Un formulario con su propio estado, como lo haría el controlador.
class _Banco extends StatefulWidget {
  const _Banco({
    required this.esquema,
    required this.inicial,
    required this.valores,
    this.errores = const {},
    this.materiales,
    this.cargados = true,
    this.catalogo,
  });

  final List<ParametroDef> esquema;
  final List<ArticuloGuardado>? materiales;
  final bool cargados;
  final Catalogo? catalogo;
  final Map<String, Object?> inicial;
  final ValueNotifier<Map<String, Object?>> valores;
  final Map<String, String> errores;
  @override
  State<_Banco> createState() => _BancoState();
}

class _BancoState extends State<_Banco> {
  final Map<String, GlobalKey> llaves = {};

  @override
  void initState() {
    super.initState();
    widget.valores.value = widget.inicial;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.valores,
    builder: (context, v, _) => FormularioGenerado(
      esquema: widget.esquema,
      valores: v,
      errores: widget.errores,
      materiales: widget.materiales ?? _materiales(),
      materialesCargados: widget.cargados,
      catalogo: widget.catalogo,
      llaves: llaves,
      alCambiar: (k, x) => widget.valores.value = {...v, k: x},
    ),
  );
}

Future<ValueNotifier<Map<String, Object?>>> _montar(
  WidgetTester t,
  List<ParametroDef> esquema, {
  Map<String, Object?> inicial = const {},
  Map<String, String> errores = const {},
  double escala = 1.0,
  List<ArticuloGuardado>? materiales,
  bool cargados = true,
  Catalogo? catalogo,
}) async {
  final valores = ValueNotifier<Map<String, Object?>>({});
  await montarComponente(
    t,
    _Banco(
      esquema: esquema,
      inicial: {...valoresPorDefecto(esquema), ...inicial},
      valores: valores,
      materiales: materiales,
      cargados: cargados,
      catalogo: catalogo,
      errores: errores,
    ),
    escalaLetra: escala,
  );
  await t.pump();
  return valores;
}

/// Prueba de widget con la semántica activa (para buscar por etiqueta).
void _probar(String nombre, Future<void> Function(WidgetTester t) cuerpo) {
  testWidgets(nombre, (t) async {
    final semantica = t.ensureSemantics();
    await cuerpo(t);
    semantica.dispose();
  });
}

/// Deja que la hoja de materiales termine de subir.
Future<void> _abrirHoja(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 600));
}

Future<void> _ver(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
}

const _inventada = <ParametroDef>[
  ParametroDef(
    clave: 'largo_total',
    etiqueta: 'Largo total',
    tipo: TipoParametro.longitud,
    defecto: 2000,
    min: 500,
    max: 4000,
    ayuda: 'De punta a punta.',
  ),
  ParametroDef(
    clave: 'holgura',
    etiqueta: 'Holgura',
    tipo: TipoParametro.longitud,
    defecto: 20,
    min: 0,
    max: 50,
  ),
  ParametroDef(
    clave: 'patas',
    etiqueta: 'Número de patas',
    tipo: TipoParametro.entero,
    defecto: 2,
    min: 0,
    max: 4,
  ),
  ParametroDef(
    clave: 'pata',
    etiqueta: 'Perfil de la pata',
    tipo: TipoParametro.articulo,
    tiposArticulo: {TipoArticulo.perfil},
    requeridoSi: SiMayorQue('patas', 0),
  ),
  ParametroDef(
    clave: 'extra',
    etiqueta: 'Pieza de más',
    tipo: TipoParametro.longitud,
    defecto: 300,
    min: 100,
    max: 900,
    requeridoSi: SiMayorQue('patas', 0),
  ),
  ParametroDef(
    clave: 'tipo_borde',
    etiqueta: 'Borde',
    tipo: TipoParametro.opcion,
    defecto: 'recto',
    opciones: ['recto', 'curvo'],
    etiquetasOpciones: {'recto': 'Borde recto', 'curvo': 'Borde curvo'},
  ),
  ParametroDef(
    clave: 'con_techo',
    etiqueta: 'Lleva techo',
    tipo: TipoParametro.booleano,
    defecto: false,
  ),
  ParametroDef(
    clave: 'nota',
    etiqueta: 'Nota del taller',
    tipo: TipoParametro.texto,
  ),
  ParametroDef(
    clave: 'piezas',
    etiqueta: 'Piezas sueltas',
    tipo: TipoParametro.lista,
    defecto: [],
  ),
  ParametroDef(
    clave: 'seguro',
    etiqueta: 'Seguro',
    tipo: TipoParametro.articulo,
    tiposArticulo: {TipoArticulo.herraje},
    requerido: false,
    avanzado: true,
  ),
];

/// Cambia un campo como lo haría el usuario, según su tipo.
Future<void> _cambiar(
  WidgetTester t,
  ParametroDef d,
  ValueNotifier<Map<String, Object?>> valores,
  Map<String, Object?> yaCambiados,
) async {
  final antes = valores.value[d.clave];
  switch (d.tipo) {
    case TipoParametro.longitud:
      final unidad = unidadDe(d, UnidadMedida.metros);
      final nuevo = ((d.min! + d.max!) / 2) == antes
          ? d.min!.toDouble()
          : ((d.min! + d.max!) / 2).toDouble();
      final etiqueta = find.text(d.etiqueta);
      await _ver(t, etiqueta);
      final tf = find.descendant(
        of: find
            .ancestor(of: etiqueta.first, matching: find.byType(Column))
            .first,
        matching: find.byType(CupertinoTextField),
      );
      await t.enterText(tf.first, textoMedida(nuevo, unidad));
    case TipoParametro.entero:
      final etiqueta = find.text(d.etiqueta);
      await _ver(t, etiqueta);
      final sube = (antes as int) < d.max!.toInt();
      final b = find.bySemanticsLabel(
        sube ? 'Agregar uno: ${d.etiqueta}' : 'Quitar uno: ${d.etiqueta}',
      );
      await t.tap(b);
    case TipoParametro.opcion:
      final otra = d.opciones.firstWhere((o) => o != antes);
      final f = find.text(d.etiquetasOpciones[otra] ?? otra);
      await _ver(t, f);
      await t.tap(f);
    case TipoParametro.booleano:
      final f = find.text(d.etiqueta);
      await _ver(t, f);
      await t.tap(f);
    case TipoParametro.texto:
      final etiqueta = find.text(d.etiqueta);
      await _ver(t, etiqueta);
      final tf = find.descendant(
        of: find
            .ancestor(of: etiqueta.first, matching: find.byType(Column))
            .first,
        matching: find.byType(CupertinoTextField),
      );
      await t.enterText(tf.first, 'hola');
    case TipoParametro.articulo:
      final f = find.bySemanticsLabel(RegExp('^${d.etiqueta}:'));
      await _ver(t, f);
      await t.tap(f);
      await _abrirHoja(t);
      final materiales = _materiales().where(
        (m) => cumpleFiltro(d, m.articulo) && m.articulo.clave != antes,
      );
      await t.tap(find.text(materiales.first.articulo.nombre).last);
      await _abrirHoja(t);
    case TipoParametro.lista:
      return;
  }
  await t.pump();
  expect(
    valores.value[d.clave],
    isNot(equals(antes)),
    reason: 'cambiar «${d.etiqueta}» no cambió el dato',
  );
  yaCambiados[d.clave] = valores.value[d.clave];
}

void main() {
  group('formulario generado desde el esquema', () {
    for (final p in plantillasEstandar.todas.where((p) => p.id != 'libre')) {
      _probar(
        'en ${p.nombre} cada parámetro tiene su campo y cambiarlo cambia el dato',
        (t) async {
          final inicial = <String, Object?>{
            if (p.id == 'reja_ventana') 'travesanos': 1,
            if (p.id == 'porton_abatible') 'relleno': 'mixto',
          };
          final valores = await _montar(t, p.esquema, inicial: inicial);
          // Abre "Más opciones" para que estén todos.
          final mas = find.text('Más opciones');
          expect(mas, findsOneWidget);
          await _ver(t, mas);
          await t.tap(mas);
          await t.pump();
          final visibles = [
            for (final d in p.esquema)
              if (esVisible(d, completar(p.esquema, valores.value))) d,
          ];
          expect(visibles, isNotEmpty);
          for (final d in visibles) {
            expect(
              find.text(d.etiqueta, skipOffstage: false),
              findsWidgets,
              reason: 'falta el campo de «${d.etiqueta}»',
            );
          }
          final cambiados = <String, Object?>{};
          // «relleno» esconde otros campos al cambiar: va al final.
          final orden = [
            ...visibles.where((d) => d.clave != 'relleno'),
            ...visibles.where((d) => d.clave == 'relleno'),
          ];
          for (final d in orden) {
            await _cambiar(t, d, valores, cambiados);
          }
          expect(
            cambiados.keys,
            containsAll([for (final d in visibles) d.clave]),
          );
          expect(t.takeException(), isNull);
        },
      );
    }

    _probar('una plantilla inventada con todos los tipos genera su formulario', (
      t,
    ) async {
      final valores = await _montar(t, _inventada);
      for (final etiqueta in [
        'Largo total',
        'Holgura',
        'Número de patas',
        'Perfil de la pata',
        'Pieza de más',
        'Borde',
        'Lleva techo',
        'Nota del taller',
        'Piezas sueltas',
      ]) {
        expect(find.text(etiqueta), findsOneWidget, reason: etiqueta);
      }
      // Etiquetas de opciones, sin las claves.
      expect(find.text('Borde recto'), findsOneWidget);
      expect(find.text('recto'), findsNothing);
      // Lo avanzado está plegado.
      expect(find.text('Seguro'), findsNothing);
      expect(find.text('Más opciones'), findsOneWidget);
      // Longitud grande en metros; la que no pasa de un metro, en centímetros.
      expect(find.text('m'), findsOneWidget);
      expect(find.text('cm'), findsWidgets);
      final cambiados = <String, Object?>{};
      for (final d in _inventada.where(
        (d) => !d.avanzado && d.tipo != TipoParametro.lista,
      )) {
        await _cambiar(t, d, valores, cambiados);
      }
      await _ver(t, find.text('Más opciones'));
      await t.tap(find.text('Más opciones'));
      await t.pump();
      expect(find.text('Seguro'), findsOneWidget);
      await _cambiar(t, _inventada.last, valores, cambiados);
    });

    _probar('un material no requerido ofrece «Sin …» y deja el campo vacío', (
      t,
    ) async {
      final valores = await _montar(
        t,
        _inventada,
        inicial: {'seguro': 'bisagra-tejuelo'},
      );
      await _ver(t, find.text('Más opciones'));
      await t.tap(find.text('Más opciones'));
      await t.pump();
      final f = find.bySemanticsLabel(RegExp('^Seguro:'));
      await _ver(t, f);
      await t.tap(f);
      await _abrirHoja(t);
      expect(find.text('Sin seguro'), findsOneWidget);
      await t.tap(find.text('Sin seguro'));
      await _abrirHoja(t);
      expect(valores.value['seguro'], isNull);
    });

    _probar('el selector de material filtra, busca y muestra el precio', (
      t,
    ) async {
      await _montar(t, _inventada);
      final f = find.bySemanticsLabel(RegExp('^Perfil de la pata:'));
      await _ver(t, f);
      await t.tap(f);
      await _abrirHoja(t);
      // Solo perfiles: la lámina y los herrajes no salen.
      expect(find.text('Sin elegir'), findsWidgets);
      expect(find.textContaining('por tramo'), findsWidgets);
      expect(find.textContaining('Bisagra'), findsNothing);
      await t.enterText(find.byType(CupertinoTextField).last, 'zzzz');
      await t.pump();
      expect(find.text('No hay materiales con ese nombre.'), findsOneWidget);
    });

    _probar(
      'un campo que depende de otro aparece y desaparece conservando lo escrito',
      (t) async {
        final valores = await _montar(t, _inventada);
        expect(find.text('Pieza de más'), findsOneWidget);
        final etiqueta = find.text('Pieza de más');
        final tf = find.descendant(
          of: find.ancestor(of: etiqueta, matching: find.byType(Column)).first,
          matching: find.byType(CupertinoTextField),
        );
        await t.enterText(tf, '50');
        await t.pump();
        expect(valores.value['extra'], 500.0);
        // Sin patas, el campo se va.
        valores.value = {...valores.value, 'patas': 0};
        await t.pump();
        expect(find.text('Pieza de más'), findsNothing);
        expect(find.text('Perfil de la pata'), findsNothing);
        // Con patas otra vez, vuelve con lo que se había escrito.
        valores.value = {...valores.value, 'patas': 1};
        await t.pump();
        expect(find.text('Pieza de más'), findsOneWidget);
        expect(find.widgetWithText(CupertinoTextField, '50'), findsOneWidget);
        expect(valores.value['extra'], 500.0);
      },
    );

    _probar('«Más opciones» se abre solo si hay un error adentro', (t) async {
      await _montar(
        t,
        _inventada,
        errores: const {'seguro': 'Elige un seguro'},
      );
      expect(find.text('Seguro'), findsOneWidget);
      expect(find.text('Elige un seguro'), findsOneWidget);
    });

    _probar(
      'mientras la lista de materiales carga se nombra desde el catálogo',
      (t) async {
        final catalogo = Catalogo([for (final m in _materiales()) m.articulo]);
        await _montar(
          t,
          _inventada,
          inicial: {'pata': 'angulo-1x1-8'},
          materiales: const [],
          cargados: false,
          catalogo: catalogo,
        );
        expect(find.text('Material desactivado'), findsNothing);
        expect(
          find.text(catalogo.articulo('angulo-1x1-8').nombre),
          findsOneWidget,
        );
        expect(
          find.text(
            'Este material está desactivado en tu catálogo. Puedes cambiarlo.',
          ),
          findsNothing,
        );
      },
    );

    _probar('solo es desactivado si existe en el catálogo y no está activo', (
      t,
    ) async {
      final todos = _materiales();
      final catalogo = Catalogo([for (final m in todos) m.articulo]);
      await _montar(
        t,
        _inventada,
        inicial: {'pata': 'angulo-1x1-8'},
        materiales: [
          for (final m in todos)
            if (m.articulo.clave != 'angulo-1x1-8') m,
        ],
        catalogo: catalogo,
      );
      expect(
        find.text(
          'Este material está desactivado en tu catálogo. Puedes cambiarlo.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(catalogo.articulo('angulo-1x1-8').nombre),
        findsOneWidget,
      );
    });

    _probar('un material que ya no existe en el catálogo da otro mensaje', (
      t,
    ) async {
      await _montar(
        t,
        _inventada,
        inicial: {'pata': 'borrado-para-siempre'},
        catalogo: Catalogo([for (final m in _materiales()) m.articulo]),
      );
      expect(
        find.text('Ese material ya no está en tu catálogo. Elige otro.'),
        findsOneWidget,
      );
      expect(find.text('Material desactivado'), findsNothing);
      expect(find.textContaining('borrado'), findsNothing);
    });

    _probar(
      'un entero sin valor muestra «—» y los botones parten del defecto',
      (t) async {
        final valores = await _montar(t, _inventada, inicial: {'patas': null});
        expect(find.text('—'), findsOneWidget);
        final mas = find.bySemanticsLabel('Agregar uno: Número de patas');
        await _ver(t, mas);
        await t.tap(mas);
        await t.pump();
        // El defecto es 2: «+» da 3.
        expect(valores.value['patas'], 3);
      },
    );

    _probar('el entero se queda dentro de su rango', (t) async {
      final valores = await _montar(t, _inventada, inicial: const {'patas': 4});
      final mas = find.bySemanticsLabel('Agregar uno: Número de patas');
      await _ver(t, mas);
      await t.tap(mas, warnIfMissed: false);
      await t.pump();
      expect(valores.value['patas'], 4);
    });
  });
}
