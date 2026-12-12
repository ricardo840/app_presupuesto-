import 'package:drift/drift.dart';

import '../base.dart';
import '../error_datos.dart';
import '../modelos/proyecto.dart';

const _conAcento = 'áàäâéèëêíìïîóòöôúùüûñÁÀÄÂÉÈËÊÍÌÏÎÓÒÖÔÚÙÜÛÑ';
const _sinAcento = 'aaaaeeeeiiiioooouuuunAAAAEEEEIIIIOOOOUUUUN';

/// Minúsculas y sin acentos, para buscar sin que importen.
String normalizarBusqueda(String texto) {
  final b = StringBuffer();
  for (final r in texto.runes) {
    final c = String.fromCharCode(r);
    final i = _conAcento.indexOf(c);
    b.write(i >= 0 ? _sinAcento[i] : c);
  }
  return b.toString().toLowerCase();
}

String? _limpiar(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

String _nombreValido(String nombre) {
  final t = nombre.trim();
  if (t.isEmpty) throw const ErrorDatos('valor_invalido', detalle: 'nombre');
  return t;
}

Cliente _aModelo(FilaCliente f) => Cliente(
  id: f.id,
  nombre: f.nombre,
  telefono: f.telefono,
  direccion: f.direccion,
  notas: f.notas,
);

class RepositorioClientes {
  RepositorioClientes(this._base);

  final BaseDatos _base;

  List<Cliente> _ordenar(List<FilaCliente> filas) {
    final l = filas.map(_aModelo).toList();
    l.sort((a, b) {
      final c = normalizarBusqueda(a.nombre)
          .compareTo(normalizarBusqueda(b.nombre));
      return c != 0 ? c : a.id.compareTo(b.id);
    });
    return l;
  }

  Stream<List<Cliente>> observar() =>
      _base.select(_base.clientes).watch().map(_ordenar);

  Future<List<Cliente>> listar() async =>
      _ordenar(await _base.select(_base.clientes).get());

  /// Sin acentos ni mayúsculas, en nombre y teléfono.
  Future<List<Cliente>> buscar(String texto) async {
    final q = normalizarBusqueda(texto.trim());
    final todos = await listar();
    if (q.isEmpty) return todos;
    return [
      for (final c in todos)
        if (normalizarBusqueda(c.nombre).contains(q) ||
            normalizarBusqueda(c.telefono ?? '').contains(q))
          c,
    ];
  }

  Future<Cliente?> porId(int id) async {
    final f = await (_base.select(
      _base.clientes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return f == null ? null : _aModelo(f);
  }

  Future<Cliente> crear({
    required String nombre,
    String? telefono,
    String? direccion,
    String? notas,
  }) async {
    final n = _nombreValido(nombre);
    final id = await _base
        .into(_base.clientes)
        .insert(
          ClientesCompanion.insert(
            nombre: n,
            telefono: Value(_limpiar(telefono)),
            direccion: Value(_limpiar(direccion)),
            notas: Value(_limpiar(notas)),
          ),
        );
    return Cliente(
      id: id,
      nombre: n,
      telefono: _limpiar(telefono),
      direccion: _limpiar(direccion),
      notas: _limpiar(notas),
    );
  }

  /// Guarda todos los campos de `cliente`; un opcional vacío lo deja en blanco.
  Future<void> editar(Cliente cliente) async {
    final n = _nombreValido(cliente.nombre);
    final filas =
        await (_base.update(
          _base.clientes,
        )..where((t) => t.id.equals(cliente.id))).write(
          ClientesCompanion(
            nombre: Value(n),
            telefono: Value(_limpiar(cliente.telefono)),
            direccion: Value(_limpiar(cliente.direccion)),
            notas: Value(_limpiar(cliente.notas)),
          ),
        );
    if (filas == 0) {
      throw ErrorDatos('no_encontrado', detalle: 'cliente ${cliente.id}');
    }
  }

  /// Los proyectos del cliente quedan sin cliente (lo hace la base).
  Future<void> borrar(int id) async {
    final filas = await (_base.delete(
      _base.clientes,
    )..where((t) => t.id.equals(id))).go();
    if (filas == 0) throw ErrorDatos('no_encontrado', detalle: 'cliente $id');
  }
}
