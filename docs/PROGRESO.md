# Progreso

Bitácora del proyecto. La escribe el agente al terminar cada tarea. La entrada más reciente va **al final**. Al empezar una sesión se leen solo las dos últimas.

Formato de una entrada:

```
## AAAA-MM-DD · F1-T3 · Optimizador de cortes
- Hecho: qué se construyó, en una o dos líneas.
- Verificación: resultado de verify (número de pruebas) y commit.
- Decisiones: lo que se eligió y no estaba escrito. Si fue una decisión de fondo, va también a DECISIONES.md.
- Sin verificar en dispositivo: lo que necesita un teléfono para probarse.
- Para revisar por Lino: cambios a dorados, supuestos del oficio, cosas raras.
- Sigue: la siguiente tarea.
```

Solo se incluyen los renglones que tengan algo que decir. Al cerrar una fase se agrega una entrada "Cierre de fase N" con el resumen y la lista "Para probar en el teléfono".

---

## 2026-11-13 · Kit inicial

- Hecho: reglas, especificación, plan, casos dorados y oráculo. Todavía no existe el proyecto de Flutter.
- Verificación: `python tool/oraculo/oraculo.py --verificar` da `ok` en los 9 archivos de `test/fixtures/dorados/`.
- Para revisar por Lino: las decisiones de `docs/PENDIENTES_LINO.md`. Las más urgentes son P-01 (nombre e identificador), P-03 (estilo) y P-04 (qué significa "Opciones").
- Sigue: F0-T1.

## 2026-11-19 · F0-T1 · Entorno

- Hecho: revisión del entorno. El repositorio ya existía (en GitHub, `origin`).
- Versiones: Flutter 3.47.1 estable (Dart 3.13.1, DevTools 2.60.0); Git 2.49.0.windows.1; Python 3.11.9; Windows 11 26H2.
- Plataformas según `flutter doctor`: listas Windows (como sistema), Chrome y Edge para web; Android con avisos (SDK 36.1.0 instalado, pero faltan `cmdline-tools` y no se han aceptado las licencias); escritorio Windows no está listo (falta Visual Studio con "Desktop development with C++"), así que no se agrega esa plataforma.
- Verificación: `python tool/oraculo/oraculo.py --verificar` da `ok` en los 9 dorados.
- Para revisar por Lino: para instalar en el teléfono hará falta, desde Android Studio, instalar "Android SDK Command-line Tools" y después correr `flutter doctor --android-licenses`. No bloquea las pruebas.
- Sigue: F0-T2.

## 2026-11-19 · F0-T2 · Proyecto de Flutter

- Hecho: `flutter create --project-name linforge --org mx.lino --platforms android .`; la app de ejemplo se sustituyó por una pantalla mínima con el nombre LinForge, hecha con `cupertino_ui`; la prueba de ejemplo se borró y la reemplaza `test/main_test.dart`.
- Verificación: `git status` solo mostró archivos nuevos (el kit quedó intacto); `dart format` sin cambios; `flutter analyze` limpio; `flutter test` 1 prueba en verde; `flutter build apk --debug` compila (`app-debug.apk`, unos 3.5 min). Todavía no existe el procedimiento `verify` completo: llega con F0-T3.
- Decisiones: D-022, `cupertino_ui` 1.1.7 en lugar de `package:flutter/cupertino.dart`, y solo Android como plataforma.
- Sigue: F0-T3.

## 2026-11-19 · F0-T3 · Análisis, estructura y soporte de pruebas

- Hecho: `analysis_options.yaml` estricto (`strict-casts`, `strict-inference`, `strict-raw-types`, sin `print`, tipos de retorno declarados y otras reglas). `test/soporte/arquitectura.dart` revisa las capas de `docs/ARQUITECTURA.md` §2 y lo usa `test/arquitectura_test.dart`. `test/soporte/fixtures.dart` carga entradas y dorados. `test/soporte/comparadores.dart` compara JSON con las tolerancias de las reglas de pruebas: enteros exactos, decimales con 1e-5 y la ruta de la primera diferencia.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 22 pruebas en verde. Las pruebas demuestran que el verificador rechaza importaciones prohibidas (motor→datos, relativas entre capas, Flutter, `dart:io` y `dart:ui` en el motor, reloj y azar) y que el cargador lee los 9 dorados. Un archivo temporal con `print`, sin tipo de retorno y con `List` sin tipo dio 6 avisos del análisis; se borró.
- Decisiones: D-023, `main.dart` y `app/` pueden importar cualquier capa.
- Sigue: F0-T4 (al implementador).

## 2026-11-19 · F0-T4 · Números y errores del motor

- Hecho: `lib/motor/numeros.dart` (`eps`, `techo`, `piso`, `cabe`, `redondear`, `centavos`, con el empuje de 1e-7 de `docs/MOTOR_RECETAS.md` §1) y `lib/motor/error_motor.dart` (`ErrorMotor(codigo, detalle:, posicion:)` con igualdad por valor). Lo programó el implementador; el director fijó el contrato y revisó el diff completo.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 47 pruebas en verde (24 nuevas: todos los casos del plan, cero y valores de 1e9); oráculo `ok` en los 9 dorados.
- Decisiones: la constante se llama `eps` (no `EPS`) por la convención de nombres de Dart; `redondear` nunca devuelve -0.0.
- Sigue: cierre de la fase 0.

## 2026-11-19 · Cierre de fase 0

- Hecho: proyecto de Flutter `linforge` (`mx.lino.linforge`, solo Android) con una pantalla mínima que dice "LinForge"; análisis estricto; prueba que vigila las capas de la arquitectura; cargador de dorados y comparadores con tolerancia; números y errores base del motor.
- Verificación: `verify` completo en verde (47 pruebas, oráculo `ok` en los 9 dorados); `flutter build apk --debug` compila.
- Requisitos de `docs/ESPECIFICACION.md` §5: la fase 0 no cubre ninguno en particular (R-25, "sin conexión", aplica a todas y por ahora no hay nada que use la red).
- Decisiones por defecto: D-022 (`cupertino_ui` en lugar de la importación vieja de Flutter; solo Android) y D-023 (`main.dart` y `app/` pueden importar cualquier capa).
- Pendiente: nada de la fase 0. El plan de la fase 1 no necesitó cambios.
- Para Lino, antes o durante la fase 1: nada bloquea. Siguen abiertas P-04 a P-09 y lo que hace falta de Hugo (H-01 a H-04), pero tienen valor por defecto y no se necesitan hasta fases posteriores. Para instalar en el teléfono conviene instalar en Android Studio "Android SDK Command-line Tools" y aceptar las licencias (`flutter doctor --android-licenses`).

### Para probar en el teléfono — fase 0

1. Copia al teléfono Android el archivo `build/app/outputs/flutter-apk/app-debug.apk` (por cable o subiéndolo a tu correo) y ábrelo. Android pedirá permiso para instalar apps de origen desconocido: acéptalo solo para este archivo. → Se instala sin error.
2. Busca la app en el cajón de aplicaciones. → Aparece con el nombre **LinForge** (por ahora con el ícono genérico de Flutter).
3. Ábrela. → Se ve una barra arriba con "LinForge" y al centro el texto "Cotizador de herrería".
4. Activa el modo avión y vuelve a abrirla. → Abre igual: no necesita internet.
5. Cambia el teléfono a tema oscuro y ábrela. → Abre sin errores (el tema oscuro bien hecho llega en la fase 4).
6. Gira el teléfono. → El texto sigue centrado y legible.
7. Desinstálala cuando termines si quieres; la siguiente versión se instala igual.

## 2026-11-19 · F1-T1 · Catálogo y derivados

- Hecho: `lib/motor/catalogo/` con `Articulo` (lectura y validación del JSON), `Catalogo`, `Constantes` y los derivados por familia (`DerivadosPerfil`, `DerivadosLamina`, `SinDerivados`), incluida la familia `otro` y el peso manual. Lo programó el implementador; el director fijó el contrato, leyó el código completo y lo pasó por el revisor, que confirmó las fórmulas contra §2.1 y el oráculo. Hubo una ronda de correcciones: un herraje con `familia` tronaba con un error interno, y faltaba exigir medidas mayores que cero.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 121 pruebas en verde; los derivados de los 11 artículos coinciden con `dorados/catalogo_derivados.json`; oráculo `ok`.
- Decisiones: D-024, código `articulo_invalido` (agregado a `docs/MOTOR_MEDICION.md` §2) y `collection` como dependencia directa del motor.
- Sigue: F1-T2.

## 2026-11-19 · F1-T2 · Calibres y pulgadas

- Hecho: `lib/motor/catalogo/calibres.dart` (tabla de calibres por defecto y consulta con tabla propia) y `lib/motor/catalogo/pulgadas.dart` (`pulgadasAMm` y `mmATextoPulgadas` en dieciseisavos). Lo programó el implementador; el director revisó el código y corrigió un número con demasiados dígitos que no daba `medida_invalida`.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 148 pruebas en verde; oráculo `ok`.
- Decisiones: código `medida_invalida` y formato del texto en pulgadas, agregados a `docs/MOTOR_MEDICION.md` §2.2. Una fracción suelta impropia (`3/2`) se acepta; en la forma mixta la fracción debe ser propia; `1 - 1/2`, con espacios alrededor del guion, se rechaza.
- Sigue: F1-T3.

## 2026-11-19 · F1-T3 · Optimizador de cortes

- Hecho: `lib/motor/medicion/cortes.dart` con `optimizarCortes` (primer ajuste decreciente con kerf y empalmes) y `PlanCortes`. Lo programó el implementador. El director leyó el código y el revisor lo comparó línea por línea con el oráculo, probando los bordes: no hay diferencias. El director agregó pruebas de esos bordes (ruido en el largo del tramo, doble exacto del tramo, kerf solo entre piezas, empates estables).
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 169 pruebas en verde; los 10 casos de `dorados/casos_cortes.json` coinciden; resultado determinista; oráculo `ok`.
- Decisiones: entradas imposibles (tramo ≤ 0, kerf negativo, largo ≤ 0) dan `ArgumentError`, porque son errores de programación: las plantillas validan antes.
- Sigue: F1-T4.

## 2026-11-19 · F1-T4 · Modelo de piezas

- Hecho: `lib/motor/medicion/modelo.dart` con `ModeloPiezas`, `Pieza`, `Panel`, `Herraje`, `Advertencia`, `Punto3` y `TipoCorte`, inmutables y con JSON escrito a mano. Lo programó el implementador; el director fijó el contrato y leyó el código completo.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 178 pruebas en verde; para los 5 trabajos dorados, `fromJson(toJson(x)) == x` y el JSON coincide con el dorado en claves, orden y nulos; oráculo `ok`.
- Decisiones: una advertencia es un código con datos libres (`articulo`, `panel`…), escrita como JSON plano; `detalle` conserva los enteros como enteros para que la ida y vuelta sea exacta.
- Sigue: F1-T5.

