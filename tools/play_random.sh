#!/usr/bin/env bash
# Corre la prueba al azar (test/play_random.gd) en varios procesos a la vez y junta lo que falla (sesión F1, docs/35).
# Uso, con el editor de Godot cerrado y desde cualquier carpeta:
#   tools/play_random.sh [noches] [procesos] [semilla inicial] [opciones de play_random.gd...]
# Por defecto: 200 noches, en 8 procesos, desde la semilla 1. Ejemplos:
#   tools/play_random.sh 400 12 1000            # 400 noches con semillas del 1000 al 1399
#   tools/play_random.sh 100 8 1 night=1        # solo la noche 1 (las 3 dificultades)
#   tools/play_random.sh 64 8 1 style=ideal     # solo el jugador ideal
# Cada semilla elige una noche, una dificultad y un estilo de juego, y repite siempre la misma partida: para ver una que
# falló, `-- from=<semilla> count=1`. Sale con 1 si alguna noche falla.
set -u
total="${1:-200}"
procs="${2:-8}"
start="${3:-1}"
shift 3 2>/dev/null || shift $# 2>/dev/null
extra=("$@")
project="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
godot="${GODOT:-$HOME/tools/godot-wsl.sh}"  # GODOT=otro ejecutable (por ejemplo, el de Linux)
out="$(mktemp -d)"
per=$(( (total + procs - 1) / procs ))
pids=()
for ((i = 0; i < procs; i++)); do
	from=$(( start + i * per ))
	left=$(( total - i * per ))
	count=$(( left < per ? left : per ))
	if (( count <= 0 )); then break; fi
	"$godot" --headless --fixed-fps 20 --path "$project" -s res://test/play_random.gd -- "from=$from" "count=$count" quiet=1 "${extra[@]}" \
		> "$out/part_$i.txt" 2>&1 &
	pids+=($!)
done
status=0
for pid in "${pids[@]}"; do
	wait "$pid" || status=1
done
cat "$out"/part_*.txt | tr -d '\r' | grep -E "^(FALLA|         |  |SCRIPT ERROR|ERROR: [^ ]+ resources|   at: )" | grep -v "resources still in use\|at: cleanup\|at: clear" || true
echo
summary="$(cat "$out"/part_*.txt | tr -d '\r' | grep -E "noches jugadas" | awk '{played += $1; failed += $4; won += $7} END {printf "%d %d %d", played, failed, won}')"
read -r played failed won <<< "${summary:-0 0 0}"
echo "TOTAL: $played noches, $failed con fallas, $won ganadas"
if (( played != total )); then
	echo "FALTAN NOCHES: se pidieron $total y se jugaron $played (un proceso no cargó el script o se cortó; revisa $out)"
	status=1
fi
# Con coverage=1, la cobertura de todos los procesos, sumada.
cat "$out"/part_*.txt | tr -d '\r' | grep "cobertura |" | awk '{
	line = $0; sub(/^ *cobertura \| /, "", line); n = split(line, a, ": "); value = a[n]
	key = substr(line, 1, length(line) - length(value) - 2); sum[key] += value
} END { for (key in sum) printf "  cobertura | %s: %d\n", key, sum[key] }' | sort
echo "Salida completa en $out"
exit "$status"
