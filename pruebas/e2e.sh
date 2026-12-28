#!/usr/bin/env bash
# Prueba completa: un servidor de sonido propio, un navegador falso y los programas de destino/.
# Los audios son las muestras públicas de transcribe.cpp. No toca el sonido, los avisos ni los datos reales. Necesita los modelos ya descargados y la GPU.
set -uo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd); D=$raiz/destino
T=${ECODER_E2E:-$HOME/.cache/ecoder-e2e}; mkdir -p "$T/audio"; W=$(mktemp -d "$T/w.XXXX")
modelos=${XDG_DATA_HOME:-$HOME/.local/share}/ecoder/modelos
for s in jfk dots-full; do
  [ -s "$T/audio/$s.wav" ] || curl -fsSL -o "$T/audio/$s.wav" "https://raw.githubusercontent.com/handy-computer/transcribe.cpp/v0.6.0/samples/$s.wav"
done
# Los demás hablan 26 s y callan; quien graba habla tres veces, casi siempre a solas.
[ -s "$T/audio/otros.wav" ] || ffmpeg -v error -i "$T/audio/dots-full.wav" -af "atrim=0:26,apad=whole_dur=90" "$T/audio/otros.wav"
[ -s "$T/audio/yo.wav" ] || ffmpeg -v error -stream_loop 2 -i "$T/audio/jfk.wav" "$T/audio/yo.wav"
if [ -z "${ECODER_E2E_DENTRO:-}" ]; then
  rm -rf "$W"
  ECODER_E2E_DENTRO=1 exec timeout -k 10s 300 dbus-run-session -- "$0" "$@"
fi
mkdir -p "$W"/{run,conf/wireplumber/wireplumber.conf.d,estado,bin,datos,ecoder} ; chmod 700 "$W/run"
export XDG_RUNTIME_DIR=$W/run XDG_CONFIG_HOME=$W/conf XDG_STATE_HOME=$W/estado PATH=$W/bin:$PATH
unset PULSE_SERVER PIPEWIRE_REMOTE WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE
export ECODER_DATOS=$W/datos ECODER_CONFIG=$W/ecoder ECODER_EJECUCION=$W/run ECODER_PRUEBA_TIEMPOS=3000,4000,60000,60000,3000
ln -s "$modelos" "$W/datos/modelos"
cat > "$W/conf/wireplumber/wireplumber.conf.d/sin-equipo.conf" <<'C'
wireplumber.profiles = { main = { hardware.audio = disabled, hardware.bluetooth = disabled, hardware.video-capture = disabled } }
C
cat > "$W/bin/notify-send" <<C
#!/bin/bash
t=""; while [ \$# -gt 0 ]; do [ "\$1" = -- ] && { t="\$2 | \${3:-}"; break; }; shift; done
echo "\$t" >> "$W/avisos"
if [ -e "$W/boton" ]; then cat "$W/boton"; rm "$W/boton"; else sleep 20 & trap 'kill \$!; exit' INT TERM; wait; fi
C
cat > "$W/bin/hyprctl" <<'C'
#!/bin/bash
echo '[{"class":"chromium","title":"Meet - abc - Google Meet"}]'
C
chmod +x "$W"/bin/*; : > "$W/avisos"
bien=0; mal=0
es() { if eval "$2"; then bien=$((bien+1)); echo "✓ $1"; else mal=$((mal+1)); echo "✗ $1"; fi; }
hasta() { local n=$(( $1 * 5 )); shift; while ! eval "$*"; do n=$((n-1)); [ $n -le 0 ] && return 1; sleep .2; done; }
limpiar() { kill $(jobs -p) 2>/dev/null; wait 2>/dev/null; [ $mal -eq 0 ] && rm -rf "$W" || echo "Queda en $W"; }
trap limpiar EXIT
pipewire >"$W/pw.log" 2>&1 & sleep .5; wireplumber >"$W/wp.log" 2>&1 & pipewire-pulse >"$W/pp.log" 2>&1 &
hasta 10 'pactl info >/dev/null 2>&1' || { echo "sin servidor de sonido"; cat "$W"/*.log; exit 1; }
pactl load-module module-null-sink sink_name=altavoz rate=48000 >/dev/null
pactl load-module module-null-sink sink_name=boca rate=48000 >/dev/null
pactl load-module module-remap-source master=boca.monitor source_name=micro >/dev/null
hasta 5 'pactl list short sources | grep -qw micro'; pactl set-default-sink altavoz; pactl set-default-source micro
escuchar() { "$D/ecoder" escuchar >>"$W/ecoder.log" 2>&1 & O=$!; hasta 5 '[ -S "$W/run/ecoder.sock" ]'; }
abre_mic() { PULSE_PROP='application.name=Chromium application.process.binary=chromium' parecord --raw >/dev/null 2>&1 & M=$!; }
habla() { paplay --device=boca "$T/audio/yo.wav" & V=$!; }
suena() { PULSE_PROP='application.name=Chromium application.process.binary=chromium' paplay "$T/audio/otros.wav" & S=$!; }
cuelga() { kill $M $S $V 2>/dev/null; wait $M $S $V 2>/dev/null; }
graba() { "$D/ecoder" estado >/dev/null 2>&1; }
estados() { grep -ho '"estado":"[a-z]*"' "$W"/datos/reuniones/*/reunion.json 2>/dev/null | cut -d'"' -f4 | tr '\n' ' '; }

