extends Control
## Pantalla del final de la noche (Plan 5): dice si se ganó o se perdió y por qué. Si murió un amigo,
## explica la solicitud (EndingText). Aparece de a poco, para que se alcance a ver cómo quedó el
## escritorio, y tapa todo porque la noche ya terminó.
## Desde el Plan 8, al ganar es el resumen entre noches (diseño §5) y su botón empieza la noche siguiente; al
## perder, se reintenta la noche. Siempre se puede volver al menú. Al ganar la noche 5, solo queda el menú.
## Desde el Plan 9.9, al ganar una noche de la 1 a la 5 muestra su nota (NightGrade).
## Desde S21aa (pedido de Benja: la victoria se sentía blanda), al ganar una noche de la 1 a la 5 es un momento de alivio,
## como el resumen de Cuphead: sin marco, el cuarto ya en silencio y el fondo que se aclara como un amanecer, a la
## izquierda aparecen en orden lo que duró la noche, la espera, las vidas y los videos, cada valor contando y con los
## rombos de sus puntos, y después, a la derecha, el medallón de la nota sale de la oscuridad. Al final aparecen lo que
## viene y los botones. Un clic o una tecla la salta. La derrota y el final del tutorial siguen con el marco.

## Se eligió volver a jugar la noche.
signal retry_pressed
## Se eligió empezar la noche siguiente.
signal next_pressed
## Se eligió volver al menú principal.
signal menu_pressed
## Terminó (o se saltó) la secuencia de la victoria: se ven lo que viene y los botones.
signal reveal_finished

const EndingText := preload("res://scripts/core/ending_text.gd")
const FriendRequest := preload("res://scripts/core/friend_request.gd")
const NightState := preload("res://scripts/core/night_state.gd")
const NightResults := preload("res://scripts/core/night_results.gd")

## Los botones (ui.csv). END_NEXT lleva {night}.
const RETRY_KEY := "END_RETRY"
const NEXT_KEY := "END_NEXT"
const MENU_KEY := "END_MENU"
## Lo de la victoria (ui.csv): el número de la noche (lleva {night}), el nombre de cada línea y el valor de la espera
## (lleva {seconds} y {goal}).
const NIGHT_KEY := "END_NIGHT_LABEL"
const TIME_KEY := "END_STAT_TIME"
const WAIT_KEY := "END_STAT_WAIT"
const WAIT_VALUE_KEY := "END_STAT_WAIT_VALUE"
const LIVES_KEY := "END_STAT_LIVES"
const CONTENT_KEY := "END_STAT_CONTENT"
## Segundos que tarda en aparecer.
const FADE_SECONDS := 1.5
## El ancho de la columna: con marco (la derrota y el tutorial) o sin él (la victoria).
const FRAMED_WIDTH := 640.0
const RESULTS_WIDTH := 880.0

## Los tiempos de la secuencia de la victoria, en segundos: cuándo aparece la primera línea, lo que tarda cada valor en
## contar, entre un rombo y otro, entre una línea y la siguiente, el silencio antes del medallón, lo que tarda en quedar
## quieto y lo que tardan en aparecer lo que viene y los botones.
const FIRST_LINE_AT := 1.3
const COUNT_SECONDS := 0.55
const PIP_GAP := 0.17
const LINE_GAP := 0.32
const MEDAL_PAUSE := 0.6
const MEDAL_SECONDS := 1.3
const OUTRO_SECONDS := 0.8
## Lo que tarda el amanecer en aclararse del todo.
const DAWN_SECONDS := 6.0
## Lo menos que pasa entre 2 tics del conteo, en milisegundos.
const TICK_GAP_MS := 45
## El medallón cae estos píxeles al aparecer, y la pantalla tiembla estos.
const MEDAL_DROP := 14.0
## Cuántas veces se agranda el medallón: entero, para que cada píxel del arte quede parejo (pedido de Benja, 28-nov).
const MEDAL_SCALE := 7
const SHAKE_PIXELS := 2.0

## Los medallones de Benja (art/sprites/medallion_sprite.aseprite, 28-nov): un cuadro de 36×36 por nota, con su tag
## (S, A, B y C). Se ven a ×MEDAL_SCALE, lo más grande que cabe (pedido de Benja: son pocos píxeles).
@export var medal_frames: SpriteFrames
## El color del metal de cada nota: los rombos llenos, el nombre de la nota y el resplandor.
@export var metal_colors: Dictionary[String, Color] = {}
## Qué tan fuerte es el resplandor detrás del medallón, de 0 a 1.
@export_range(0.0, 1.0) var glow_alpha := 0.45

