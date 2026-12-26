#!/usr/bin/env bash
# Descarga las bibliotecas nativas fijadas en vendor/ y comprueba su SHA-256. Repetirlo no hace nada.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p vendor/lib vendor/include
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
bajar() { # url sha destino
  curl -fsSL --retry 3 -o "$3" "$1"
  echo "$2  $3" | sha256sum -c --quiet -
}
if [ ! -e vendor/lib/libtranscribe.so ]; then
  bajar https://github.com/handy-computer/transcribe.cpp/releases/download/v0.6.0/transcribe-native-0.6.0-linux-x86_64-cpu-vulkan.tar.gz \
    6c5825c73f98f7413c66450fabb31e9c3213434f9491356aa78e09ea8964da6d "$tmp/t.tgz"
  tar xzf "$tmp/t.tgz" -C "$tmp"; cp "$tmp"/transcribe-native-*/*.so vendor/lib/
fi
if [ ! -e vendor/catalog.db ]; then
  bajar https://github.com/handy-computer/transcribe.cpp/releases/download/v0.6.0/catalog.db \
    b358236ef3a5d44a1a8eed747c0f25d05272a17755ca7d460e26f9c9d22b933e "$tmp/catalog.db"
  mv "$tmp/catalog.db" vendor/
fi
if [ ! -e vendor/lib/libsherpa-onnx-c-api.so ]; then
  bajar https://github.com/k2-fsa/sherpa-onnx/releases/download/v1.13.8/sherpa-onnx-v1.13.8-linux-x64-shared-no-tts-lib.tar.bz2 \
    bf2d998c8b07012cd5098f3b92673bc1333fd9b927767d7cb664be8190d8bc0b "$tmp/s.tbz"
  tar xjf "$tmp/s.tbz" -C "$tmp"; cp "$tmp"/sherpa-onnx-*/lib/{libsherpa-onnx-c-api,libonnxruntime}.so vendor/lib/
fi
if [ ! -e vendor/huella.onnx ]; then
  bajar https://github.com/k2-fsa/sherpa-onnx/releases/download/speaker-recongition-models/wespeaker_en_voxceleb_resnet34_LM.onnx \
    ce2c5db3fb2c438f1d58de35577c951bc27ea0d41ef74968de4a480a1a59e39b "$tmp/h.onnx"
  mv "$tmp/h.onnx" vendor/huella.onnx
fi
# Blood solo enlaza bibliotecas que estén dentro del paquete, y no acepta enlaces simbólicos: van como enlaces duros.
mkdir -p asr/lib
for b in transcribe sherpa-onnx-c-api onnxruntime ggml ggml-base; do ln -f "vendor/lib/lib$b.so" asr/lib/; done
