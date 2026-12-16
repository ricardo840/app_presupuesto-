# Decisiones

Registro corto de lo que se decidió y por qué. Se agrega al final. Una decisión no se borra: si cambia, se escribe otra que la sustituye y se cita la anterior.

Formato: `D-NNN · fecha · decisión` y, debajo, el motivo y lo que se descartó.

---

**D-001 · 2026-11-13 · Un solo modelo paramétrico para precio e imagen.**
La IA no dibuja ni calcula: traduce a parámetros. Un motor determinista produce las piezas, y de ellas salen el precio, el despiece, los cortes y todo lo visual. Así lo que ve el cliente coincide con lo que se cobra. Se descartó generar la imagen desde un texto: no respeta medidas ni número de barrotes.

**D-002 · 2026-11-13 · El motor es Dart puro y tiene una sola puerta de entrada.**
`lib/motor/` no importa Flutter ni toca disco o red; todo pasa por `calcularPresupuesto`. Se prueba rápido, corre sin conexión y no puede haber dos cálculos distintos del mismo presupuesto.

**D-003 · 2026-11-13 · Dinero en centavos enteros y redondeo comercial con empuje.**
Cada línea se redondea al calcularse y los agregados suman líneas ya redondeadas, para que lo mostrado sume exacto. Se descartó una biblioteca de decimales: las fórmulas mezclan medidas en punto flotante y habría que convertir en cada paso.

**D-004 · 2026-11-13 · La forma de cobrar es una receta configurable.**
No se sabe cómo cotiza el herrero y puede variar. Una receta es una lista de conceptos con fórmulas sobre las cantidades que mide el motor. Los precios y las tarifas van aparte de las fórmulas.

**D-005 · 2026-11-13 · Evaluador de fórmulas propio.**
Hacen falta mensajes de error en español con posición, extraer las dependencias para ordenar el cálculo, el literal de porcentaje y evaluación perezosa en `si`. Se consideró el paquete `expressions`: habría que envolverlo para lograr lo mismo y le agregaría una dependencia al motor, que debe quedar casi sin ellas. El lenguaje es pequeño y su comportamiento está fijado por `dorados/casos_formulas.json`.

**D-006 · 2026-11-13 · Casos dorados y oráculo en Python.**
Los resultados esperados salen de una implementación de referencia independiente del código en Dart. Cada plantilla nueva se calcula dos veces: a mano y en el oráculo.

**D-007 · 2026-11-13 · Unidades internas en milímetros; nombres del dominio en español sin acentos.**
Evita conversiones a mitad del cálculo y traducciones forzadas del vocabulario del oficio.

**D-008 · 2026-11-13 · SQLite con Drift; recetas con versiones; instantánea al enviar.**
Un presupuesto enviado guarda todo lo necesario para reproducirse. Cambiar precios o recetas no altera cotizaciones viejas.

**D-009 · 2026-11-13 · 3D con three.js dentro de un WebView.**
El 3D nativo de Flutter (`flutter_scene`) seguía en vista previa y pedía el canal de desarrollo. La escena es un JSON que también entiende el servidor de render. Revisar esta decisión al llegar a la fase 6.

**D-010 · 2026-11-13 · Montaje sobre la foto por cuatro puntos, sin IA.**
Es inmediato, funciona sin conexión y respeta las medidas. La IA solo se usa después, de forma opcional, para armonizar la luz.

**D-011 · 2026-11-13 · La IA propone acciones; el usuario confirma; las cifras las dice la app.**
El modelo indica qué valores leer, no cuánto valen.

**D-012 · 2026-11-13 · Sin servidor propio, salvo el de render.**
App personal: los servicios de IA se llaman desde el teléfono con la clave del usuario, guardada en el almacenamiento seguro.

**D-013 · 2026-11-13 · Android como objetivo; Windows como plataforma de desarrollo si está disponible.**
El equipo de Lino es Windows, desde donde no se compila para iOS.

**D-014 · 2026-11-13 · Fable dirige y delega a modelos más económicos.**
La sesión principal decide, encarga y revisa; Sonnet implementa y revisa; Haiku hace lo mecánico y las búsquedas. Los dorados y `verify` son la red de seguridad. Detalle en `docs/DIRECCION.md`.

**D-015 · 2026-11-13 · Las reglas viven en `AGENTS.md`; `CLAUDE.md` solo las importa.**
Para que el proyecto funcione igual con cualquier agente de programación.

