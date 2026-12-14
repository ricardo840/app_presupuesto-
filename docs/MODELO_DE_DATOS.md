# Modelo de datos

SQLite en el teléfono, con Drift. Un solo usuario, sin sincronización. Las reglas de la capa están en `.claude/rules/datos.md`.

## 1. Convenciones

- Dinero en centavos enteros (`*_centavos`). Longitudes en mm.
- Fechas en UTC, como texto ISO 8601 con milisegundos (`2026-11-13T18:00:00.000Z`): ordenar el texto es ordenar las fechas, y al leerlas siguen en UTC.
- Documentos: `parametros_json`, `datos_trabajo_json`, `ajustes_json`, `documento_json` y `fotos.datos_json` se guardan como `{"version": 1, "datos": {…}}`. El sobre evita chocar con la `version` propia de una receta. `instantanea_json` ya trae su `version` (§4). Se leen con tolerancia: lo que falta toma su valor por defecto. Texto que no es un documento da `documento_invalido`.
- Valores sueltos, sin sobre: `geometria_json`, `opciones_json`, `valor_json` y `defecto_json` (`ajustes_app.valor_json` incluido).
- Las relaciones se vigilan (`PRAGMA foreign_keys`). Borrar un proyecto borra sus opciones, fotos y horas; borrar un artículo, su historial de precios; borrar un cliente deja el proyecto sin cliente; borrar la opción elegida deja el proyecto sin elección.
- `es_ejemplo` marca lo que vino de las semillas y nadie ha confirmado como real.
- Las claves (`clave`) son texto estable, en minúsculas; los `id` son enteros internos.

## 2. Tablas

**`articulos`**: catálogo.

| Columna | Tipo | Nota |
|---|---|---|
| `id` | entero, llave | |
| `clave` | texto, única | `ptr-2x2-c14` |
| `nombre` | texto | como se pide en la tienda |
| `tipo` | texto | `perfil`, `lamina`, `herraje`, `consumible` |
| `familia` | texto, opcional | ver `docs/MOTOR_MEDICION.md` §2.1 |
| `geometria_json` | texto | `{a, b, d, e, cara, fondo}` según la familia |
| `unidad_compra` | texto | `tramo`, `kg`, `m`, `hoja`, `m2`, `pieza`, `litro` |
| `largo_tramo_mm` | real, opcional | perfiles |
| `hoja_ancho_mm`, `hoja_largo_mm` | real, opcional | láminas |
| `peso_kg_m_manual` | real, opcional | peso de tabla del proveedor |
| `precio_centavos` | entero | por unidad de compra |
| `precio_actualizado_en` | fecha | |
| `proveedor`, `notas` | texto, opcional | |
| `es_ejemplo`, `activo` | booleano | un artículo usado no se borra: se desactiva |

**`historial_precios`**: `id`, `articulo_id`, `precio_centavos`, `fecha`. Una fila por cada cambio de precio.

**`parametros`**: tarifas del usuario. `id`, `clave` (única), `nombre`, `tipo` (`numero`, `booleano`), `valor_json`, `unidad`, `descripcion`, `es_ejemplo`.

**`campos_trabajo`**: datos que el usuario quiere capturar en cada trabajo. `id`, `clave` (única), `nombre`, `tipo` (`numero`, `booleano`, `opcion`), `opciones_json`, `defecto_json`, `orden`.

**`recetas`**: formas de cobrar, con versiones. `id`, `clave`, `version`, `nombre`, `documento_json`, `es_ejemplo`, `archivada`, `creada_en`. Única por (`clave`, `version`). Editar crea una fila con la versión siguiente.

**`receta_por_plantilla`**: `plantilla` (llave), `receta_clave`. La forma de cobrar por defecto de cada tipo de trabajo.

**`clientes`**: `id`, `nombre`, `telefono`, `direccion`, `notas`.

**`proyectos`**

