import 'package:flutter_test/flutter_test.dart';
import 'package:linforge/datos/error_datos.dart';
import 'package:linforge/datos/estados.dart';

void main() {
  const validas = {
    (EstadoTrabajo.borrador, EstadoTrabajo.enviado),
    (EstadoTrabajo.enviado, EstadoTrabajo.aprobado),
    (EstadoTrabajo.enviado, EstadoTrabajo.rechazado),
    (EstadoTrabajo.aprobado, EstadoTrabajo.enProceso),
    (EstadoTrabajo.aprobado, EstadoTrabajo.rechazado),
    (EstadoTrabajo.enProceso, EstadoTrabajo.terminado),
  };

  test('de 36 combinaciones solo 6 son válidas', () {
    var n = 0;
    for (final de in EstadoTrabajo.values) {
      for (final a in EstadoTrabajo.values) {
        final esperada = validas.contains((de, a));
        expect(transicionValida(de, a), esperada, reason: '$de → $a');
        if (esperada) {
          n++;
          comprobarTransicion(de, a);
        } else {
          expect(
            () => comprobarTransicion(de, a),
            throwsA(
              ErrorDatos(
                'transicion_invalida',
                detalle: '${de.clave} → ${a.clave}',
              ),
            ),
          );
        }
      }
    }
    expect(n, 6);
  });

  test('el detalle del error usa las claves', () {
    expect(
      () => comprobarTransicion(EstadoTrabajo.borrador, EstadoTrabajo.aprobado),
      throwsA(
        const ErrorDatos('transicion_invalida', detalle: 'borrador → aprobado'),
      ),
    );
  });

  test('claves, porClave y estados finales', () {
    expect(EstadoTrabajo.enProceso.clave, 'en_proceso');
    for (final e in EstadoTrabajo.values) {
      expect(EstadoTrabajo.porClave(e.clave), e);
    }
    expect(EstadoTrabajo.porClave('raro'), isNull);
    expect(EstadoTrabajo.porClave(null), isNull);
    expect(EstadoTrabajo.values.where((e) => e.esFinal), [
      EstadoTrabajo.terminado,
      EstadoTrabajo.rechazado,
    ]);
    expect(TipoRegistro.porClave('modelo'), TipoRegistro.modelo);
    expect(TipoRegistro.porClave('x'), isNull);
  });
}
