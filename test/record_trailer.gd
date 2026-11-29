extends SceneTree
## Graba las tomas del tráiler (S21y, docs/39). No es una prueba: lo corre tools/trailer/record_takes.sh, y
## tools/trailer/render_trailer.py monta el tráiler con ellas.
## La ventana no puede ser más grande que la pantalla, así que el juego se dibuja en un SubViewport fuera de pantalla, a
## 1280×720 por `escala` (3 = 3840×2160, para que los zooms de la edición queden nítidos), y cada cuadro se guarda como
## PNG. El audio lo graba el Movie Maker (--write-movie, con --fixed-fps 30): el cuadro n de los PNG es el instante n/30
## del audio. Cada toma deja además marks.json: los momentos y los rectángulos (en el escritorio de 1280×720) que la
## edición usa para saber dónde hacer zoom y dónde suenan los clics.
## Uso: ~/tools/godot-wsl.sh --path "$PWD" --write-movie <toma>.avi --fixed-fps 30 -s res://test/record_trailer.gd \
##     -- <toma> <carpeta de cuadros> [escala]
## Las tomas: call, room, solve, wrong, sync, download, window, hand, phone, meters, chaos, help y menu.

const DESK := preload("res://scenes/desk/desk.tscn")
const MENU := preload("res://scenes/menu/main_menu.tscn")
const ChatMessage := preload("res://scripts/core/chat_message.gd")
const GameSettings := preload("res://scripts/core/game_settings.gd")
const MessageBuilder := preload("res://scripts/core/message_builder.gd")
const NightState := preload("res://scripts/core/night_state.gd")
const RuleEvaluator := preload("res://scripts/core/rule_evaluator.gd")

## La flecha del cursor: # el borde y o el relleno (la misma de los videos del tutorial).
const CURSOR: Array[String] = [
	"#",
	"##",
	"#o#",
	"#oo#",
	"#ooo#",
	"#oooo#",
	"#ooooo#",
	"#oooooo#",
	"#ooooooo#",
	"#oooo#####",
	"#oo#oo#",
	"#o# #oo#",
	"##  #oo#",
	"#    #oo#",
	"     #oo#",
	"      ##",
]

## Las entradas del PC (León, Gonzalo y Agustín), en el escritorio de 1280×720: son Node2D, sin rectángulo propio.
const ENTRY_RECTS: Array[Rect2] = [Rect2(516, 452, 246, 28), Rect2(516, 492, 246, 28), Rect2(516, 532, 246, 28)]

## La tabla de reglas del cuaderno abierto, en el escritorio de 1280×720 (medida en la toma "solve").
const TABLE_CONDITION_X := 985.0
const TABLE_FIRST_ROW_Y := 508.0
const TABLE_ROW_STEP := 25.0
const TABLE_FIRST_COLUMN_X := 1128.0
const TABLE_COLUMN_STEP := 24.0

var _viewport: SubViewport
var _frames_dir := ""
var _frame := 0
var _capturing := false
var _marks: Array = []
var _cursor: Sprite2D
var _tickers: Array[Callable] = []
var _desk: Node2D
var _manager: Node
var _chat: Control
var _messages: Array = []


func _initialize() -> void:
	_record.call_deferred()


