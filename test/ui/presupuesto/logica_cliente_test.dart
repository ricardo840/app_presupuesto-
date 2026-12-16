import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/estados.dart';
import 'package:linforge/datos/modelos/proyecto.dart';
import 'package:linforge/datos/presupuestos.dart';
import 'package:linforge/motor/plantillas/registro_estandar.dart';
import 'package:linforge/motor/recetas/presentacion.dart';
import 'package:linforge/ui/formato.dart';
import 'package:linforge/ui/presupuesto/logica_cliente.dart';

import '../proyectos/ayudas_proyectos.dart';
import 'soporte_presupuesto.dart';

typedef _Op = ({Opcion opcion, PresupuestoDeOpcion presupuesto});

Future<List<_Op>> _opciones(Banco b, int proyecto) async => [
  for (final o in await b.repo.opciones(proyecto))
    (opcion: o, presupuesto: await b.servicio.deOpcion(o)),
];

List<PaginaCliente> _paginas(
  List<_Op> ops, {
  bool ejemplo = false,
  String titulo = 'Reja de ventana 47 1/4 × 39 3/8"',
}) => armarPaginasCliente(
  tituloTrabajo: titulo,
  opciones: ops,
  registro: plantillasEstandar,
  unidad: UnidadMedida.metros,
  esEjemplo: (_) => ejemplo,
);

void main() {
  late Banco b;

  setUp(() async => b = Banco(await baseConDorados()));
  tearDown(() => b.db.close());

  test('por categorías: total y renglones, sin nombres internos', () async {
    final y = await b.trabajo('Reja', opciones: ['Reja']);
    final p = _paginas(await _opciones(b, y.id)).single;
    expect(p.total, totalRejaDorada);
    expect(p.renglones, isNotEmpty);
    final texto = [
      p.titulo,
      p.descripcion,
      for (final r in p.renglones) '${r.nombre} ${r.monto}',
    ].join(' ').toLowerCase();
    for (final interno in ['utilidad', 'consumible', 'costo', 'merma']) {
      expect(texto, isNot(contains(interno)));
    }
    expect(p.plano, isNotNull);
    expect(p.descripcion, isNotNull);
    expect(p.etiquetaOpcion, isNull);
  });

  test('en modo total no hay renglones', () async {
    final y = await b.repo.crear(
      titulo: 'Reja',
      tipo: TipoRegistro.trabajo,
      opcion: await b.conTotal(
        datosReja().copyWith(presentacion: ModoPresentacion.total),
      ),
    );
    final p = _paginas(await _opciones(b, y.id)).single;
    expect(p.renglones, isEmpty);
    expect(p.total, totalRejaDorada);
  });

  test('con varias opciones se numeran y la inicial se elige por id', () async {
    final y = await b.trabajo('Reja', opciones: ['Sencilla', 'Reforzada']);
    final ps = _paginas(await _opciones(b, y.id));
    expect(ps.map((p) => p.etiquetaOpcion), ['Opción 1 de 2', 'Opción 2 de 2']);
    expect(ps.map((p) => p.nombreOpcion), ['Sencilla', 'Reforzada']);
    expect(paginaInicial(ps, ps[1].opcionId), 1);
    expect(paginaInicial(ps, 9999), 0);
    expect(paginaInicial(ps, null), 0);
  });

  test('el título no parte las medidas', () async {
    final y = await b.trabajo('Reja');
    final p = _paginas(await _opciones(b, y.id)).single;
    expect(p.titulo, sinPartirMedidas('Reja de ventana 47 1/4 × 39 3/8"'));
    expect(p.titulo, isNot(contains('47 1/4')));
  });

  test('la marca EJEMPLO sale cuando hay datos de ejemplo', () async {
    final y = await b.trabajo('Reja');
    final ops = await _opciones(b, y.id);
    expect(_paginas(ops, ejemplo: true).single.esEjemplo, isTrue);
    expect(_paginas(ops).single.esEjemplo, isFalse);
  });

  test('usaDatosDeEjemplo detecta lo sembrado como ejemplo', () async {
    final y = await b.trabajo('Reja');
    final ops = await _opciones(b, y.id);
    expect(
      usaDatosDeEjemplo(
        ops.single.presupuesto,
        materiales: await b.catalogo.observar().first,
        tarifas: const [],
        formas: const [],
      ),
      isTrue,
    );
    expect(
      usaDatosDeEjemplo(
        ops.single.presupuesto,
        materiales: const [],
        tarifas: const [],
        formas: const [],
      ),
      isFalse,
    );
  });

  test('una opción enviada usa su instantánea', () async {
    final y = await b.trabajo('Reja', estado: EstadoTrabajo.enviado);
    final o = (await b.repo.opciones(y.id)).single;
    expect(o.congelada, isTrue);
    expect(o.instantanea, isNotNull);
    final ops = await _opciones(b, y.id);
    expect(ops.single.presupuesto.congelado, isTrue);
    final p = _paginas(ops).single;
    expect(p.total, dinero(ops.single.presupuesto.presentacion!.total));
    expect(p.total, totalRejaDorada);
  });

  test('una opción con errores no es página', () async {
    final y = await b.trabajo('Reja');
    final malo = datosReja(nombre: 'Rota', ancho: -5);
    await b.repo.agregarOpcion(y.id, malo);
    final ps = _paginas(await _opciones(b, y.id));
    expect(ps, hasLength(1));
    expect(ps.single.etiquetaOpcion, isNull);
  });
}