## 2026-11-19 · F1-T5 · Medición

- Hecho: `lib/motor/medicion/medir.dart` con `medir(modelo, catalogo)`: despiece agrupado, planes de corte, resumen por artículo con costo de compra y usado según la unidad, uniones con empalmes, las 26 cantidades de las recetas y las advertencias `pieza_mayor_que_tramo` y `panel_no_cabe_en_hoja`. Lo programó el implementador. El director leyó el código completo y el revisor lo comparó línea por línea con el oráculo: no hay diferencias. El revisor también comprobó las cuentas a mano de las pruebas.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 233 pruebas en verde; los 5 trabajos dorados coinciden en despiece, cortes, por artículo, uniones, cantidades y advertencias; unidades de compra `kg`, `m` y `m2` (y `tramo` y `hoja`) con cuentas a mano; oráculo `ok`.
- Decisiones: si una pieza usa un artículo que no es perfil (o un panel uno que no es lámina, o un herraje uno que no es herraje), la medición da `familia_no_permitida`; el oráculo no lo revisa, pero las plantillas ya lo impiden.
- Para revisar por Lino (técnico, no urge): el oráculo suma con la versión de Python instalada (3.11.9). Si algún día se regeneran los dorados con Python 3.12 o más nuevo, la suma cambia de método y podría mover el último decimal.
- Sigue: F1-T6.

## 2026-11-19 · F1-T6 · Plantillas: interfaz, esquema, validación y registro

- Hecho: el director escribió la interfaz (`Plantilla`, `ParametroDef`, condiciones de `requerido_si`, `Problema`). El implementador programó la validación genérica desde el esquema (`validarParametros`, `aplicarPlantilla`), el registro (`RegistroPlantillas`) y `numeroBarrotes`. El director leyó el código completo.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 265 pruebas en verde. Una plantilla de prueba da cada error genérico desde su esquema (`parametro_faltante`, `valor_invalido`, `fuera_de_rango`, `articulo_desconocido`, `familia_no_permitida`, código propio de opción) y el registro devuelve plantillas por id o `plantilla_desconocida`. Oráculo `ok`.
- Decisiones: D-025 (tipos `texto` y `lista`, orden de la validación, códigos `valor_invalido` y `plantilla_desconocida`, advertencias dentro del modelo).
- Sigue: F1-T7.

## 2026-11-19 · F1-T7 · Plantilla `libre`

- Hecho: `lib/motor/plantillas/libre.dart` (`PlantillaLibre`): esquema con listas de piezas, paneles y herrajes, defectos de grupo y corte, y generación del modelo sin posiciones. Lo programó el implementador; el director revisó el código.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 274 pruebas en verde; `dorados/libre_barandal_7500.json` coincide de punta a punta (modelo y medición), con su advertencia de empalme; oráculo `ok`.
- Decisiones: rangos del esquema, que la especificación no fijaba (medidas de 1 a 50 000 mm, cantidad de 1 a 10 000, uniones de 0 a 100 000), anotados en `docs/MOTOR_MEDICION.md` §4.3.
- Sigue: F1-T8.

## 2026-11-19 · F1-T8 · Plantilla `reja_ventana`

- Hecho: `lib/motor/plantillas/reja_ventana.dart` (`PlantillaRejaVentana`): esquema de §4.1, `claro_insuficiente`, marco a inglete, barrotes, soleras de amarre por detrás, anclas sin posición y la advertencia `sin_barrotes`. Lo programó el implementador. El director leyó el código y el revisor lo comparó línea por línea con el oráculo: no hay diferencias, salvo `sin_barrotes`, que pide la especificación y el oráculo no tiene. Se agregaron pruebas de bordes: 2 travesaños, marco tubular rectangular y cero barrotes.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 293 pruebas en verde; `dorados/reja_1200x1000.json` coincide completo (modelo con posiciones y medición); las cuentas de §7 están fijadas en pruebas; hay un caso por cada error; oráculo `ok`.
- Decisiones: el travesaño y el ancla aceptan cualquier perfil (la especificación no los limitaba).
- Para validar con Hugo: el supuesto de la reja sigue siendo el de `docs/PENDIENTES_LINO.md` (1 solera de amarre, 4 anclas, 12 cm entre barrotes).
- Sigue: F1-T9.

## 2026-11-19 · F1-T9 · Plantilla `porton_abatible`

- Hecho: `lib/motor/plantillas/porton_abatible.dart` (`PlantillaPortonAbatible`) con una o dos hojas y los rellenos mixto, barrotes y lámina; bisagras según la altura, pasador y picaporte; `claro_insuficiente` y la advertencia `hoja_ancha`. Lo programó el implementador. El director leyó el código y el revisor lo comparó línea por línea con el oráculo: no hay diferencias, salvo `hoja_ancha`, que pide la especificación. Se agregaron pruebas del orden de claves en casos que los dorados no cubren (mixto sin barrotes, barrotes con 2 hojas, lámina con 1 hoja).
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 319 pruebas en verde; coinciden completos `porton_3000x2200`, `porton_1hoja_barrotes_1000x2100` y `porton_lamina_2400x2000` (modelo con posiciones y medición); errores y `hoja_ancha` cubiertos; oráculo `ok`.
- Decisiones: completé `docs/MOTOR_MEDICION.md` §4.2 con el rango de `alto_zoclo` (100 a 3000 mm), los casos de `claro_insuficiente` y las familias del barrote y del travesaño.
- Para validar con Hugo: siguen los supuestos del portón de `docs/PENDIENTES_LINO.md` (2 bisagras por hoja hasta 2.00 m y 3 si es más alta, lámina sobrepuesta por fuera, puntos de soldadura cada 15 cm).
- Sigue: F1-T10.

## 2026-11-19 · F1-T10 · Descripción del trabajo

- Hecho: `lib/motor/plantillas/descripcion.dart` con `describirTrabajo`: una frase por plantilla con medidas en metros, materiales tomados del catálogo y "Incluye instalación." cuando aplica. El director fijó las reglas y los textos esperados en `docs/VISUAL.md` §5; el implementador lo programó; el director revisó el código.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 331 pruebas en verde; los textos de los 5 dorados están fijados en pruebas; oráculo `ok`.
- Decisiones: la función vive en el motor porque la usan la IA, la voz y el PDF.
- Para revisar por Lino: las frases de los dorados, por ejemplo "Portón abatible de 2 hojas, 3.00 × 2.20 m. Bastidor de PTR 2" x 2" cal. 14, zoclo de lamina lisa cal. 18 y barrotes de tubular 1" x 1" cal. 18. Incluye instalación." Los nombres de material salen tal cual del catálogo; los de ejemplo no llevan acentos ("lamina", "angulo"), y con el catálogo real de Hugo saldrán como él los escriba.
- Sigue: cierre de la fase 1.

## 2026-11-19 · Cierre de fase 1

- Hecho: el motor de medición completo (`docs/MOTOR_MEDICION.md`). Hay catálogo con valores derivados, calibres y pulgadas, optimizador de cortes, modelo de piezas, medición, validación genérica de parámetros y registro, las plantillas `libre`, `reja_ventana` y `porton_abatible`, y la frase que describe cada trabajo. El motor mide los cinco trabajos dorados igual que el oráculo, posiciones incluidas.
- Verificación: `verify` completo en verde (331 pruebas; oráculo `ok` en los 9 dorados); `flutter build apk --debug` compila.
- Requisitos de `docs/ESPECIFICACION.md` §5:
  - R-02 (trabajo libre), parte del motor: `lib/motor/plantillas/libre.dart`, con su prueba `test/motor/plantillas/libre_test.dart` (dorado `libre_barandal_7500` de punta a punta). La pantalla queda para F4-T6.
  - R-28 (plantillas reja, portón abatible y libre): `reja_ventana.dart`, `porton_abatible.dart` y `libre.dart` en `lib/motor/plantillas/`, con sus pruebas en `test/motor/plantillas/` contra los 5 dorados. Las demás plantillas son de la fase 9.
  - No quedó ningún requisito de la fase sin cubrir.
- Decisiones por defecto: D-024 (`articulo_invalido`, `collection`), D-025 (interfaz de plantillas, tipos `texto` y `lista`, códigos `valor_invalido` y `plantilla_desconocida`) y D-026 (registro estándar en F2-T6). Se completó la especificación donde le faltaban datos: rangos del trabajo libre y de `alto_zoclo`, cuándo da el portón `claro_insuficiente`, el formato de pulgadas, `medida_invalida` y las reglas de la descripción. También se agregaron las advertencias `sin_barrotes` y `hoja_ancha`, que pedía la especificación y el oráculo no tenía.
- Pendiente: nada de la fase 1. El plan de la fase 2 ganó un paso en F2-T6 (D-026).
- Para Lino, antes o durante la fase 2: nada bloquea. Conviene que Hugo revise los supuestos de "Para validar con el herrero" en `docs/PENDIENTES_LINO.md` (bisagras, anclas, separación de barrotes, kerf). En la fase 2 se calibra la forma de cobrar, así que desde ya sirve H-01 (3 a 5 cotizaciones reales de Hugo).

### Para probar en el teléfono — fase 1

Esta fase es el "cerebro" que mide; todavía no tiene pantallas nuevas, así que en el teléfono la app se ve igual que en la fase 0.

1. Instala el `app-debug.apk` nuevo (`build/app/outputs/flutter-apk/`) encima del anterior. → Se actualiza sin pedir desinstalar.
2. Ábrela. → Sigue mostrando "LinForge" y "Cotizador de herrería", sin errores.
3. Ábrela en modo avión. → Abre igual.
4. Sin teléfono: lee en voz alta las frases de los 5 trabajos de ejemplo (están en la entrada de F1-T10, arriba). → Deben sonar como Hugo describiría el trabajo; si algo suena raro, anótalo en "Correcciones de Lino".
5. Sin teléfono: revisa con Hugo la lista "Para validar con el herrero" de `docs/PENDIENTES_LINO.md`. → Lo que no cuadre con su forma de trabajar, anótalo ahí mismo.

Verificado en dispositivo el 2026-11-19, en el teléfono de Lino (23090RA98G, Android 13): la versión de la fase 1 se instaló por cable con `flutter install` y abre con "LinForge" y "Cotizador de herrería", en tema oscuro y en horizontal (captura de pantalla). Ese teléfono necesitó "Instalar vía USB" activado en las opciones de desarrollador. Falta probar: abrir en modo avión y los pasos 4 y 5.

