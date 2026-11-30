#!/usr/bin/env bash
# Exporta el arte del título (S22, 30 de noviembre) a la resolución elegida por Benja, sin suavizar (vecino más cercano):
#   - titulo_x4.png (5120×2880) y portada_<a|b>_x4.png (2520×2000, la proporción de la portada de itch.io), y sus
#     originales a escala 1 en la carpeta x1/;
#   - titulo_x2.gif (2560×1440) y portada_a_x2.gif (1260×1000): un loop sin cortes con una ráfaga de viento.
# Usa test/capture_title_art.gd y test/record_title_art.gd (con ventana; el editor de Godot cerrado).
# Uso, desde la carpeta del proyecto: tools/export_title_art.sh [carpeta de Windows, por defecto C:\dev\capturas\titulo_final]
set -euo pipefail
cd "$(dirname "$0")/.."

OUT_WIN="${1:-C:\\dev\\capturas\\titulo_final}"
OUT="$(wslpath -u "$OUT_WIN")"
PNG_SCALE=4
GIF_SCALE=2
GIFS=(titulo a)
mkdir -p "$OUT/x1"
TMP_WIN="C:\\dev\\capturas\\_titulo_cuadros"
TMP="$(wslpath -u "$TMP_WIN")"

# Las imágenes a escala 1, y agrandadas.
timeout 150 ~/tools/godot-wsl.sh --path "$PWD" --resolution 1280x720 -s res://test/capture_title_art.gd -- "$OUT_WIN\\x1" \
	> /dev/null 2>&1
/usr/bin/python3 - "$OUT" "$PNG_SCALE" <<'EOF'
import sys
from pathlib import Path
from PIL import Image
out, scale = Path(sys.argv[1]), int(sys.argv[2])
for source in sorted((out / "x1").glob("*.png")):
    if source.stem.endswith("_lista"):
        continue
    image = Image.open(source)
    image.resize((image.width * scale, image.height * scale), Image.NEAREST).save(out / f"{source.stem}_x{scale}.png")
    print(out / f"{source.stem}_x{scale}.png", image.width * scale, "×", image.height * scale)
EOF

# Los GIF: se graban los cuadros y se arman con una paleta exacta (el arte tiene pocos colores) y sin trama.
for framing in "${GIFS[@]}"; do
	rm -rf "$TMP"
	mkdir -p "$TMP"
	frames=$(timeout 150 ~/tools/godot-wsl.sh --path "$PWD" --resolution 1280x720 --fixed-fps 50 \
		--write-movie "$TMP_WIN\\cuadro.png" -s res://test/record_title_art.gd -- "$framing" 2>&1 \
		| tr -d '\r' | sed -n 's/^CUADROS=//p')
	# El loop empieza en el primer cuadro distinto del primero: el comienzo de la ráfaga.
	start=$(/usr/bin/python3 - "$TMP" <<'EOF'
import sys
from pathlib import Path
from PIL import Image, ImageChops
frames = sorted(Path(sys.argv[1]).glob("cuadro*.png"))
first = Image.open(frames[0]).convert("RGB")
for index, path in enumerate(frames[1:], 1):
    if ImageChops.difference(first, Image.open(path).convert("RGB")).getbbox():
        print(index)
        break
EOF
)
	if [ "$framing" = "titulo" ]; then
		crop="crop=1280:720:0:0"
		name="titulo"
	else
		rect=$(/usr/bin/python3 -c "
import re,sys
text=open('test/title_covers.gd').read()
m=re.search(r'\"$framing\": \{\"from\": Vector2i\((\d+), (\d+)\)', text)
print(m.group(1), m.group(2))")
		read -r x y <<< "$rect"
		crop="crop=630:500:$x:$y"
		name="portada_$framing"
	fi
	# En 2 pasadas: la paleta (a escala 1, que tiene los mismos colores) y después el GIF agrandado.
	ffmpeg -v error -y -framerate 50 -start_number "$start" -i "$TMP/cuadro%08d.png" -frames:v "$frames" \
		-vf "$crop,palettegen=max_colors=256:stats_mode=full:reserve_transparent=0" -update 1 "$TMP/paleta.png"
	ffmpeg -v error -y -framerate 50 -start_number "$start" -i "$TMP/cuadro%08d.png" -i "$TMP/paleta.png" -frames:v "$frames" \
		-lavfi "[0:v]$crop,scale=iw*$GIF_SCALE:ih*$GIF_SCALE:flags=neighbor[v];[v][1:v]paletteuse=dither=none" \
		-loop 0 "$OUT/${name}_x$GIF_SCALE.gif"
	echo "$OUT/${name}_x$GIF_SCALE.gif ($frames cuadros, $(awk "BEGIN{print $frames/50}") s)"
done
rm -rf "$TMP"