func _record() -> void:
	var args := OS.get_cmdline_user_args()
	var take: String = args[0]
	_frames_dir = args[1]
	var scale := int(args[2]) if args.size() > 2 else 3
	DirAccess.make_dir_recursive_absolute(_frames_dir)
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1280, 720) * scale
	_viewport.size_2d_override = Vector2i(1280, 720)
	_viewport.size_2d_override_stretch = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_viewport.snap_2d_transforms_to_pixel = true
	_viewport.snap_2d_vertices_to_pixel = true
	root.add_child(_viewport)
	var preview := TextureRect.new()
	preview.texture = _viewport.get_texture()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.size = Vector2(1280, 720)
	root.add_child(preview)
	_cursor = _make_cursor()
	RenderingServer.frame_post_draw.connect(_save_frame)
	process_frame.connect(_tick)
	_capturing = true
	match take:
		"call":
			await _take_call()
		"room":
			await _take_room()
		"solve":
			await _take_solve()
		"wrong":
			await _take_wrong()
		"sync":
			await _take_sync()
		"download":
			await _take_download()
		"window":
			await _take_window()
		"hand":
			await _take_hand()
		"phone":
			await _take_phone()
		"meters":
			await _take_meters()
		"chaos":
			await _take_chaos()
		"help":
			await _take_help()
		"menu":
			await _take_menu()
	_capturing = false
	var file := FileAccess.open(_frames_dir.path_join("marks.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"take": take, "frames": _frame, "fps": 30, "marks": _marks}, "\t"))
	file.close()
	quit()


# --- Tomas ---------------------------------------------------------------------------------------------------------


## La llamada grupal de la noche 1: el vlog empieza.
func _take_call() -> void:
	_setup_desk(1, 5, true)
	await _wait(0.6)
	_desk.get_node("DeskPlane/Entries").get_child(0).pressed.emit()
	_mark("call_open", _chat.get_global_rect())
	for index in 12:
		await _wait(1.0)
		var views: Array = _chat.call_views()
		if not views.is_empty():
			_mark("call_line_%d" % views.size(), (views[-1] as Control).get_global_rect())


## El cuarto de noche, con una ráfaga de viento desde el comienzo.
func _take_room() -> void:
	_setup_desk(1, 3)
	_desk.get_node("Wind").setup(_manager.catalog.balance, 3, true)
	_mark("start")
	await _wait(9.0)


## León pide ayuda: se pregunta, se identifica a la criatura, se abre su página y se responde bien.
func _take_solve() -> void:
	_setup_desk(1, 11)
	_cursor.position = Vector2(900, 650)
	await _wait(0.8)
	var request: RefCounted = _manager.start_request(0)
	_mark("alarm")
	var entry: Node = _desk.get_node("DeskPlane/Entries").get_child(0)
	await _wait(0.3)
	_mark("entry_leon", ENTRY_RECTS[0])
	await _wait(1.6)
	await _click_at(ENTRY_RECTS[0].get_center(), 0.7)
	entry.pressed.emit()
	await _wait(0.2)
	_mark("first_message", _last_view(0))
	await _wait(2.0)
	# Pregunta lo que se ve y, si hace falta, otra categoría con la otra característica.
	var categories: Array = []
	for clue: TraitData in request.traits:
		if not categories.has(clue.category):
			categories.append(clue.category)
	for category: int in categories:
		var button: Control = _chat._question_buttons[category]
		await _click_at(button.get_global_rect().get_center(), 0.6)
		_mark("question", button.get_global_rect())
		_chat._on_question_pressed(category)
		await _wait(0.2)
		_mark("answer_message", _last_view(0))
		await _wait(2.2)
	# Marca las dos características, como el jugador.
	for clue: TraitData in request.traits:
		var message := _message_with_clue(clue.id)
		if message == null:
			continue
		var view := _view_of(0, message)
		var target := view.get_center() if view != Rect2() else Vector2(220, 300)
		await _click_at(target, 0.5)
		_manager.click_clue(message, clue.id)
		_mark("clue", view)
		await _wait(0.5)
	_mark("thinking", _chat._entity_button.get_global_rect())
	await _wait(2.4)
	_mark("name", _chat._entity_button.get_global_rect())
	await _wait(0.8)
	await _click_at(_chat._entity_button.get_global_rect().get_center(), 0.6)
	_chat._on_entity_pressed()
	await _wait(0.3)
	var notebook: Control = _desk.get_node("UI/NotebookPanel")
	_mark("notebook", notebook.get_global_rect())
	var page: RefCounted = _desk.notebook_memory.page_for(0)
	var correct := 0
	for index in page.actions.size():
		if RuleEvaluator.outcome(request.entity, request.situation, page.actions[index]) == RuleEvaluator.Outcome.CORRECT:
			correct = index
	# El cursor baja por la tabla de reglas hasta la fila que vale y va al ✓ (posiciones medidas en la toma).
	var row: int = request.entity.rules.find(RuleEvaluator.applicable_rule(request.entity, request.situation))
	var row_y := TABLE_FIRST_ROW_Y + TABLE_ROW_STEP * row
	await _move_cursor(Vector2(TABLE_CONDITION_X, TABLE_FIRST_ROW_Y - 30.0), 0.7)
	await _move_cursor(Vector2(TABLE_CONDITION_X, row_y), 0.6)
	_mark("rule_row", Rect2(TABLE_CONDITION_X - 110.0, row_y - 12.0, 340.0, 24.0))
	await _wait(0.3)
	await _move_cursor(Vector2(TABLE_FIRST_COLUMN_X + TABLE_COLUMN_STEP * correct, row_y), 0.6)
	_mark("check", Rect2(TABLE_FIRST_COLUMN_X + TABLE_COLUMN_STEP * correct - 10.0, row_y - 10.0, 20.0, 20.0))
	await _wait(0.6)
	var answer: Control = _chat._answer_buttons[correct]
	await _click_at(answer.get_global_rect().get_center(), 0.8)
	_mark("answer", answer.get_global_rect())
	_chat._on_answer_pressed(correct)
	await _wait(0.2)
	_mark("reaction", _last_view(0))
	await _wait(3.0)


## Gonzalo pide ayuda y la respuesta es incorrecta: la criatura lo hiere.
func _take_wrong() -> void:
	_setup_desk(1, 23)
	var request: RefCounted = _manager.start_request(1)
	_chat.open_for(1)
	_desk.get_node("UI/ChatPanel").show()
	_desk._on_entity_page_requested(1, request.entity)
	_cursor.position = Vector2(700, 520)
	await _wait(2.5)
	var page: RefCounted = _desk.notebook_memory.page_for(1)
	var wrong := 0
	for index in page.actions.size():
		if RuleEvaluator.outcome(request.entity, request.situation, page.actions[index]) == RuleEvaluator.Outcome.WRONG:
			wrong = index
	# Que la criatura lo hiera (en el juego, una respuesta incorrecta hiere con cierta probabilidad).
	_manager.balance.wrong_hurt_chance = 1.0
	var answer: Control = _chat._answer_buttons[wrong]
	await _click_at(answer.get_global_rect().get_center(), 0.7)
	_mark("answer", answer.get_global_rect())
	_chat._on_answer_pressed(wrong)
	await _wait(0.1)
	_mark("reaction", _last_view(1))
	await _wait(1.6)
	_mark("damage", _last_view(1))
	await _wait(2.5)


## Agustín pierde la señal: la estática tapa palabras, el botón de la señal parpadea y Audio Sync la recupera.
func _take_sync() -> void:
	_setup_desk(2, 31)
	_manager.start_request(2)
	_manager.state.friends[2].signal_level = 22.0
	_chat.open_for(2)
	_desk.get_node("UI/ChatPanel").show()
	_cursor.position = Vector2(300, 600)
	await _wait(1.2)
	var button: Control = _chat._question_buttons[ClueCategory.Kind.SIGHT]
	await _click_at(button.get_global_rect().get_center(), 0.5)
	_chat._on_question_pressed(ClueCategory.Kind.SIGHT)
	await _wait(0.2)
	_mark("static_message", _last_view(2))
	await _wait(2.0)
	_manager.state.friends[2].signal_level = 0.0
	_mark("offline", _chat._sync_button.get_global_rect())
	await _wait(1.6)
	await _click_at(_chat._sync_button.get_global_rect().get_center(), 0.6)
	_chat._on_sync_pressed()
	var mixer: Control = _desk.get_node("UI/MixerView")
	await _wait(0.2)
	_mark("mixer", mixer.get_global_rect())
	_cursor.visible = false
	_tickers.append(_autotap.bind(mixer))
	for index in 16:
		await _wait(1.0)
		if not mixer.visible or (not mixer.is_playing() and mixer._rounds_passed >= mixer.rounds_total()):
			break
	_mark("synced")
	await _wait(1.5)


## Un video por descargar: se mantiene apretada su barra hasta que llega.
func _take_download() -> void:
	_setup_desk(1, 41)
	var videos: RefCounted = _manager.state.videos
	videos.received = maxi(videos.quota - 1, 0)
	videos.add_extra(0, _manager.state.elapsed)
	_chat.open_for(0)
	_desk.get_node("UI/ChatPanel").show()
	_cursor.position = Vector2(600, 600)
	await _wait(1.5)
	var hold: Control = _chat._download_hold
	_mark("download", hold.get_global_rect())
	await _click_at(hold.get_global_rect().get_center(), 0.6, false)
	_tickers.append(func() -> void:
		_chat._mouse_held = true
		_chat._mouse_position = hold.get_global_rect().get_center())
	_mark("hold")
	for index in 24:
		await _wait(0.5)
		if videos.offer_for(0) == null:
			break
	_tickers.clear()
	_chat._mouse_held = false
	_mark("received", (_desk.get_node("DeskPlane/PC/Videos") as Control).get_global_rect())
	await _wait(2.5)


## Llega la criatura y su sombra cae en el escritorio; la cortina se cierra y, al abrirla, sigue ahí.
func _take_window() -> void:
	_setup_desk(3, 9)
	_cursor.position = Vector2(560, 470)
	await _wait(1.2)
	var screamers := _desk.get_node("Screamers")
	screamers.play(ScareKind.Kind.JUMPSCARE)
	_mark("creature")
	await _wait(3.0)
	await _click_at(Vector2(300, 260), 0.6)
	screamers.toggle_curtains()
	_mark("curtains_closed")
	await _wait(1.8)
	await _click_at(Vector2(300, 260), 0.2)
	screamers.toggle_curtains()
	_mark("curtains_open")
	await _wait(2.5)


## La Mano avanza hacia un dial; se abre el celular y el flash la espanta.
func _take_hand() -> void:
	_setup_desk(3, 9)
	var hands := _desk.get_node("Hands")
	hands.start_visit(NightState.Dial.CONNECTION)
	hands.visit.step = hands.visit.steps - 9
	var phone := _desk.get_node("UI/PhoneView") as Control
	phone._rest_position = Vector2(990, 250)
	_cursor.position = Vector2(900, 470)
	_mark("hand")
	await _wait(4.0)
	_desk.open_phone()
	_mark("phone_open")
	await _wait(0.6)
	var target: Vector2 = phone.global_position + phone.flash_rect().get_center()
	await _move_cursor(target, 0.8)
	var motion := InputEventMouseMotion.new()
	motion.position = phone.flash_rect().get_center()
	phone._gui_input(motion)
	await _wait(0.25)
	_mark("click")
	_mark("flash", Rect2(target - Vector2(20, 10), Vector2(40, 20)))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = phone.flash_rect().get_center()
	phone._gui_input(click)
	await _wait(2.5)


## Snapgram: gatitos, y con Sanity baja, una foto perturbadora.
func _take_phone() -> void:
	_setup_desk(3, 9)
	_manager.state.sanity = 100.0
	_manager.state.battery = 80.0
	_desk.open_phone()
	var phone := _desk.get_node("UI/PhoneView") as Control
	await _wait(0.8)
	_mark("phone", phone.get_global_rect())
	for step in 70:
		if step == 22:
			_manager.state.sanity = 4.0
			_mark("sanity_low")
		phone.scroll_by(30.0)
		await _wait(0.08)
	await _wait(1.0)


## Los 3 medidores bajan: una interferencia, un susto y Trust.
func _take_meters() -> void:
	_setup_desk(3, 9)
	var state: NightState = _manager.state
	await _wait(0.8)
	state.friends[0].interfere(60.0)
	state.friends[1].interfere(60.0)
	_mark("connection")
	await _wait(1.6)
	_desk.get_node("Screamers").play(ScareKind.Kind.LIGHTS)
	state.scare(30.0)
	_mark("sanity")
	await _wait(1.8)
	state.trust -= 35.0
	_mark("trust")
	await _wait(2.5)


## El caos: la tinta tapa el cuaderno, el cuaderno se cierra de golpe, las luces parpadean y la interferencia llena el
## chat de estática.
func _take_chaos() -> void:
	_setup_desk(3, 9)
	var entities: Array = _manager.catalog.known_entities(3, null)
	_desk._on_entity_page_requested(0, entities[0])
	await _wait(0.8)
	var screamers := _desk.get_node("Screamers")
	screamers.play(ScareKind.Kind.INK)
	_mark("ink")
	await _wait(2.6)
	_desk.close_panels()
	await _wait(0.4)
	_desk._on_entity_page_requested(0, entities[1])
	await _wait(0.6)
	screamers.play(ScareKind.Kind.NOTEBOOK_SLAM)
	_mark("slam")
	await _wait(1.6)
	screamers.play(ScareKind.Kind.LIGHTS)
	_mark("lights")
	await _wait(1.6)
	_manager.start_request(0)
	_chat.open_for(0)
	_desk.get_node("UI/ChatPanel").show()
	await _wait(1.5)
	_manager._jam_left = 2.5
	_mark("jam", _chat.get_global_rect())
	await _wait(3.0)


## Los 3 amigos piden ayuda, cada vez más rápido, y las 3 entradas quedan en alerta.
func _take_help() -> void:
	_setup_desk(1, 51)
	var catalog: Resource = _manager.catalog
	var greetings := ["FIRST_CALL_1", "FIRST_CALL_1", "FIRST_CALL_1", "FIRST_CALL_2", "FIRST_CALL_4", "FIRST_CALL_6"]
	for index in greetings.size():
		var friend := index % 3
		_manager.requests[friend] = null
		var keys: Array[String] = [greetings[index]]
		catalog.greeting_keys = keys
		_chat.open_for(friend)
		_desk.get_node("UI/ChatPanel").show()
		_manager.start_request(friend)
		await _wait(0.15)
		_mark("help_%d" % index, _last_view(friend))
		await _wait(2.3)
	# Agustín, al final de la noche 1.
	_chat.open_for(2)
	var line := MessageBuilder.line(ChatMessage.Sender.FRIEND, "STORY_N1_BUILDUP_AGUSTIN", _manager.tr)
	line.urgent = true
	_manager._add_friend_message(2, line)
	await _wait(0.15)
	_mark("help_caps", _last_view(2))
	await _wait(5.0)
	_desk.close_panels()
	await _wait(0.2)
	_mark("entries", ENTRY_RECTS[0].merge(ENTRY_RECTS[2]))
	await _wait(3.0)


## El menú como cinta VHS, sin sus botones: el fondo del título.
func _take_menu() -> void:
	var menu := MENU.instantiate()
	menu.use_game_state = false
	_viewport.add_child(menu)
	menu.setup(2, GameSettings.new())
	menu.get_node("Center").visible = false
	var vhs := menu.get_node("Vhs")
	vhs.haunt = null
	var material := (vhs as ColorRect).material as ShaderMaterial
	material.set_shader_parameter(&"glitch", 0.0)
	_mark("start")
	await _wait(3.0)
	for index in 3:
		material.set_shader_parameter(&"glitch", 1.0)
		material.set_shader_parameter(&"glitch_seed", 91.0 * (index + 1))
		_mark("glitch_%d" % index)
		await _wait(0.2)
		material.set_shader_parameter(&"glitch", 0.0)
		await _wait(1.6)
	await _wait(3.0)


# --- Ayudas --------------------------------------------------------------------------------------------------------


## Un escritorio con la cámara quieta, dentro del SubViewport, sin la señal que baja sola, interferencias, videos del
## director ni historia (salvo `with_story`): cada toma pone lo suyo.
func _setup_desk(night_number: int, seed: int, with_story := false) -> void:
	_desk = DESK.instantiate()
	_manager = _desk.get_node("RequestManager")
	_manager.night_number = night_number
	_manager.requests_arrive = false
	_manager.random_seed = seed
	_viewport.add_child(_desk)
	var settings := GameSettings.new()
	settings.still_camera = true
	_desk.apply_settings(settings)
	_chat = _desk.get_node("UI/ChatPanel")
	for friend: RefCounted in _manager.state.friends:
		friend.signal_decay_interval = 0.0
	_manager.state.interferences.pending.clear()
	_manager.state.videos.pending.clear()
	if not with_story:
		_manager.story = null
		_manager.waiting_for_call = false
	_manager.message_added.connect(func(_friend: int, message: ChatMessage) -> void: _messages.append(message))


func _save_frame() -> void:
	if not _capturing:
		return
	var image := _viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.save_png(_frames_dir.path_join("%05d.png" % _frame))
	_frame += 1


func _tick() -> void:
	for ticker: Callable in _tickers:
		ticker.call()


func _wait(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout


func _mark(mark_name: String, rect := Rect2()) -> void:
	_marks.append({"name": mark_name, "frame": _frame, "x": rect.position.x, "y": rect.position.y,
			"w": rect.size.x, "h": rect.size.y})


## El rectángulo del último mensaje del chat del amigo `friend`, o vacío.
func _last_view(friend: int) -> Rect2:
	var views: Array = _chat.message_views(friend)
	return (views[-1] as Control).get_global_rect() if not views.is_empty() else Rect2()


## El rectángulo de la vista del mensaje `message` en el chat del amigo `friend`, o vacío.
func _view_of(friend: int, message: ChatMessage) -> Rect2:
	for view: Node in _chat.message_views(friend):
		if view.get(&"message") == message:
			return (view as Control).get_global_rect()
	return Rect2()


## El último mensaje que trae la frase clickeable `clue_id`.
func _message_with_clue(clue_id: StringName) -> ChatMessage:
	for index in range(_messages.size() - 1, -1, -1):
		var message: ChatMessage = _messages[index]
		for token: ChatMessage.Token in message.tokens:
			if token.is_clue() and token.clue_id == clue_id and not token.covered:
				return message
	return null


## Golpea en Audio Sync justo a tiempo, como un jugador que acierta.
func _autotap(mixer: Control) -> void:
	var sync_round: RefCounted = mixer.sync_round
	if sync_round == null or not mixer.is_playing():
		return
	for step: int in sync_round.pattern:
		if sync_round.hits().has(step):
			continue
		if sync_round.elapsed >= sync_round._tap_time(step) - 0.02:
			mixer.tap()
			_mark("tap")
		return


## Lleva el cursor a `target` en `seconds` y hace clic (deja la marca "click").
func _click_at(target: Vector2, seconds: float, press := true) -> void:
	_cursor.visible = true
	await _move_cursor(target, seconds)
	await _wait(0.12)
	_mark("click", Rect2(target - Vector2(4, 4), Vector2(8, 8)))
	if press:
		var tween := create_tween()
		tween.tween_property(_cursor, ^"scale", Vector2(0.85, 0.85), 0.05)
		tween.tween_property(_cursor, ^"scale", Vector2.ONE, 0.08)


func _move_cursor(target: Vector2, seconds: float) -> void:
	_cursor.visible = true
	var move := create_tween()
	move.tween_property(_cursor, ^"position", target, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await move.finished


## Un cursor de mentira, porque el Movie Maker no graba el del sistema: una flecha blanca con borde negro, arriba de todo.
func _make_cursor() -> Sprite2D:
	var image := Image.create(CURSOR[9].length(), CURSOR.size(), false, Image.FORMAT_RGBA8)
	for row in CURSOR.size():
		for column in CURSOR[row].length():
			match CURSOR[row][column]:
				"#":
					image.set_pixel(column, row, Color(0.05, 0.05, 0.07))
				"o":
					image.set_pixel(column, row, Color(0.95, 0.95, 0.93))
	var layer := CanvasLayer.new()
	layer.layer = 120
	_viewport.add_child(layer)
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.centered = false
	sprite.visible = false
	layer.add_child(sprite)
	return sprite