## 2026-12-12 · Página de estado

- Hecho: a petición de Lino, `docs/ESTADO.md` resume en una página cómo va el proyecto. Las reglas y los procedimientos `continuar`, `cierre-de-fase` y `estado` ya lo incluyen. No cambió código.
- Verificación: revisión del estado sobre `c1607ee`: formato sin cambios; `flutter analyze` limpio; `flutter test` 331 pruebas en verde; oráculo `ok` en los 9 dorados; `main` y las etiquetas `fase-0` y `fase-1` están en GitHub.
- Decisiones: D-027.
- Sigue: F2-T1.

## 2026-12-12 · F2-T1 · Léxico y sintaxis

- Hecho: `lib/motor/recetas/lexico.dart` (`separarComponentes`) y `lib/motor/recetas/sintaxis.dart` (`analizarFormula`, los nodos del árbol y `nombresDe`, que lista variables y funciones). Lo programó el implementador; el director leyó el código y el revisor lo comparó línea por línea con el oráculo: no hay diferencias.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 361 pruebas en verde; los 16 casos de sintaxis de `dorados/casos_formulas.json` dan su código y posición y los demás se analizan; oráculo `ok`.
- Decisiones: se completó `docs/MOTOR_RECETAS.md` §2: qué trae el `detalle` de un error de sintaxis, que la posición cuenta unidades de `String` de Dart, y qué pasa con números enormes (`no_finito`, y a partir de 2⁵³ un número ya es entero).
- Para revisar por Lino: los commits ya no llevan la firma de la IA, tampoco los anteriores (D-028).
- Sigue: F2-T2.

## 2026-12-12 · F2-T2 · Evaluador

- Hecho: `lib/motor/recetas/evaluador.dart` con `evaluarFormula`, la interfaz `ContextoFormula` (variables y datos de artículos) y las 17 funciones de §2.4. Lo programó el implementador; el director leyó el código y el revisor lo comparó línea por línea con el oráculo: no hay diferencias.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 386 pruebas en verde; pasan los 99 casos de `dorados/casos_formulas.json` (valores, códigos de error y posición); oráculo `ok`.
- Decisiones: todo error del evaluador lleva la posición del operador, función o variable que falló. `redondear` de `lib/motor/numeros.dart` devuelve el número igual a partir de 2⁵³, porque la conversión a entero se saturaba en silencio; no cambia ningún importe normal.
- Sigue: F2-T3.

## 2026-12-12 · F2-T3 · Receta: modelo y validación

- Hecho: `lib/motor/recetas/receta.dart` (`Receta`, `Concepto`, `RedondeoTotal`, `Ajustes`, `LineaExtra`, `Categoria`, con su JSON), `nombres.dart` (cantidades estándar, agregados, nombres reservados y reglas de clave) y `validacion_receta.dart` (`validarReceta`, pasos 1 a 3 de §5). Lo programó el implementador; el director leyó el código y el revisor lo comparó con el oráculo: no hay diferencias. El director agregó pruebas de datos raros (números infinitos, claves que no son texto) y el rechazo de una `version` enorme o menor que 1.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 488 pruebas en verde; las cuatro recetas se leen, validan y hacen ida y vuelta; los casos de nombres, categorías, sintaxis y referencias de `dorados/casos_recetas_error.json` dan su código; oráculo `ok`.
- Decisiones: se completó `docs/MOTOR_RECETAS.md` §3 a §5 con los códigos `receta_invalida`, `ajustes_invalidos`, `redondeo_invalido` y `valor_invalido`, y con el `lugar` del error (`conceptos[2].formula`), para que la pantalla pueda señalar el renglón exacto.
- Sigue: F2-T4.

## 2026-12-12 · F2-T4 · Evaluación de recetas

- Hecho: `lib/motor/recetas/evaluar_receta.dart` (`evaluarReceta`: orden por dependencias, evaluación, agregados, redondeo del total) y `evaluacion.dart` (`Evaluacion`, `LineaEvaluada`, `Rastro`, con su JSON). El dinero se suma siempre en centavos enteros y cada línea guarda de dónde salió. Lo programó el implementador; el director leyó el código y el revisor lo comparó línea por línea con el oráculo. El revisor encontró que, con dos ciclos encadenados, el error nombraba conceptos de más: corregido por el director, con su prueba.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 587 pruebas en verde; las 16 evaluaciones de los 5 trabajos dorados coinciden al centavo y pasa completo `dorados/casos_recetas_error.json`; oráculo `ok`.
- Decisiones: se definió en `docs/MOTOR_RECETAS.md` §5 el JSON de la evaluación (dinero en centavos, claves terminadas en `centavos`), qué entra al rastro (solo lo que de verdad se consultó) y el límite de 2⁵³ centavos.
- Sigue: F2-T5.

## 2026-12-12 · F2-T5 · Presentación al cliente

- Hecho: `lib/motor/recetas/presentacion.dart` con `presentar`: arma los renglones en los modos `conceptos`, `categorias` y `total`, y reparte lo oculto (utilidad, consumibles, redondeo) entre lo visible. Lo programó el implementador; el director leyó el código y el revisor lo comparó con el oráculo e hizo a mano la cuenta de la reja: no hay diferencias.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 606 pruebas en verde; coinciden las 5 presentaciones de los dorados; 2000 casos generados con semilla fija confirman que los renglones más el impuesto dan el total; oráculo `ok`.
- Decisiones: si el impuesto se fija a mano sobre una base que no es positiva, se muestra tal cual, porque no hay tasa que aplicar. El JSON de la presentación va en centavos (`docs/MOTOR_RECETAS.md` §7).
- Sigue: F2-T6.

## 2026-12-12 · F2-T6 · `calcularPresupuesto`

- Hecho: `lib/motor/presupuesto.dart` con `EntradaPresupuesto`, `ResultadoPresupuesto` y `calcularPresupuesto`, la única puerta de entrada del motor; `plantillas/registro_estandar.dart` con las tres plantillas; `Problema` dice ahora el `lugar` y la `posicion` dentro de la forma de cobrar. El director fijó el contrato, lo programó el implementador y lo leyeron el director y el revisor.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 680 pruebas en verde (junto con F2-T7 y F2-T8); los 5 dorados pasan de su `entrada` a sus 16 evaluaciones al centavo; cada medida, dato, tarifa y artículo se sustituyó por 14 valores absurdos y nunca lanza; oráculo `ok`.
- Tiempo: 0.69 ms de mediana para el portón dorado en la PC de Lino (el límite es 50 ms en un teléfono).
- Decisiones: si falla la forma de cobrar, el modelo y la medición sí se devuelven, para seguir viendo el plano y los cortes. Las constantes tienen rangos (`constante_invalida`, `docs/MOTOR_MEDICION.md` §1): el revisor hizo notar que nadie las validaba, y una pérdida por corte negativa tronaba y una densidad negativa daba un precio equivocado sin avisar.
- Sigue: F2-T7.

## 2026-12-12 · F2-T7 · Calibración

- Hecho: `lib/motor/recetas/calibracion.dart` con `calibrar`: barrido de 200 puntos y sección áurea; devuelve el valor, el error por caso y el error medio. Lo programó el implementador en paralelo con F2-T6 y F2-T8. El revisor y el director encontraron que con un rango muy angosto la búsqueda podía no terminar: corregido por el director, con pruebas de rangos extremos.
- Verificación: la misma corrida de F2-T6 (680 pruebas). Recupera `tarifa_m2_reja` con 5 valores conocidos (extremos incluidos), y también `tarifa_hora` y `factor_material`; el error por caso es de 1 centavo o menos.
- Decisiones: D-029, el `1e-4` es un error relativo (absoluto es imposible con precios en centavos), y D-030, trabajo en paralelo. Códigos nuevos en `docs/MOTOR_RECETAS.md` §8.
- Sigue: F2-T8.

## 2026-12-12 · F2-T8 · Variables documentadas y recetas semilla

- Hecho: `lib/motor/recetas/ayuda.dart` explica en una frase cada cantidad, agregado y función que una fórmula puede usar (55 nombres), y `assets/semillas/recetas.json` trae las cuatro formas de cobrar de ejemplo, marcadas con `es_ejemplo` y con sus acentos. Lo hizo el mecánico; el director revisó todos los textos y reescribió los que sonaban técnicos.
- Verificación: la misma corrida de F2-T6 (680 pruebas). Una prueba confirma que no falta ni sobra ninguna explicación; las cuatro semillas validan y dan el mismo total que las recetas de prueba en los 5 trabajos.
- Sigue: cierre de la fase 2.

## 2026-12-12 · Cierre de fase 2

- Hecho: el motor de recetas completo (`docs/MOTOR_RECETAS.md`). La app ya sabe leer y calcular fórmulas, validar una forma de cobrar, sacar el precio renglón por renglón, armar lo que ve el cliente, encontrar una tarifa a partir de precios ya cobrados y explicar cada dato que una fórmula puede usar. `calcularPresupuesto` junta todo: de las medidas al precio en una sola llamada.
- Verificación: `verify` completo en verde (680 pruebas; oráculo `ok` en los 9 dorados); los 5 trabajos dorados reproducen sus 16 evaluaciones al centavo; `flutter build apk --debug` compila. El portón dorado se calcula en 0.69 ms en la PC de Lino.
- Requisitos de `docs/ESPECIFICACION.md` §5, en la parte que toca al motor (las pantallas son de la fase 4, salvo R-20):
  - R-05 (formas de cobrar configurables y validadas): `lib/motor/recetas/receta.dart` y `validacion_receta.dart`; pruebas `receta_test.dart`, `validacion_receta_test.dart` y `evaluar_receta_test.dart`.
  - R-06 (de dónde sale cada número): el `Rastro` de `lib/motor/recetas/evaluacion.dart`; grupo "rastro" de `evaluar_receta_test.dart`.
  - R-07 (ajustes por presupuesto): `Ajustes` en `receta.dart`; evaluaciones doradas `despiece_iva_descuento` y `despiece_ajustes_manuales`.
  - R-20 (calibración): `lib/motor/recetas/calibracion.dart` y `calibracion_test.dart`. El asistente y las pruebas del usuario son de la fase 8.
  - No quedó ningún requisito de la fase sin cubrir.
