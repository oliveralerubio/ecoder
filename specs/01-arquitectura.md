# 01 · Arquitectura

## Dos programas

| Programa | Vida | Contiene |
|---|---|---|
| `oido` | Siempre encendido (`oido escuchar`) y comandos | PipeWire, detección, grabación, avisos |
| `oido-motor` | Arranca por reunión y termina | Transcripción, voces, APIs, resumen |

Separarlos da tres cosas: el servicio no carga las bibliotecas de GPU, al terminar se libera toda la memoria y un fallo del motor no afecta a una grabación en curso.

`oido` lanza el motor con `systemd-run --user`, de uno en uno y con prioridad baja. Si llega otra reunión, espera en cola. La cola es el propio disco: toda reunión en estado `grabada` está pendiente, así que sobrevive a un reinicio.

## Dependencias

| Pieza | Versión | Uso | Cómo se une |
|---|---|---|---|
| Blood | 0.0.23 | Lenguaje | `toolchain` en `package.blood` |
| libpipewire | la del sistema (1.6) | Audio y detección | puente en C |
| [transcribe.cpp](https://github.com/handy-computer/transcribe.cpp) (MIT) | 0.6.0, Vulkan | Transcribir y separar voces | API de C |
| [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) (Apache 2.0) | versión estable fijada en la entrega 3 | Huella de voz | API de C |
| libcurl | la del sistema | HTTPS | puente en C |
| `flac`, `toml`, `bsqlite` de Blood | 0.0.23 | Audio, configuración, catálogo | paquetes de Blood |
| `notify-send`, `ffmpeg` | las del sistema | Avisos con botones; leer audios importados | procesos |

- **Por qué libcurl y no el HTTPS de Blood:** su propia documentación dice que su criptografía no está auditada, y por ahí viajan claves de pago.
- **Vulkan y no CUDA:** la descarga es mucho menor y ya rinde de sobra (ver medidas).
- El instalador descarga las bibliotecas en `vendor/lib` y comprueba su SHA-256.
- Blood 0.0.23 rechaza rutas de cabeceras fuera del paquete, aunque sean `-isystem`. Las de PipeWire se copian a `vendor/include`.
- Blood también rechaza `$ORIGIN` en Linux, así que las unidades de systemd y el lanzador fijan `LD_LIBRARY_PATH`.

## Archivos

```
~/.config/oido/config.toml
~/.local/share/oido/
  reuniones/2026-01-31_10-00-00/
    reunion.json          estado y datos
    mic.flac              tu micrófono, 16 kHz mono
    sistema.flac          lo que suena de la llamada, 16 kHz mono
    transcripcion.json    palabras con tiempo y persona
    resumen.json
  modelos/<modelo>/<archivo>.gguf
  voces/voces.json        0600
$XDG_RUNTIME_DIR/oido.sock  0600, una orden por línea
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
    "palabras": [[1200, 1500, "Hola"], [1500, 1650, "a"], [1650, 4100, "todos."]]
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
motor = "claude"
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
| Blood deja de mantenerse | El C del puente, los modelos y los formatos de archivo no dependen de él |
| transcribe.cpp cambia su API | Versión fijada; al arrancar se comprueba el tamaño de sus estructuras con `transcribe_abi_struct_size` |
