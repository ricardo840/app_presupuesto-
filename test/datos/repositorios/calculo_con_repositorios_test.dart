import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/base.dart';
import 'package:linforge/datos/modelos/configuracion.dart';
import 'package:linforge/datos/repositorios/ajustes.dart';
import 'package:linforge/datos/repositorios/catalogo.dart';
import 'package:linforge/datos/repositorios/cobro.dart';
import 'package:linforge/motor/catalogo/articulo.dart';
import 'package:linforge/motor/catalogo/catalogo.dart';
import 'package:linforge/motor/presupuesto.dart';
import 'package:linforge/motor/recetas/receta.dart';

import '../../soporte/fixtures.dart';
import '../soporte_base.dart';
import 'soporte_configuracion.dart';

List<Map<String, Object?>> _lista(Object? v) =>
    (v! as List<Object?>).cast<Map<String, Object?>>();

void main() {
  late BaseDatos db;
  setUp(() => db = abrirEnMemoria());
  tearDown(() => db.close());

  test(
    'catálogo, tarifas, campos y receta guardados reproducen el dorado',
    () async {
      final reloj = RelojFijo();
      final catalogoRepo = RepositorioCatalogo(db, ahora: reloj.reloj);
      final tarifas = RepositorioTarifas(db);
      final campos = RepositorioCampos(db);
      final recetas = RepositorioRecetas(db, ahora: reloj.reloj);
      final ajustes = RepositorioAjustes(db);

      final catalogoJson = cargarEntrada('catalogo');
      await ajustes.guardarConstantes(
        Constantes.fromJson(
          (catalogoJson['constantes']! as Map).cast<String, Object?>(),
        ),
      );
      for (final a in _lista(catalogoJson['articulos'])) {
        await catalogoRepo.crear(Articulo.fromJson(a), esEjemplo: true);
      }

      final params = cargarEntrada('parametros');
      for (final e in (params['parametros']! as Map<String, Object?>).entries) {
        final p = e.value! as Map<String, Object?>;
        await tarifas.crear(
          clave: e.key,
          nombre: e.key,
          tipo: TipoTarifa.values.byName(p['tipo']! as String),
          valor: p['valor']!,
          unidad: p['unidad']! as String,
          descripcion: p['descripcion']! as String,
        );
      }
      for (final e
          in (params['campos_trabajo']! as Map<String, Object?>).entries) {
        final c = e.value! as Map<String, Object?>;
        await campos.crear(
          clave: e.key,
          nombre: c['nombre']! as String,
          tipo: TipoCampo.values.byName(c['tipo']! as String),
          defecto: c['defecto'],
        );
      }
      for (final r in _lista(cargarEntrada('recetas')['recetas'])) {
        await recetas.guardar(Receta.fromJson(r), esEjemplo: true);
      }

      final dorado = cargarDorado('reja_1200x1000');
      final entrada = dorado['entrada']! as Map<String, Object?>;
      final esperado =
          ((dorado['esperado']! as Map<String, Object?>)['evaluaciones']!
                  as Map<String, Object?>)['despiece']!
              as Map<String, Object?>;

      final catalogo = await catalogoRepo.catalogoDelMotor(
        await ajustes.constantes(),
      );
      final vigente = (await recetas.vigente('despiece'))!;
      final r = calcularPresupuesto(
        EntradaPresupuesto(
          plantilla: entrada['plantilla']! as String,
          parametros: (entrada['parametros']! as Map).cast<String, Object?>(),
          datosTrabajo: {
            ...await campos.valoresIniciales(),
            ...(entrada['datos_trabajo']! as Map).cast<String, Object?>(),
          },
          catalogo: catalogo,
          parametrosUsuario: await tarifas.valores(),
          receta: vigente.receta,
          ajustes: const Ajustes(),
        ),
      );

      expect(r.hayErrores, false, reason: '${r.problemas}');
      int cent(Object? pesos) => ((pesos! as num) * 100).round();
      final ev = r.evaluacion!;
      expect(ev.total, cent(esperado['total']));
      expect(ev.suma, cent(esperado['suma']));
      expect(ev.ajusteRedondeo, cent(esperado['ajuste_redondeo']));
      final lineas = _lista(esperado['lineas']);
      expect(
        [for (final l in ev.lineas) l.clave],
        [for (final l in lineas) l['clave']],
      );
      for (var i = 0; i < lineas.length; i++) {
        if (ev.lineas[i].categoria != Categoria.auxiliar) {
          expect(
            ev.lineas[i].centavos,
            cent(lineas[i]['valor']),
            reason: '${lineas[i]['clave']}',
          );
        }
      }
    },
  );
}