- Decisiones: D-027 a D-031. Las de fondo: los rangos de las constantes, el error relativo de la calibración y el trabajo en paralelo. No se usó ningún valor por defecto de `docs/PENDIENTES_LINO.md`.
- Pendiente: nada de la fase 2. La fase 3 ganó un paso en F3-T4 (D-031).
- Para Lino, antes o durante la fase 3: nada bloquea. Ya sirve H-01 (de 3 a 5 cotizaciones reales de Hugo): con eso se ajusta su forma de cobrar. Hay una pregunta nueva, P-12, sobre el motor en las formas de cobrar de ejemplo.

### Para probar en el teléfono — fase 2

Esta fase es el "cerebro" que cobra; todavía no tiene pantallas, así que en el teléfono la app se ve igual que antes. El teléfono no estaba conectado al cerrar, así que esta versión no se ha instalado en él.

1. Instala el `app-debug.apk` nuevo (`build/app/outputs/flutter-apk/`) encima del anterior. → Se actualiza sin pedir desinstalar.
2. Ábrela. → Muestra "LinForge" y "Cotizador de herrería", sin errores.
3. Ábrela en modo avión. → Abre igual (quedó pendiente desde la fase 1).
4. Sin teléfono: revisa con Hugo esta tabla. Los precios y tarifas son de EJEMPLO; lo que importa es si alguna de las cuatro maneras se parece a la suya. → Anota en H-01 cuál se parece más y qué le cambiaría.

   | Forma de cobrar | Reja de 1.20 × 1.00 m, instalada | Portón de 3.00 × 2.20 m, con motor e instalado |
   |---|---|---|
   | Despiece detallado | $2,800 | $24,400 |
   | Por metro cuadrado | $1,820 | $12,710 (no suma el motor, P-12) |
   | Por kilo de acero | $2,100 | $20,100 |
   | Material por factor | $2,550 | $10,650 (no suma el motor, P-12) |

5. Sin teléfono: pregúntale a Hugo cómo le gusta enseñar el precio (H-04). Con la reja de $2,800 por despiece, el cliente vería: Materiales $1,434.06, Mano de obra $678.92 y Extras $687.02. La utilidad va repartida y no se menciona. → Debe parecerle bien enseñarlo así, o decir qué cambiaría.

## 2026-12-12 · F3-T1 · Base y esquema

- Hecho: `lib/datos/` con la base de Drift: las 13 tablas de `docs/MODELO_DE_DATOS.md` §2, sus relaciones, los convertidores de fechas y documentos, `ErrorDatos` y la apertura en la carpeta privada del teléfono. El esquema v1 quedó exportado en `drift_schemas/` para probar migraciones futuras. El director fijó el contrato, lo programó el implementador y lo leyeron el director y el revisor.
- En paralelo se adelantaron dos partes de otras tareas, cada una en su commit: leer de regreso un resultado guardado (F3-T4) y los archivos de semillas con 59 materiales (F3-T5).
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 798 pruebas en verde; cada tabla tiene su prueba de inserción y lectura, el dinero es entero y las fechas regresan en UTC; oráculo `ok`.
- Decisiones: D-032 (Drift), D-033 (P-12 por defecto) y D-034 (`archive`). En `docs/MODELO_DE_DATOS.md` §1 se precisó cómo se guardan fechas y documentos y qué se borra en cascada. El total de una opción puede ser negativo, para que un descuento excesivo no impida guardar el borrador.
- Sin verificar en dispositivo: abrir la base en el teléfono (se prueba con F4-T1, cuando la app la use).
- Sigue: F3-T2.

## 2026-12-12 · F3-T2 · Repositorios de configuración

- Hecho: `lib/datos/repositorios/` con catálogo e historial de precios (`catalogo.dart`), tarifas, campos y recetas con versiones (`cobro.dart`) y ajustes de la app con constantes y calibres (`ajustes.dart`). Devuelven modelos propios (`modelos/configuracion.dart`), nunca filas. Lo programó el implementador, en paralelo con F3-T3 y F3-T6; el director leyó el código.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 996 pruebas en verde (junto con F3-T3 y F3-T6); con catálogo, tarifas, campos y receta leídos de la base, la reja dorada da su precio al centavo; oráculo `ok`.
- Decisiones: las reglas de guardado quedaron en `docs/MODELO_DE_DATOS.md` §2.1. Un artículo en uso se busca en las opciones, en los casos de calibración y en las fórmulas, analizándolas.
- Sigue: F3-T3.

## 2026-12-12 · F3-T3 · Proyectos y opciones

- Hecho: `lib/datos/estados.dart` (estados y pasos válidos), `modelos/proyecto.dart`, y los repositorios de clientes y de proyectos con folio, opciones, fotos y horas. Lo programó el implementador; lo leyeron el director y el revisor. Tras la revisión se cerró lo que se podía tocar en un trabajo ya cerrado y los modelos quedaron inmodificables por dentro.
- Verificación: la misma corrida de F3-T2 (996 pruebas). Las 36 combinaciones de estados: las 6 válidas funcionan y las otras 30 dan `transicion_invalida` sin cambiar nada; un proyecto nunca queda sin opciones.
- Decisiones: el folio usa el año local y no se reutiliza; las reglas de trabajos cerrados están en `docs/MODELO_DE_DATOS.md` §2.1.
- Sigue: F3-T4 (falta congelar; la lectura de resultados guardados ya está).

## 2026-12-12 · F3-T6 · Respaldo

- Hecho: `lib/datos/respaldo/servicio_respaldo.dart`: exporta toda la base y las fotos a un zip, revisa un archivo antes de tocar nada e importa todo o nada, con un respaldo automático previo. `recuperar()` se llama al abrir la app y termina o deshace una importación interrumpida. Lo programó el implementador; lo leyeron el director y el revisor.
- Verificación: la misma corrida de F3-T2 (996 pruebas). Ida y vuelta de las 13 tablas y las fotos, byte por byte; una falla y la muerte del proceso en cada uno de los 6 pasos de la importación dejan base y fotos de la misma época; un respaldo más nuevo, dañado o con rutas peligrosas se rechaza.
- Decisiones: el revisor encontró que, si el teléfono mataba la app a la mitad de importar, podían quedar datos de una época y fotos de otra. Se resolvió con una marca escrita en la misma transacción (`docs/MODELO_DE_DATOS.md` §6). El director corrigió además que la marca no se quite mientras existan las fotos viejas. Las filas de ajustes que parecen un secreto no se exportan.
- Sin verificar en dispositivo: exportar e importar en el teléfono, y elegir el archivo (llega con F4-T11).
- Para revisar por Lino: nada. Un descuido de los agentes dejó dos procesos de prueba abiertos que bloqueaban las pruebas; se identificaron como propios y se cerraron.
- Sigue: F3-T4.

## 2026-12-14 · F3-T4 · Instantáneas

- Hecho: `lib/datos/presupuestos.dart` (`ServicioPresupuestos`: calcular en vivo, leer lo congelado, duplicar para modificar y usar como base) y `modelos/instantanea.dart`. Congelar vive dentro de `cambiarEstado`, en la misma transacción: no hay forma de enviar sin congelar. Antes de guardar una instantánea se comprueba que se pueda volver a calcular idéntica. Lo programó el implementador; lo leyeron el director y el revisor.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 1065 pruebas en verde (junto con F3-T5); las pruebas (a) y (b) de `docs/MODELO_DE_DATOS.md` §4 pasan con los 5 trabajos dorados y las 4 recetas; oráculo `ok`.
- Decisiones: las reglas que faltaban (opciones con errores, reenviar, aprobar una opción editable) están en `docs/MODELO_DE_DATOS.md` §4. El revisor hizo notar que un material nombrado en un dato del trabajo no entraba a la instantánea y bloqueaba el envío: corregido por el director, con su prueba.
- Sigue: F3-T5.

## 2026-12-14 · F3-T5 · Semillas

- Hecho: `lib/datos/semillas.dart` carga una sola vez los archivos de `assets/semillas/`: 59 materiales, calibres, 19 tarifas, 3 campos y 4 formas de cobrar, todo marcado como ejemplo. Lee y valida todo antes de escribir; si algo falla, la base queda vacía y lo intenta la próxima vez. Lo programaron el mecánico (archivos) y el implementador (carga); lo leyeron el director y el revisor, que comprobó a mano la geometría de 24 materiales.
- Verificación: la misma corrida de F3-T4 (1065 pruebas). Una carga completa tarda unos 65 ms en la PC de Lino.
- Decisiones: D-033, el motor se cobra aparte en las cuatro formas de ejemplo (P-12 por defecto).
- Sigue: cierre de la fase 3.

## 2026-12-14 · Cierre de fase 3

- Hecho: la capa de datos completa (`docs/MODELO_DE_DATOS.md`). Materiales con historial de precios, tarifas, formas de cobrar con versiones, clientes, trabajos con folio y estado, fotos y horas se guardan en el teléfono. Al enviar, el presupuesto se congela. Todo se respalda en un archivo y se recupera, aunque el teléfono se apague a la mitad. La primera vez, la app se llena con datos de ejemplo.
- Verificación: `verify` completo en verde (1065 pruebas; oráculo `ok` en los 9 dorados); `flutter build apk --debug` compila con SQLite incluido.
- Requisitos de `docs/ESPECIFICACION.md` §5, en la parte que toca a los datos (las pantallas son de la fase 4):
  - R-03 (precios con fecha e historial): `lib/datos/repositorios/catalogo.dart`; `test/datos/repositorios/catalogo_test.dart`.
  - R-04 (tarifas y campos propios): `lib/datos/repositorios/cobro.dart`; `cobro_test.dart`.
  - R-08 (proyectos con estados): `lib/datos/estados.dart` y `repositorios/proyectos.dart`; `estados_test.dart` y `proyectos_test.dart`.
  - R-10 (un presupuesto enviado no cambia): `lib/datos/presupuestos.dart`; grupos (a) y (b) de `test/datos/instantaneas_test.dart`.
  - R-24 (respaldo y restauración): `lib/datos/respaldo/servicio_respaldo.dart`; `test/datos/respaldo/`.
  - No quedó ningún requisito de la fase sin cubrir.
- Decisiones: D-032 a D-036. Por defecto se usó P-12 (el motor se cobra aparte en las formas de ejemplo). Las reglas de guardado que no estaban escritas quedaron en `docs/MODELO_DE_DATOS.md` §2.1, §4, §6 y §7.
- Pendiente: nada de la fase 3. La fase 4 empieza sin esperar la revisión, como pidió Lino (D-035).
- Sin verificar en dispositivo: abrir la base, cargar las semillas, y exportar e importar un respaldo en el teléfono. Se prueba con F4-T1 y F4-T11.

### Para probar en el teléfono — fase 3

Todavía no hay pantallas, así que la app se ve igual. El teléfono no estaba conectado: conviene esperar a la versión con las cinco secciones (F4-T1) para instalar.

