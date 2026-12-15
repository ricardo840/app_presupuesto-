/// Traducción de las unidades técnicas de las tarifas (`$/h`, `fraccion`…) a
/// lo que ve y escribe el herrero. Es el único lugar que las conoce; el resto
/// de las pantallas solo pregunta por el tipo de valor y su etiqueta.
library;

import '../../datos/modelos/configuracion.dart';
import '../formato.dart';

/// Cómo se captura y se muestra el valor de una tarifa.
enum TipoValor { dinero, porcentaje, numero, sino }

/// Un tipo de valor con lo que se escribe junto a él.
class UnidadCobro {
  const UnidadCobro(this.tipo, this.sufijo, {this.sufijoUno});

  final TipoValor tipo;

  /// `por hora`, `%`, `min`; vacío si no lleva.
  final String sufijo;

  /// Forma para el valor 1 (`persona`), si cambia.
  final String? sufijoUno;

  String sufijoPara(double valor) =>
      valor == 1 && sufijoUno != null ? sufijoUno! : sufijo;
}

const Map<String, UnidadCobro> _conocidas = {
  r'$/h': UnidadCobro(TipoValor.dinero, 'por hora'),
  r'$/m2': UnidadCobro(TipoValor.dinero, 'por m²'),
  r'$/kg': UnidadCobro(TipoValor.dinero, 'por kg'),
  r'$/km': UnidadCobro(TipoValor.dinero, 'por km'),
  r'$': UnidadCobro(TipoValor.dinero, ''),
  'fraccion': UnidadCobro(TipoValor.porcentaje, '%'),
  'min': UnidadCobro(TipoValor.numero, 'min'),
  'personas': UnidadCobro(TipoValor.numero, 'personas', sufijoUno: 'persona'),
  'factor': UnidadCobro(TipoValor.numero, 'veces'),
  'h/m2': UnidadCobro(TipoValor.numero, 'h por m²'),
  '': UnidadCobro(TipoValor.numero, ''),
};

/// La unidad guardada, vista por el usuario. Una desconocida se muestra tal
/// cual y se captura como número.
UnidadCobro unidadCobroDe(String unidad, {required TipoTarifa tipo}) {
  if (tipo == TipoTarifa.booleano) return const UnidadCobro(TipoValor.sino, '');
  return _conocidas[unidad] ?? UnidadCobro(TipoValor.numero, unidad);
}

/// Lo que se guarda en la tarifa nueva según el tipo elegido.
String unidadGuardadaDe(TipoValor tipo, {String unidadLibre = ''}) =>
    switch (tipo) {
      TipoValor.dinero => r'$',
      TipoValor.porcentaje => 'fraccion',
      TipoValor.numero => unidadLibre.trim(),
      TipoValor.sino => '',
    };

/// 0.07 → 7, sin las colas del punto flotante.
double porcentajeDeFraccion(double fraccion) =>
    double.parse((fraccion * 100).toStringAsFixed(6));

/// 7 → 0.07.
double fraccionDePorcentaje(double porcentaje) =>
    double.parse((porcentaje / 100).toStringAsFixed(10));

/// Las tarifas guardan pesos; el campo de dinero entrega centavos.
int centavosDePesos(double pesos) => (pesos * 100).round();

double pesosDeCentavos(int centavos) => centavos / 100;

/// `$150.00 por hora`, `5 %`, `4 min`, `Sí`.
String textoValorTarifa(Tarifa t) {
  final u = unidadCobroDe(t.unidad, tipo: t.tipo);
  if (u.tipo == TipoValor.sino) return (t.valor as bool) ? 'Sí' : 'No';
  final v = (t.valor as num).toDouble();
  final String cifra;
  switch (u.tipo) {
    case TipoValor.dinero:
      cifra = dinero(centavosDePesos(v));
    case TipoValor.porcentaje:
      cifra = numero(porcentajeDeFraccion(v), decimales: 4);
    case TipoValor.numero || TipoValor.sino:
      cifra = numero(v, decimales: 4);
  }
  final sufijo = u.sufijoPara(v);
  if (sufijo.isEmpty) return cifra;
  return '$cifra $sufijo';
}
