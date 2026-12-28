# 01 · Arquitectura

## Blood puro

No hay C en el repo. Lo que no existe en Blood se usa como biblioteca ya compilada, con su API declarada en Blood (`extern service`), o como programa del sistema.

| Programa | Vida | Contiene |
|---|---|---|
| `ecoder` | Siempre encendido (`ecoder escuchar`) y comandos | Audio, detección, grabación, avisos |
| `ecoder-motor` | Arranca por reunión y termina | Transcripción, voces, APIs, resumen |
| `ecoder-panel` | Solo mientras la ventana está abierta | Interfaz nativa con `ui` de Blood |

Separarlos da tres cosas: el servicio no carga las bibliotecas de GPU, al terminar se libera toda la memoria y un fallo del motor o del panel no afecta a una grabación en curso.

`ecoder` lanza el motor como proceso hijo, de uno en uno y con prioridad baja. La cola es el propio disco: toda reunión en estado `grabada` o `transcrita` está pendiente, así que sobrevive a un reinicio.

## Paquetes

| Paquete | Qué hace | Depende de |
|---|---|---|
| `nucleo` | Tipos, archivos y configuración | `toml` |
| `audio` | FLAC: escribir en vivo, recuperar y leer | `nucleo`, `flac` |
| `grabadora` | Servidor de sonido, detección, avisos, servicio | `nucleo`, `audio` |
| `asr` | Modelos locales, separar voces, huellas, catálogo, descargas | `nucleo`, transcribe.cpp, sherpa-onnx |
| `personas` | Eco, asignar palabras, reconocer y nombrar | `nucleo` |
| `nube` | HTTPS, claves, APIs de voz y de texto | `nucleo` |
| `resumen` | Clasificar, resumir y escribir en Obsidian | `nucleo` |
| `panel` | Ventana | `nucleo`, `ui` |
| `app` | Los programas `ecoder` y `ecoder-motor`: une lo demás | todos |

## Dependencias

| Pieza | Versión | Uso | Cómo se une |
|---|---|---|---|
| Blood | 0.0.23 | Lenguaje | `toolchain` en `workspace.blood` |
| Servidor de sonido | PipeWire del sistema | Audio y detección | Su socket PulseAudio, con el protocolo escrito en Blood |
| [transcribe.cpp](https://github.com/handy-computer/transcribe.cpp) (MIT) | 0.6.0, Vulkan | Transcribir y separar voces | API de C |
| [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) (Apache 2.0) | 1.13.8 | Huella de voz | API de C |
| wgpu-native | 29 | Pintar el panel | La usa `ui` |
| `curl`, `notify-send`, `ffmpeg` | las del sistema | HTTPS, avisos con botones, leer audios importados | Procesos |

- **Por qué el socket de PulseAudio:** es estable, PipeWire lo sirve siempre y evita tanto C como memoria sin comprobar. El servidor ya entrega 16 kHz mono y avisa por eventos.
- **Por qué `curl` y no el HTTPS de Blood:** su propia documentación dice que su criptografía no está auditada, y por ahí viajan claves de pago.
- **Vulkan y no CUDA:** la descarga es mucho menor y ya rinde de sobra (ver medidas).
- **Equipo:** x86-64 con AVX2, que exige Blood; transcribe.cpp y sherpa-onnx se descargan compilados solo para x86-64. El instalador lo comprueba.
- `construir` trae los paquetes de Blood de `package.lock`. `dependencias.sh` descarga lo fijado en `vendor/` y comprueba su SHA-256.
- Blood rechaza `$ORIGIN` en Linux, así que el lanzador fija `LD_LIBRARY_PATH`.

## Archivos

```
~/.config/ecoder/config.toml
~/.local/share/ecoder/
  reuniones/2026-01-31_10-00-00/
    reunion.json          estado y datos
    mic.flac              tu micrófono, 16 kHz mono
    sistema.flac          lo que suena de la llamada, 16 kHz mono
    transcripcion.json    palabras con tiempo y persona
    resumen.json          lo que devolvió el modelo, para rehacer la nota sin repetirlo
    resultado.json        título, nota y preguntas que enseñan el servicio y el panel
  modelos/<modelo>/<archivo>.gguf
  voces/voces.json        0600
$XDG_RUNTIME_DIR/ecoder.sock  0600, una orden por línea
```

Las carpetas son 0700. Todo archivo se escribe aparte y se renombra, salvo los FLAC, que crecen mientras se graba.

### Estados

`grabando → grabada → transcrita → resumida`, más `descartada` (se borra) y `fallida` (guarda en qué paso y el error).

Cada paso escribe su resultado antes de cambiar el estado, así que repetirlo es seguro. Un fallo de red se reintenta a los 1, 5 y 30 minutos y luego cada hora durante un día. Solo entonces avisa, una vez.

### `transcripcion.json`

```json
{
  "version": 1,
  "motor": "local",
  "modelo": "cohere-transcribe-2.0/Q8_0",
  "idioma": "auto",
  "personas": [{"id": "p1", "voz": "v_7f3a", "nombre": "Ana", "origen": "sistema"}],
  "tramos": [{
    "persona": "p1", "inicio_ms": 1200, "fin_ms": 4100, "texto": "Hola a todos.",
    "palabras": [{"inicio_ms": 1200, "fin_ms": 1500, "texto": "Hola"}]
  }]
}
```

## Configuración

Funciona sin archivo. Estos son los valores por defecto:

```toml
[grabacion]
automatica = true            # false: pregunta antes de grabar
apps = ["chrom", "brave", "firefox", "zen", "vivaldi", "edge", "zoom", "teams", "slack", "discord", "vesktop", "signal"]
conservar_audio_dias = 30    # 0 = siempre

[transcripcion]
motor = "local"              # o el nombre de un [proveedor.*]
modelo = "cohere-transcribe-2.0"
vocabulario = []

[personas]
yo = "Yo"

[resumen]
motor = "ninguno"        # o el nombre de un [proveedor.*]
```

Una clave o un valor desconocido es un error que dice la línea, no algo que se ignore.

## Qué se ha comprobado

Medido el 2026-12-25 en un Core Ultra 5 225F con RTX 5070, sobre 3 minutos de una reunión real en español con frases en inglés:

| Prueba | Resultado |
|---|---|
| Programa en Blood que graba micrófono y salida a 16 kHz por PipeWire y enlaza transcribe.cpp | Funciona; el binario pesa 228 KB |
| Cohere Transcribe 2.0 Q8_0 | 1,9 s, más 1,8 s de carga; unos 2,6 GB de GPU |
| Cohere Transcribe 2.0 Nano Q8_0 | 9,6 s en su primera ejecución. No se repitió, así que puede incluir preparación de la GPU |
| Nemotron 3 Diarization Q8_0 | 2,9 s |
| Huella de voz WeSpeaker ResNet34-LM | Misma persona: 0,87 y 0,88. Personas distintas: 0,30 o menos |

Las transcripciones se hicieron desde Python con la misma biblioteca, no desde Blood. La muestra de voces son dos personas de una sola llamada: basta para elegir el camino, no para fijar umbrales.

## Riesgos

| Riesgo | Qué hacemos |
|---|---|
| Blood es pre-alfa y rompe compatibilidad | Versión fijada; subirla es un cambio aparte |
| Su comprobador de memoria tiene huecos conocidos | Dos procesos; el audio va a disco cada segundo |
| Blood deja de mantenerse | Los modelos y los formatos de archivo no dependen de él |
| transcribe.cpp cambia su API | Versión fijada; al arrancar se comprueba el tamaño de sus estructuras con `transcribe_abi_struct_size` |