1. Sin teléfono: lee la lista de los 59 materiales de ejemplo (`assets/semillas/catalogo.json`) con Hugo. → Dice cuáles usa, cuáles sobran y cuáles faltan; anótalo en H-02. Los precios son inventados.
2. Sin teléfono: dile los estados de un trabajo: borrador, enviado, aprobado, en proceso, terminado o rechazado. → Deben alcanzarle para su forma de trabajar; si falta uno ("con anticipo", por ejemplo), anótalo en "Correcciones de Lino".
3. Sin teléfono: confírmale que, al enviar un presupuesto, el precio queda fijo aunque suba el acero, y que para cambiarlo se hace una copia. → Debe parecerle bien.

## 2026-12-14 · F4-T1 · Arranque, navegación y componentes

- Hecho: la app ya abre con cinco secciones (Inicio, Proyectos, Catálogo, Cobro y Ajustes), tema claro y oscuro, y arranca abriendo la base, recuperando lo que haya quedado a medias y cargando las semillas. `lib/app/` tiene arranque, rutas y proveedores; `lib/ui/` tiene estilo, formatos, textos con el mensaje de cada código de error, y los componentes. El director fijó el contrato; lo programó el implementador.
- En paralelo se adelantaron, en sus propios commits: las ayudas de las medidas en palabras del taller y el contexto de cálculo en memoria (F4-T4), y la lógica del editor simple (F4-T7).
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 1215 pruebas en verde; una prueba recorre las cinco pestañas con la base y las semillas reales; todas caben en 360×640 con la letra al 200 %; el contraste de cada color es de 4.5 o más; oráculo `ok`.
- Decisiones: D-036 (Riverpod y go_router) y D-037 (fotos de las pantallas sin teléfono). El director revisó las pantallas en imagen y corrigió dos desalineaciones.
- Sin verificar en dispositivo: abrir la base y cargar las semillas en el teléfono. Lino lo conectará más tarde.
- Sigue: F4-T2.

## 2026-12-14 · F4-T2 · Catálogo

