# 05 · Resumen y Obsidian

## Punto de partida

Sustituye a un script de Python con el mismo formato de notas. Con `copia` en `[resumen]`, `ecoder` deja además cada transcripción en el formato de Meetily, para lo que ya lea esas carpetas.

## Qué se porta

Se conserva el comportamiento actual, con sus instrucciones y su esquema:

- Clasificar por proyecto, según calendario y contexto. Con confianza menor de 0,75, preguntar con un aviso.
- Resumen, decisiones, ideas clave, tareas propias, compromisos de otros y contexto nuevo.
- Partir en dos una grabación que mezcla dos reuniones, sin que una nota nombre a la otra.
- Al rehacer una nota, conservar las tareas marcadas o editadas.
- No resumir grabaciones de menos de 2 minutos.

## Proyectos

Un proyecto es lo que separa unas reuniones de otras: un trabajo, un cliente, un estudio. Sus reglas viven en `~/.config/ecoder/proyectos/`, **fuera del repo**, y todas son opcionales.

- **Sin proyectos:** las notas van a `<carpeta>/Reuniones`, con sus tareas, y no se pregunta nada.
- **Con proyectos:** cada nota va a `<carpeta>/<nombre>/Reuniones`; lo que no es de ninguno, a `Otras reuniones`, sin seguimiento de tareas.

| `general.toml` | Por defecto |
|---|---|
| `nombre` | `yo` de `config.toml` |
| `carpeta` | La bóveda abierta en Obsidian, o la única que haya. Si no está claro cuál, `diagnostico` y el resumen lo dicen |
| `sin_clasificar`, `otras` | `Reuniones sin clasificar`, `Otras reuniones` |
| `confianza_minima` | 0.75 |
| `reglas` | Instrucciones para todas las reuniones |
| `ics` | Archivo con una dirección de calendario por línea |
| `al_terminar` | Órdenes que se lanzan con la nota escrita |

| `<id>.toml`, uno por proyecto | Para qué |
|---|---|
| `nombre` | Obligatorio. También es su carpeta. El id es la etiqueta de sus tareas |
| `reglas` | Cómo reconocerlo y qué anotar |
| `contexto`, `contexto_max` | Archivos con lo que ya se sabe. Sin ellos se amplía `<nombre> - Contexto.md` |
| `[calendario]`, `ocupado` | Calendario propio, o uno que solo dice cuándo está ocupado |
| `[banco]` | Archivo donde dejar los datos nuevos |
| `al_terminar` | Órdenes propias |

Las notas de `<carpeta>/<nombre>/Proyectos/` con la propiedad `etiqueta` son subproyectos: sus tareas llevan esa etiqueta.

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

1. En 10 reuniones ya resumidas, la versión nueva elige el mismo proyecto y no pierde ninguna tarea ni decisión.
2. Rehacer una nota conserva las tareas editadas.
3. Una reunión con dos proyectos mezclados sale en dos notas que no se nombran entre sí.
4. Funciona con un modelo local de Ollama y sin internet.