## Sin el brillo que cruza el medallón (opción "Reducir destellos").
var reduce_flashes := false

var _results: NightResults
## Los medallones ya copiados de medal_frames, por nota.
var _medal_textures: Dictionary[String, Texture2D] = {}
var _revealing := false
var _medal_landed := false
var _last_tick_ms := -TICK_GAP_MS
## La secuencia, el aparecer del medallón, el amanecer y el aparecer de la pantalla.
var _reveal: Tween
var _medal_tween: Tween
var _dawn_tween: Tween
var _fade_tween: Tween
var _shake_tween: Tween

@onready var _box: VBoxContainer = $Center/Box
@onready var _kicker: Label = $Center/Box/Kicker
@onready var _title: Label = $Center/Box/Title
@onready var _results_box: HBoxContainer = $Center/Box/Results
@onready var _rows: Array[Node] = [$Center/Box/Results/Stats/Time, $Center/Box/Results/Stats/Wait,
		$Center/Box/Results/Stats/Lives, $Center/Box/Results/Stats/Content]
@onready var _medal: TextureRect = $Center/Box/Results/Medal/Sprite
@onready var _glow: ColorRect = $Center/Box/Results/Medal/Glow
@onready var _caption: Label = $Center/Box/Results/Medal/Caption
@onready var _dawn: ColorRect = $Dawn
@onready var _body: RichTextLabel = $Center/Box/Body
@onready var _buttons: HBoxContainer = $Center/Box/Buttons
@onready var _retry: Button = $Center/Box/Buttons/Retry
@onready var _next: Button = $Center/Box/Buttons/Next
@onready var _menu: Button = $Center/Box/Buttons/Menu
@onready var _stat_sound: AudioStreamPlayer = $Sounds/Stat
@onready var _tick_sound: AudioStreamPlayer = $Sounds/Tick
@onready var _pip_sound: AudioStreamPlayer = $Sounds/Pip
@onready var _medal_sound: AudioStreamPlayer = $Sounds/Medal
@onready var _dawn_sound: AudioStreamPlayer = $Sounds/Dawn
## Dónde queda quieto el medallón.
@onready var _medal_rest: Vector2 = _medal.position


func _ready() -> void:
	hide()
	_retry.text = tr(RETRY_KEY)
	_menu.text = tr(MENU_KEY)
	_retry.pressed.connect(retry_pressed.emit)
	_next.pressed.connect(next_pressed.emit)
	_menu.pressed.connect(menu_pressed.emit)
	_dawn.resized.connect(_fit_dawn)
	_fit_dawn()


## Durante la secuencia de la victoria, un clic o una tecla la salta.
func _input(event: InputEvent) -> void:
	if not _revealing or not visible:
		return
	var pressed: bool = (event is InputEventMouseButton and event.pressed) \
			or (event is InputEventKey and event.pressed and not event.echo)
	if pressed:
		skip_reveal()
		get_viewport().set_input_as_handled()


## Muestra cómo terminó la noche `night_number`. `friend_names` son los nombres de los amigos, en orden, y
## `new_pages`, los nombres de las páginas que el cuaderno suma la noche siguiente, y `unlocked`, los de las dificultades
## que se desbloquean al ganar la última noche.
func show_ending(ending: NightState.Ending, state: NightState, fatal_request: FriendRequest,
		friend_names: Array[String], night_number := 1, new_pages: Array[String] = [],
		unlocked: Array[String] = []) -> void:
	_stop_tweens()
	var won := ending == NightState.Ending.WON
	# La nota y su secuencia, solo al ganar una noche de la 1 a la 5 (Plan 9.9 y S21aa).
	var graded := won and night_number >= 1
	_kicker.visible = graded
	_results_box.visible = graded
	_dawn.visible = graded
	_box.framed = not graded
	_box.custom_minimum_size.x = RESULTS_WIDTH if graded else FRAMED_WIDTH
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if graded else HORIZONTAL_ALIGNMENT_LEFT
	if won:
		_title.text = EndingText.won_title(night_number, tr, state.clock_text())
		if graded:
			_kicker.text = tr(NIGHT_KEY).format({"night": night_number})
			_body.text = EndingText.outlook(night_number, new_pages, tr, unlocked)
		else:
			_body.text = EndingText.summary(night_number, state, new_pages, tr, unlocked)
	else:
		_title.text = EndingText.title(ending, tr)
		_body.text = EndingText.body(ending, state, fatal_request, friend_names, tr)
	_retry.visible = not won
	_next.visible = won and night_number < EndingText.LAST_NIGHT
	_next.text = tr(NEXT_KEY).format({"night": night_number + 1})
	modulate.a = 0.0
	show()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, ^"modulate:a", 1.0, FADE_SECONDS)
	if graded:
		_prepare(NightResults.new(state))
		_start_reveal()
	else:
		_set_outro(1.0)


