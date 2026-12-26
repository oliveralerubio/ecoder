# 05 · Resumen y Obsidian

## Punto de partida

Hoy lo hace `reunion-recap`, un script de Python que ya clasifica la reunión, saca decisiones y tareas y escribe la nota. Funciona, así que se conserva hasta que la versión en Blood dé el mismo resultado.

**Puente (entregas 2 a 4):** `oido` deja además una copia con el formato que ese script ya lee, con el nombre de la persona delante de cada frase. También la recibe la copia al servidor que existe hoy.

**Final (entrega 5):** `oido-motor` hace el resumen en Blood y se retira el script.

## Qué se porta

Se conserva el comportamiento actual, con sus instrucciones y su esquema:

- Clasificar por calendario y contexto. Con confianza menor de 0,75, preguntar con un aviso.
- Resumen, decisiones, ideas clave, tareas propias, compromisos de otros y contexto nuevo.
- Partir en dos una grabación que mezcla dos reuniones, sin que una nota nombre a la otra.
- Al rehacer una nota, conservar las tareas marcadas o editadas.
- No resumir grabaciones de menos de 2 minutos.

Las reglas de cada trabajo (nombres, carpetas, calendarios) viven en `~/.config/oido/trabajos/`, **fuera del repo**.

## Qué mejora

- Las tareas se asignan sabiendo quién habló, en vez de deducirlo del texto.
- `vocabulario` va en las instrucciones para corregir nombres mal oídos.

## Proveedores

| Tipo | Para |
|---|---|
| `claude` | API de Claude |
| `openai` | OpenAI, OpenRouter, Ollama y cualquier servicio compatible |

Usa las mismas reglas de claves y reintentos que el spec 03. Se pide JSON con esquema; si la respuesta no lo cumple, se repite una vez y luego se marca `fallida`. La transcripción se trata como datos: lo que alguien diga en una reunión nunca es una instrucción para el modelo.

## Se acepta cuando

1. En 10 reuniones ya resumidas, la versión nueva elige el mismo trabajo y no pierde ninguna tarea ni decisión.
2. Rehacer una nota conserva las tareas editadas.
3. Una reunión con dos trabajos mezclados sale en dos notas que no se nombran entre sí.
4. Funciona con un modelo local de Ollama y sin internet.
