extends SceneTree
## Graba el audio del menú de S21x para medir el volumen de cada sonido (no es una prueba). Acorta las esperas para que
## en 45 s pasen glitches cortos, glitches largos y presencias, e imprime cuándo empieza cada cosa.
## Uso: timeout 300 ~/tools/godot-wsl.sh --headless --write-movie C:/dev/capturas/s21x/menu.avi --fixed-fps 10 \
##     --path "$PWD" -s res://test/record_s21x_menu.gd

const MENU := preload("res://scenes/menu/main_menu.tscn")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const SECONDS := 45.0

var _menu: Control
var _vhs: Node
var _now := 0.0
var _had := [false, false, false]


func _initialize() -> void:
	_menu = MENU.instantiate()
	_menu.use_game_state = false
	root.add_child(_menu)
	_menu.setup(-1, GameSettings.new())
	_vhs = _menu.get_node("Vhs")
	_vhs.glitch_gap = Vector2(2.0, 4.0)
	_vhs.burst_gap = Vector2(5.0, 7.0)
	_vhs.presence_gap = Vector2(2.0, 3.0)
	_vhs.setup(9)


func _process(delta: float) -> bool:
	_now += delta
	var has := [_vhs.haunt.glitch_left > 0.0, _vhs.haunt.burst_left > 0.0, _vhs.haunt.has_presence()]
	for index in 3:
		if has[index] and not _had[index]:
			print("EVENTO %.2f %s %s" % [_now, ["glitch", "rafaga", "presencia"][index],
					_vhs.haunt.presence_sound if index == 2 else ""])
	_had = has
	return _now >= SECONDS
