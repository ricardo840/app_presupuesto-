/// Fuente de la hora para la capa de datos. Las pruebas pasan un reloj fijo.
typedef Reloj = DateTime Function();

/// Reloj real; el único lugar de la capa que consulta la hora del sistema.
DateTime relojDelSistema() => DateTime.now();
