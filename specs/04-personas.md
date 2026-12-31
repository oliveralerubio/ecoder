# 04 · Personas

Son dos problemas distintos: **separar** (quién habla en cada momento) y **reconocer** (cómo se llama, también en la próxima reunión).

## Separar

- Modelo: Nemotron 3 Diarization Q8_0 (109 MB), con transcribe.cpp. Hasta **8 personas** por pista.
- En una llamada, la pista del micrófono es siempre `yo`. Solo se separa la del sistema.
- En una grabación manual sin llamada (en persona), se separa la del micrófono y se busca a `yo` por su voz.
- Cada palabra va a quien hablaba en su punto medio. Si no hay nadie, al tramo más cercano a menos de 500 ms. Si hablan dos a la vez, a quien ya venía hablando.
- Con más de 8 personas, las voces sobrantes se mezclan. La nota lo advierte cuando se detectan las 8.

## Reconocer

1. De cada persona se juntan sus tramos limpios (sin nadie encima, de al menos 1,5 s), hasta 60 s.
2. WeSpeaker ResNet34-LM (26 MB) los convierte en una huella de voz, con sherpa-onnx.
3. Se compara con las guardadas por similitud de coseno.

| Resultado | Qué se hace |
|---|---|
| Al menos 0,70 y 0,10 por encima de la segunda | Se pone el nombre |
| Entre 0,50 y 0,70, o dos muy parecidas | «Ana (?)» y se pregunta |
| Menos de 0,50 | «Persona 1» y se pregunta |
| Menos de 8 s de voz limpia | «Persona 1», sin preguntar ni guardar huella |

Los umbrales son provisionales: se ajustan en la entrega 3 con reuniones propias. Un nombre equivocado es peor que ninguno, así que se eligen para que haya 0 nombres falsos en esa muestra.

Dos personas de la misma reunión nunca reciben el mismo nombre: se queda con él la más parecida.

## Preguntar

- Un aviso por voz nueva, como mucho 3 por reunión, empezando por quien más habló.
- Muestra una frase suya y sugiere nombres de los invitados del calendario a esa hora.
- «Escribir nombre», o pulsar el propio aviso, abre la ventana en esa reunión con el cursor en el campo de esa voz (`ecoder panel REUNION VOZ`): los avisos del escritorio no dejan escribir. `ecoder voces nombrar` hace lo mismo, y con `--oir` reproduce un trozo.
- Si se ignora, no insiste en esa reunión. Vuelve a preguntar si la voz aparece en otra.
- Al poner un nombre se corrigen las transcripciones donde salió esa voz. En las notas de Obsidian solo se cambia la etiqueta de quien habla, nunca texto editado a mano.

## Guardar voces

- `voces.json`: identificador, nombre, hasta 5 huellas por persona y el modelo que las hizo. No guarda audio.
- Solo se añade una huella si alguien confirmó el nombre o la similitud pasa de 0,80. Así un error no contamina el perfil.
- Al cambiar el modelo de huellas, se recalculan con el audio que se conserve. Si no queda audio, se vuelve a preguntar.
- `ecoder voces borrar` elimina la huella y deja el nombre ya escrito. `ecoder voces unir` junta dos perfiles de la misma persona.

## Se acepta cuando

1. En 10 reuniones propias, marcadas a mano, no hay ningún nombre falso y se reconoce al menos al 80 % de las personas ya conocidas.
2. Alguien nombrado en una reunión sale con su nombre en la siguiente sin preguntar.
3. Una grabación en persona separa a dos personas y reconoce a `yo`.
4. Tras `voces borrar`, no queda ninguna huella suya en el disco.