- Hecho: `lib/ui/catalogo/`: lista con búsqueda sin acentos (`2 14` encuentra el PTR de 2" cal. 14), filtro por tipo, precio con su unidad, antigüedad del precio y EJEMPLO; detalle con medidas en pulgadas y calibre, peso calculado e historial; cambio rápido de precio desde la lista; alta y edición con los campos de cada familia, medidas en pulgadas o mm y espesor por calibre. Lo programó el implementador, en paralelo con F4-T3, F4-T4 y F4-T10; el director revisó las pantallas en imagen.
- Verificación: `flutter analyze` limpio; 75 pruebas de la sección en verde, más las comunes; crear un PTR desde "2 x 2 cal. 14" guarda 50.8 × 50.8 × 1.905 mm y el precio en centavos; cambiar un precio agrega historial y quita EJEMPLO; las pantallas caben con la letra al 200 %. La corrida completa va con el cierre de F4-T10.
- Decisiones: los componentes comunes ganaron lo que tres secciones resolvieron por separado: el buscador con botón de borrar de 48 px, el encabezado interno con "Atrás" de 48 px y título de dos renglones (D-038), y los campos de varios renglones. Las medidas de un trabajo se capturan al milímetro; las de un material se leen exactas.
- Sigue: F4-T3.

## 2026-12-14 · F4-T3 · Tarifas y datos del trabajo

- Hecho: `lib/ui/cobro/`: tarifas con su valor como lo diría el herrero (`$150.00 por hora`, `5 %`), edición, alta y baja; datos del trabajo con sus tres tipos, opciones, valor inicial, orden con botones Subir y Bajar, y vista previa. Lo que usa una forma de cobrar avisa con su nombre antes de borrarse. Lo programó el implementador.
- Verificación: 59 pruebas de la sección en verde; nombres repetidos o reservados se rechazan contra tarifas, datos y conceptos; editar una tarifa de ejemplo le quita EJEMPLO.
- Sigue: F4-T4.

## 2026-12-14 · F4-T10 · Negocio, condiciones y preferencias

- Hecho: en Ajustes, "Mi taller" (nombre, responsable, teléfono, correo, dirección), "Condiciones" (anticipo, vigencia, entrega, garantía, notas) y "Medidas y cálculo" (unidad de las medidas grandes, pérdida por corte, holgura de lámina, densidad y tabla de calibres, con sus valores normales). `lib/datos/modelos/negocio.dart` lo leerá el PDF. Lo programó el implementador.
- Verificación: formato sin cambios; `flutter analyze` limpio; todo se guarda y se lee tras reabrir; las pruebas de las secciones terminadas, las comunes y las de `test/app` en verde.
- Verificado en dispositivo: la versión de F4-T1 se instaló en el teléfono de Lino (23090RA98G, Android 13), abrió en 2.9 s y creó la base con los 59 materiales, 19 tarifas, 3 datos y 4 formas de cobrar de ejemplo.
- Sigue: terminar F4-T4.

## 2026-12-14 · F4-T4 · Formulario generado y cálculo en vivo

- Hecho: ya se puede cotizar. Inicio tiene "Nuevo presupuesto" y los pendientes recientes; se elige el tipo de trabajo con su dibujo; el formulario se genera solo desde el esquema de la plantilla (lo poco usado bajo "Más opciones") y el total cambia al momento. El borrador se guarda solo: se crea con el primer cambio, junta lo escrito, guarda al salir y al pasar al fondo, y reintenta si falla. Una opción ya enviada se abre en solo lectura. Lo programó el implementador; lo leyeron el director y el revisor, y el director revisó cada pantalla en imagen.
- Verificación: formato sin cambios; `flutter analyze` limpio; `flutter test` 1467 pruebas en verde (todas las secciones juntas); con la reja dorada y la receta `despiece` el total en pantalla es $2,800.00; cambiar una medida recalcula; fuera de rango muestra el rango en metros; el borrador sobrevive a cerrar y abrir la app; oráculo `ok`.
- Decisiones: un campo vacío o mal escrito deja el presupuesto sin total; nunca se calcula con un valor que no está en pantalla. En una foto de la pantalla el director vio que, mientras cargaba la lista, los materiales aparecían como "desactivados": corregido.
- Sin verificar en dispositivo: el teclado real, el paso al fondo y el gesto de volver.
- Sigue: F4-T5.

## 2026-12-15 · Corrección de Lino · Medidas en pulgadas

- Hecho: Lino probó la app en su teléfono y pidió pulgadas. Ahora las medidas del trabajo se escriben y se ven en pulgadas por defecto (`47 1/2"`): en el formulario, en los mensajes de rango y en el título automático del presupuesto. En Ajustes → Medidas se puede volver a metros, centímetros o milímetros. Lo hizo el director.
- Verificación: pruebas nuevas de lectura y escritura en pulgadas (cada dieciseisavo hasta 200" se guarda al mm y se vuelve a ver igual), del campo, del rango redondeado hacia adentro y del título en cada unidad. Las pruebas del formulario se pasaron a pulgadas: con 47 1/4" la reja dorada da $2,800.00.
- Decisiones: D-039. Un título que quedó en metros no cuenta como escrito a mano si después se cambia la unidad.
- Sin verificar en dispositivo: que el teclado del teléfono traiga la diagonal y el guion (se pidió el teclado de fechas).
- Sigue: F4-T9.

## 2026-12-15 · F4-T9 · Proyectos

- Hecho: `lib/ui/proyectos/`: lista con las vistas Pendientes, Opciones y Anteriores, búsqueda sin acentos y el estado de cada trabajo; detalle con el estado y sus pasos (enviar, aprobó el cliente, rechazado, empezar, terminado, volver a enviar), las opciones con su total, el cliente (elegir, crear o quitar) y los datos del trabajo, que se guardan solos como en Ajustes. Duplicar, agregar, borrar y elegir opción; usar como base y guardar como modelo. Lo programó el implementador; lo leyó el revisor y el director revisó las pantallas en imagen.
- Verificación: en una copia limpia del commit, formato sin cambios, `flutter analyze` limpio, `flutter test` 1532 pruebas en verde y oráculo `ok`. Un trabajo recorre todos los estados desde la interfaz; al enviarlo queda congelado aunque suba un precio del catálogo, y la copia en borrador sí cambia.
- Decisiones: solo se ofrecen los botones que sí se pueden usar (una opción enviada solo se duplica; un trabajo cerrado no se edita). Aprobar con varias opciones pregunta cuál; si falla, la elegida queda como estaba. "Terminado" pide confirmación. El detalle empieza por el estado y las opciones. El guardado sin botón pasó a `lib/ui/componentes/guardado.dart` para que lo usen todas las secciones.
- Sigue: F4-T5.

## 2026-12-15 · F4-T5 · Resultado

- Hecho: la pantalla del resultado: total grande, la frase del trabajo en la unidad elegida, la forma de cobrar con "Cambiar" (muestra el total con cada forma antes de elegir) y tres pestañas. **Desglose**: cada renglón con su origen; al tocarlo se ve la fórmula en palabras y con los valores de este trabajo ("3.294 × $150.00 × 1 = $494.10"). **Materiales**: lista de compra con lo que se compra, lo que se usa, kilos y costo. **Cortes**: cada tramo con sus piezas y lo que sobra, en pulgadas. Abajo, "Guardar cotización" (guarda y lleva al trabajo en Proyectos) y "Agregar otra opción". El formulario avisa "Borrador guardado". Lo programó el implementador; el director corrigió dos detalles al revisar las fotos.
- Verificación: en una copia limpia del commit, formato sin cambios, `flutter analyze` limpio, `flutter test` 1565 pruebas en verde y oráculo `ok`. Materiales y Cortes del portón coinciden con el dorado ($24,400.00); la mano de obra de la reja muestra su cuenta completa.
- Decisiones: los valores de una fórmula se muestran con tres decimales para que la cuenta se pueda comprobar. La unidad de una línea de apoyo (horas, min, kg) se deduce de su nombre por palabras completas, porque la receta no la trae. Los kilos que se compran por kilo se calculan en la lógica del resultado a partir de los tramos u hojas del motor.
- Sin verificar en dispositivo: las hojas de cambiar forma y de origen, y el paso a Proyectos al guardar.
- Sigue: F4-T6.

## 2026-12-15 · F4-T8 · Ajustes del presupuesto

- Hecho: botón "Ajustar" en el resultado, que abre "Ajustar este presupuesto": descuento e IVA arriba; cambiar una tarifa solo para este trabajo (con su valor normal y "Volver al valor normal"); fijar un renglón a mano; agregar un renglón extra. El total cambia en vivo y los ajustes se guardan solos. La forma de cobrar no se toca. Lo programó el implementador, en paralelo con F4-T6, F4-T7 y F4-T11.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1591 pruebas en verde (junto con F4-T11) y oráculo `ok`. Desde la interfaz se reproducen `despiece_iva_descuento` y `despiece_ajustes_manuales` del portón dorado: total y renglones iguales al dorado.
- Decisiones: el descuento se escribe en % y viaja como fracción; fuera de 0 a 100 no se aplica. Quitar un ajuste no pide confirmación: deshacerlo es volver a escribir el valor. En un presupuesto enviado o un trabajo cerrado no aparece "Ajustar".
- Sigue: F4-T11.

## 2026-12-15 · F4-T11 · Respaldo desde Ajustes

- Hecho: Ajustes → Respaldo. "Guardar un respaldo" crea el archivo con todo (trabajos, materiales, tarifas, formas de cobrar y fotos) y abre la hoja del teléfono para mandarlo a Drive, WhatsApp o correo; dice cuándo fue el último. "Recuperar un respaldo" elige el archivo, revisa que sea un respaldo, dice qué trae y pide confirmar que reemplaza todo; antes guarda solo un respaldo de lo que había. Lo programó el implementador en una copia aparte, porque agrega dependencias.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1591 pruebas en verde y oráculo `ok`. Prueba del flujo con dobles: guardar entrega el archivo al compartidor; cancelar no toca nada; confirmar cambia los datos; un archivo que no es respaldo se avisa y no toca nada; sin la capacidad, el botón se desactiva con aviso.
- Decisiones: D-040 (`share_plus` y `file_picker`, detrás de `Compartidor` y `SelectorDeArchivos`). Al recuperar, las pantallas se refrescan solas porque la base avisa de cada tabla.
- Sin verificar en dispositivo: la hoja de compartir y el selector de archivos reales.
- Sigue: F4-T6.

## 2026-12-15 · F4-T7 · Formas de cobrar

- Hecho: en Cobro, las formas de cobrar se ven, se editan y se crean (en blanco o copiando otra). Cada renglón se arma en modo simple, con palabras ("5 % sobre el material comprado"), o en modo avanzado con su fórmula y la lista de nombres que se pueden usar; un error dice en qué punto está. Vista previa con trabajos de muestra (los tipos de trabajo y los últimos guardados), comparación de dos formas por grupo, asignación de una forma a cada tipo de trabajo, archivar y desarchivar. Guardar crea una versión nueva. Lo programó el implementador; lo leyó el revisor y se corrigió lo que encontró.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1647 pruebas en verde (junto con F4-T6) y oráculo `ok`. Las 15 bases del modo simple se capturan desde la interfaz y evalúan sin errores; la vista previa da el mismo total que `calcularPresupuesto`; guardar una forma no cambia el total congelado de un presupuesto ya enviado.
- Decisiones: la comparación toma los totales por grupo del motor y solo resta dos enteros. Las muestras usan los valores por defecto del formulario, los materiales que siguen activos y los ajustes de cada trabajo. Quitar un renglón no pide confirmación: es borrador y se descarta saliendo sin guardar.
- Sigue: F4-T6.

## 2026-12-15 · F4-T6 · Trabajo libre

- Hecho: la tarjeta "Trabajo libre" ya abre. Su formulario se genera del esquema, como los demás, y ahora sabe capturar listas: piezas (grupo, material, largo, cantidad, corte), láminas y herrajes, cada una con agregar, duplicar y quitar (con confirmación si ya tiene datos). Las cantidades se cambian con − y + o tocando el número para escribirlo. Lo programó el implementador; el director agregó lo de escribir las cantidades.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1647 pruebas en verde y oráculo `ok`. Capturando desde la interfaz el barandal dorado el total es $9,750.00, igual que el dorado; guardar 798.4 mm como 798 no lo cambia.
- Decisiones: un renglón a medias se marca junto a su campo y deja el presupuesto sin total; un texto vacío se manda vacío para que el motor lo marque y no use el valor por defecto sin que se vea.
- Sigue: cierre de la fase 4.

## 2026-12-15 · Cierre de fase 4

- Hecho: la app base completa. Desde el teléfono se cotiza una reja, un portón o un trabajo libre con el total en vivo, las medidas en pulgadas y el borrador guardado solo; el resultado muestra el precio desglosado (cada renglón dice de dónde sale), la lista de compra y la de cortes, y se puede ajustar (descuento, IVA, tarifa solo para ese trabajo, renglones a mano). Los trabajos se guardan con cliente y se llevan por sus estados, con opciones. En Catálogo se cambian materiales y precios; en Cobro, tarifas, datos del trabajo y formas de cobrar (modo simple y avanzado, vista previa, comparar); en Ajustes, el taller, las condiciones, las medidas y el respaldo a un archivo.
- Verificación: `verify` completo en una copia limpia de `fase-4`: formato sin cambios, `flutter analyze` limpio, 1650 pruebas en verde y oráculo `ok` en los 9 dorados. `flutter build apk --debug` compila.
- Requisitos de `docs/ESPECIFICACION.md` §5 que toca la fase 4:
  - R-01 (plantilla, formulario generado, cálculo en vivo): `lib/ui/presupuesto/formulario_generado.dart` y `controlador_edicion.dart`; `test/ui/presupuesto/pantalla_formulario_test.dart` y `controlador_edicion_test.dart`.
  - R-02 (trabajo libre): `lib/ui/presupuesto/campo_lista.dart`; `test/ui/presupuesto/trabajo_libre_test.dart` (barandal dorado, $9,750.00).
  - R-03 (catálogo con fecha e historial): `lib/ui/catalogo/`; `test/ui/catalogo/detalle_catalogo_test.dart` y `pantalla_catalogo_test.dart`.
  - R-04 (tarifas y campos propios): `lib/ui/cobro/pantalla_tarifa.dart` y `pantalla_dato.dart`; `test/ui/cobro/pantallas_cobro_test.dart`.
  - R-05 (formas de cobrar con editor simple y avanzado, validación y vista previa): `lib/ui/cobro/pantalla_forma.dart`, `pantalla_renglon.dart` y `vista_previa_cobro.dart`; `test/ui/cobro/formas_cobro_test.dart`.
  - R-06 (origen de cada número): `lib/ui/presupuesto/vistas_resultado.dart` y `formula_legible.dart`; `test/ui/presupuesto/pantalla_resultado_test.dart` y `formula_legible_test.dart`.
  - R-07 (ajustes por presupuesto): `lib/ui/presupuesto/pantalla_ajustar.dart`; `test/ui/presupuesto/pantalla_ajustar_test.dart` (dos casos del portón dorado).
  - R-08 (proyectos, estados y vistas): `lib/ui/proyectos/`; `test/ui/proyectos/detalle_proyecto_test.dart` y `pantalla_proyectos_test.dart`.
  - R-16 (lista de compra y de cortes): pestañas Materiales y Cortes de `vistas_resultado.dart`; `pantalla_resultado_test.dart` (portón dorado).
  - R-24 (respaldo, la parte de pantallas): `lib/ui/ajustes/pantalla_respaldo.dart`; `test/ui/ajustes/respaldo_test.dart`.
  - R-27 (datos del negocio y condiciones): se capturan y guardan (`lib/ui/ajustes/pantalla_taller.dart` y `pantalla_condiciones.dart`; `test/ui/ajustes/ajustes_test.dart`); salen en el PDF en la fase 5.
  - R-25 (sin conexión): nada de la fase usa la red.
  - Faltaba algo que Lino pidió: el dibujo de las piezas para armar. Quedó como F5-T8 (D-041).
- Decisiones: D-039 (pulgadas por defecto, corrección de Lino), D-040 (`share_plus` y `file_picker`) y D-041 (plano de armado). Las reglas de cada pantalla que no estaban escritas quedaron en las entradas de cada tarea.
- Pendiente: nada de la fase 4. La fase 5 sigue sin esperar la revisión, como pidió Lino (D-035).

### Para probar en el teléfono — fase 4

1. Toca "Nuevo presupuesto" → "Reja de ventana" y escribe el ancho `47 1/2` y el alto `39 3/8`. → El teclado trae la diagonal `/` (si no, prueba `47-1/2` o `47.5`); el total aparece y cambia al momento; abajo dice "Borrador guardado".
2. Cambia una medida a algo imposible, como `2`. → Debajo del campo dice entre qué medidas debe estar, en pulgadas, y el total desaparece hasta corregirla.
3. Toca "Ver resultado", luego un renglón como "Mano de obra". → Se ve de dónde sale ("3.294 × $150.00 × 1 = $494.10"). En "Cortes", cada tramo dice qué piezas cortar en pulgadas y cuánto sobra.
4. Toca "Ajustar", pon 5 % de descuento y activa el IVA. → El total cambia al momento; al volver, el desglose lo muestra.
5. Toca "Guardar cotización". → Te lleva al trabajo en Proyectos. Ahí ponle un cliente nuevo y toca "Marcar como enviado". → Pide confirmar y queda "Enviado".
6. En Catálogo sube el precio del ángulo que usaste y vuelve al trabajo enviado. → Su total no cambia: quedó congelado al enviarlo.
7. Cierra la app a la mitad de un presupuesto (quítala de las recientes) y vuelve a abrirla. → El borrador sigue en Inicio con lo que escribiste.
8. Pon el teléfono en modo avión y cotiza un portón. → Todo funciona igual.
9. "Nuevo presupuesto" → "Trabajo libre": agrega dos piezas con su material, largo y cantidad (toca el número para escribirlo). → Sale el total y la lista de cortes.
10. Ajustes → Respaldo → "Guardar un respaldo". → Se abre la hoja para mandarlo a Drive o WhatsApp. Guárdalo, y después prueba "Recuperar un respaldo" con ese archivo. → Pide confirmar y todo queda igual.
11. En Cobro abre "Despiece detallado" y cambia la tarifa de la mano de obra en un renglón. → La vista previa muestra el total nuevo antes de guardar.

## 2026-12-15 · F5-T6 · Homografía

- Hecho: `lib/visual/montaje/homografia.dart`: `calcularHomografia` resuelve el sistema de 8 × 8 con pivoteo parcial y da la matriz para deformar el dibujo sobre las cuatro esquinas del vano en la foto. `ErrorVisual` con `puntos_invalidos` y su mensaje para el herrero. Lo programó el implementador, en paralelo con F5-T1; lo leyó el revisor.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1661 pruebas en verde y oráculo `ok`. Las cuatro esquinas caen en sus puntos (1e-6), un rectángulo igual da la identidad, y tres puntos en línea, puntos repetidos o un cuadrilátero cruzado o cóncavo dan `puntos_invalidos`.
- Decisiones: tres puntos cuentan como en línea si el seno del ángulo entre sus lados es menor que 0.001, una medida que no depende del tamaño de la foto. El cuadrilátero debe ser convexo (agregado a `docs/VISUAL.md` §4). La prueba de que cada código de error tiene su mensaje ahora recorre también `lib/visual`.
- Sigue: F5-T1.

## 2026-12-15 · F5-T1 · Plano 2D

- Hecho: `lib/visual/plano/`: `construirPlano` dibuja de frente cada pieza del modelo (barras con su cara, láminas) en el orden de §1, con las cotas de §2 (ancho y alto totales, cada hoja, el hueco entre barrotes, el zoclo y la holgura del portón). `disponerPlano` acomoda las cotas en niveles medidos en px para que ningún texto se encime, y `PintorPlano` solo pinta eso, con la letra de la app y un fondo detrás de cada texto. Las medidas van en la unidad que le pasa la interfaz. Lo programó el implementador; lo leyó el revisor y el director revisó el dibujo en imagen.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1692 pruebas en verde y oráculo `ok`. Reja dorada: 13 formas y cotas `1.20 m` y `1.00 m`; portón dorado: 30 barras, 2 láminas y la cota del zoclo. Con un medidor de texto falso, en 393×420 y 900×700, ningún texto se cruza con otro ni con otra línea.
- Decisiones: en la primera foto las cotas se encimaban porque la separación iba en mm del modelo y la letra en px; ahora cada cota dice su lado y su nivel, y la distancia la decide `disponerPlano` (`docs/VISUAL.md` §2). La holgura al piso se acota solo en el portón, cuyo modelo pone el piso en y = 0; agregarla al modelo cambiaría los dorados. Los barrotes se reconocen por su grupo.
- Sigue: F5-T2.

## 2026-12-15 · F5-T2 · Plano en el formulario y en el resultado

- Hecho: en el formulario, arriba de "Medidas y materiales", el dibujo del trabajo con sus medidas, que se redibuja con cada cambio; al tocarlo se abre grande con zoom y desplazamiento. En el resultado, la pestaña **Plano** va primera. Las medidas salen en la unidad de Ajustes (pulgadas por defecto). Sin medidas completas queda un aviso del mismo alto, sin saltos; el trabajo libre no lleva dibujo. Lo programó el implementador; el director revisó las pantallas en imagen.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1703 pruebas en verde y oráculo `ok`. Cambiar el ancho cambia la cota; con una medida inválida no hay dibujo y la pantalla no se cae; la vista grande acepta pellizco y arrastre; todo cabe a 360×640 con letra al 200 %.
- Decisiones: el modelo sale del resultado que ya calcula el controlador, sin volver a medir. Las cotas van a 15 px y no crecen con la letra del sistema, para que el dibujo siga cabiendo. El resultado abre en Desglose; la pestaña Plano está a un toque.
- Sin verificar en dispositivo: el pellizco real y el desplazamiento de la lista mientras se toca el dibujo.
- Sigue: F5-T8.

## 2026-12-15 · F5-T8 · Plano de armado

- Hecho: lo pidió Lino ("los dibujos de las piezas para armar el proyecto"). En el resultado, la pestaña **Armado**: el mismo dibujo con una letra por tipo de pieza (A, B, C…), puesta una sola vez arriba del dibujo con una línea guía hasta su pieza; las láminas llevan su letra dentro. Debajo, "Piezas por marca": qué es (marco, barrote, travesaño, bastidor, zoclo), material, cuántas piezas, largo en la unidad elegida y corte (recto o 45°); anclas y herrajes van en la lista sin letra en el dibujo. Lo programó el implementador; el director revisó el dibujo en imagen dos veces.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1741 pruebas en verde y oráculo `ok`. En la reja y el portón dorados la lista coincide con el despiece (cantidad, largo y corte) y la suma da las piezas del modelo; cada letra sale una vez; ninguna marca se cruza con otra ni con una cota, y las guías no se cruzan.
- Decisiones: en la primera foto había un círculo en cada barrote y letras lejos de su pieza; se cambió al estilo de un plano de taller (una marca por letra, afuera, con guía). Piezas iguales son las del mismo material, largo y corte. El PDF podrá usar las mismas marcas.
- Sigue: F5-T3.

## 2026-12-16 · F5-T3 · PDF

- Hecho: `construirPdf` (en `lib/visual/pdf/`) arma el presupuesto en PDF tamaño carta. La hoja 1, para el cliente, lleva el encabezado con logo, negocio, contacto, folio (o "Borrador") y fecha; luego cliente y lugar, el plano dibujado en vectores con sus cotas en la unidad elegida, título, descripción, el precio según la presentación (renglones, IVA y total), las condiciones y las leyendas "Imagen ilustrativa" y, con datos de ejemplo, "Precios de EJEMPLO". La hoja interna es para el taller ("no entregar al cliente"): el plano de armado con sus letras, la lista de marcas y las tablas de compra y de cortes. Lo programó el implementador.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1754 pruebas en verde y oráculo `ok`. El director generó el PDF de la reja y del portón dorados y lo revisó en imagen. En la primera vuelta encontró dos fallas: el plano de armado no salía (ancho 0) y las cotas mostraban un guion en lugar del espacio. Las dos se corrigieron con su prueba.
- Decisiones: D-042 (paquete `pdf` y letra Roboto incluida). `construirPdf` devuelve un `Future` y recibe los textos ya escritos, porque la capa visual no lee el reloj ni depende de la interfaz. Armar los datos desde un presupuesto y compartirlo es F5-T4.
- Sigue: F5-T5.

## 2026-12-16 · F5-T5 · Modo cliente

- Hecho: botón **Enseñar al cliente** en el resultado y en el detalle del proyecto. Abre una pantalla completa, sin barras, con una página por opción del trabajo, que se pasa deslizando ("Opción 1 de 2 · Con travesaño"). Cada página lleva el plano sobre una tarjeta, el título, la descripción, el total en grande y los renglones de la presentación elegida, con IVA si lo hay. Si la opción ya se envió, se enseña su instantánea. Con datos de ejemplo se ve la etiqueta EJEMPLO. Lo programó el implementador y el director revisó la pantalla en imagen, en claro y en oscuro.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1769 pruebas en verde y oráculo `ok`. Las pruebas confirman que no aparecen utilidad, costos, consumibles, fórmulas, despiece ni cortes. Un toque en "Salir" solo avisa, mantenerlo presionado sale y el botón atrás no sale.
- Decisiones: D-043, se sale manteniendo presionado "Salir". El director puso el plano sobre una tarjeta, porque el fondo de los textos de las cotas no combinaba con el de la pantalla. La herramienta de fotos ahora también retrata el modo cliente.
- Sin verificar en dispositivo: la pantalla completa sin barras y el botón atrás de Android.
- Sigue: F5-T7 y después F5-T4.

## 2026-12-16 · F5-T7 · Montaje sobre la foto

- Hecho: botón **Montar en la foto** en el resultado. Pregunta si se toma la foto o se elige de la galería. Encima de la foto pone el dibujo del trabajo con cuatro puntos, que se arrastran a las esquinas del vano con una lupa, y el dibujo cae en perspectiva. Lleva control de opacidad y de acabado (negro, gris, blanco, café) y la leyenda "Imagen ilustrativa". Con tres puntos en línea avisa y no deja guardar. Al guardar, la imagen compuesta (1600 px como máximo) queda como foto `montaje` de la opción, con sus cuatro puntos, la opacidad y el acabado. Lo programó el implementador.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1787 pruebas en verde, oráculo `ok` y el APK compila. El director probó con una foto de una pared con una ventana en perspectiva: la reja cae sobre la ventana y la imagen guardada la conserva.
- Decisiones: D-044 (paquete `image_picker`; el acabado empieza en negro, que lo cambió el director porque el gris casi no se veía sobre el vidrio). El PDF, la imagen para WhatsApp y el modo cliente usarán el montaje más reciente de la opción (F5-T4).
- Sin verificar en dispositivo: la cámara, el selector de fotos de Android 13, la lupa al arrastrar y el tiempo de guardado con una foto real.
- Sigue: F5-T4.

## 2026-12-16 · F5-T4 · Compartir

- Hecho: botón **Enviar al cliente** en el resultado, con tres maneras: "PDF para el cliente", "Imagen para WhatsApp" (tarjeta de 1080 × 1350 con el dibujo o el montaje, el título, el total, el nombre del taller, "Imagen ilustrativa" y, si hay datos de ejemplo, "Precios de EJEMPLO") y "PDF con hoja del taller". Abre la hoja de compartir del teléfono con `Presupuesto <folio>.pdf` o `.png`. Al mandar un borrador para el cliente, pregunta "¿Lo marcas como enviado?". Si se acepta, el trabajo queda congelado y el resultado y el formulario pasan a solo lectura. En un trabajo ya enviado con una opción nueva, congela esa opción. El PDF, la imagen y el modo cliente usan el montaje más reciente de la opción. El modo cliente tiene el selector "Foto | Plano". En Ajustes → Mi taller ya se elige y se quita el **logo**, que sale en el encabezado del PDF. Lo programaron dos implementadores en paralelo.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1819 pruebas en verde, oráculo `ok` y el APK compila. Las pruebas con el doble de `Compartidor` comparten un PDF que empieza con `%PDF` y lleva el folio en el nombre, y "Marcar como enviado" congela el trabajo. El director revisó la imagen para WhatsApp en imagen.
- Decisiones: D-045 (el logo va dentro de los datos del taller, en base64, para que viaje en el respaldo). El director agregó `pasarASoloLectura` al controlador, porque el formulario de abajo seguía dejando editar un trabajo ya congelado. Puso la letra de la app en la imagen para WhatsApp. Cerró un proceso de pruebas huérfano que bloqueaba la base de datos de prueba.
- Sin verificar en dispositivo: la hoja de compartir real, que WhatsApp reciba el PDF y la imagen, y elegir el logo de la galería.
- Sigue: cierre de la fase 5.

## 2026-12-16 · Cierre de fase 5

- Hecho: el presupuesto ya se puede enseñar y enviar.
  - El dibujo del trabajo con sus medidas en pulgadas sale en el formulario y en el resultado, y se acerca con los dedos.
  - Hay un plano de armado con cada pieza marcada por letra y su lista.
  - El PDF lleva logo, datos del taller, dibujo, precio en el nivel de detalle elegido y condiciones, y se puede sacar con una hoja aparte para el taller.
  - Hay una imagen para WhatsApp.
  - El modo cliente es una pantalla limpia, sin costos, de la que se sale manteniendo presionado.
  - El dibujo se monta en perspectiva sobre la foto de la casa del cliente.
  - Al mandar un borrador, la app ofrece marcarlo como enviado, y así queda congelado.
- Verificación: `verify` completo en una copia limpia de `fase-5`. Formato sin cambios, `flutter analyze` limpio, 1819 pruebas en verde y oráculo `ok` en los 9 dorados. `flutter build apk --debug` compila. El director revisó en imagen el plano, el armado, el PDF (las dos hojas), el modo cliente (claro y oscuro), la imagen para WhatsApp y el montaje con una foto de prueba.
- Requisitos de `docs/ESPECIFICACION.md` §5 que toca la fase 5:
  - R-11 (plano 2D con cotas): `lib/visual/plano/`, en `test/visual/plano/plano_test.dart` y `disposicion_test.dart`. En pantalla está en `test/ui/presupuesto/plano_pantallas_test.dart`. El plano de armado está en `armado_test.dart`.
  - R-13 (montaje sobre la foto): `lib/visual/montaje/` y `lib/ui/montaje/`, en `test/visual/montaje/homografia_test.dart` y `componer_montaje_test.dart` y en `test/ui/montaje/pantalla_montaje_test.dart`.
  - R-14 (PDF e imagen en tres niveles de detalle): `lib/visual/pdf/` y `lib/visual/compartir/tarjeta.dart`, en `test/visual/pdf/construir_pdf_test.dart` (modos conceptos y total; el de categorías sale de la misma presentación) y `test/visual/compartir/tarjeta_test.dart`. Compartir está en `test/ui/presupuesto/envio_test.dart`.
  - R-15 (modo cliente): `lib/ui/presupuesto/pantalla_cliente.dart`, en `test/ui/presupuesto/pantalla_cliente_test.dart` y `logica_cliente_test.dart`.
  - R-27 (datos del negocio y condiciones en el PDF): `lib/ui/presupuesto/logica_envio.dart`, en `test/ui/presupuesto/logica_envio_test.dart`. El logo está en `test/ui/ajustes/logica_logo_test.dart`.
  - R-25 (sin conexión): el PDF, la imagen, el montaje y el modo cliente funcionan sin red. La letra va incluida.
- Decisiones: D-042 (`pdf` y la letra Roboto), D-043 (se sale del modo cliente manteniendo presionado "Salir"), D-044 (`image_picker`; el montaje empieza en negro) y D-045 (el logo va dentro de los datos del taller).
- Pendiente:
  - Si Android cierra la app mientras la cámara está abierta, esa foto se pierde (D-044).
  - El acabado del montaje cambia solo el color del dibujo plano. El 3D de la fase 6 lo hará con volumen.
  - Las columnas de las tablas de la hoja del taller están escritas en el código de envío y no en el archivo de textos. No afecta nada.
- La fase 6 está bien ordenada y no cambia. La fase 6 sigue sin esperar la revisión, como pidió Lino (D-035).

### Para probar en el teléfono — fase 5

1. Ajustes → Mi taller: escribe el nombre del taller y tu teléfono, toca "Elegir logo" y escoge una imagen de la galería. → Se ve el logo chico debajo; al salir y volver sigue ahí.
2. Abre un presupuesto de reja y toca "Ver resultado" → "Enviar al cliente" → "PDF para el cliente". → Se abre la hoja para compartir con "Presupuesto 2026-00XX.pdf"; mándalo a WhatsApp (a ti mismo). Ábrelo: logo, taller, folio, fecha, el dibujo con medidas en pulgadas, el precio y las condiciones.
3. Al volver de compartir, la app pregunta "¿Lo marcas como enviado?". Toca "Todavía no". → El trabajo sigue en borrador y se puede editar.
4. Repite con "Imagen para WhatsApp". → Llega una imagen vertical con el dibujo, el nombre, el precio grande y el nombre del taller. Esta vez toca "Marcar como enviado". → El resultado queda de solo lectura, y al regresar al formulario tampoco deja cambiar nada.
5. En otro trabajo: "Enviar al cliente" → "PDF con hoja del taller". → El PDF trae una segunda hoja "Para el taller": el dibujo con letras, la lista de piezas, la de compra y la de cortes. No pregunta si se envió.
6. En el resultado toca "Montar en la foto" → "Tomar foto" y fotografía una ventana de tu casa. → Aparece el dibujo encima con cuatro puntos; arrastra cada uno a una esquina de la ventana (sale una lupa mientras arrastras) y el dibujo se acomoda en perspectiva. Prueba la opacidad y los colores. Toca "Guardar". → "Montaje guardado".
7. Prueba también "Elegir de la galería" con una foto que ya tengas. → Igual que el paso 6.
8. Toca "Enseñar al cliente". → Pantalla completa, sin barras de arriba ni de abajo, con la foto del montaje; arriba, "Foto | Plano" cambia al dibujo. No aparecen costos ni utilidad.
9. En el modo cliente toca "Salir" una vez y luego usa el botón o el gesto de atrás del teléfono. → No sale; solo avisa "Mantén presionado para salir". Mantén presionado "Salir". → Sale.
10. Comparte después un PDF del trabajo con montaje. → La imagen del PDF es la foto con la reja montada, no el dibujo.
11. Pon el teléfono en modo avión y repite el paso 2. → El PDF se arma igual (mandarlo sí necesita red).

## 2026-12-16 · F6-T1 · Escena 3D

- Hecho: `lib/visual/escena/`. `construirEscena` convierte el modelo de piezas en el JSON de `docs/VISUAL.md` §3, que leerán el visor del teléfono y más adelante el servidor de render. Cada barra con posición lleva sus extremos, su sección (redonda para redondo y tubo, rectangular para las demás; el ángulo va como caja), su cara y su fondo, que salen del catálogo. Cada lámina lleva su origen, sus medidas y el espesor de su calibre. En el portón van las hojas, con su bisagra en la orilla de afuera y el sentido de giro. También están los ocho acabados de §3, con negro mate por defecto. Lo programó el implementador y el director revisó la lógica.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1835 pruebas en verde y oráculo `ok`. En la reja dorada salen 13 barras con los mismos ids que las formas del plano y los mismos extremos del modelo, sin hojas. En el portón dorado salen 30 barras, 2 láminas y las bisagras en las dos orillas. El JSON va y vuelve igual, y la misma entrada da el mismo texto.
- Decisiones: los números se redondean a 0.1 mm, para que el JSON sea idéntico entre llamadas. La bisagra va en la orilla de la pieza, no en su eje (el ejemplo de §3 da `bisagra_x: 10`). Un tipo de elemento desconocido al leer da `escena_invalida`.
- Sigue: F6-T2.

## 2026-12-16 · F6-T2 · Visor 3D

- Hecho: pestaña **3D** en el resultado, junto a "Plano". No sale en el trabajo libre. El trabajo se ve con volumen, en negro mate, con luz, sombra en el piso y la cámara en tres cuartos. Se gira con un dedo y se acerca con dos, sin pasar bajo el piso ni perderse de vista. Abajo están los botones "Frente" y "Tres cuartos". La página `assets/visor3d/` lleva three.js 0.187.0 incluido (MIT), con su licencia. Responde a los cinco mensajes de `docs/VISUAL.md` §3: cargar la escena, cambiar el acabado, la vista, abrir hojas y capturar. Un servidor de la app en `127.0.0.1` la entrega sin conexión (D-046). En la PC se ve con `dart run tool/visor3d/servir.dart` y `?prueba=reja` o `?prueba=porton`. Lo programó el implementador.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1853 pruebas en verde, oráculo `ok` y el APK compila. El director abrió la página en Chrome sin red con la reja y el portón dorados, en un recuadro vertical de teléfono y en uno horizontal como el de la pestaña. El servidor solo escucha en 127.0.0.1, no sale de su carpeta y rechaza lo que no sea GET.
- Decisiones: D-046. El director corrigió el encuadre: la cámara se aleja lo justo para que quepan las ocho esquinas del trabajo, contando con la perspectiva, porque antes la orilla cercana se salía de la pantalla. Cambió la sombra a `PCFShadowMap`, porque `PCFSoft` ya no existe en three 0.187. Agregó el permiso `INTERNET` al manifiesto principal, que Android pide hasta para un servidor local; sin él, la versión final no abriría el 3D. Quitó una carpeta vacía que el pubspec declaraba y git no guarda.
- Sin verificar en dispositivo: que el 3D cargue en el WebView del teléfono, la órbita con el dedo dentro de la pantalla que se desplaza, el rendimiento y las sombras en el Xiaomi.
- Sigue: F6-T3.

## 2026-12-16 · F6-T5 · Dibujo de los cortes

- Hecho: lo pidió Lino ("en los cortes, ¿podemos hacer algo similar a lo del 3D, para ver cómo se harían los cortes complicados?"), y eligió tramos y esquinas.
  - En la pestaña **Cortes**, arriba va "Esquinas": cada esquina a inglete (por ejemplo, "A con B · Ángulo 1" x 1/8"") dibujada de frente. Lleva la línea de 45° donde se juntan, el largo de cada pieza y la indicación de cortar las dos puntas a 45° en sentidos contrarios y medir por la orilla larga.
  - Después va cada tramo de compra dibujado: las piezas en el orden del plan de cortes, con la letra del armado y su largo. Las puntas a 45° se ven inclinadas, el desperdicio entre dos ingletes se ve como triángulo, los cortes van numerados en el orden en que se hacen y el sobrante va sombreado. La lista de texto de antes sigue igual.
  - Lo mismo sale en la hoja del taller del PDF.
  - Lo programó el implementador. El director conectó la pestaña y revisó los dibujos de la reja y del portón en imagen.
- Verificación: en una copia limpia, formato sin cambios, `flutter analyze` limpio, `flutter test` 1873 pruebas en verde, oráculo `ok` y el APK compila e instala. En la reja y el portón dorados, cada tramo dibujado tiene los mismos largos, orden y sobrante que el plan de cortes, y la suma por letra da la cantidad del armado. Cada esquina sale una vez. La pestaña real del portón dibuja la esquina y sus 7 tramos.
- Decisiones: D-047. Los números de corte van en texto ("Cortes 1, 2 y 3"), porque los círculos con número no salen en todas las letras. La inclinación de 45° se dibuja con el alto de la franja, porque a escala real no se vería. No se dice hacia dónde va el ala del ángulo: el modelo no lo sabe.
- Verificado en el teléfono por Lino, el mismo día: el 3D carga, gira y se mueve con fluidez. Se le puso un fondo claro fijo, porque en el tema oscuro la reja negra casi no se veía.
- Sigue: F6-T3.
