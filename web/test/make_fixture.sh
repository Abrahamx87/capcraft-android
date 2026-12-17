#!/usr/bin/env bash
# Genera los medios del proyecto de prueba (no se guardan en el repo).
set -euo pipefail
d="$(dirname "$0")/fixture/proyectos/demo"
mkdir -p "$d/media" "$d/fonts"
ffmpeg -v error -y -f lavfi -i "testsrc2=size=1080x1920" -frames:v 1 "$d/media/fondo.jpg"
ffmpeg -v error -y -f lavfi -i "sine=frequency=440:duration=8" -ac 2 -ar 44100 "$d/media/tono.wav"
