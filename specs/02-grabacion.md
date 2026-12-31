# 02 · Grabación

## Detectar una llamada

Se escuchan los eventos del servidor de sonido (`subscribe`); no se consulta cada pocos segundos.

Hay llamada cuando una app de la lista tiene **a la vez** el micrófono abierto y audio saliendo, los dos activos, durante 12 segundos. Exigir ambos evita grabar un dictado o una nota de voz.

- Se identifica la app por `application.process.binary` y `application.name`. Vienen en las propiedades de cada flujo.
- La llamada sigue mientras quede el micrófono **o** la salida. Termina a los 10 segundos sin micrófono; reabrirlo antes la continúa. El plazo es corto para no juntar dos llamadas seguidas, que pueden ser de proyectos distintos.
- Si en una llamada abierta vuelve a oírse algo tras 15 minutos de silencio, empieza otra reunión.
- El nombre («Google Meet», «Zoom»…) sale de los títulos de ventana de Hyprland. Si falla, se usa el de la app.
- Falso positivo conocido: dictar en el navegador mientras suena un video. Se resuelve con **Descartar**.

## Grabar

- Dos flujos de grabación, S16 mono a 16 kHz: el micrófono que usa la app y el monitor de la salida que usa la app. Sin llamada, los predeterminados.
- Si la app cambia de dispositivo, se vuelve a crear solo ese flujo. El hueco se rellena con silencio.
- Cada pista se alinea con el reloj monótono: lo que falta tras 500 ms se rellena con silencio y lo que sobra se descarta. Tras una hora, las dos pistas no pueden separarse más de 100 ms.
- El servidor entrega bloques de unos 200 ms, para despertar poco. Se codifica en FLAC y se escribe al menos cada segundo.
- El monitor recoge todo lo que suena por esa salida, también música o avisos. Se acepta en la primera versión.

## Terminar

| Causa | Resultado |
|---|---|
| Termina la llamada | Se procesa |
| F10 | Se procesa, y no vuelve a grabar esa misma llamada. Otra pulsación en el mismo segundo no cuenta |
| Descartar | Se borra, y no vuelve a grabar esa misma llamada |
| 5 min de silencio en grabación manual | Se procesa sin el silencio final |
| 15 min de silencio en llamada | Sigue atento. Al colgar o al volver a oírse algo, se procesa sin ese silencio |
| Menos de 10 s | Se borra sin avisar |
| Quedan menos de 2 GB de disco | Se cierra, se procesa y avisa |
| Se suspende el equipo | Se cierra y se procesa al volver |

## Recuperarse

Al arrancar, toda reunión en `grabando` es de un corte. Se recorta el FLAC al último bloque válido, se marca `grabada` y sigue el camino normal. Un corte de luz pierde como mucho los últimos 2 segundos.

## Avisos

| Momento | Texto | Botones |
|---|---|---|
| Empieza | Grabando · {nombre} | Descartar |
| Empieza, con `automatica = false` | ¿Grabo esta reunión? | Grabar, Ahora no |
| Lista | Reunión lista · {título} | Abrir nota |
| Voz nueva | ¿Quién es? «{frase suya}» | hasta 3 nombres sugeridos, Escribir nombre |
| Falla sin remedio | No pude {paso} · {causa} | Reintentar |

El de inicio dura 20 segundos; después se puede usar `ecoder descartar`. Mientras graba, el indicador de la barra está encendido, si se añadió con `./instalar.sh omarchy`.

## Se acepta cuando

1. Una llamada de prueba en el navegador se graba sola y se detiene sola, con las dos voces cada una en su pista.
2. Un dictado sin audio de salida no graba.
3. `kill -9` a mitad de grabación: al volver, la reunión se procesa y falta como mucho lo de los últimos 2 segundos.
4. Cambiar de altavoces a audífonos Bluetooth a mitad no corta ninguna pista.
5. Una hora de grabación cumple los límites de consumo y de alineación.
