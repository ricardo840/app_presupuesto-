# Arquitectura

## 1. Vista general

```
                 ┌──────────────────────────── teléfono (sin conexión) ───────────────────────────┐
  voz / foto ──▶ │  IA: propone acciones ──▶ tarjeta de confirmación                              │
  formulario ──▶ │                                   │                                            │
                 │                                   ▼                                            │
                 │   catálogo, tarifas, receta ──▶ MOTOR (Dart puro) ──▶ resultado del presupuesto │
                 │        (base de datos)          plantilla → piezas → cantidades → precio        │
                 │                                   │                                            │
                 │            ┌──────────┬───────────┼────────────┬──────────────┐                │
                 │            ▼          ▼           ▼            ▼              ▼                │
                 │        desglose    plano 2D     3D (visor)    PDF        listas de compra      │
                 │                                                           y de cortes          │
                 └────────────────────────────────────────────────────────────────────────────────┘
        solo con red:  modelo de lenguaje (interpretar) · servidor de render (Blender) · editor de imagen
```

Todo lo que se muestra sale de un único resultado calculado por el motor. Ninguna capa vuelve a medir o a sumar por su cuenta.

## 2. Capas y carpetas

```
lib/
  main.dart
  app/            arranque, rutas, tema, proveedores globales
  motor/          Dart puro. No conoce nada de lo demás
    numeros.dart       EPS, techo, piso, redondear, centavos
    catalogo/          artículo, derivados, calibres, medidas en pulgadas
    plantillas/        interfaz y esquema, registro, reja_ventana, porton_abatible, libre
    medicion/          modelo de piezas, optimizador de cortes, medir, cantidades
    recetas/           léxico, sintaxis, evaluador, receta, evaluar, presentación, calibración
    presupuesto.dart   calcularPresupuesto: la única puerta de entrada
  datos/          Drift: tablas, repositorios, semillas, instantáneas, respaldo
  ia/             acciones, intérprete, clientes de proveedores, instrucciones
  voz/            transcriptor, locutor, sesión de voz
  visual/         plano 2D, escena 3D, PDF, montaje sobre foto, exportación
  ui/             componentes, pantallas por sección, formularios generados
assets/
  semillas/       catálogo, calibres, recetas y tarifas iniciales (EJEMPLO)
  visor3d/        página del visor y three.js
  fuentes/        fuente para el PDF
servidor_render/  servicio de Blender (fase 10)
test/             espejo de lib/, más fixtures/, soporte/ y arquitectura_test.dart
tool/             utilidades en Dart; oraculo/ en Python
docs/
```

Dependencias permitidas entre capas (una flecha es "puede importar"):

```
ui ──▶ app, visual, voz, ia, datos, motor
visual ──▶ motor
ia, voz ──▶ motor
datos ──▶ motor
motor ──▶ (nada)
```

`test/arquitectura_test.dart` recorre los `import` de `lib/` y falla si alguno rompe estas reglas.

## 3. La puerta de entrada del motor

```dart
ResultadoPresupuesto calcularPresupuesto(EntradaPresupuesto entrada, {RegistroPlantillas? plantillas}); // sin registro, el estándar
```

| `EntradaPresupuesto` | |
|---|---|
| `plantilla`, `parametros` | qué trabajo es y sus medidas |
| `datosTrabajo` | campos del trabajo (`con_instalacion`, `distancia_km`…) |
| `catalogo` | artículos y constantes vigentes, o los de una instantánea |
| `parametrosUsuario` | tarifas |
| `receta`, `ajustes` | forma de cobrar y ajustes de este presupuesto |

| `ResultadoPresupuesto` | |
|---|---|
| `problemas` | errores y advertencias; si hay errores, lo demás puede venir vacío |
| `modelo` | modelo de piezas |
| `medicion` | despiece, cortes, por artículo, cantidades |
| `evaluacion` | líneas, agregados, total, rastro |

Es una función pura y rápida: la interfaz la llama en cada cambio del formulario. Nunca lanza por un dato del usuario; los errores esperados regresan en `problemas` con su código.

