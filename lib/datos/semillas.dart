/// Carga única de las semillas de EJEMPLO en una base vacía
/// (`docs/MODELO_DE_DATOS.md` §7).
library;

import 'dart:convert';

import '../motor/catalogo/articulo.dart';
import '../motor/catalogo/catalogo.dart';
import '../motor/error_motor.dart';
import '../motor/recetas/receta.dart';
import 'base.dart';
import 'error_datos.dart';
import 'modelos/configuracion.dart';
import 'reloj.dart';
import 'repositorios/ajustes.dart';
import 'repositorios/catalogo.dart';
import 'repositorios/cobro.dart';

/// Lee un recurso empaquetado; en la app es `rootBundle.loadString`.
typedef LectorDeRecursos = Future<String> Function(String ruta);

const String _carpeta = 'assets/semillas';

class _TarifaSemilla {
  _TarifaSemilla(
    this.clave,
    this.nombre,
    this.tipo,
    this.valor,
    this.unidad,
    this.descripcion,
  );

  final String clave;
  final String nombre;
  final TipoTarifa tipo;
  final Object valor;
  final String unidad;
  final String descripcion;
}

class _CampoSemilla {
  _CampoSemilla(
    this.clave,
    this.nombre,
    this.tipo,
    this.opciones,
    this.defecto,
  );

  final String clave;
  final String nombre;
  final TipoCampo tipo;
  final List<String> opciones;
  final Object? defecto;
}

enum _Estado { marcada, conDatos, vacia }

/// Lo ya leído y validado de los cuatro archivos.
class _Semillas {
  _Semillas({
    required this.constantes,
    required this.articulos,
    required this.calibres,
    required this.tarifas,
    required this.campos,
    required this.recetas,
    required this.porPlantilla,
    required this.materialesIniciales,
  });

  final Constantes constantes;
  final List<Articulo> articulos;
  final Map<int, double> calibres;
  final List<_TarifaSemilla> tarifas;
  final List<_CampoSemilla> campos;
  final List<Receta> recetas;
  final Map<String, String> porPlantilla;

  /// Plantilla → parámetro → clave de artículo.
  final Map<String, Map<String, String>> materialesIniciales;
}

class CargadorSemillas {
  CargadorSemillas(
    this._base, {
    required LectorDeRecursos leer,
    Reloj ahora = relojDelSistema,
  }) : _leer = leer, // ignore: prefer_initializing_formals
       _ahora = ahora; // ignore: prefer_initializing_formals

  /// Versión del juego de semillas que escribe este código.
  static const int version = 1;

  final BaseDatos _base;
  final LectorDeRecursos _leer;
  final Reloj _ahora;

  Future<bool>? _enCurso;

  /// `true` si cargó ahora. Comparte la carga en curso solo dentro de esta
  /// instancia; entre instancias, la marca (revisada otra vez dentro de la
  /// transacción) evita que se cargue dos veces.
  Future<bool> cargarSiHaceFalta() => _enCurso ??= _hacer().whenComplete(() {
    _enCurso = null;
  });

  Future<_Estado> _estado() async {
    if (await RepositorioAjustes(_base).leer(ClaveAjuste.semillas) != null) {
      return _Estado.marcada;
    }
    return await _hayDatos() ? _Estado.conDatos : _Estado.vacia;
  }

  Future<bool> _hacer() async {
    _Semillas? leidas;
    while (true) {
      // La lectura de archivos va fuera de la transacción: una lectura lenta
      // no debe bloquear las demás consultas de la base.
      if (leidas == null) {
        final estado = await _estado();
        if (estado == _Estado.marcada) return false;
        if (estado == _Estado.vacia) leidas = await _leerTodo();
      }
      final listo = await _base.transaction<bool?>(() async {
        final estado = await _estado();
        if (estado == _Estado.marcada) return false;
        final ajustes = RepositorioAjustes(_base);
        if (estado == _Estado.conDatos) {
          await _marcar(ajustes);
          return false;
        }
        if (leidas == null) return null; // se vació entre las dos revisiones
        await _escribir(leidas, ajustes);
        await _marcar(ajustes);
        return true;
      });
      if (listo != null) return listo;
    }
  }

  Future<void> _marcar(RepositorioAjustes a) => a.guardar(
    ClaveAjuste.semillas,
    {'version': version, 'fecha': _ahora().toUtc().toIso8601String()},
  );

  Future<bool> _hayDatos() async {
    final b = _base;
    final filas = [
      await (b.select(b.articulos)..limit(1)).get(),
      await (b.select(b.parametros)..limit(1)).get(),
      await (b.select(b.camposTrabajo)..limit(1)).get(),
      await (b.select(b.recetas)..limit(1)).get(),
      await (b.select(b.proyectos)..limit(1)).get(),
    ];
    return filas.any((f) => f.isNotEmpty);
  }

  Future<Map<String, Object?>> _archivo(String nombre) async {
    ErrorDatos mal(Object motivo) =>
        ErrorDatos('semilla_invalida', detalle: '$nombre: $motivo');
    final String texto;
    try {
      texto = await _leer('$_carpeta/$nombre.json');
    } on Object catch (e) {
      throw mal('ilegible ($e)');
    }
    try {
      return (jsonDecode(texto) as Map).cast<String, Object?>();
    } on Object catch (e) {
      throw mal('mal formado ($e)');
    }
  }