escuchar
es "el servicio arranca y espera" '[ "$("$D/ecoder" estado)" = "Esperando una llamada" ]'
abre_mic; sleep 5; es "solo con micrófono no graba" '! graba'
suena; habla
es "una llamada empieza a grabarse sola" 'hasta 8 graba'
es "avisa con el nombre de la app" 'hasta 3 "grep -q \"Grabando · Google Meet\" $W/avisos"'
sleep 48; cuelga
es "al colgar deja de grabar sola" 'hasta 8 "! graba"'
es "se transcribe y termina sola" 'hasta 90 "[[ \$(estados) == \"resumida \" ]]"'
es "avisa de que está lista" 'hasta 3 "grep -q \"Reunión lista\" $W/avisos"'
J=$(echo "$W"/datos/reuniones/*/transcripcion.json)
yo=$(jq -r '[.tramos[]|select(.persona=="yo").texto]|join(" ")|ascii_downcase' "$J"); otros=$(jq -r '[.tramos[]|select(.persona!="yo").texto]|join(" ")|ascii_downcase' "$J")
es "lo que dije sale a mi nombre" '[[ $yo == *"your country"* && $otros != *"your country"* ]]'
es "lo de los demás sale aparte" '[ $(wc -w <<<"$otros") -gt 20 ]'
es "mi voz queda aprendida" 'jq -e ".voces[]|select(.nombre==\"Yo\")" "$W/datos/voces/voces.json" >/dev/null'
es "pregunta por la voz nueva" 'hasta 3 "grep -q \"¿Quién es?\" $W/avisos"'

abre_mic; suena; hasta 8 graba; echo descartar > "$W/boton"; : > "$W/avisos"
"$D/ecoder" descartar; es "descartar borra y no vuelve a grabar esa llamada" 'sleep 5; ! graba && [ $(ls "$W/datos/reuniones" | wc -l) = 1 ]'
rm -f "$W/boton"; cuelga 2>/dev/null; sleep 5

"$D/ecoder"; es "F10 empieza" 'hasta 3 graba'; habla; sleep 26
kill -9 $O; wait $O 2>/dev/null; kill $V; escuchar
es "tras un corte se recupera y se procesa" 'hasta 90 "[[ \$(estados) == \"resumida resumida \" ]]"'
J=$(ls -d "$W"/datos/reuniones/*/transcripcion.json | tail -1)
es "lo recuperado se entiende" 'jq -r ".tramos[].texto" "$J" | grep -qi country'
es "reconoce mi voz aunque no sea una llamada" '[ "$(jq -r ".personas[].nombre" "$J")" = Yo ]'
"$D/ecoder"; hasta 3 graba; sleep 5; "$D/ecoder"; es "F10 termina" 'hasta 3 "! graba"'
hasta 60 '[[ $(estados) == "resumida resumida resumida " ]]'
es "una grabación en silencio no inventa texto" '[ "$(jq ".tramos|length" "$(ls -d "$W"/datos/reuniones/*/transcripcion.json | tail -1)")" = 0 ]'
: > "$W/avisos"; "$D/ecoder" importar "$T/audio/yo.wav" >/dev/null; "$D/ecoder" importar "$T/audio/otros.wav" >/dev/null
es "dos importadas a la vez se procesan y se avisa de las dos" 'hasta 60 "[ \$(grep -c \"Reunión lista\" $W/avisos) = 2 ]"'
V=$(jq -r '.voces[]|select(.nombre=="").id' "$W/datos/voces/voces.json" | head -1); "$D/ecoder" voces nombrar "$V" "Eva Mar"
es "poner nombre corrige las transcripciones ya hechas" '[ $(grep -l "Eva Mar" "$W"/datos/reuniones/*/transcripcion.json | wc -l) -ge 2 ]'
kill -TERM $O; es "se apaga limpio" 'wait $O'

# Una llamada que se queda abierta en silencio y en la que después empieza otra reunión.
antes=$(ls "$W/datos/reuniones" | wc -l)
ECODER_PRUEBA_TIEMPOS=2000,4000,60000,8000,1000 escuchar
abre_mic; suena; hasta 8 graba; uno=$("$D/ecoder" estado --json | jq -r .id); sleep 38
es "en silencio la llamada sigue atendida" '[ "$("$D/ecoder" estado --json | jq -r .id)" = "$uno" ]'
habla; es "al volver a oírse a alguien empieza otra reunión" 'hasta 4 "[ \"\$(\"$D/ecoder\" estado --json | jq -r .id)\" != \"$uno\" ]" && graba'
sleep 6; cuelga; hasta 8 '! graba'
es "quedan dos reuniones, la primera sin el silencio" '[ $(ls "$W/datos/reuniones" | wc -l) = $((antes + 2)) ] && [ "$(jq .duracion_ms "$W/datos/reuniones/$uno/reunion.json")" -lt 32000 ]'
"$D/ecoder"; "$D/ecoder"; es "pulsar F10 dos veces seguidas no borra lo que empieza" 'sleep 1; graba'
"$D/ecoder"; hasta 60 '[ "$(estados | wc -w)" = "$(estados | grep -o resumida | wc -l)" ]'
kill -TERM $O; wait $O
es "no queda ningún motor" '! pgrep -f "$D/ecoder-motor" >/dev/null'
echo "$bien bien, $mal mal"; [ $mal -eq 0 ]
