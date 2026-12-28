# 00 · Producto

## Qué resuelve

Las apps de reuniones giran alrededor de una ventana. `ecoder` es un servicio: no se abre, no se mira y solo habla cuando hace falta.

## Flujo normal

1. Empieza una llamada. A los 12 segundos `ecoder` ya está grabando y avisa: «Grabando · Google Meet», con el botón **Descartar**.
2. La llamada termina. `ecoder` deja de grabar y procesa el audio en la GPU.
3. Avisa: «Reunión lista», con un botón que abre la nota.
4. Si oyó a alguien que no conoce, lo pregunta una vez. Desde entonces lo reconoce.

## Qué hace

| Función | Spec |
|---|---|
| Detectar la llamada y grabar solo | 02 |
| Grabar a mano (F10), también en persona | 02 |
| Micrófono y audio de los demás en pistas separadas | 02 |
| Recuperar una grabación cortada | 02 |
| Transcribir con modelos locales: Cohere, Whisper, Parakeet y otros | 03 |
| Descargar, cambiar y borrar modelos | 03 |
| Transcribir con APIs de pago | 03 |
| Importar un audio o volver a transcribir una reunión | 03 |
| Reconocer a cada persona por su voz, entre reuniones | 04 |
| Resumen, decisiones y tareas en Obsidian o en Documentos | 05 |

## Qué no hace

Transcripción en vivo, una ventana que haya que tener abierta, bots que entran a la llamada, Windows o Mac, exportar a PDF o Word, estadísticas de uso, servidor MCP. Los agentes usan los comandos y leen las notas de Obsidian.

## Comandos

```
ecoder                          empieza o termina una grabación (F10)
ecoder estado [--json]          qué está haciendo; sale con 0 si graba y con 1 si no
ecoder descartar                borra la grabación en curso
ecoder lista                    últimas reuniones y su estado
ecoder importar ARCHIVO         procesa un audio externo
ecoder procesar ID [--modelo M] repite la transcripción de una reunión
ecoder resumir ID               repite solo el resumen
ecoder asignar ID PARTE PROYECTO pone el proyecto de una reunión
ecoder modelos [listar|descargar|usar|borrar] [M]
ecoder voces [listar|nombrar|unir|borrar]
ecoder notas obsidian|documentos  pasa las notas a tu bóveda o las deja en Documentos
ecoder panel                    abre la ventana
ecoder diagnostico              comprueba audio, GPU, modelos, claves y versiones
ecoder escuchar                 el servicio (lo arranca systemd)
```

## Panel

`ecoder panel` abre una ventana nativa hecha con `ui` de Blood. Es opcional: todo funciona sin ella y al cerrarla no queda nada en memoria. Muestra las reuniones con su estado y transcripción, permite decir quién es cada voz, elegir y descargar modelos, y empezar, terminar o descartar una grabación. Solo lee los archivos y llama a los comandos: no tiene lógica propia.

## Límites de consumo

Son objetivos que se comprueban en cada entrega, no medidas.

| Momento | Límite |
|---|---|
| Esperando | 0,1 % de un núcleo y 20 MB de RAM |
| Grabando | 1 % de un núcleo y 30 MB de RAM |
| Procesar 1 hora de reunión | 2 minutos, con el modelo por defecto en una RTX 5070 |
| Tras procesar | 0 MB de GPU: el proceso termina |

## Privacidad

- Por defecto el audio y las voces no salen del equipo.
- Una API de transcripción recibe audio solo si se elige en la configuración. Un fallo local **nunca** pasa solo a la nube.
- Los perfiles de voz son datos biométricos: solo locales, legibles solo por el usuario, y no se envían a ninguna API.
- El resumen sí envía el texto al proveedor de IA que se configure, que puede ser local.
