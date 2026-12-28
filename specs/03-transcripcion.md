# 03 · Transcripción

## Una interfaz, dos caminos

Todo motor recibe una pista y devuelve palabras con tiempo. Lo que viene después (personas, resumen) no sabe cuál se usó.

```blood
service Transcriptor {
    fn transcribir(audio: Pista, opciones: Opciones) -> Vec<Palabra> fails { ErrorMotor }
}
```

Implementaciones: `Local` (transcribe.cpp), `ApiCohere`, `ApiOpenAI` y `Falso` para pruebas.

## Modelos locales

Sirve cualquier modelo de transcripción del catálogo de transcribe.cpp 0.6.0: Cohere, Whisper, Parakeet, Canary, Qwen3-ASR, Voxtral, Granite y más. No se mantiene una lista propia: `ecoder` lee el `catalog.db` que publica cada versión, con tamaños, idiomas, licencia, precisión y funciones.

| Modelo | Descarga | Para qué |
|---|---|---|
| **`cohere-transcribe-2.0`** (por defecto) | 2,35 GB | El elegido. En la prueba conservó bien las frases en inglés dentro del español |
| `cohere-transcribe-2.0-nano` | 528 MB | Equipos con poca GPU |
| `whisper-large-v3` | según catálogo | Cuando importe el vocabulario propio |
| `parakeet-tdt-0.6b-v3` | según catálogo | Alternativa ligera que admite vocabulario |

Cohere 2.0 tiene licencia Apache 2.0, 14 idiomas (con español e inglés), detección automática de idioma y tiempo por palabra. **No admite vocabulario propio**: con él, `vocabulario` se pasa al resumen para corregir nombres, y `ecoder modelos usar` lo advierte.

### Descargar

- `ecoder modelos descargar M[/cuantización]`. Por defecto Q8_0.
- Viene de Hugging Face, fijado a un commit. Continúa si se corta, comprueba tamaño y SHA-256 (lo da la API de Hugging Face para ese commit) y solo entonces se renombra a su sitio.
- Antes comprueba el disco y muestra tamaño y licencia.
- La primera vez, el servicio descarga solo el modelo por defecto y los de voces.
- No se puede borrar el modelo en uso.

### Ejecutar

- Se transcribe cada pista por separado, así no se pisan las voces.
- El modelo se carga una vez por reunión. El orden es separar voces, descargar ese modelo de memoria y transcribir, para no sumar memoria de GPU.
- Si un modelo no da tiempo por palabra, se transcribe cada tramo de voz por separado y el tiempo es el del tramo.
- Si falta memoria de GPU: reintenta a los 2 y a los 10 minutos y luego usa la CPU. No cambia de modelo por su cuenta.
- `OUTPUT_TRUNCATED` en un trozo: se parte en dos por el silencio más largo y se repite una vez.

### Eco

Con altavoces, el micrófono también oye a los demás. Se quita un tramo del micrófono si coincide en el tiempo con uno del sistema y el texto se parece en un 60 % o más.

## APIs de pago

```toml
[transcripcion]
motor = "cohere"
modelo = "cohere-transcribe-2.0"

[proveedor.cohere]
tipo = "cohere"
clave = "cmd:muster secret get cohere/API_KEY"

[proveedor.otro]
tipo = "openai"
url = "https://api.ejemplo.com/v1"
clave = "env:OTRO_API_KEY"
```

| Tipo | Llamada | Sirve para |
|---|---|---|
| `cohere` | `POST https://api.cohere.com/v2/audio/transcriptions` | Cohere |
| `openai` | `POST {url}/audio/transcriptions` | OpenAI, Groq y cualquier servicio compatible |

- **Cohere:** formulario con `model`, `language` (`auto` si no se fija), `response_format=verbose_json`, `timestamp_granularities=word` y `file`. Admite FLAC y hasta 25 MB por petición. La guía oficial escribe el campo como `timestamp_granularities[]` y la referencia sin corchetes: se confirma con una petición real en la entrega 4.
- La API de Cohere es gratuita con límite de uso, para pruebas. Para producción piden un servidor dedicado por horas ([documentación](https://docs.cohere.com/docs/transcribe)). Por eso el modo local es el normal.
- El audio se parte por silencios en trozos de 20 MB como máximo. Los tiempos se suman al volver.
- Cada trozo terminado se guarda: un reintento no se vuelve a pagar.
- 429 y 5xx: reintenta respetando `Retry-After`. 401 y 403: avisa enseguida, sin reintentar.
- `clave` admite `env:` y `cmd:`. Una clave escrita directamente en el archivo es un error. Nunca aparece en registros ni en los argumentos de un proceso.
- `ecoder lista` muestra los minutos enviados a cada proveedor en el mes.

## Se acepta cuando

1. Una reunión de una hora se transcribe con Cohere local dentro del límite y la GPU queda libre al acabar.
2. `modelos usar whisper-large-v3` funciona sin tocar código.
3. Una descarga cortada continúa, y un archivo alterado se rechaza.
4. Con un servidor falso: 429, 401, corte a mitad y tres trozos dan el resultado correcto, sin pagar dos veces.
5. Con el motor local roto y una clave de API puesta, no sale ni una petición de red.
6. En 5 reuniones ya grabadas, el resultado se compara con el sistema actual y ninguna queda claramente peor.