| Columna | Tipo | Nota |
|---|---|---|
| `id` | entero, llave | |
| `folio` | texto, único | `2026-0001`, consecutivo por año |
| `titulo` | texto | |
| `tipo_registro` | texto | `trabajo` (real) o `modelo` (simulación o ejemplo reutilizable) |
| `cliente_id` | entero, opcional | |
| `estado` | texto, opcional | ver §3; un `trabajo` siempre tiene estado y un `modelo` nunca |
| `direccion_obra`, `notas` | texto, opcional | |
| `opcion_elegida_id` | entero, opcional | |
| `creado_en`, `actualizado_en` | fecha | |
| `enviado_en`, `aprobado_en`, `terminado_en` | fecha, opcional | |

**`opciones`**: cada alternativa de un proyecto. Un proyecto tiene al menos una.

| Columna | Tipo | Nota |
|---|---|---|
| `id`, `proyecto_id`, `nombre`, `orden` | | "Económica", "Reforzada" |
| `plantilla` | texto | |
| `parametros_json`, `datos_trabajo_json`, `ajustes_json` | texto | entradas del motor |
| `receta_clave`, `receta_version` | | |
| `presentacion` | texto | `total`, `categorias` (por defecto), `conceptos` |
| `acabado` | texto | acabado elegido para el 3D; `negro_mate` por defecto (`docs/VISUAL.md` §3) |
| `congelada` | booleano | |
| `instantanea_json` | texto, opcional | se llena al congelar (§4) |
| `total_centavos` | entero, opcional | copia del total para las listas; vacío si la opción tiene errores. Puede ser negativo en un borrador con un descuento excesivo |
| `actualizado_en` | fecha | |

**`fotos`**: `id`, `proyecto_id`, `opcion_id` (opcional), `tipo` (`lugar`, `referencia`, `terminado`, `montaje`, `render`), `ruta` (relativa a la carpeta de la app), `datos_json` (por ejemplo, las cuatro esquinas del montaje), `creada_en`.

**`registros_horas`**: `id`, `proyecto_id`, `fecha`, `horas`, `personas`, `nota`.

**`casos_calibracion`**: trabajos pasados que sirven de prueba para las recetas. `id`, `nombre`, `plantilla`, `parametros_json`, `datos_trabajo_json`, `precio_cobrado_centavos`, `fecha`, `notas`.

**`ajustes_app`**: `clave` (llave), `valor_json`. Datos del negocio, condiciones por defecto, constantes del motor, unidades, tema, modelos de IA elegidos. Las claves de servicios no van aquí: van en el almacenamiento seguro.

### 2.1 Reglas al guardar

Configuración:

- Crear un artículo escribe su primera fila de historial; después, una por cada cambio de precio (el mismo precio no agrega ninguna, pero sí renueva `precio_actualizado_en`: el usuario lo confirmó).
- Editar cualquier cosa sembrada le quita `es_ejemplo`.
- La `clave` de un artículo, tarifa, campo o receta no cambia después de creada: `clave_inmutable`.
- Borrar un artículo que aparece en una opción, en un caso de calibración o en una fórmula (`art_kg("clave")`) solo lo desactiva. El catálogo que recibe el motor incluye los desactivados, para que los borradores que los usan sigan calculando; las listas para elegir material, no.
- Los nombres de tarifas, campos y conceptos siguen `docs/MOTOR_RECETAS.md` §4: se revisan contra las demás tarifas, los campos y los conceptos de la versión vigente de cada receta no archivada.
- Una tarifa o un campo que usa la versión vigente de alguna receta no archivada no se borra: `en_uso`, con las claves de las recetas en el detalle.
- Guardar una receta la valida con las tarifas y campos vigentes. Si es igual a la última versión no crea otra.
- No se archiva una receta asignada a una plantilla: `en_uso`.
- Un campo sin defecto vale 0, falso o su primera opción, según su tipo.

