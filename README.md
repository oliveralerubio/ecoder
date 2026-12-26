# oido

Graba, transcribe y resume tus reuniones en segundo plano. Sin ventana, solo Linux, escrito en [Blood](https://github.com/anomalyco/blood).

Detecta la llamada, graba solo, y al terminar deja en Obsidian la transcripción con el nombre de cada persona y el resumen. Se inspira en [Meetily](https://github.com/Zackriya-Solutions/meetily), pero no copia su código.

**Estado:** specs escritos, sin implementar. Lo único que existe es la prueba de [`spikes/pipewire`](spikes/pipewire).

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