**D-016 · 2026-11-19 · Opus dirige en lugar de Fable. Sustituye a D-014 en el modelo del director.**
Lo decidió Lino. El reparto no cambia: Opus decide, encarga y revisa; Sonnet implementa y revisa; Haiku hace lo mecánico y las búsquedas.

**D-017 · 2026-11-19 · El proyecto vive en la raíz del repositorio.**
El kit estaba en la subcarpeta `cotizador-herreria/` y Claude Code no cargaba `.claude/` al abrir el repositorio. Se movió a la raíz con `git mv`, sin cambiar el contenido.

**D-018 · 2026-11-19 · La app se llama LinForge.**
Respuesta de Lino a P-01 (nombre visible). El identificador se fija antes de F0-T2.

**D-019 · 2026-11-19 · Identificador `mx.lino.linforge` y paquete de Dart `linforge`.**
Completa P-01. Lino es el dueño del proyecto; la app es para Hugo, el herrero. Se fija antes de F0-T2 porque cambiarlo después obliga a reinstalar.

**D-020 · 2026-11-19 · El agente se detiene al cerrar cada fase.**
Lino revisa cada fase antes de empezar la siguiente. Sustituye el paso "continúa con la siguiente fase" de `cierre-de-fase`.

**D-021 · 2026-11-19 · Cada commit se sube a GitHub.**
Respuesta de Lino a P-10: el historial en GitHub sirve de respaldo. Nunca se fuerza un push ni se reescribe la historia. Claude Code sigue pidiendo confirmación de cada `git push` en `.claude/settings.json`; quitarla es decisión de Lino.

**D-022 · 2026-11-19 · Widgets de `cupertino_ui` 1.1.7; solo Android como plataforma.**
`cupertino_ui` es el paquete oficial (publicador flutter.dev, BSD-3, todas las plataformas) que sustituye a `package:flutter/cupertino.dart`; su README pide migrar a `package:cupertino_ui/cupertino_ui.dart`. Con Flutter 3.47.1 la importación vieja todavía existe y la plantilla de `flutter create` la sigue usando, pero se adopta el paquete desde el principio para no migrar después. Va con P-03 (Cupertino). `material_ui` no se agrega mientras no haga falta. El escritorio de Windows no se agrega como plataforma: `flutter doctor` no lo reporta listo (falta Visual Studio).

**D-023 · 2026-11-19 · `main.dart` y `lib/app/` pueden importar cualquier capa.**
`docs/ARQUITECTURA.md` §2 no dice qué importa `app`. Como arma la app (rutas hacia pantallas, proveedores con repositorios), se le permite todo; ninguna otra capa puede importar `main.dart`. La prueba de arquitectura también rechaza en el motor `DateTime.now`, `Stopwatch` y `Random`, y cualquier carpeta de `lib/` que no esté en la tabla.

**D-024 · 2026-11-19 · Código `articulo_invalido` y paquete `collection` en el motor.**
`docs/MOTOR_MEDICION.md` §2 exigía `peso_kg_m_manual` para la familia `otro`, pero no daba código para un artículo mal formado; se agrega `articulo_invalido` al documento. `collection` 1.19.1 (de dart.dev, ya venía como dependencia indirecta de Flutter) pasa a dependencia directa para comparar por valor los modelos inmutables del motor; `docs/ARQUITECTURA.md` §6 ya lo permite.

**D-025 · 2026-11-19 · Interfaz de plantillas y validación genérica.**
El director fijó `Plantilla`, `ParametroDef`, `Condicion` y `Problema` (`lib/motor/plantillas/plantilla.dart`, `lib/motor/problema.dart`). Se agregaron a `docs/MOTOR_MEDICION.md` §4 lo que faltaba: los tipos `texto` y `lista` (para el trabajo libre), los tipos de artículo aceptados junto a las familias (un herraje no tiene familia), el orden de la validación (defectos, esquema, reglas propias) y los códigos `valor_invalido` y `plantilla_desconocida`. Una opción desconocida da `fuera_de_rango`, salvo que el parámetro declare su propio código (el portón declara `relleno_no_soportado`). Las advertencias de una plantilla van en el modelo, no en la validación.