Trabajos:

- El folio usa el año local de la fecha de creación y un contador por año en `ajustes_app` (`folios`): no se reutiliza aunque se borre el proyecto. Los modelos también llevan folio.
- Un proyecto se crea junto con su primera opción, y la última no se puede borrar: `proyecto_sin_opciones`.
- Una opción congelada no se edita ni se borra: `opcion_congelada`.
- La opción elegida debe ser del mismo proyecto: `opcion_ajena`. Se elige en borrador (como preferencia) o en enviado; para aprobar hace falta una: `falta_elegir_opcion`.
- En un trabajo `terminado` o `rechazado` no se agregan, editan, borran ni reordenan opciones, y desde `aprobado` la elegida no se cambia ni se borra: `proyecto_cerrado`. Título, cliente, dirección, notas y fotos se pueden editar siempre.
- Las horas se registran en `en_proceso` y `terminado`; en otro estado, `horas_no_permitidas`.
- Borrar un proyecto o una foto devuelve las rutas de los archivos que ya nadie usa; quien llama los borra del disco.
- Cualquier cambio en una opción, foto u hora renueva `actualizado_en` del proyecto.
- Lo que no existe da `no_encontrado`.

## 3. Estados de un trabajo

```
borrador ──▶ enviado ──▶ aprobado ──▶ en_proceso ──▶ terminado
                │            │
                └────────────┴──▶ rechazado
```

| Paso | Qué exige | Qué provoca |
|---|---|---|
| borrador → enviado | al menos una opción sin errores | se congelan todas las opciones |
| enviado → aprobado | una opción elegida | `aprobado_en` |
| enviado o aprobado → rechazado | confirmación | |
| aprobado → en_proceso | | se habilita el registro de horas |
| en_proceso → terminado | | `terminado_en`; se compara lo estimado con lo real |

`terminado` y `rechazado` son finales. Cualquier otro paso es inválido y la función de transición lo rechaza con `transicion_invalida`.

Para cambiar algo de un trabajo ya enviado no se descongela nada: **"Duplicar para modificar"** crea una opción nueva, editable, dentro del mismo proyecto. Al volver a enviar se congela también.

Un `modelo` siempre es editable. "Usar como base" crea un `trabajo` nuevo en borrador con una copia de sus opciones.

## 4. Instantánea

Mientras una opción no está congelada, se recalcula con el catálogo, las tarifas y la receta vigentes. Al congelarse guarda todo lo necesario para reproducirla sin depender de nada más:

```json
{
  "version": 1,
  "congelada_en": "2026-11-13T18:00:00Z",
  "entrada": {
    "plantilla": "porton_abatible",
    "parametros": {},
    "datos_trabajo": {},
    "ajustes": {},
    "receta": {},
    "parametros_usuario": {},
    "catalogo": { "constantes": {}, "articulos": [] }
  },
  "resultado": { "problemas": [], "modelo": {}, "medicion": {}, "evaluacion": {} },
  "presentacion": { "modo": "categorias", "items": [], "impuesto_centavos": 0, "total_centavos": 0 }
}
```

- `receta` es el documento completo, no una referencia. `catalogo.articulos` trae solo los artículos que el trabajo usa, con el precio de ese momento.
- `catalogo.articulos` incluye también los que nombra la receta entre comillas (`art_precio("…")`), los que nombra un dato del trabajo y los de parámetros que esta vez no se usaron, para que la entrada se pueda volver a calcular igual.
- Un borrador usa la última versión de su receta, aunque se haya creado con otra. Al congelar, `receta_version` queda con la versión usada. Los datos del trabajo son los de la opción sobre los defectos de los campos vigentes; un campo que ya no existe se ignora.
- Si la receta ya no existe, el resultado trae el problema `receta_desconocida`.
- Una opción con errores también se congela, sin evaluación ni renglones, pero no se puede elegir: `opcion_con_errores`. Si ninguna se puede calcular, el trabajo no se envía: `sin_opciones_validas`.
- "Enviar" otra vez un trabajo ya enviado congela solo las opciones nuevas y renueva `enviado_en`; las ya congeladas no se tocan. Al aprobar, si la elegida sigue editable, se congela en ese momento.
- Una opción congelada se muestra, se imprime y se comparte desde `resultado`; nunca se recalcula.
- Pruebas obligatorias: (a) después de congelar, cambiar precios, tarifas y receta no altera lo que se muestra; (b) `calcularPresupuesto(instantanea.entrada)` reproduce `instantanea.resultado` exactamente.