Cada `Problema` dice dónde está: `parametro` si es una medida o un material de la plantilla (`ancho`, `piezas[2].largo`), o `lugar` y `posicion` si es de la forma de cobrar (`conceptos[2].formula`, `docs/MOTOR_RECETAS.md` §5). Las advertencias de la medición también salen ahí, con sus `datos`.

Hasta dónde llega cuando algo falla: si la plantilla no se puede generar, solo hay `problemas`; si falla la medición, hay además `modelo`; si falla la receta, hay `modelo` y `medicion`, para que el plano y la lista de corte se sigan viendo.

`EntradaPresupuesto` se escribe y se lee como el `entrada` de la instantánea (`docs/MODELO_DE_DATOS.md` §4), y `ResultadoPresupuesto` como su `resultado`; leerlo no recalcula nada. Una entrada mal formada da `entrada_invalida` al leerla y un resultado mal formado, `resultado_invalido` (o `evaluacion_invalida`), con la ruta en `detalle`.

## 4. Estado y navegación

- Estado con Riverpod. Un controlador por flujo (presupuesto en edición, catálogo, proyectos). Los controladores hablan con repositorios y con `calcularPresupuesto`.
- Navegación con go_router.
- El borrador en edición se guarda solo en cada cambio: cerrar la app a medias no pierde nada.
- `lib/app/`: `app.dart` (la `CupertinoApp` con tema e idioma), `arranque.dart` (abre la base, llama a `recuperar()`, carga las semillas y solo entonces muestra la app; si falla, una pantalla de error con "Reintentar"), `rutas.dart` y `proveedores.dart` (base, reloj, repositorios y servicios; las pruebas los sustituyen).
- `lib/ui/`: `textos.dart` (todo texto visible y el mensaje de cada código de error), `formato.dart` (dinero, medidas, fechas), `estilo.dart` (colores, tamaños y letra), `componentes/` y una carpeta por sección con sus pantallas y controladores.
- Rutas: las cinco pestañas son ramas de un `StatefulShellRoute` (`/inicio`, `/proyectos`, `/catalogo`, `/cobro`, `/ajustes`) y cada una conserva su estado. Lo que ocupa toda la pantalla (formulario, resultado, modo cliente) va en el navegador raíz, encima de la barra.
- Los reintentos automáticos de Riverpod están apagados: un error se muestra con su acción, no se repite a escondidas.

### 4.1 El presupuesto en edición

- Un controlador (`lib/ui/presupuesto/controlador_edicion.dart`) tiene los datos de la opción y su resultado. Cada cambio recalcula en el momento, en memoria, con un **contexto de cálculo** ya leído de la base (catálogo, tarifas, campos, recetas vigentes); si algo de eso cambia en otra pantalla, el contexto se renueva y se recalcula.
- Un campo con texto que no se entiende ("abc", `1..2`) se queda como lo escribió el usuario, con su error al lado, y mientras tanto no hay total: nunca se calcula con un valor que no está en pantalla.
- El trabajo se crea en la base con el primer cambio, como borrador, y desde ahí se guarda solo: se junta lo escrito en 400 ms y se escribe en orden; también al salir de la pantalla y al mandar la app al fondo. Entrar y salir sin tocar nada no deja un borrador vacío.
- El título se pone solo ("Reja de ventana 1.20 × 1.00 m") hasta que el usuario escribe el suyo.
- Los materiales con que empieza un trabajo nuevo son los últimos que se usaron en ese tipo de trabajo (`ajustes_app`, `ultimos_materiales`); la primera vez, los de las semillas. Si uno ya no está activo, el campo queda vacío y lo pide.
- Las medidas se capturan al milímetro (`1.2345 m` se guarda como 1235 mm), para que lo escrito, lo guardado y lo que se ve al volver a abrir coincidan.
- Unidades en el formulario: se capturan en la unidad elegida en Ajustes, pulgadas por defecto (D-039). En pulgadas todo va en pulgadas, con fracción (`47 1/2`, `47-1/2`) o decimales, y se ve al dieciseisavo. Con una unidad métrica, las medidas que no pasan de 1 m (separación, holguras, anclas) van en centímetros. El título automático del presupuesto usa la misma unidad.

