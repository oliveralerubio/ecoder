#!/usr/bin/env bash
# Compila e instala ecoder para este usuario. Repetirlo actualiza; `./instalar.sh quitar` lo retira y conserva los datos.
set -euo pipefail
cd "$(dirname "$0")"
sitio="$HOME/.local/lib/ecoder"
unidades="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
if [ "${1:-}" = quitar ]; then
  systemctl --user disable --now ecoder.service 2>/dev/null || true
  rm -f "$unidades/ecoder.service" "$HOME/.local/bin/ecoder" "$HOME/.local/share/applications/ecoder.desktop"
  rm -rf "$sitio"
  systemctl --user daemon-reload
  echo "ecoder retirado. Tus reuniones siguen en ~/.local/share/ecoder."
  exit
fi
for p in curl ffmpeg notify-send clang bwrap jq; do command -v "$p" >/dev/null || { echo "Falta $p" >&2; exit 1; }; done
if [ ! -x "$HOME/.blood/toolchains/v0.0.23/blood" ]; then
  t=$(mktemp -d); curl -fsSL -o "$t/i.sh" https://raw.githubusercontent.com/anomalyco/blood/v0.0.23/tools/install/install.sh
  sh "$t/i.sh" --version 0.0.23; rm -rf "$t"
fi
if [ ! -e "$HOME/.local/wgpu-native/lib/libwgpu_native.so" ]; then
  t=$(mktemp -d); curl -fsSL -o "$t/w.zip" https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
  echo "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a  $t/w.zip" | sha256sum -c --quiet -
  mkdir -p "$HOME/.local/wgpu-native"; bsdtar xf "$t/w.zip" -C "$HOME/.local/wgpu-native"; rm -rf "$t"
fi
./construir
if [ "$(destino/ecoder estado --json 2>/dev/null | jq -r .grabando)" = true ]; then
  echo "Hay una reunión grabándose: vuelve a instalar cuando termine." >&2; exit 1
fi
# Se cambia la carpeta entera de una vez: nunca queda una mezcla de versiones.
rm -rf "$sitio.nuevo" "$sitio.viejo"; mkdir -p "$(dirname "$sitio")"; cp -r destino "$sitio.nuevo"
[ ! -e "$sitio" ] || mv "$sitio" "$sitio.viejo"
mv "$sitio.nuevo" "$sitio"; rm -rf "$sitio.viejo"
mkdir -p "$HOME/.local/bin" "$unidades" "$HOME/.local/share/applications"
# Un lanzador y no un enlace: los programas buscan a sus hermanos junto a sí mismos.
printf '#!/bin/sh\nexec "$HOME/.local/lib/ecoder/ecoder" "$@"\n' > "$HOME/.local/bin/ecoder"; chmod +x "$HOME/.local/bin/ecoder"
cat > "$unidades/ecoder.service" <<'E'
[Unit]
Description=ecoder: graba y transcribe las reuniones en segundo plano
After=pipewire-pulse.service graphical-session.target
PartOf=graphical-session.target

[Service]
ExecStart=%h/.local/lib/ecoder/ecoder escuchar
Restart=always
RestartSec=3
# Al parar, el servicio cierra bien la grabación en curso.
TimeoutStopSec=15
UMask=0077

[Install]
WantedBy=graphical-session.target
E
cat > "$HOME/.local/share/applications/ecoder.desktop" <<E
[Desktop Entry]
Type=Application
Name=ecoder
Comment=Tus reuniones, transcritas y resumidas
Exec=$sitio/ecoder panel
Icon=audio-input-microphone
Categories=AudioVideo;Office;
E
systemctl --user daemon-reload
systemctl --user enable ecoder.service >/dev/null 2>&1
systemctl --user restart ecoder.service
sleep 1
"$HOME/.local/bin/ecoder" diagnostico