## 5. Documentos JSON

| Documento | Dónde se define |
|---|---|
| Receta | `docs/MOTOR_RECETAS.md` §3 |
| Ajustes del presupuesto | `docs/MOTOR_RECETAS.md` §5 |
| Modelo de piezas | `docs/MOTOR_MEDICION.md` §3 |
| Parámetros de una plantilla | esquema de cada plantilla, `docs/MOTOR_MEDICION.md` §4 |
| Escena 3D | `docs/VISUAL.md` §3 |

## 6. Respaldo

Un archivo `.zip` que el usuario guarda donde quiera:

```
respaldo.json     { "version", "creado_en", "version_app", "tablas": { "<tabla>": [filas] } }
fotos/            los archivos de la tabla fotos
```

- Exportar incluye todas las tablas y todas las fotos. Las claves de servicios no se exportan: viven en el almacenamiento seguro y, por si alguna llegara a `ajustes_app`, las filas cuya clave parezca un secreto (`api_key`, `token`, `secreto`) se omiten.
- El JSON lleva además `secuencias` (los contadores de `id`) y `fotos_faltantes` (fotos que la tabla menciona y ya no estaban en el teléfono).
- `version` es la del esquema de la base (`schemaVersion`). Las filas van con los nombres y valores tal como están en SQLite.
- Importar reemplaza todo, después de pedir confirmación y de hacer un respaldo automático de lo que había. Es todo o nada: si algo falla, la base y las fotos quedan como estaban.
- También si el teléfono mata la app a la mitad. La importación deja las fotos viejas en `<fotos>.anteriores` y, dentro de la misma transacción que reemplaza las tablas, escribe `importacion_en_curso` en `ajustes_app`. Al abrir la app, `recuperar()` mira las dos señales: con la marca, la importación sí se confirmó y solo falta limpiar; sin la marca y con `.anteriores`, no se confirmó y las fotos viejas vuelven a su lugar.
- Antes de tocar nada se revisa el archivo: si no es un respaldo, le falta una tabla o una foto, o trae una ruta que se sale de la carpeta de fotos, `respaldo_invalido`.
- Un respaldo de una versión anterior se migra al leerlo. Uno de una versión más nueva se rechaza: `respaldo_mas_nuevo`.
- Prueba obligatoria: exportar, borrar la base, importar y comprobar que cada tabla y cada foto quedaron iguales.

## 7. Semillas

Al primer arranque se cargan desde `assets/semillas/`, todo marcado como EJEMPLO:

- catálogo con los perfiles, láminas y herrajes más comunes, con precios de ejemplo;
- tabla de calibres;
- las cuatro recetas de ejemplo y su asignación por plantilla;
- tarifas y campos del trabajo iniciales (los de `test/fixtures/entradas/parametros.json`);
- los materiales con que empieza cada tipo de trabajo (`iniciales.json`, que se guarda en el ajuste `ultimos_materiales`).

Se cargan una sola vez, todas o ninguna, y queda la marca `semillas` en `ajustes_app` con su versión y fecha. Si el usuario borra los ejemplos, no vuelven. Una base que ya trae datos (un respaldo) no las recibe.

Las semillas de la app pueden cambiar con el tiempo. Los archivos de `test/fixtures/` no: son de las pruebas.