**D-026 · 2026-11-19 · F2-T6 arma el registro estándar de plantillas.**
Al cerrar la fase 1, `RegistroPlantillas` existe pero nadie lo llena con las tres plantillas. Se agrega ese paso a F2-T6, que es donde se usa por primera vez.

**D-027 · 2026-12-12 · `docs/ESTADO.md`, una página con la foto del momento.**
Lino pidió un archivo que se actualice con cada avance para analizar el proyecto más fácil. `docs/PROGRESO.md` es un historial técnico que solo crece; `docs/ESTADO.md` se reescribe en cada tarea, en palabras sencillas, y es parte de "una tarea está terminada cuando". Si no coincide con `docs/PLAN.md`, manda el plan.

**D-028 · 2026-12-12 · Commits sin firma de la IA; historial reescrito una sola vez.**
Lino pidió quitar la firma `Co-Authored-By` del repositorio. Los commits nuevos ya no la llevan (`AGENTS.md`, Git) y, con su autorización expresa, se quitó de los 20 anteriores que la tenían. Es una excepción única a la regla de no reescribir la historia. Se comprobó que los 23 commits conservan contenido, autor, fechas y título; solo cambiaron sus identificadores y las etiquetas `fase-0` y `fase-1` apuntan a los nuevos. El historial anterior está en `.git/respaldo-historial-2026-12-12.bundle`, solo en la PC de Lino.

**D-029 · 2026-12-12 · El `1e-4` de la calibración es un error relativo.**
F2-T7 pide recuperar `tarifa_m2_reja` "con error menor que `1e-4`" sin decir de qué tipo. Como error absoluto es imposible: cada línea se redondea a centavos, así que en la reja dorada (1.2 m²) todas las tarifas dentro de ±0.004 pesos dan el mismo precio, y el refinamiento que fija la especificación (`1e-6` del rango) ya es más ancho que `1e-4` con cualquier rango mayor que 100 pesos. Se toma como relativo: 11 centavos sobre $1,100. Se aclaró en `docs/MOTOR_RECETAS.md` §8.

**D-030 · 2026-12-12 · Tareas independientes en paralelo.**
Lino pidió avanzar más rápido. `docs/DIRECCION.md` §6 solo permitía un subagente escribiendo a la vez; ahora se permiten varios cuando sus tareas no dependen entre sí y no comparten archivos. Se estrenó con F2-T6, F2-T7 y F2-T8.

**D-031 · 2026-12-12 · F3-T4 incluye leer de regreso un resultado guardado.**
Al cerrar la fase 2, `ModeloPiezas` y `Evaluacion` se pueden leer de su JSON, pero `Medicion`, `Problema` y `ResultadoPresupuesto` solo se escriben. Un presupuesto congelado se muestra desde su `resultado` sin recalcularse (`docs/MODELO_DE_DATOS.md` §4), así que hace falta leerlos. Se agrega a F3-T4, donde se usa por primera vez.

**D-032 · 2026-12-12 · Drift para la base de datos.**
Revisado en pub.dev: `drift` 2.36.0 (2026-12-09, MIT, simonbinder.eu, 160/160), `drift_flutter` 0.3.1 (abre la base en el teléfono) y `path_provider` 2.1.6 (flutter.dev, carpeta privada de la app); para desarrollo, `drift_dev` 2.36.0 y `build_runner` 2.17.1 (generan el código de las tablas). SQLite ya viene incluido con `sqlite3` 3.x: no hace falta `sqlite3_flutter_libs`. El código generado (`*.g.dart`) se sube al repositorio para que las pruebas corran sin generarlo antes. Las fechas se guardan como texto UTC con un convertidor propio, porque el formato por defecto de Drift pierde el UTC al leer.

**D-033 · 2026-12-12 · P-12 por defecto: el motor se cobra aparte en las cuatro formas de cobrar de ejemplo.**
Lino no ha respondido P-12. `por_m2` y `material_por_factor` de `assets/semillas/recetas.json` ganan el concepto `motor`, igual que en `por_kilo`. Las recetas de `test/fixtures/` no cambian.

**D-034 · 2026-12-12 · `archive` para el respaldo en zip.**
Revisado en pub.dev: `archive` 4.7.1 (2026-11-13, MIT, 909 recomendaciones, todas las plataformas). Es el candidato de `docs/ARQUITECTURA.md` §6 y lo usa F3-T6.