## El medallón de la nota `grade`, como una textura suelta: el cuadro de su tag en medal_frames viene recortado de la hoja
## (un AtlasTexture), y el brillo del shader cuenta los píxeles de la textura que recibe. Null si no hay medallón.
func medal_texture(grade: String) -> Texture2D:
	if medal_frames == null or not medal_frames.has_animation(grade):
		return null
	if not _medal_textures.has(grade):
		var image := medal_frames.get_frame_texture(grade, 0).get_image()
		image.convert(Image.FORMAT_RGBA8)
		_clear_outer_black(image)
		_medal_textures[grade] = ImageTexture.create_from_image(image)
	return _medal_textures[grade]


## El medallón de Benja trae debajo una capa negra que llena el cuadro: adentro es el negro de los detalles, pero en las
## esquinas, fuera del medallón, se vería como un cuadrado. Se vuelve transparente solo el negro que toca el borde del
## cuadro (relleno por inundación desde los bordes); el de adentro, rodeado de metal, se queda.
static func _clear_outer_black(image: Image) -> void:
	var width := image.get_width()
	var height := image.get_height()
	var pending: Array[Vector2i] = []
	for x in width:
		pending.append(Vector2i(x, 0))
		pending.append(Vector2i(x, height - 1))
	for y in height:
		pending.append(Vector2i(0, y))
		pending.append(Vector2i(width - 1, y))
	while not pending.is_empty():
		var point: Vector2i = pending.pop_back()
		if point.x < 0 or point.y < 0 or point.x >= width or point.y >= height:
			continue
		var color := image.get_pixelv(point)
		if color.a < 1.0 or color.r > 0.0 or color.g > 0.0 or color.b > 0.0:
			continue
		image.set_pixelv(point, Color(0.0, 0.0, 0.0, 0.0))
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			pending.append(point + step)


## Está mostrando la secuencia de la victoria.
func is_revealing() -> bool:
	return _revealing


## La nota que muestra el medallón ("" si no hay).
func grade() -> String:
	return _results.grade if _results != null else ""


## Termina la secuencia de la victoria de una vez: todas las líneas completas, el medallón quieto, el amanecer, lo que
## viene y los botones.
func skip_reveal() -> void:
	if not _revealing:
		return
	_reveal.kill()
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	modulate.a = 1.0
	for row: Node in _rows:
		row.finish()
	if not _medal_landed:
		_land_medal()
	if _medal_tween != null and _medal_tween.is_valid():
		_medal_tween.custom_step(MEDAL_SECONDS * 2.0)
	if _dawn_tween != null and _dawn_tween.is_valid():
		_dawn_tween.custom_step(DAWN_SECONDS)
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	_finish_reveal(0.0)


## Prepara la victoria con `results`, todavía oculta: las líneas, el medallón de su nota y su metal.
func _prepare(results: NightResults) -> void:
	_results = results
	var color: Color = metal_colors.get(results.grade, Color.WHITE)
	var wait_value := func(value: int) -> String:
		return tr(WAIT_VALUE_KEY).format({"seconds": value, "goal": results.wait_goal})
	var lives_value := func(value: int) -> String: return "%d/%d" % [value, results.lives_max]
	var videos_value := func(value: int) -> String: return "%d/%d" % [value, results.quota]
	_rows[0].setup(tr(TIME_KEY), results.seconds, NightResults.clock)
	_rows[1].setup(tr(WAIT_KEY), results.wait, wait_value, results.wait_points, color)
	_rows[2].setup(tr(LIVES_KEY), results.lives, lives_value, results.life_points, color)
	_rows[3].setup(tr(CONTENT_KEY), results.videos, videos_value)
	_medal.texture = medal_texture(results.grade)
	_medal.visible = false
	_medal.position = _medal_rest
	_medal_material().set_shader_parameter(&"light", 0.0)
	_medal_material().set_shader_parameter(&"sweep", -1.0)
	_caption.text = EndingText.grade_title(results.grade, tr)
	_caption.add_theme_color_override(&"font_color", color)
	_caption.modulate.a = 0.0
	var glow := _glow.material as ShaderMaterial
	glow.set_shader_parameter(&"inner_color", Color(color, glow_alpha))
	glow.set_shader_parameter(&"strength", 0.0)
	(_dawn.material as ShaderMaterial).set_shader_parameter(&"strength", 0.0)
	_medal_landed = false
	_set_outro(0.0)


