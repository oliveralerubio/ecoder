# 06 · Plan

**Estado (2026-12-25):** entregas 1 a 5 hechas. La 6 está a medias: `ecoder` ya es el que graba y Meetily sigue instalado, sin automatización, hasta pasar una semana de reuniones reales.

Cada entrega sirve por sí sola y se comprueba antes de empezar la siguiente. Meetily sigue instalado hasta el final.

| # | Entrega | Incluye | Al terminar |
|---|---|---|---|
| 1 | Grabadora | Servicio, detección, dos pistas, avisos, F10, recuperación, instalador, unidades de systemd | Graba sola, en paralelo con Meetily |
| 2 | Transcripción local | `ecoder-motor`, Cohere, catálogo, descargas, eco, copia para el resumen actual | El resumen de Obsidian sale de `ecoder` |
| 3 | Personas | Separar, reconocer, preguntar, calibrar umbrales | Las notas dicen quién habló |
| 4 | APIs de pago | Cohere y compatibles con OpenAI | Se puede elegir la nube |
| 5 | Resumen en Blood | Port de `reunion-recap` | Todo en Blood |
| 6 | Relevo | Retirar Meetily y sus scripts; barra, F10 y reglas de ventana apuntan a `ecoder` | Una sola herramienta |

La entrega 6 exige una semana de reuniones reales sin perder ninguna. Las grabaciones viejas de Meetily no se borran.

## Pruebas

- **Lógica** (detección, alineación, eco, asignar personas, reintentos): pruebas de Blood con reloj, archivos y red falsos. La máquina de estados de la grabación se comprueba con `verify`, que recorre todos sus estados.
- **PipeWire:** una salida virtual con audio sintético y un cliente que se hace pasar por el navegador.
- **Modelos:** un audio corto de dominio público con el modelo Nano. Se comprueban palabras clave, no el texto exacto.
- **Reuniones reales:** solo en local, nunca en el repo ni en CI.

## Decisiones tomadas

| Decisión | Motivo |
|---|---|
| Blood y no Rattle | Rattle no admite glibc, que necesitan PipeWire y las bibliotecas de GPU, y se publica como vista previa sin mantenimiento |
| Repo nuevo y no un fork | Lo que se conservaría de Meetily es muy poco |
| Sin transcripción en vivo | Es lo que más consume y no se usa |
| Procesar al final | Una sola carga del modelo y mejor separación de voces |
| Grabar solo, con Descartar | Olvidarse de pulsar pierde la reunión; descartar es un clic |

## Falta comprobar

- Las APIs de pago de voz con una petición real: solo se han probado contra un servidor falso.
- Una hora seguida de grabación y suspender el equipo a mitad. Lo más largo medido son 16 minutos, sin separarse las pistas.
- Umbrales de voz con 10 reuniones marcadas a mano.
