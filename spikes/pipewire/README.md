# Prueba: Blood + PipeWire + transcribe.cpp

Graba 2 segundos del micrófono y 2 de la salida, a 16 kHz mono, y enlaza `libtranscribe`. No guarda nada.

Con Blood 0.0.23, desde esta carpeta:

```sh
mkdir -p vendor/include vendor/lib
cp -r /usr/include/pipewire-0.3/pipewire /usr/include/spa-0.2/spa vendor/include/
# copia en vendor/lib las .so de transcribe-native-0.6.0-linux-x86_64-cpu-vulkan
blood build pwspike.main -o ./spike
LD_LIBRARY_PATH=$PWD/vendor/lib ./spike
```

Resultado esperado: `32000 muestras` en cada fuente.