**D-035 · 2026-12-14 · Lino pidió no detenerse al cerrar la fase 3.**
Escribió "tú sigue trabajando hasta que se acaben los tokens". La fase 3 se cierra igual (verificación, etiqueta y lista de prueba), pero la fase 4 empieza sin esperar su revisión. Lo que anote en "Correcciones de Lino" se atiende antes que cualquier otra tarea.

**D-036 · 2026-12-14 · Riverpod y go_router para la interfaz.**
Revisados en pub.dev: `flutter_riverpod` 3.5.0 (2026-11-06, MIT, dash-overflow.net) y `go_router` 18.2 (2026-12-07, BSD-3, flutter.dev; ya usa `cupertino_ui`). Son los candidatos de `docs/ARQUITECTURA.md` §6. `intl` no hizo falta: los formatos de dinero, medidas y fechas son funciones propias con sus pruebas. Sin generación de código en Riverpod: los proveedores se escriben a mano para no sumar otro paso de construcción.

**D-037 · 2026-12-14 · Fotos de las pantallas sin teléfono.**
`flutter test tool/fotos/fotos_test.dart` deja en `build/fotos/` una imagen de cada pantalla, en claro y oscuro, con letra de verdad. El director las revisa en cada tarea de interfaz: en la primera corrida mostraron dos desalineaciones que las pruebas no veían. No compara nada y no forma parte de `verify`. Se corre sola, sin mezclarla con `test/` en el mismo comando.

**D-038 · 2026-12-14 · Lo común sale de lo que cada sección resolvió mejor.**
Cuatro agentes armaron pantallas a la vez y tres resolvieron por su cuenta el mismo hueco de los componentes comunes (el botón "Atrás" sin nombre para el lector de pantalla y de 44 px, el botón de borrar la búsqueda de 30 px). El director adoptó la mejor versión de cada uno como componente común y quitó las copias. En adelante, lo que falte en `lib/ui/componentes/` se pide en el reporte y lo agrega el director, para no tener varias versiones.

**D-039 · 2026-12-15 · Las medidas del trabajo van en pulgadas por defecto.**
Lino lo pidió al probar la app: "te faltan pulgadas, es lo principal". La unidad `pulgadas` se agregó a las de Ajustes y es la que se usa cuando no se ha elegido otra. Se escribe como en la cinta (`47 1/2`, `47-1/2`, `47.5`) con un teclado que trae la diagonal y el guion, se guarda al milímetro y se ve al dieciseisavo más cercano. Un dieciseisavo guardado al mm vuelve a verse igual, y los rangos del mensaje se redondean hacia adentro para que lo que dice se pueda escribir. El motor sigue en mm. Las longitudes de compra (tramos de 6 m), los m² y la frase que describe el trabajo siguen en métrico.

**D-040 · 2026-12-15 · Compartir y elegir archivos con `share_plus` y `file_picker`.**
Para el respaldo desde Ajustes (F4-T11): `share_plus` 13.3.1 (BSD-3) manda el .zip a Drive, WhatsApp o correo con la hoja del sistema; `file_picker` 13.6.3 (MIT) abre el selector del sistema para elegir el respaldo, sin pedir permisos. Las dos tienen mantenimiento activo, piden Android 5 (minSdk 21) y no requieren cambios en `android/`. Cada una vive detrás de su interfaz (`Compartidor`, `SelectorDeArchivos`, en `lib/app/capacidades/`) con un doble para pruebas; fuera de Android e iOS el botón se desactiva con aviso.

**D-041 · 2026-12-15 · Plano de armado con cada pieza marcada.**
Lino preguntó por "los dibujos de las piezas para armar el proyecto". El plano de §2 solo acota lo general (ancho, alto, hojas, zoclo), así que se agregó F5-T8: el mismo plano con una marca por pieza y la lista de marcas con cantidad, largo y corte, para el taller. Va después de F5-T2 porque usa el mismo plano.

**D-042 · 2026-12-16 · El PDF se arma con `pdf` y la letra Roboto incluida.**
`pdf` 3.13.1 (Apache-2.0, Dart puro, sin permisos ni cambios en `android/`) arma el documento en el teléfono, sin conexión, y dibuja el plano en vectores con la misma `disponerPlano` de la pantalla. No se usa `printing`: compartir ya lo hace `share_plus` (D-040). La letra es Roboto Regular y Bold (Apache-2.0), copiada del SDK de Flutter a `assets/fuentes/` con su licencia: trae acentos, ñ, × y °, y mide el texto igual en cualquier teléfono. Como `Document.save()` es asíncrono, `construirPdf` devuelve un `Future`, y los datos llegan ya escritos (fecha, dinero, condiciones) porque la capa visual no lee el reloj ni depende de la interfaz.

