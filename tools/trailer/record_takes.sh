#!/usr/bin/env bash
# Graba las tomas del tráiler (S21y, docs/39) con test/record_trailer.gd: los cuadros a 3840×2160 como PNG y el audio del
# juego como WAV, en C:\dev\trailer\takes\<toma>\ (fuera de OneDrive: pesan). Después, tools/trailer/render_trailer.py
# monta el tráiler.
# Uso, desde la carpeta del proyecto y con el editor de Godot cerrado (se abre una ventana en la pantalla 1):
#     tools/trailer/record_takes.sh             # todas
#     tools/trailer/record_takes.sh solve help  # solo las que se nombran
set -euo pipefail
cd "$(dirname "$0")/../.."

OUT="${TRAILER_DIR:-/mnt/c/dev/trailer}/takes"
TAKES=(call room solve wrong sync download window hand phone meters chaos help menu)
takes=("$@")
if [ ${#takes[@]} -eq 0 ]; then
	takes=("${TAKES[@]}")
fi
mkdir -p "$OUT"
for take in "${takes[@]}"; do
	rm -rf "${OUT:?}/$take"
	mkdir -p "$OUT/$take"
	# El Godot de Windows escribe en rutas de Windows; godot-wsl.sh traduce las que existen.
	timeout 600 ~/tools/godot-wsl.sh --path "$PWD" --write-movie "$OUT/$take/movie.avi" --fixed-fps 30 \
		-s res://test/record_trailer.gd -- "$take" "$(wslpath -m "$OUT/$take")" 3 \
		| tr -d '\r' | grep -E "SCRIPT ERROR|ERROR: .*res://|Parse Error" || true
	ffmpeg -v error -y -i "$OUT/$take/movie.avi" -vn -c:a pcm_s16le "$OUT/$take/audio.wav"
	rm -f "$OUT/$take/movie.avi"
	echo "$take: $(ls "$OUT/$take" | grep -c '\.png$') cuadros"
done
