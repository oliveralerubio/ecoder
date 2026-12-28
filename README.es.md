# Ecoder

[English](README.md)

El eco de tus reuniones: las graba, transcribe y resume en segundo plano. Sin ventana, solo Linux, escrito en [Blood](https://github.com/anomalyco/blood).

Detecta la llamada, graba solo, y al terminar deja en Obsidian, o en una carpeta si no lo usas, la transcripción con el nombre de cada persona y el resumen. Se inspira en [Meetily](https://github.com/Zackriya-Solutions/meetily), pero no copia su código.

Por defecto el audio y las voces no salen de tu equipo. El resumen está apagado hasta que eliges un proveedor de IA, que puede ser local. Antes de grabar a otras personas, avísales: en muchos sitios la ley exige su permiso.

## Usarlo

```sh
git clone https://github.com/oliveralerubio/ecoder && cd ecoder
./instalar.sh          # compila, instala y arranca el servicio; repetirlo actualiza
ecoder panel             # la ventana
ecoder ayuda             # todos los comandos
```

Funciona en cualquier Omarchy con un procesador Intel o AMD con AVX2 (desde 2013-2015); en ARM no. El instalador pone lo que falte y, la primera vez, pregunta si añade **F10** para grabar, **SUPER+ALT+M** para la ventana y un indicador en la barra (Omarchy 4). Nunca cambia un atajo que ya uses. Para añadirlos después: `./instalar.sh omarchy`.

Con una GPU con Vulkan va más rápido, pero la CPU basta. La primera reunión descarga los modelos, unos GB. En otro Linux con PipeWire necesita además `curl`, `ffmpeg`, `libnotify`, `clang`, `bubblewrap`, `jq` y `libarchive`.

## Resumen y proyectos

Para tener resúmenes basta elegir una IA en `~/.config/ecoder/config.toml`. Las notas van a la bóveda que tengas abierta en Obsidian. Si no usas Obsidian, van a `Documentos/Ecoder` como archivos de texto; si lo instalas después, Ecoder te pregunta si las pasa:

```toml
[resumen]
motor = "claude"

[proveedor.claude]
tipo = "claude"
clave = "env:ANTHROPIC_API_KEY"   # o "cmd:orden que la imprime"
```

El servicio debe ver esa variable; con `cmd:` no hace falta.

Si quieres separar las reuniones por trabajo, cliente o tema, crea un archivo por proyecto en `~/.config/ecoder/proyectos/`. Solo el nombre es obligatorio:

```toml
# ~/.config/ecoder/proyectos/tienda.toml
nombre = "Tienda"
reglas = "Todo lo de pedidos y proveedores es de aquí."
```

Ecoder decide de qué proyecto es cada reunión, deja la nota en `Tienda/Reuniones` y pregunta si duda. El [spec 05](specs/05-resumen.md) explica las demás opciones.

## Medido

En un Core Ultra 5 225F con RTX 5070, el 2026-12-25:

| | ecoder | Meetily 0.4.1 |
|---|---|---|
| Esperando | 0,002 % de un núcleo, 4 MB | 0,07 %, 359 MB |
| Grabando | 0,14 %, 4 MB | 167 %, 1.757 MB |

Las dos se midieron grabando en un servidor de sonido aislado, en momentos distintos. Meetily transcribe en vivo y ecoder al terminar: 52 minutos de reunión tardan 33 segundos, con 3 GB de GPU que se liberan al acabar.

## Probar

```sh
./construir prueba                    # lógica
panel/construir test panel            # ventana, sin abrirla (con blood en el PATH)
pruebas/e2e.sh                        # llamada falsa completa: graba, transcribe, reconoce, avisa y se recupera de un corte
```

## Specs

| Spec | Qué define |
|---|---|
| [00 Producto](specs/00-producto.md) | Qué hace, qué no hace y cuánto puede consumir |
| [01 Arquitectura](specs/01-arquitectura.md) | Los dos programas, archivos, dependencias y riesgos |
| [02 Grabación](specs/02-grabacion.md) | Detectar llamadas, grabar, avisar y recuperarse de fallos |
| [03 Transcripción](specs/03-transcripcion.md) | Cohere, Whisper y demás modelos; descargas y APIs de pago |
| [04 Personas](specs/04-personas.md) | Separar voces y ponerles nombre |
| [05 Resumen](specs/05-resumen.md) | Resumen con IA y nota en Obsidian |
| [06 Plan](specs/06-plan.md) | Entregas en orden y cómo se comprueba cada una |

## Licencia

[MIT](LICENSE). Las bibliotecas y los modelos que se descargan al instalar o al usarlo tienen sus propias licencias.