## Arma la secuencia: el amanecer que se aclara todo el rato y, en orden, cada línea (aparece con un golpe, su valor
## cuenta y se llenan sus rombos), un silencio, el medallón y, al final, lo que viene y los botones.
func _start_reveal() -> void:
	_revealing = true
	_dawn_tween = create_tween()
	_dawn_tween.tween_property(_dawn.material, ^"shader_parameter/strength", 1.0, DAWN_SECONDS) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_reveal = create_tween()
	_reveal.tween_interval(FIRST_LINE_AT)
	for row: Node in _rows:
		_reveal.tween_callback(_show_line.bind(row))
		_reveal.tween_method(_count_line.bind(row), 0.0, 1.0, COUNT_SECONDS)
		for index in maxi(row.points, 0):
			_reveal.tween_interval(PIP_GAP)
			_reveal.tween_callback(_fill_pip.bind(row, index))
		_reveal.tween_interval(LINE_GAP)
	_reveal.tween_interval(MEDAL_PAUSE)
	_reveal.tween_callback(_land_medal)
	_reveal.tween_interval(MEDAL_SECONDS)
	_reveal.tween_callback(_finish_reveal.bind(OUTRO_SECONDS))


func _show_line(row: Node) -> void:
	row.reveal()
	_stat_sound.play()


## Un tic por cada número que cambia, sin amontonarlos.
func _count_line(progress: float, row: Node) -> void:
	if not row.show_count(progress):
		return
	var now := Time.get_ticks_msec()
	if now - _last_tick_ms < TICK_GAP_MS:
		return
	_last_tick_ms = now
	_tick_sound.pitch_scale = randf_range(0.94, 1.08)
	_tick_sound.play()


## Cada rombo suena un poco más agudo que el anterior.
func _fill_pip(row: Node, index: int) -> void:
	if row.fill_pip(index):
		_pip_sound.pitch_scale = 1.0 + 0.07 * index
		_pip_sound.play()


## El medallón sale de la oscuridad: cae un poco mientras se ilumina hasta su metal, con el resplandor detrás y un golpe
## que hace temblar la pantalla; después lo cruza un brillo y aparece el nombre de la nota.
func _land_medal() -> void:
	_medal_landed = true
	_medal.visible = true
	_medal.position = _medal_rest - Vector2(0.0, MEDAL_DROP)
	_medal_sound.play()
	var material := _medal_material()
	_medal_tween = create_tween().set_parallel()
	_medal_tween.tween_property(material, ^"shader_parameter/light", 1.0, 0.45).set_ease(Tween.EASE_OUT)
	_medal_tween.tween_property(_medal, ^"position", _medal_rest, 0.35) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_medal_tween.tween_property(_glow.material, ^"shader_parameter/strength", 1.0, 0.7).set_ease(Tween.EASE_OUT)
	_medal_tween.tween_property(_caption, ^"modulate:a", 1.0, 0.4).set_delay(0.35)
	if not reduce_flashes:
		_medal_tween.tween_property(material, ^"shader_parameter/sweep", 1.15, 0.7).from(-0.15).set_delay(0.5)
	_shake_tween = create_tween()
	for offset: Vector2 in [Vector2(SHAKE_PIXELS, 0.0), Vector2(-SHAKE_PIXELS, SHAKE_PIXELS * 0.5),
			Vector2(SHAKE_PIXELS * 0.5, -SHAKE_PIXELS * 0.5), Vector2.ZERO]:
		_shake_tween.tween_property(self, ^"position", offset, 0.045)


## Termina la secuencia: suena el alivio y aparecen lo que viene y los botones en `seconds`.
func _finish_reveal(seconds: float) -> void:
	_revealing = false
	if _shake_tween == null or not _shake_tween.is_running():
		position = Vector2.ZERO
	_dawn_sound.play()
	if seconds <= 0.0:
		_set_outro(1.0)
	else:
		create_tween().tween_method(_set_outro, 0.0, 1.0, seconds)
	reveal_finished.emit()


## Qué tanto se ven lo que viene y los botones, de 0 a 1.
func _set_outro(alpha: float) -> void:
	_body.modulate.a = alpha
	_buttons.modulate.a = alpha


func _medal_material() -> ShaderMaterial:
	return _medal.material as ShaderMaterial


## La trama del amanecer va en píxeles del arte.
func _fit_dawn() -> void:
	(_dawn.material as ShaderMaterial).set_shader_parameter(&"art_size", _dawn.size)


func _stop_tweens() -> void:
	for tween: Tween in [_reveal, _medal_tween, _dawn_tween, _fade_tween, _shake_tween]:
		if tween != null and tween.is_valid():
			tween.kill()
	_revealing = false
	position = Vector2.ZERO
