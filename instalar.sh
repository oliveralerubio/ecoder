#!/usr/bin/env bash
# Compila e instala ecoder para este usuario. Repetirlo actualiza.
#   ./instalar.sh omarchy   añade los atajos y el indicador de la barra (la primera instalación lo pregunta)
#   ./instalar.sh quitar    lo retira y conserva los datos
set -euo pipefail
cd "$(dirname "$0")"
sitio="$HOME/.local/lib/ecoder"
conf="${XDG_CONFIG_HOME:-$HOME/.config}"
unidades="$conf/systemd/user"
atajos="$conf/hypr/bindings.lua"; [ -e "$atajos" ] || atajos="$conf/hypr/bindings.conf"
barra="$conf/omarchy/plugins/ecoder.grabando"

# Un atajo que ya se usa no se toca.
atajo() { # modmask tecla nombre orden
  local usado mods=""
  usado=$(hyprctl binds -j | jq -r --argjson m "$1" --arg k "$2" 'first(.[] | select(.modmask == $m and (.key | ascii_upcase) == $k and .submap == "")) | if .description == "" then "otra orden" else .description end')
  [ "$1" = 0 ] || mods="SUPER + ALT + "
  if [ -n "$usado" ]; then echo "$mods$2 ya se usa («$usado»): no se cambia."; return; fi
  case "$atajos" in
    *.lua) printf 'o.bind("%s", "%s", os.getenv("HOME") .. "/.local/bin/%s") -- ecoder\n' "$mods$2" "$3" "$4" >> "$atajos" ;;
    *) printf 'bindd = %s, %s, %s, exec, ~/.local/bin/%s # ecoder\n' "${mods:+SUPER ALT}" "$2" "$3" "$4" >> "$atajos" ;;
  esac
  echo "$mods$2: $3"
}
omarchy() {
  if [ -e "$atajos" ] && hyprctl binds -j >/dev/null 2>&1; then
    # Por si el archivo no acaba en salto de línea.
    [ -z "$(tail -c1 "$atajos")" ] || echo >> "$atajos"
    atajo 0 F10 "Grabar reunión (ecoder)" ecoder
    atajo 72 M "Reuniones (ecoder)" "ecoder panel"
  else
    echo "Sin atajos: hace falta una sesión de Hyprland abierta."
  fi
  if command -v omarchy-plugin-enable >/dev/null; then
    mkdir -p "$barra"; cp barra/* "$barra/"
    omarchy-shell shell rescanPlugins >/dev/null || true
    # Al ver archivos nuevos la barra se recarga y tarda unos segundos en contestar.
    local n=0
    until omarchy-plugin-enable ecoder.grabando --section centerEnd 2>/dev/null; do
      n=$((n + 1)); [ $n -lt 15 ] || { echo "La barra no contesta. Actívalo luego con: omarchy plugin enable ecoder.grabando"; return; }
      sleep 1
    done
  else
    echo "Sin indicador en la barra: necesita Omarchy 4."
  fi
}
if [ "${1:-}" = omarchy ]; then omarchy; exit; fi
if [ "${1:-}" = quitar ]; then
  systemctl --user disable --now ecoder.service 2>/dev/null || true
  rm -f "$unidades/ecoder.service" "$HOME/.local/bin/ecoder" "$HOME/.local/share/applications/ecoder.desktop"
  rm -rf "$sitio"
  [ ! -e "$atajos" ] || sed -i --follow-symlinks -E '/(--|#) ecoder$/d' "$atajos"
  if [ -e "$barra" ]; then
    omarchy-shell shell setPluginEnabled ecoder.grabando false >/dev/null || true
    rm -rf "$barra"; omarchy-shell shell rescanPlugins >/dev/null || true
  fi
  systemctl --user daemon-reload
  echo "ecoder retirado. Tus reuniones siguen en ~/.local/share/ecoder."
  exit
fi
if [ "$(uname -m)" != x86_64 ] || ! grep -qw avx2 /proc/cpuinfo; then
  echo "ecoder necesita un procesador x86-64 con AVX2 (Intel o AMD desde 2013-2015). En ARM no funciona." >&2; exit 1
fi
faltan=()
for p in curl ffmpeg notify-send:libnotify clang bwrap:bubblewrap jq bsdtar:libarchive gio:glib2; do command -v "${p%:*}" >/dev/null || faltan+=("${p#*:}"); done
if [ ${#faltan[@]} -gt 0 ]; then
  echo "Falta: ${faltan[*]}" >&2
  command -v pacman >/dev/null || exit 1
  sudo pacman -S --needed "${faltan[@]}"
fi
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
[ -e "$sitio" ] && primera="" || primera=1
# Antes se llamaban trabajos.
if [ -d "$conf/ecoder/trabajos" ] && [ ! -e "$conf/ecoder/proyectos" ]; then
  mv "$conf/ecoder/trabajos" "$conf/ecoder/proyectos"
  [ ! -e "$conf/ecoder/proyectos/general.toml" ] || sed -i -E 's/^areas( *=)/carpeta\1/' "$conf/ecoder/proyectos/general.toml"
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
if [ -n "$primera" ]; then
  echo "La primera reunión tarda más: descarga los modelos que falten. Para bajar ya el principal: ecoder modelos descargar cohere-transcribe-2.0"
  if [ -t 0 ] && [ -e "$atajos" ]; then
    read -rp "¿Añado F10 para grabar, SUPER+ALT+M para la ventana y el indicador de la barra? [S/n] " r
    case "$r" in [nN]*) echo "Cuando quieras: ./instalar.sh omarchy" ;; *) omarchy ;; esac
  else
    echo "Atajos e indicador de la barra: ./instalar.sh omarchy"
  fi
fi