## 5. Capacidades del teléfono

Cada capacidad va detrás de una interfaz propia, con una implementación real y un doble para pruebas:

| Interfaz | Para qué |
|---|---|
| `Transcriptor` | voz a texto |
| `Locutor` | texto a voz |
| `SelectorDeFotos` | cámara y galería |
| `Compartidor` | enviar PDF, imagen o respaldo a otra app |
| `SelectorDeArchivos` | elegir un respaldo para recuperarlo |
| `AlmacenSeguro` | claves de servicios |
| `ArchivosDeApp` | carpeta de fotos y respaldos |

Si la plataforma no ofrece una capacidad (por ejemplo, al correr en Windows para probar), la función se desactiva con un aviso.

## 6. Dependencias candidatas

Revisa cada una en pub.dev antes de agregarla y anota la versión en `docs/DECISIONES.md`. Si alguna está abandonada o no soporta la plataforma, elige otra y explica por qué.

| Necesidad | Candidato |
|---|---|
| Widgets | `cupertino_ui` (y `material_ui` si hace falta) |
| Estado | `flutter_riverpod` |
| Rutas | `go_router` |
| Base de datos | `drift`, con su paquete de SQLite para Flutter, `drift_dev` y `build_runner` |
| Rutas de archivos | `path_provider`, `path` |
| Formato de dinero y fechas | `intl` |
| PDF | `pdf`, `printing` |
| Compartir | `share_plus` |
| Fotos | `image_picker` |
| Visor 3D | `webview_flutter` con three.js incluido en `assets/` |
| Claves | `flutter_secure_storage` |
| Voz a texto y texto a voz | `speech_to_text`, `flutter_tts` |
| Red | `http` |
| Respaldo en zip | `archive` |
| Elegir archivo de respaldo | `file_picker` |

El motor solo puede usar `collection` y `meta`.

## 7. Plataformas

- **Objetivo**: Android. Es lo que se puede compilar desde Windows.
- **Desarrollo**: si `flutter doctor` reporta listo el escritorio de Windows, agrégalo como plataforma para probar rápido la interfaz. Lo que no exista ahí se desactiva (§5).
- **iOS**: el código no debe impedirlo, pero no se compila ni se prueba: hace falta una Mac.

## 8. Servicios externos

Ninguno es necesario para cotizar.

| Servicio | Uso | Quién lo llama |
|---|---|---|
| Modelo de lenguaje con herramientas y visión | interpretar voz, texto y fotos; redactar recetas | el teléfono, directo, con la clave del usuario |
| Servidor de render | imagen fotorrealista con Blender | el teléfono, a un servidor propio |
| Editor de imagen | armonizar el montaje sobre la foto | el teléfono, directo |
| Voz en la nube (opcional) | transcripción con vocabulario del oficio; conversación en tiempo real | el teléfono, directo |

No hay servidor propio salvo el de render. Como la app es personal, las claves viven en el almacenamiento seguro del teléfono.

## 9. Errores y registro

- Motor: `ErrorMotor(codigo, detalle, posicion, lugar)` y listas de problemas. Nada de textos para el usuario dentro del motor.
- Interfaz: traduce cada código a un mensaje claro en `lib/ui/textos.dart`.
- Registro con niveles, sin datos de clientes ni claves. En depuración va a consola; en producción, a un archivo rotativo pequeño que se puede adjuntar al respaldo.

## 10. Identidad del proyecto

- Paquete de Dart: `linforge`.
- Nombre visible: **LinForge**. Identificador de la app: `mx.lino.linforge` (P-01 de `docs/PENDIENTES_LINO.md`). El identificador se decide antes de instalar en el teléfono; cambiarlo después obliga a reinstalar y restaurar el respaldo.
