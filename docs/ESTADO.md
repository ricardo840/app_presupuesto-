# Estado del proyecto

La foto de hoy, en una página y en palabras sencillas. Se **reescribe** al terminar cada tarea; no se acumula. El historial completo está en `docs/PROGRESO.md` y el detalle de cada tarea en `docs/PLAN.md`.

**Actualizado:** 2026-12-12
**Última tarea terminada:** F1-T10 · Descripción del trabajo (y cierre de la fase 1)
**Tarea siguiente:** F2-T1 · Léxico y sintaxis

## Avance

**Fases completas: 2 de 13 · Tareas hechas: 14 de 82**

| Fase | Qué deja listo | Tareas | Estado |
|---|---|---|---|
| 0 | El proyecto creado y con sus pruebas | 4 de 4 | Terminada |
| 1 | El cerebro que mide: piezas, cortes y kilos | 10 de 10 | Terminada |
| 2 | El cerebro que cobra: formas de cobrar y precio | 0 de 8 | **Sigue** |
| 3 | Guardar todo en el teléfono y respaldarlo | 0 de 6 | Pendiente |
| 4 | Pantallas: ya se puede cotizar con la app | 0 de 11 | Pendiente |
| 5 | Plano, PDF, WhatsApp y montaje sobre la foto | 0 de 7 | Pendiente |
| 6 | Ver el trabajo en 3D | 0 de 4 | Pendiente |
| 7 | Cotizar hablando y desde una foto | 0 de 8 | Pendiente |
| 8 | Comparar opciones y aprender cómo cobra Hugo | 0 de 6 | Pendiente |
| 9 | Más trabajos: puertas, barandales, escaleras… | 0 de 7 | Pendiente |
| 10 | Imagen fotorrealista | 0 de 3 | Pendiente |
| 11 | Opcionales | 0 de 3 | Pendiente (por defecto no se hacen) |
| 12 | Pulido, instalador y manual | 0 de 5 | Pendiente |

## Qué se puede hacer hoy

- **En el teléfono:** la app se instala y abre, pero solo muestra el nombre. Todavía no cotiza.
- **Por dentro:** ya mide rejas de ventana, portones abatibles y trabajos libres. De las medidas saca la lista de piezas, cuántos tramos comprar, cómo cortarlos, el peso y una frase que describe el trabajo.
- **Todavía no:** calcular el precio al cliente (fase 2), guardar (fase 3) ni capturar datos en pantalla (fase 4).

## Qué sigue

1. **F2-T1** · Que la app sepa leer una fórmula escrita y avise en qué punto está mal.
2. **F2-T2** · Que calcule el resultado de esas fórmulas.
3. **F2-T3** · Que junte varias fórmulas en una "forma de cobrar" y revise que esté completa.

## Qué hace falta de Lino y de Hugo

Nada detiene el trabajo: todo tiene un valor por defecto. Se responde en `docs/PENDIENTES_LINO.md`.

| Qué | Conviene tenerlo | Si no hay respuesta |
|---|---|---|
| H-01 · De 3 a 5 cotizaciones reales de Hugo | al cerrar la fase 2 | se usan formas de cobrar de ejemplo |
| H-02 a H-04 · Sus materiales y precios, qué más considera al cotizar y cómo presenta el precio | antes de la fase 4 | se usan datos de ejemplo |
| Validar con Hugo los supuestos del oficio (bisagras, anclas, separación de barrotes, corte) | cuanto antes | se quedan los valores anotados |
| P-04 · Qué significa la sección "Opciones" | antes de la fase 4 | modelos guardados y presupuestos con alternativas |
| P-05 · Datos del taller para el PDF | antes de la fase 5 | campos vacíos, 50 % de anticipo, 15 días de vigencia, sin IVA |
| P-06 · Servicio de IA | antes de la fase 7 | Claude, con clave propia |
| P-07 · Voz | antes de la fase 7 | la del teléfono, sin costo |
| P-08 · Dónde se hacen las imágenes realistas | antes de la fase 10 | en la PC de Lino |
| P-09 · Servicio de IA para mejorar el montaje sobre la foto | antes de F10-T3 | ninguno; el montaje funciona sin IA |
| P-11 · Fases opcionales | al cerrar la fase 10 | no se hacen |

## Avisos

- **Bloqueos:** ninguno.
- **Correcciones de Lino por atender:** ninguna.
- **Falta probar en el teléfono:** abrir la app en modo avión.
- **Falta revisar sin teléfono:** que las frases de los 5 trabajos de ejemplo suenen como las diría Hugo (están en la entrada de F1-T10 de `docs/PROGRESO.md`).
- **Casos de referencia cambiados que esperen revisión:** ninguno.

## Última verificación

2026-12-12, sobre el commit `3aa0f07`: formato y análisis sin avisos, 331 pruebas en verde y los 9 casos de referencia coinciden.

---

### Cómo se actualiza (para el agente)

- Al terminar **cada tarea**, junto con la casilla de `docs/PLAN.md` y la entrada de `docs/PROGRESO.md`, y en el mismo commit. También al cerrar una fase y cuando Lino responda un pendiente.
- Se reemplaza lo que cambió; no se agregan entradas ni fechas viejas. Debe seguir cabiendo en una página.
- Los números salen de contar las casillas de `docs/PLAN.md`. Si los dos no coinciden, manda el plan.
- Sin tecnicismos, sin porcentajes inventados y sin fechas estimadas.
- "Última verificación" solo lleva resultados que se vieron pasar. Como el commit de la tarea todavía no existe al escribirla, se anota su identificador (`F2-T1`).