  Future<_Semillas> _leerTodo() async {
    final catalogo = await _archivo('catalogo');
    final calibres = await _archivo('calibres');
    final parametros = await _archivo('parametros');
    final recetas = await _archivo('recetas');
    final iniciales = await _archivo('iniciales');

    T en<T>(String nombre, T Function() f) {
      try {
        return f();
      } on ErrorDatos {
        rethrow;
      } on Object catch (e) {
        throw ErrorDatos('semilla_invalida', detalle: '$nombre: $e');
      }
    }

    Map<String, Map<String, Object?>> mapa(Object? m) => {
      for (final e in (m! as Map).entries)
        e.key as String: (e.value! as Map).cast<String, Object?>(),
    };

    return _Semillas(
      constantes: en(
        'catalogo',
        () => Constantes.fromJson(
          (catalogo['constantes']! as Map).cast<String, Object?>(),
        ),
      ),
      articulos: en(
        'catalogo',
        () => [
          for (final a in catalogo['articulos']! as List)
            Articulo.fromJson((a! as Map).cast<String, Object?>()),
        ],
      ),
      calibres: en(
        'calibres',
        () => {
          for (final e in (calibres['calibres']! as Map).entries)
            int.parse(e.key as String): (e.value! as num).toDouble(),
        },
      ),
      tarifas: en('parametros', () {
        return [
          for (final e in mapa(parametros['parametros']).entries)
            _tarifa(e.key, e.value),
        ];
      }),
      campos: en('parametros', () {
        return [
          for (final e in mapa(parametros['campos_trabajo']).entries)
            _campo(e.key, e.value),
        ];
      }),
      recetas: en(
        'recetas',
        () => [
          for (final r in recetas['recetas']! as List)
            Receta.fromJson((r! as Map).cast<String, Object?>()),
        ],
      ),
      porPlantilla: en(
        'recetas',
        () => {
          for (final e in (recetas['por_plantilla']! as Map).entries)
            e.key as String: e.value! as String,
        },
      ),
      materialesIniciales: en(
        'iniciales',
        () => {
          for (final e in mapa(iniciales['materiales']).entries)
            e.key: {for (final m in e.value.entries) m.key: m.value! as String},
        },
      ),
    );
  }

  static _TarifaSemilla _tarifa(String clave, Map<String, Object?> p) {
    final tipo = TipoTarifa.values.byName(p['tipo']! as String);
    final valor = p['valor'];
    final bien = switch (tipo) {
      TipoTarifa.numero => valor is num,
      TipoTarifa.booleano => valor is bool,
    };
    if (!bien) {
      throw FormatException('valor de $clave no es de tipo ${tipo.name}');
    }
    return _TarifaSemilla(
      clave,
      p['nombre']! as String,
      tipo,
      valor!,
      (p['unidad'] as String?) ?? '',
      (p['descripcion'] as String?) ?? '',
    );
  }

  static _CampoSemilla _campo(String clave, Map<String, Object?> c) {
    final opciones = [
      for (final o in (c['opciones'] as List?) ?? const []) o! as String,
    ];
    return _CampoSemilla(
      clave,
      c['nombre']! as String,
      TipoCampo.values.byName(c['tipo']! as String),
      opciones,
      c['defecto'],
    );
  }

  /// Los errores esperados de los repositorios se cuentan como semilla mala;
  /// los de la base (cerrada, sin espacio) salen tal cual.
  Future<void> _paso(String archivo, Future<void> Function() f) async {
    try {
      await f();
    } on ErrorDatos catch (e) {
      throw ErrorDatos(
        'semilla_invalida',
        detalle: '$archivo: ${e.codigo} ${e.detalle ?? ''}'.trim(),
      );
    } on ErrorMotor catch (e) {
      throw ErrorDatos(
        'semilla_invalida',
        detalle: '$archivo: ${e.codigo} ${e.detalle ?? ''}'.trim(),
      );
    }
  }

  Future<void> _escribir(_Semillas s, RepositorioAjustes ajustes) async {
    await _paso('catalogo', () => ajustes.guardarConstantes(s.constantes));
    await _paso('calibres', () => ajustes.guardarCalibres(s.calibres));

    final catalogo = RepositorioCatalogo(_base, ahora: _ahora);
    await _paso('catalogo', () async {
      for (final a in s.articulos) {
        await catalogo.crear(a, esEjemplo: true);
      }
    });

    final tarifas = RepositorioTarifas(_base);
    await _paso('parametros', () async {
      for (final t in s.tarifas) {
        await tarifas.crear(
          clave: t.clave,
          nombre: t.nombre,
          tipo: t.tipo,
          valor: t.valor,
          unidad: t.unidad,
          descripcion: t.descripcion,
          esEjemplo: true,
        );
      }
    });

    final campos = RepositorioCampos(_base);
    await _paso('parametros', () async {
      for (final c in s.campos) {
        await campos.crear(
          clave: c.clave,
          nombre: c.nombre,
          tipo: c.tipo,
          opciones: c.opciones,
          defecto: c.defecto,
        );
      }
    });

    final recetas = RepositorioRecetas(_base, ahora: _ahora);
    await _paso('recetas', () async {
      for (final r in s.recetas) {
        await recetas.guardar(r, esEjemplo: true);
      }
      for (final e in s.porPlantilla.entries) {
        await recetas.asignar(e.key, e.value);
      }
    });

    await _paso('iniciales', () async {
      final claves = {for (final a in s.articulos) a.clave};
      for (final clave in s.materialesIniciales.values.expand(
        (m) => m.values,
      )) {
        if (!claves.contains(clave)) {
          throw ErrorDatos('no_encontrado', detalle: 'articulo $clave');
        }
      }
      await ajustes.guardar(
        ClaveAjuste.ultimosMateriales,
        s.materialesIniciales,
      );
    });
  }
}