**D-043 · 2026-12-16 · Del modo cliente se sale manteniendo presionado "Salir".**
La especificación pide "un gesto deliberado" y no dice cuál. Hay un botón pequeño, "Salir", en una esquina: un toque solo avisa "Mantén presionado para salir" y mantenerlo presionado sale. El botón atrás del teléfono no saca, y la pantalla se pone completa, sin barras. Así el cliente puede tocar y deslizar entre opciones sin cerrar la pantalla ni ver los costos.

**D-044 · 2026-12-16 · Fotos con `image_picker`; el montaje arranca en negro.**
Para el montaje sobre la foto (F5-T7): `image_picker` 1.2.4 (Apache-2.0 y BSD-3) toma la foto con la cámara o la elige de la galería. Pide Android 7 (minSdk 24), igual que la app, y no necesita permisos ni cambios en el manifiesto; en Android 13 usa el selector de fotos del sistema. Vive detrás de `SelectorDeFotos` con su doble. Se pide la foto a 2048 px como máximo para gastar menos memoria, y la imagen compuesta se guarda en PNG de 1600 px como máximo. El acabado del dibujo empieza en negro, el color más común en herrería; también hay gris, blanco y café. Queda pendiente: si Android cierra la app mientras la cámara está abierta, esa foto se pierde y hay que tomarla otra vez.

**D-045 · 2026-12-16 · El logo del taller va dentro de los datos del negocio.**
El respaldo solo lleva las fotos que nombra la tabla `fotos`, y el logo no es de ningún proyecto. Por eso `negocio.logo` guarda el PNG en base64 dentro del mismo documento de `ajustes_app`, y viaja en el respaldo sin cambiarlo. Se reduce a 512 px por el lado más largo al elegirlo, así que pesa poco. `DatosNegocio.logoPng` lo devuelve en bytes, o `null` si no hay o está dañado.

**D-046 · 2026-12-16 · El visor 3D se sirve desde un servidor local dentro del teléfono.**
El visor usa `webview_flutter` 4.14.1 (BSD-3, Android 7 como la app) y three.js 0.187.0 (MIT), incluido en `assets/visor3d/vendor/three/` con su licencia. Lleva `three.module.js`, `three.core.js` y `OrbitControls.js`, sin minificar porque esa versión ya no trae la versión minificada. Son módulos de JavaScript que se importan entre sí, y el WebView de Android no deja cargar módulos desde `file://`. Por eso la app abre un servidor HTTP propio en `127.0.0.1`, en un puerto libre, que solo entrega los archivos de `assets/visor3d/` y solo responde al mismo teléfono. Funciona sin conexión. Android pide permitir HTTP sin cifrar solo para `127.0.0.1` y `localhost`, con `network_security_config`, y el permiso `INTERNET` en el manifiesto principal, que hace falta hasta para un servidor local. En la PC, la misma página se abre en el navegador con `dart run tool/visor3d/servir.dart`. Fuera de Android e iOS, la pestaña 3D avisa que solo funciona en el teléfono.

**D-047 · 2026-12-16 · Los cortes también se dibujan: tramos y esquinas.**
Lino pidió ver cómo se hacen los cortes complicados, sobre todo los de 45°, y eligió las dos ayudas. Cada tramo de compra se dibuja con sus piezas en el orden del plan de cortes, con su letra del armado, su largo, las puntas a 45° inclinadas, los cortes numerados en el orden en que se hacen y el sobrante sombreado. Cada tipo de esquina a inglete (por ejemplo, A con B) se dibuja de frente, con las dos piezas, la línea de 45° donde se juntan y el largo de cada una por la orilla larga. El dibujo sale del mismo plan de cortes del motor, así que no puede contradecir la lista. No dice hacia dónde va el ala del ángulo, porque el modelo no lo sabe; si Hugo lo necesita, se agrega cuando él diga cómo lo arma. Se agregó F6-T5 antes de F6-T3, porque lo pedido por Lino va primero.
