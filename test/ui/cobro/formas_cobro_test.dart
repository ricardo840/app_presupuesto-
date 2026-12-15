import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/semillas.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/proyectos.dart';
import 'package:linforge/datos/presupuestos.dart';
import 'package:linforge/datos/modelos/configuracion.dart' show RecetaGuardada;
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/motor/plantillas/plantilla.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';
import 'package:linforge/motor/presupuesto.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/motor/recetas/receta.dart';
import 'package:linforge/ui/cobro/pantalla_cobro.dart';
import 'package:linforge/ui/componentes/componentes.dart';

import '../soporte_ui.dart';

// --- ayudas ------------------------------------------------------------

Future<void> asentar(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> hacerVisible(WidgetTester t, Finder f) async {
  if (f.hitTestable().evaluate().isNotEmpty) return;
  // Primero al inicio y después hacia abajo. El arrastre sale del margen:
  // en medio puede haber un campo de texto que se queda el gesto.
  for (var i = 0; i < 14; i++) {
    await t.dragFrom(const Offset(6, 320), const Offset(0, 500));
    await t.pump(const Duration(milliseconds: 300));
    if (f.hitTestable().evaluate().isNotEmpty) return;
  }
  for (var i = 0; i < 80 && f.hitTestable().evaluate().isEmpty; i++) {
    await t.dragFrom(const Offset(6, 320), const Offset(0, -150));
    await t.pump(const Duration(milliseconds: 400));
  }
}

Future<void> tocarFinder(WidgetTester t, Finder f) async {
  await hacerVisible(t, f);
  await t.tap(f.hitTestable().first);
  await asentar(t);
}

Finder textoVisible(String texto) =>
    find.byWidgetPredicate((w) => w is Text && w.data == texto);

Future<void> tocarTexto(WidgetTester t, String texto) =>
    tocarFinder(t, textoVisible(texto));

Future<void> tocarEnCampo(WidgetTester t, Key k, String texto) => tocarFinder(
  t,
  find.descendant(of: find.byKey(k), matching: find.text(texto)),
);

Finder _caja(Key k) => find.descendant(
  of: find.byKey(k),
  matching: find.byType(CupertinoTextField),
);

Future<void> escribir(WidgetTester t, Key k, String texto) async {
  final f = _caja(k);
  await hacerVisible(t, f);
  await t.enterText(f, texto);
  await t.pump(const Duration(milliseconds: 100));
}

/// Elige [texto] de un campo que se abre en una hoja.
Future<void> elegirEnHoja(WidgetTester t, Key k, String texto) async {
  final campo = find.descendant(
    of: find.byKey(k),
    matching: find.byType(GestureDetector),
  );
  await tocarFinder(t, campo);
  await t.tap(find.text(texto).last);
  await asentar(t);
}

Future<void> atras(WidgetTester t) async {
  await t.tap(find.byKey(const Key('atras')));
  await asentar(t);
}

Future<T> enBase<T>(WidgetTester t, Future<T> Function() f) async =>
    (await t.runAsync(f)) as T;

Future<EntornoApp> abrirCobro(
  WidgetTester t, {
  double escala = 1.0,
  Brightness brillo = Brightness.light,
}) async {
  final e = await montarApp(t, escalaLetra: escala, brillo: brillo);
  await tocarPestana(t, 'Cobro');
  await asentar(t);
  return e;
}

Finder _icono(String etiqueta) =>
    find.byWidgetPredicate((w) => w is BotonIcono && w.etiqueta == etiqueta);

Future<void> abrirForma(WidgetTester t, String nombre) async {
  await tocarTexto(t, nombre);
}

Future<void> nuevaForma(
  WidgetTester t,
  String nombre, {
  String? copiaDe,
}) async {
  await tocarFinder(
    t,
    find.byWidgetPredicate(
      (w) => w is BotonIcono && w.etiqueta == 'Nueva forma de cobrar',
    ),
  );
  await escribir(t, const Key('campo_nombre'), nombre);
  if (copiaDe != null) {
    await elegirEnHoja(t, const Key('campo_copia'), 'Copia de $copiaDe');
  }
  await tocarTexto(t, 'Crear');
}

Future<List<RecetaGuardada>> versiones(
  WidgetTester t,
  EntornoApp e,
  String clave,
) => enBase(t, () => RepositorioRecetas(e.base).versiones(clave));

Future<Map<String, Object?>> _parametrosDe(
  WidgetTester t,
  EntornoApp e,
  Plantilla p,
) => enBase(t, () => _parametrosEn(e.base, p));

Future<Map<String, Object?>> _parametrosEn(BaseDatos base, Plantilla p) async {
  final valores = <String, Object?>{
    for (final d in p.esquema)
      if (d.defecto != null)
        d.clave: d.tipo == TipoParametro.longitud
            ? (d.defecto! as num).toDouble()
            : d.defecto,
  };
  final g = await RepositorioAjustes(base).leer(ClaveAjuste.ultimosMateriales);
  final m = g is Map ? g[p.id] : null;
  if (m is Map) {
    for (final x in m.entries) {
      valores['${x.key}'] = x.value;
    }
  }
  return valores;
}

String _miles(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

// --- pruebas -----------------------------------------------------------

void main() {
  group('detalle de una forma de cobrar', () {
    testWidgets('dice el redondeo y cada renglón en palabras', (t) async {
      await abrirCobro(t);
      await abrirForma(t, 'Despiece detallado');
      expect(find.text(r'Sube al siguiente múltiplo de $50'), findsOneWidget);
      await hacerVisible(t, find.text('Instalación'));
      expect(
        find.textContaining('solo si incluye instalación'),
        findsOneWidget,
      );
      // La mano de obra no tiene forma simple: se marca como avanzado.
      expect(find.textContaining('avanzado'), findsWidgets);
      await hacerVisible(t, find.text('Versión 1'));
      expect(find.text('Versión 1'), findsOneWidget);
    });

    testWidgets('subir, bajar y quitar cambian el orden y piden guardar', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await abrirForma(t, 'Por kilo de acero');
      final antes = (await versiones(t, e, 'por_kilo')).first.receta.conceptos;
      await tocarFinder(t, _icono('Subir Herrajes'));
      await tocarFinder(t, _icono('Quitar Motor'));
      await tocarTexto(t, 'Guardar');
      final v = await versiones(t, e, 'por_kilo');
      expect(v, hasLength(2));
      final claves = v.first.receta.conceptos.map((c) => c.clave).toList();
      expect(claves, ['herrajes', 'acero', 'instalacion']);
      expect(antes.map((c) => c.clave), [
        'acero',
        'herrajes',
        'motor',
        'instalacion',
      ]);
    });

    testWidgets('guardar sin cambios no crea otra versión; con cambios, sí', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await abrirForma(t, 'Por metro cuadrado');
      await tocarTexto(t, 'Guardar');
      expect(await versiones(t, e, 'por_m2'), hasLength(1));

      await abrirForma(t, 'Por metro cuadrado');
      await escribir(t, const Key('campo_nombre'), 'Por m² nuevo');
      await tocarTexto(t, 'Guardar');
      final v = await versiones(t, e, 'por_m2');
      expect(v, hasLength(2));
      expect(v.first.receta.nombre, 'Por m² nuevo');
    });

    testWidgets('salir con cambios pide confirmar', (t) async {
      final e = await abrirCobro(t);
      await abrirForma(t, 'Por metro cuadrado');
      await escribir(t, const Key('campo_nombre'), 'Otro nombre');
      await atras(t);
      expect(find.text('Hay cambios sin guardar'), findsOneWidget);
      await tocarTexto(t, 'Cancelar');
      await atras(t);
      await tocarTexto(t, 'Salir sin guardar');
      expect(find.byType(PantallaCobro), findsOneWidget);
      expect(
        (await versiones(t, e, 'por_m2')).first.receta.nombre,
        'Por metro cuadrado',
      );
    });

    testWidgets('archivar una forma asignada explica por qué no', (t) async {
      final e = await abrirCobro(t);
      await abrirForma(t, 'Despiece detallado');
      await tocarTexto(t, 'Archivar esta forma de cobrar');
      expect(find.textContaining('No se puede archivar'), findsOneWidget);
      expect(find.textContaining('Portón abatible'), findsWidgets);
      await tocarTexto(t, 'Entendido');
      expect(
        (await enBase(
          t,
          () => RepositorioRecetas(e.base).vigente('despiece'),
        ))!.archivada,
        isFalse,
      );
    });

    testWidgets('una forma sin uso se archiva y se vuelve a usar', (t) async {
      final e = await abrirCobro(t);
      await abrirForma(t, 'Por kilo de acero');
      await tocarTexto(t, 'Archivar esta forma de cobrar');
      expect(
        (await enBase(
          t,
          () => RepositorioRecetas(e.base).vigente('por_kilo'),
        ))!.archivada,
        isTrue,
      );
      await hacerVisible(t, find.text('Archivadas'));
      expect(find.text('Archivadas'), findsOneWidget);
      await abrirForma(t, 'Por kilo de acero');
      await tocarTexto(t, 'Volver a usar esta forma de cobrar');
      expect(
        (await enBase(
          t,
          () => RepositorioRecetas(e.base).vigente('por_kilo'),
        ))!.archivada,
        isFalse,
      );
    });
  });

  group('asignar y crear', () {
    testWidgets('cada tipo de trabajo cambia su forma', (t) async {
      final e = await abrirCobro(t);
      await hacerVisible(t, find.text('Qué forma usa cada trabajo'));
      expect(find.text('Qué forma usa cada trabajo'), findsOneWidget);
      await elegirEnHoja(t, const Key('asignar_libre'), 'Por kilo de acero');
      final a = await enBase(
        t,
        () => RepositorioRecetas(e.base).asignaciones(),
      );
      expect(a['libre'], 'por_kilo');
      expect(a['porton_abatible'], 'despiece');
      expect(find.textContaining('quedó asignada'), findsOneWidget);
      expect(find.textContaining('Trabajo libre'), findsWidgets);
    });

    testWidgets('una forma nueva en blanco y otra como copia', (t) async {
      final e = await abrirCobro(t);
      await nuevaForma(t, 'Mi forma');
      expect(
        find.text('Todavía no tiene renglones. Agrega el primero.'),
        findsOneWidget,
      );
      final v = await versiones(t, e, 'mi_forma');
      expect(v.single.receta.conceptos, isEmpty);
      await atras(t);

      await nuevaForma(t, 'Copia mía', copiaDe: 'Por metro cuadrado');
      final copia = (await versiones(t, e, 'copia_mia')).single.receta;
      final origen = (await versiones(t, e, 'por_m2')).single.receta;
      expect(copia.conceptos, origen.conceptos);
      expect(copia.redondeoTotal, origen.redondeoTotal);
    });

    testWidgets('un nombre repetido avisa', (t) async {
      await abrirCobro(t);
      await nuevaForma(t, 'Por metro cuadrado');
      expect(
        find.text('Ya tienes una forma de cobrar con ese nombre. Usa otro.'),
        findsOneWidget,
      );
    });
  });

  group('editor de renglón', () {
    testWidgets('simple a avanzado y de vuelta, sin perder nada', (t) async {
      final e = await abrirCobro(t);
      await abrirForma(t, 'Por metro cuadrado');
      await tocarFinder(t, _icono('Editar Instalación'));
      await hacerVisible(t, find.text('Escribir como fórmula (avanzado)'));
      expect(find.text('Escribir como fórmula (avanzado)'), findsOneWidget);
      await tocarTexto(t, 'Escribir como fórmula (avanzado)');
      await hacerVisible(t, find.byKey(const Key('campo_formula')));
      expect(find.byKey(const Key('campo_formula')), findsOneWidget);
      expect(find.text('instalacion_base'), findsOneWidget);
      await tocarTexto(t, 'Volver al modo simple');
      expect(find.byKey(const Key('campo_formula')), findsNothing);
      await tocarTexto(t, 'Listo');
      await tocarTexto(t, 'Guardar');
      // Nada cambió: sigue la versión 1.
      expect(await versiones(t, e, 'por_m2'), hasLength(1));
    });

    testWidgets('el avanzado explica un error con su posición', (t) async {
      await abrirCobro(t);
      await abrirForma(t, 'Por metro cuadrado');
      await tocarFinder(t, _icono('Editar Instalación'));
      await tocarTexto(t, 'Escribir como fórmula (avanzado)');
      await escribir(t, const Key('campo_formula'), 'area_m2 * tarifa_mano');
      expect(find.textContaining('No conozco «tarifa_mano»'), findsWidgets);
      await hacerVisible(t, find.byKey(const Key('marcador_error')));
      expect(find.byKey(const Key('marcador_error')), findsOneWidget);
      await escribir(t, const Key('campo_formula'), '(area_m2 * 2');
      expect(find.text('Falta cerrar un paréntesis'), findsWidgets);
      await escribir(t, const Key('campo_formula'), '1,5 * area_m2');
      expect(find.textContaining('punto decimal'), findsWidgets);
    });

    testWidgets('tocar un nombre de la ayuda lo inserta', (t) async {
      await abrirCobro(t);
      await abrirForma(t, 'Por metro cuadrado');
      await tocarFinder(t, _icono('Editar Instalación'));
      await tocarTexto(t, 'Escribir como fórmula (avanzado)');
      await escribir(t, const Key('campo_formula'), '');
      await tocarTexto(t, 'Ver nombres que puedo usar');
      await tocarTexto(t, 'area_m2');
      await hacerVisible(t, _caja(const Key('campo_formula')));
      debugPrint(
        'DBG ${find.byKey(const Key('campo_formula')).evaluate().length} ${_caja(const Key('campo_formula')).evaluate().length} ${find.byType(CupertinoTextField).evaluate().length}',
      );
      final campo = t.widget<CupertinoTextField>(
        find.descendant(
          of: find.byKey(const Key('campo_formula')),
          matching: find.byType(CupertinoTextField),
        ),
      );
      expect(campo.controller!.text, 'area_m2');
    });

    testWidgets('una fórmula sin forma simple abre directo en avanzado', (
      t,
    ) async {
      await abrirCobro(t);
      await abrirForma(t, 'Despiece detallado');
      await tocarFinder(t, _icono('Editar Mano de obra'));
      expect(find.byKey(const Key('campo_formula')), findsOneWidget);
      await tocarTexto(t, 'Volver al modo simple');
      expect(find.textContaining('no se puede mostrar'), findsOneWidget);
    });

    testWidgets('un renglón por tipo de trabajo se describe y calcula', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await nuevaForma(t, 'Por tipo');
      await tocarTexto(t, 'Agregar renglón');
      await escribir(t, const Key('campo_nombre'), 'Trabajo');
      await tocarTexto(t, 'Precio por medida');
      await tocarEnCampo(
        t,
        const Key('v0_modo'),
        'Distinto por tipo de trabajo',
      );
      await tocarTexto(t, 'Agregar un tipo de trabajo');
      await tocarEnCampo(t, const Key('v0_caso0_tipo'), 'Portón abatible');
      await escribir(t, const Key('v0_caso0_numero'), '1850');
      await escribir(t, const Key('v0_otro_numero'), '1100');
      await tocarTexto(t, 'Listo');
      expect(
        find.textContaining(
          r'$1,850 por metro cuadrado si es portón abatible; si no, $1,100',
        ),
        findsOneWidget,
      );
      await tocarTexto(t, 'Guardar');
      final r = (await versiones(t, e, 'por_tipo')).first.receta;
      expect(
        r.conceptos.single.formula,
        'area_m2 * si(tipo == "porton_abatible", 1850, 1100)',
      );
    });

    testWidgets('cada una de las 15 bases se guarda, valida y evalúa', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await nuevaForma(t, 'Todas');
      // (nombre, grupo, base o null si es la primera del grupo, valor)
      const casos = [
        ('Fija', 'Cantidad fija', null, '100'),
        ('Area', 'Precio por medida', 'Por metro cuadrado', '10'),
        ('Largo', 'Precio por medida', 'Por metro lineal', '10'),
        ('Peso', 'Precio por medida', 'Por kilo de acero', '10'),
        ('Hojas', 'Precio por medida', 'Por hoja', '10'),
        ('Pintura', 'Precio por medida', 'Por metro cuadrado pintado', '10'),
        ('Uniones', 'Mano de obra', 'Por unión soldada', '10'),
        ('Cortes', 'Mano de obra', 'Por corte', '10'),
        ('Material', 'Sobre el material', 'Sobre el material comprado', '2'),
        ('Herrajes', 'Sobre el material', 'Sobre los herrajes', '2'),
        ('Dato', 'Por un dato del trabajo', null, '12'),
        (
          'Sobre mat',
          'Porcentajes',
          'Porcentaje sobre lo cobrado de material',
          '5',
        ),
        ('Utilidad x', 'Porcentajes', 'Utilidad sobre el costo', '30'),
        ('Desc', 'Porcentajes', 'Descuento', '10'),
        ('Iva', 'Porcentajes', 'Impuesto (IVA)', '16'),
      ];
      for (final c in casos) {
        await tocarTexto(t, 'Agregar renglón');
        await escribir(t, const Key('campo_nombre'), c.$1);
        await tocarTexto(t, c.$2);
        if (c.$3 != null) await tocarTexto(t, c.$3!);
        if (c.$2 == 'Por un dato del trabajo') {
          await tocarEnCampo(
            t,
            const Key('campo_dato_0'),
            'Distancia a la obra (km)',
          );
        }
        await escribir(t, const Key('v0_numero'), c.$4);
        await tocarTexto(t, 'Listo');
      }
      await tocarTexto(t, 'Guardar');
      final receta = (await versiones(t, e, 'todas')).first.receta;
      expect(receta.conceptos, hasLength(15));
      final formulas = receta.conceptos.map((c) => c.formula).toList();
      expect(formulas, [
        '100',
        'area_m2 * 10',
        'largo_m * 10',
        'kg_acero * 10',
        'num_hojas * 10',
        'm2_pintura * 10',
        'uniones * 10',
        'cortes * 10',
        'costo_material_compra * 2',
        'costo_herrajes * 2',
        'distancia_km * 12',
        'total_material * 5%',
        'costo_directo * 30%',
        '-subtotal * 10%',
        'base_impuesto * 16%',
      ]);
      // Y la receta guardada evalúa con un trabajo real.
      final ctx = await enBase(t, () => CalculadorOpciones(e.base).contexto());
      final entrada = EntradaPresupuesto(
        plantilla: 'porton_abatible',
        parametros: await _parametrosDe(
          t,
          e,
          plantillasEstandar.porId('porton_abatible'),
        ),
        datosTrabajo: ctx.iniciales,
        catalogo: ctx.catalogo,
        parametrosUsuario: ctx.tarifas,
        receta: receta,
        ajustes: const Ajustes(),
      );
      final r = calcularPresupuesto(entrada);
      expect(r.hayErrores, isFalse, reason: '${r.problemas}');
      expect(r.evaluacion!.total, greaterThan(0));
    });

    testWidgets('un valor incompleto avisa y no se guarda', (t) async {
      await abrirCobro(t);
      await nuevaForma(t, 'Incompleta');
      await tocarTexto(t, 'Agregar renglón');
      await tocarTexto(t, 'Listo');
      expect(find.text('Escribe un nombre para el renglón.'), findsOneWidget);
      await hacerVisible(t, find.text('Faltan valores por escribir.'));
      expect(find.text('Faltan valores por escribir.'), findsOneWidget);
    });

    testWidgets('salir del renglón con cambios pide confirmar', (t) async {
      await abrirCobro(t);
      await abrirForma(t, 'Por metro cuadrado');
      await tocarFinder(t, _icono('Editar Motor'));
      await escribir(t, const Key('campo_nombre'), 'Motor eléctrico');
      await atras(t);
      expect(find.text('Hay cambios sin guardar'), findsOneWidget);
    });
  });

  group('vista previa y comparación', () {
    testWidgets('la vista previa da el mismo total que el motor', (t) async {
      final e = await abrirCobro(t);
      await abrirForma(t, 'Por metro cuadrado');
      await hacerVisible(t, find.byKey(const Key('previa_total')));
      final textoTotal = t
          .widget<Text>(find.byKey(const Key('previa_total')))
          .data!;
      final ctx = await enBase(t, () => CalculadorOpciones(e.base).contexto());
      final receta = ctx.recetas['por_m2']!;
      // El primer trabajo de muestra es la primera plantilla del registro.
      final entrada = EntradaPresupuesto(
        plantilla: plantillasEstandar.todas.first.id,
        parametros: await _parametrosDe(t, e, plantillasEstandar.todas.first),
        datosTrabajo: ctx.iniciales,
        catalogo: ctx.catalogo,
        parametrosUsuario: ctx.tarifas,
        receta: receta,
        ajustes: const Ajustes(),
      );
      final total = calcularPresupuesto(entrada).evaluacion!.total;
      final pesos = total ~/ 100;
      final esperado =
          '\$${_miles(pesos)}.${(total % 100).toString().padLeft(2, '0')}';
      expect(textoTotal, esperado);
    });

    testWidgets('la vista previa dice qué renglón tiene el error', (t) async {
      await abrirCobro(t);
      await nuevaForma(t, 'Con error');
      await tocarTexto(t, 'Agregar renglón');
      await escribir(t, const Key('campo_nombre'), 'Roto');
      await escribir(t, const Key('v0_numero'), '1');
      await tocarTexto(t, 'Escribir como fórmula (avanzado)');
      await escribir(t, const Key('campo_formula'), 'area_m2 / 0');
      await asentar(t);
      await hacerVisible(t, find.byKey(const Key('previa_errores')));
      expect(find.textContaining('En «Roto»'), findsOneWidget);
      expect(find.textContaining('entre cero'), findsWidgets);
    });

    testWidgets('comparar da los montos que calcula el motor', (t) async {
      final e = await abrirCobro(t);
      await tocarTexto(t, 'Comparar formas de cobrar');
      final ctx = await enBase(t, () => CalculadorOpciones(e.base).contexto());
      final plantilla = plantillasEstandar.todas.first;
      final materiales = await _parametrosDe(t, e, plantilla);
      int totalCon(String clave) => calcularPresupuesto(
        EntradaPresupuesto(
          plantilla: plantilla.id,
          parametros: materiales,
          datosTrabajo: ctx.iniciales,
          catalogo: ctx.catalogo,
          parametrosUsuario: ctx.tarifas,
          receta: ctx.recetas[clave]!,
          ajustes: const Ajustes(),
        ),
      ).evaluacion!.total;
      final a = totalCon('despiece');
      final b = totalCon('material_por_factor');
      String din(int c) =>
          '\$${_miles(c ~/ 100)}.${(c % 100).toString().padLeft(2, '0')}';
      expect(t.widget<Text>(find.byKey(const Key('total_a'))).data, din(a));
      expect(t.widget<Text>(find.byKey(const Key('total_b'))).data, din(b));
      final d = b - a;
      final esperado = d >= 0 ? '+${din(d)}' : '-${din(-d)}';
      expect(
        t.widget<Text>(find.byKey(const Key('comparar_diferencia'))).data,
        endsWith(esperado),
      );
      await hacerVisible(t, find.textContaining('Material:'));
      expect(find.textContaining('Material:'), findsWidgets);
    });
  });

  group('presupuestos y muestras', () {
    testWidgets('guardar una forma no cambia un presupuesto ya enviado', (
      t,
    ) async {
      // El proyecto se envía antes de abrir la app, con su propia base.
      final db = baseEnMemoria();
      final plantilla = plantillasEstandar.porId('reja_ventana');
      final proyecto = await enBase(t, () async {
        await CargadorSemillas(
          db,
          leer: lectorDeMemoria(leerSemillasDelDisco()),
          ahora: () => ahoraDePrueba,
        ).cargarSiHaceFalta();
        final ctx = await CalculadorOpciones(db).contexto();
        final repo = RepositorioProyectos(db, ahora: () => ahoraDePrueba);
        final p = await repo.crear(
          titulo: 'Reja de la casa',
          tipo: TipoRegistro.trabajo,
          opcion: DatosOpcion(
            nombre: 'Reja',
            plantilla: plantilla.id,
            parametros: await _parametrosEn(db, plantilla),
            datosTrabajo: ctx.iniciales,
            ajustes: const Ajustes(),
            recetaClave: 'despiece',
            recetaVersion: 1,
          ),
        );
        await repo.cambiarEstado(p.id, EstadoTrabajo.enviado);
        return p;
      });
      final e = await montarApp(t, base: db);
      await tocarPestana(t, 'Cobro');
      await asentar(t);
      Future<Opcion> opcion() => enBase(
        t,
        () async => (await RepositorioProyectos(
          e.base,
          ahora: () => ahoraDePrueba,
        ).opciones(proyecto.id)).first,
      );
      final antes = await opcion();
      expect(antes.congelada, isTrue);
      expect(antes.datos.totalCentavos, isNotNull);

      await abrirForma(t, 'Despiece detallado');
      await escribir(t, const Key('campo_multiplo'), '5000');
      await tocarTexto(t, 'Guardar');
      expect(await versiones(t, e, 'despiece'), hasLength(2));

      final despues = await opcion();
      expect(despues.congelada, isTrue);
      expect(despues.datos.totalCentavos, antes.datos.totalCentavos);
      expect(despues.instantanea, antes.instantanea);
      // Y la forma nueva sí cobra distinto con lo vigente.
      final ctx = await enBase(t, () => CalculadorOpciones(e.base).contexto());
      final hoy = ctx.calcular(antes.datos).resultado.evaluacion!.total;
      expect(hoy, isNot(antes.datos.totalCentavos));
    });

    testWidgets('un material descontinuado no rompe la vista previa', (
      t,
    ) async {
      final e = await abrirCobro(t);
      await enBase(t, () async {
        final repo = RepositorioCatalogo(e.base);
        for (final a in await repo.listar()) {
          if (a.articulo.clave == 'angulo-1x1-8') {
            await repo.activar(a.id, activo: false);
          }
        }
      });
      await abrirForma(t, 'Por metro cuadrado');
      await asentar(t);
      expect(find.textContaining('no está en tu catálogo'), findsNothing);
    });
  });

  group('formato en pantalla chica y letra grande', () {
    for (final escala in [1.3, 2.0]) {
      for (final brillo in [Brightness.light, Brightness.dark]) {
        testWidgets('sin desbordes con letra $escala en $brillo', (t) async {
          final guias = t.ensureSemantics();
          await abrirCobro(t, escala: escala, brillo: brillo);
          await abrirForma(t, 'Despiece detallado');
          await asentar(t);
          await expectLater(t, meetsGuideline(textContrastGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await tocarFinder(t, _icono('Editar Instalación'));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
          expect(t.takeException(), isNull);
          await atras(t);
          await atras(t);
          await tocarTexto(t, 'Comparar formas de cobrar');
          expect(t.takeException(), isNull);
          guias.dispose();
        });
      }
    }

    testWidgets('ningún texto del cobro usa jerga ni claves', (t) async {
      final guias = t.ensureSemantics();
      await abrirCobro(t);
      final jerga = RegExp(r'receta|concepto|f[oó]rmula', caseSensitive: false);
      // Todo lo que se lee: Text, Text.rich y las etiquetas de accesibilidad.
      String visible() {
        final textos = t
            .widgetList<RichText>(find.byType(RichText))
            .map((w) => w.text.toPlainText());
        final etiquetas = t
            .widgetList<Semantics>(find.byType(Semantics))
            .map((w) => w.properties.label ?? '');
        // El botón del modo avanzado puede llamarse así: es el editor.
        return [
          ...textos,
          ...etiquetas,
        ].join('\n').replaceAll('Escribir como fórmula (avanzado)', '');
      }

      expect(jerga.hasMatch(visible()), isFalse);
      await abrirForma(t, 'Despiece detallado');
      expect(visible(), isNot(contains('costo_material_compra')));
      expect(visible(), isNot(contains('tarifa_hora')));
      expect(jerga.hasMatch(visible()), isFalse);
      await tocarFinder(t, _icono('Editar Instalación'));
      expect(visible(), isNot(contains('instalacion_base')));
      expect(jerga.hasMatch(visible()), isFalse);
      guias.dispose();
    });
  });
}
