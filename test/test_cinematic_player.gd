extends "res://test/test_case.gd"
## La cinemática final (docs/46): se reproduce entera y avisa al terminar, se salta manteniendo 1 s, cada línea se
## escribe con el nombre y la cabeza de quien habla (que mueve la boca mientras se escribe), lo que llega por el
## celular o el PC empieza con un asterisco y todas sus claves están en los 2 idiomas. Desde la versión 3 la final no
## tiene diálogo (Benja, 9-dic): el reproductor centra el cuadro, y los rayos de León salen de detrás de él. Desde la
## versión 4: nadie se desliza, las linternas alumbran hacia donde mira quien las lleva (giran de golpe y no tiemblan),
## los personajes no llevan objetos de Claude pegados y León se desvanece en la cabaña con su animación disappear.
## Desde la versión 5 (Benja, 10-dic): León se deshace amarrado en su silla, después de que su sombra se transforma, y
## la sombra se apaga con él, justo antes de que Matías se dé vuelta; los brujos son los de Benja (neutral y a lo más un
## accesorio), con la luz de la escena y sin borde, y León levita con su cara asustada desde que empieza Levitate.

const PLAYER := preload("res://scenes/cinematics/cinematic_player.tscn")
const FINAL := preload("res://scenes/cinematics/final_cinematic.tscn")

var _finished := 0
var _lines: Array[String] = []
var _credits := 0


func _make() -> Array:
	_finished = 0
	_lines.clear()
	_credits = 0
	var player: Node = PLAYER.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(player)
	var stage: Node = FINAL.instantiate()
	player.call(&"play", stage)
	player.connect(&"finished", func() -> void: _finished += 1)
	stage.connect(&"line_requested", func(key: String, _speaker: StringName, _style: StringName) -> void:
		_lines.append(key))
	stage.connect(&"credits_requested", func(_keys: PackedStringArray, _seconds: float) -> void: _credits += 1)
	return [player, stage]


## Todas las claves de texto que usa la cinemática: las de say() en las pistas de métodos, los créditos y saltar.
func _keys(stage: Node) -> PackedStringArray:
	var keys := PackedStringArray(["CINE_SKIP_QUESTION", "CINE_SKIP_YES", "CINE_SKIP_NO"])
	keys.append_array(stage.get(&"credit_keys"))
	var player: AnimationPlayer = stage.get(&"animation_player")
	for animation_name in player.get_animation_list():
		var animation := player.get_animation(animation_name)
		for track in animation.get_track_count():
			if animation.track_get_type(track) != Animation.TYPE_METHOD:
				continue
			for index in animation.track_get_key_count(track):
				if animation.method_track_get_name(track, index) == &"say":
					keys.append(animation.method_track_get_params(track, index)[0])
	return keys


func test_se_reproduce_entera_y_avisa_al_terminar() -> bool:
	var made := _make()
	var player: Node = made[0]
	var stage: Node = made[1]
	var animation_player: AnimationPlayer = stage.get(&"animation_player")
	var total: float = stage.call(&"total_length")
	check(total >= 180.0 and total <= 300.0, "dura de 3 a 5 minutos (%.0f s)" % total)
	var elapsed := 0.0
	while _finished == 0 and elapsed < total + 10.0:
		animation_player.advance(0.1)
		player.call(&"_type", 0.1)
		elapsed += 0.1
	check_eq(_finished, 1, "avisa una vez que terminó")
	check(absf(elapsed - total) < 1.0, "termina al final de la última escena (%.1f de %.1f s)" % [elapsed, total])
	check_eq(_lines.size(), 0, "no dice ninguna línea: no tiene diálogo")
	check_eq(_credits, 1, "suben los créditos")
	player.free()
	return true


func test_espacio_o_clic_preguntan_si_saltar() -> bool:
	var made := _make()
	var player: Node = made[0]
	var stage: Node = made[1]
	var confirm := player.get_node("SkipConfirm") as Control
	var viewport := player.get_node("Viewport") as SubViewport
	var sound := _first_sound(stage)
	sound.play()
	check(not confirm.visible, "sin apretar nada no pregunta")
	player.call(&"_unhandled_input", _key(KEY_SPACE))
	check(player.get(&"asking") and confirm.visible, "espacio pregunta si saltar")
	check_eq(viewport.process_mode, Node.PROCESS_MODE_DISABLED, "y la cinemática se detiene")
	check(sound.stream_paused, "con sus sonidos en pausa")
	check_eq((confirm.get_node("Center/Box/Question") as Label).text, tr("CINE_SKIP_QUESTION"), "con la pregunta")
	player.call(&"_unhandled_input", _key(KEY_ESCAPE))
	check(not player.get(&"asking") and not confirm.visible, "Esc es No")
	check_eq(viewport.process_mode, Node.PROCESS_MODE_INHERIT, "y la cinemática sigue")
	check(not sound.stream_paused, "con sus sonidos")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	player.call(&"_unhandled_input", click)
	check(player.get(&"asking"), "un clic también pregunta")
	(confirm.get_node("Center/Box/Buttons/No") as Button).pressed.emit()
	check(not player.get(&"asking"), "No la sigue")
	check_eq(_finished, 0, "sin saltarla")
	player.call(&"_unhandled_input", _key(KEY_SPACE))
	(confirm.get_node("Center/Box/Buttons/Yes") as Button).pressed.emit()
	check_eq(_finished, 1, "Sí la salta y avisa que terminó")
	check(not confirm.visible, "sin la pregunta")
	check(not sound.playing, "y se calla")
	player.call(&"_unhandled_input", _key(KEY_SPACE))
	check(not player.get(&"asking"), "terminada, ya no pregunta")
	player.free()
	return true


func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event


func _first_sound(node: Node) -> AudioStreamPlayer:
	for child in node.find_children("*", "AudioStreamPlayer", true, false):
		if (child as AudioStreamPlayer).stream != null:
			return child
	return null


func test_la_linea_se_escribe_con_el_nombre_y_la_cabeza() -> bool:
	var made := _make()
	var player: Node = made[0]
	var box := player.get_node("Caption/Box") as Control
	var portrait := player.get_node("Caption/Portrait") as TextureRect
	player.call(&"show_line", "CINE_FINAL_S1_AGUSTIN_1", &"agustin", &"talk")
	check(box.visible, "la línea va en su recuadro")
	check(portrait.visible and portrait.texture != null, "con la cabeza de quien habla")
	check(player.call(&"portrait_talking"), "que mueve la boca mientras se escribe")
	player.call(&"_type", 10.0)
	var shown: String = player.call(&"shown_text")
	check(shown.contains("AGUSTÍN:"), "con el nombre de quien habla: " + shown)
	check(shown.contains(tr("CINE_FINAL_S1_AGUSTIN_1")), "y su línea")
	check(not shown.contains("* "), "lo que se dice en persona va sin asterisco")
	check(not player.call(&"portrait_talking"), "al terminar de escribirse, cierra la boca")
	player.call(&"show_line", "CINE_FINAL_S3_AGUSTIN_1", &"agustin", &"chat")
	player.call(&"_type", 10.0)
	check(String(player.call(&"shown_text")).contains("* " + tr("CINE_FINAL_S3_AGUSTIN_1")),
			"lo que se lee en el PC empieza con un asterisco")
	player.call(&"show_line", "CINE_FINAL_S2_MATIAS_1", &"matias", &"phone")
	player.call(&"_type", 10.0)
	check(String(player.call(&"shown_text")).contains("* " + tr("CINE_FINAL_S2_MATIAS_1")),
			"lo que llega por el celular, también")
	player.call(&"clear_line")
	check_eq(String(player.call(&"shown_text")), "", "se borra")
	check(not box.visible and not portrait.visible, "y el recuadro y la cabeza se esconden")
	player.free()
	return true


func test_cada_escena_calla_los_sonidos_de_la_anterior() -> bool:
	var stage: Node = FINAL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(stage)
	var animation_player: AnimationPlayer = stage.get(&"animation_player")
	for animation_name in stage.get(&"sequence"):
		var animation := animation_player.get_animation(animation_name)
		var track := animation.find_track(^".", Animation.TYPE_METHOD)
		var key := animation.track_find_key(track, 0.0, Animation.FIND_MODE_EXACT) if track != -1 else -1
		check(key != -1 and animation.method_track_get_name(track, key) == &"hush",
				"%s empieza con hush()" % animation_name)
		# Lo que una escena hace sonar lo empieza ella: el volumen de un sonido que no empieza no se oiría.
		var started := {}
		var adjusted := {}
		for index in animation.get_track_count():
			var path := String(animation.track_get_path(index))
			if not path.begins_with("Sound/"):
				continue
			var sound := path.get_slice(":", 0)
			if animation.track_get_type(index) == Animation.TYPE_METHOD:
				for at in animation.track_get_key_count(index):
					if animation.method_track_get_name(index, at) == &"play":
						started[sound] = true
			else:
				adjusted[sound] = true
		for sound in adjusted:
			check(started.has(sound), "%s empieza %s antes de cambiarle el volumen" % [animation_name, sound])
	# El mar de la entrada de la cueva no sigue sonando en la cabaña.
	stage.set(&"sequence", PackedStringArray(["scene_2", "scene_3"]))
	stage.call(&"start")
	var sea: AudioStreamPlayer = stage.get_node("Sound/Sea")
	var heard_sea := false
	var steps := 0
	while stage.get(&"current") == 0 and steps < 400:
		animation_player.advance(0.1)
		heard_sea = heard_sea or sea.playing
		steps += 1
	animation_player.advance(0.1)
	check(heard_sea, "en la entrada suena el mar")
	check_eq(stage.get(&"current"), 1, "pasa a la cabaña")
	check(not sea.playing, "y en la cabaña ya no")
	stage.free()
	return true


func test_sin_dialogo_el_cuadro_va_centrado() -> bool:
	var made := _make()
	var player: Node = made[0]
	var stage: Node = made[1]
	check(not stage.call(&"speaks"), "la final no tiene diálogo")
	check(player.call(&"frame_centered"), "el cuadro va centrado")
	var frame := player.get_node("Frame") as Control
	check_eq(frame.offset_top + frame.offset_bottom, 720.0, "a la misma distancia de arriba que de abajo")
	var credits := player.get_node("Credits") as Control
	check_eq(credits.offset_top, frame.offset_top, "y los créditos, a su lado")
	player.free()
	return true


func test_los_rayos_salen_de_detras_de_leon() -> bool:
	var stage: Node = FINAL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(stage)
	var leon: Node2D = stage.get_node("Hall/World/Leon")
	var storm: Node2D = stage.get_node("Hall/World/Leon/Storm")
	leon.set(&"anim", &"Levitate")
	leon.set(&"lift", 20)
	storm.set(&"rate", 40.0)
	storm.set(&"reach", 60.0)
	storm.set(&"time", 5.0)
	storm.call(&"_read_silhouette")
	var chest: Vector2 = storm.call(&"origin")
	check(storm.call(&"hidden", chest), "donde está León no se dibuja ningún rayo")
	check(not storm.call(&"hidden", chest + Vector2(0, -60)), "lejos de él, sí")
	var shape: Dictionary = leon.call(&"silhouette")
	var rect: Rect2i = shape["rect"]
	check_eq(rect.position.y, -55 - 20, "la silueta sube con lo que flota")
	stage.free()
	return true


## Lo que vale una pista en `t` (la que mueve `path`), o null si la animación no la tiene.
func _value_at(animation: Animation, path: String, t: float) -> Variant:
	var track := animation.find_track(NodePath(path), Animation.TYPE_VALUE)
	if track == -1:
		return null
	return animation.value_track_interpolate(track, t)


func _key_time(animation: Animation, path: String, value: Variant) -> float:
	var track := animation.find_track(NodePath(path), Animation.TYPE_VALUE)
	if track == -1:
		return -1.0
	for index in animation.track_get_key_count(track):
		if animation.track_get_key_value(track, index) == value:
			return animation.track_get_key_time(track, index)
	return -1.0


func test_nadie_se_desliza() -> bool:
	var stage: Node = FINAL.instantiate()
	var player: AnimationPlayer = stage.get(&"animation_player")
	var checked := 0
	for animation_name in player.get_animation_list():
		var animation := player.get_animation(animation_name)
		for track in animation.get_track_count():
			var path := str(animation.track_get_path(track))
			if animation.track_get_type(track) != Animation.TYPE_VALUE or not path.ends_with(":spot"):
				continue
			if not stage.get_node(NodePath(path.get_slice(":", 0))) is CineCharacter:
				continue
			# Entre 2 claves que no son un salto (jump: 0,01 s), nadie va más rápido que corriendo (unos 50 px/s).
			for index in range(1, animation.track_get_key_count(track)):
				var seconds := animation.track_get_key_time(track, index) - animation.track_get_key_time(track, index - 1)
				if seconds <= 0.02:
					continue
				var from: Vector2 = animation.track_get_key_value(track, index - 1)
				var to: Vector2 = animation.track_get_key_value(track, index)
				var speed := from.distance_to(to) / seconds
				checked += 1
				check(speed <= 60.0, "%s en %s a %.1f s no se desliza (%.0f px/s)"
						% [path, animation_name, animation.track_get_key_time(track, index), speed])
	check(checked > 20, "revisa los pasos de todos (%d)" % checked)
	stage.free()
	return true


func test_las_linternas_alumbran_hacia_donde_mira() -> bool:
	var stage: Node = FINAL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(stage)
	var lights := ["Cabin/World/Matias/PhoneLight", "Tunnel/World/Matias/PhoneLight",
			"Entrance/World/Gonzalo/Flashlight", "Entrance/World/Agustin/Flashlight"]
	var player: AnimationPlayer = stage.get(&"animation_player")
	for path in lights:
		check(stage.get_node(path).get(&"held"), "%s va en la mano" % path)
		for animation_name in player.get_animation_list():
			var animation := player.get_animation(animation_name)
			for property in ["direction_degrees", "aim_shake_degrees"]:
				check_eq(animation.find_track(NodePath(path + ":" + property), Animation.TYPE_VALUE), -1,
						"%s no barre ni tiembla en %s (%s)" % [path, animation_name, property])
	var matias: Node2D = stage.get_node("Tunnel/World/Matias")
	var light: CineLight = stage.get_node("Tunnel/World/Matias/PhoneLight")
	for pair in [[&"IL", Vector2.LEFT], [&"IR", Vector2.RIGHT], [&"IU", Vector2.UP], [&"WU", Vector2.UP],
			[&"ID", Vector2.DOWN], [&"HoldCam", Vector2.DOWN]]:
		matias.set(&"anim", pair[0])
		check(light.current_direction().is_equal_approx(pair[1]), "mirando %s alumbra hacia %s (%s)"
				% [pair[0], pair[1], light.current_direction()])
	matias.set(&"anim", &"IR")
	check_eq(light.current_position() - matias.global_position, Vector2(4, -18), "la lleva en la mano, a la derecha")
	matias.set(&"anim", &"IL")
	check_eq(light.current_position() - matias.global_position, Vector2(-4, -18), "y mirando a la izquierda, al otro lado")
	var cabin: Node2D = stage.get_node("Cabin/World/Matias")
	cabin.set(&"anim", &"FloorPhone")
	var phone: CineLight = stage.get_node("Cabin/World/Matias/PhoneLight")
	check(phone.current_direction().is_equal_approx(Vector2.UP), "en el suelo, de espaldas, alumbra hacia arriba")
	check_eq(phone.current_position() - cabin.global_position, Vector2(13, -21), "desde el celular de la pose")
	stage.free()
	return true


func test_sin_objetos_de_relleno_pegados_a_los_personajes() -> bool:
	var stage: Node = FINAL.instantiate()
	var characters := 0
	for node in stage.find_children("*", "Node2D", true, false):
		if not node is CineCharacter:
			continue
		characters += 1
		for child in node.get_children():
			check(child is CineLight or child.get_script() == preload("res://scripts/cinematics/cine_storm.gd"),
					"%s no lleva %s pegado" % [stage.get_path_to(node), child.name])
	check(characters >= 10, "revisa a todos los personajes (%d)" % characters)
	for path in ["Cabin/World/Backpack", "Cabin/World/Backpack2", "Cabin/World/Jerrycan", "Hall/World/Backpack"]:
		check(not stage.has_node(path), "ya no está %s (la mochila de Gonzalo es la de Benja)" % path)
	stage.free()
	return true


func test_leon_se_desvanece_en_la_cabana() -> bool:
	var stage: Node = FINAL.instantiate()
	var animation: Animation = (stage.get(&"animation_player") as AnimationPlayer).get_animation(&"scene_3")
	const LEON := "Cabin/World/Leon"
	const SHADOW := "Cabin/Wall/LeonShadow"
	var start := _key_time(animation, LEON + ":anim", &"TiedDisappear")
	check(start > 0.0, "León se deshace en la escena 3 (%.1f s)" % start)
	# La animación disappear de Benja, pasada a la pose sentada y amarrada.
	var frames: SpriteFrames = stage.get_node(LEON).get(&"pose_frames")
	check(frames.has_animation(&"TiedDisappear") and not frames.get_animation_loop(&"TiedDisappear"),
			"con su animación disappear, sentado, que se ve una vez")
	var seconds := 0.0
	for index in frames.get_frame_count(&"TiedDisappear"):
		seconds += frames.get_frame_duration(&"TiedDisappear", index) / frames.get_animation_speed(&"TiedDisappear")
	check(absf(seconds - 0.9) < 0.05, "que dura 0,9 s (%.2f)" % seconds)
	check_eq(_value_at(animation, LEON + ":anim", start - 0.05), &"TiedDown", "sigue amarrado hasta deshacerse")
	check_eq(_key_time(animation, LEON + ":anim", &"IU"), -1.0, "no se para ni se suelta antes")
	check_eq(_key_time(animation, LEON + ":spot", Vector2(92, 129)), -1.0, "ni se mueve de la silla")
	# Él y su sombra se van apagando juntos.
	for path in [LEON, SHADOW]:
		var before: Color = _value_at(animation, path + ":modulate", start)
		var middle: Color = _value_at(animation, path + ":modulate", start + seconds / 2.0)
		var after: Color = _value_at(animation, path + ":modulate", start + seconds)
		check_eq(before.a, 1.0, "%s empieza entero" % path)
		check(middle.a > 0.3 and middle.a < 0.7, "%s se va apagando (%.2f)" % [path, middle.a])
		check_eq(after.a, 0.0, "%s termina invisible" % path)
		check_eq(_value_at(animation, path + ":visible", start + seconds + 0.05), false, "%s ya no está" % path)
	# Antes, la sombra se transforma en el Piuchén (crece y abre las alas).
	var grow := _key_time(animation, SHADOW + ":anim", &"Grow")
	var wings := _key_time(animation, SHADOW + ":anim", &"Wings")
	check(grow > 0.0 and grow < wings and wings < start, "la sombra crece y abre las alas antes (%.1f, %.1f)" % [grow, wings])
	# Las cuerdas se quedan mientras se deshace y caen cuando ya no está.
	check_eq(_value_at(animation, "Cabin/World/LeonChair:anim", start + seconds / 2.0), &"Tied", "la silla sigue con él")
	check_eq(_value_at(animation, "Cabin/World/TiedRopes:visible", start + seconds / 2.0), true, "las cuerdas se quedan")
	check_eq(_value_at(animation, "Cabin/World/CutRopes:visible", start + seconds / 2.0), false, "y no están en el suelo")
	check_eq(_value_at(animation, "Cabin/World/LeonChair:anim", start + seconds + 0.05), &"Empty", "la silla queda vacía")
	check_eq(_value_at(animation, "Cabin/World/TiedRopes:visible", start + seconds + 0.05), false, "las cuerdas caen")
	check_eq(_value_at(animation, "Cabin/World/CutRopes:visible", start + seconds + 0.05), true, "al suelo")
	# Casi al instante, Matías nota que ya no está y se da vuelta.
	var turn := _key_time(animation, "Cabin/World/Matias:anim", &"SitTurn")
	check(turn > start + seconds and turn <= start + seconds + 0.5,
			"Matías se da vuelta justo después (%.2f s después)" % (turn - start - seconds))
	# Los mensajes de sus amigos llegan antes, mientras él lee de espaldas.
	var track := animation.find_track(NodePath("Sound/Notify"), Animation.TYPE_METHOD)
	check(track != -1 and animation.track_get_key_count(track) == 3, "suenan los 3 mensajes")
	for index in animation.track_get_key_count(track):
		check(animation.track_get_key_time(track, index) < grow, "el mensaje %d llega antes de la sombra" % index)
	stage.free()
	return true


func test_los_brujos_son_los_de_benja() -> bool:
	var stage: Node = FINAL.instantiate()
	var animation: Animation = (stage.get(&"animation_player") as AnimationPlayer).get_animation(&"scene_5")
	var counts := {}
	var brujos: Array[Node] = []
	for node in stage.get_node("Hall/World").get_children():
		if node.name.begins_with("Brujo"):
			brujos.append(node)
	check(brujos.size() >= 5, "hay brujos (%d)" % brujos.size())
	var look := -1.0
	for brujo in brujos:
		var path := "Hall/World/" + brujo.name
		var file: String = (brujo as AnimatedSprite2D).sprite_frames.resource_path.get_file()
		check(file.begins_with("sorcerer_"), "%s es el sprite de Benja (%s)" % [brujo.name, file])
		var variant := file.trim_prefix("sorcerer_").trim_suffix("_frames.tres")
		counts[variant] = counts.get(variant, 0) + 1
		check((brujo as CanvasItem).material == null, "%s va con la luz de la escena, sin borde" % brujo.name)
		var eyes: Node = brujo.get_node("Eyes")
		check(eyes.is_in_group(&"cine_glow"), "los ojos de %s brillan solos" % brujo.name)
		check_eq(_value_at(animation, path + "/Eyes:visible", 0.0), false, "%s no mira al comienzo" % brujo.name)
		var when := _key_time(animation, path + "/Eyes:visible", true)
		check(when > 0.0, "%s mira a Matías" % brujo.name)
		check_eq(_value_at(animation, path + ":anim", when), &"eyes", "con su tag eyes")
		look = when if look < 0.0 else look
		check_eq(when, look, "%s mira al mismo tiempo que los demás" % brujo.name)
	# Neutral y a lo más un accesorio; si se repite uno, que sea el neutral o el del sombrero (Benja, 10-dic).
	for variant in ["neutral", "hat", "skull", "horns", "mask"]:
		check(counts.get(variant, 0) >= 1, "hay un brujo %s" % variant)
	for variant in counts:
		check(variant in ["neutral", "hat", "skull", "horns", "mask"], "%s es una combinación permitida" % variant)
		var most := 2 if variant in ["neutral", "hat"] else 1
		check(counts[variant] <= most, "%s se repite a lo más %d veces (%d)" % [variant, most, counts[variant]])
	stage.free()
	return true


func test_leon_levita_con_la_cara_asustada() -> bool:
	var stage: Node = FINAL.instantiate()
	var animation: Animation = (stage.get(&"animation_player") as AnimationPlayer).get_animation(&"scene_5")
	const LEON := "Hall/World/Leon"
	var faces: SpriteFrames = stage.get_node(LEON).get(&"face_frames")
	check(faces != null and faces.has_animation(&"Levitate"), "León tiene su cara asustada en Levitate (su capa Scared)")
	var calm := _key_time(animation, LEON + ":anim", &"LevitateStart")
	var rise := _key_time(animation, LEON + ":anim", &"Levitate")
	check(calm > 0.0 and rise > calm, "primero quieto en el primer cuadro y después Levitate (%.1f, %.1f)" % [calm, rise])
	check_eq(_value_at(animation, LEON + ":scared", calm + 0.1), false, "quieto, con la cara tranquila")
	check_eq(_value_at(animation, LEON + ":scared", rise), true, "desde que empieza Levitate, con la cara asustada")
	check_eq(_key_time(animation, LEON + ":scared", true), rise, "y se asusta justo ahí")
	stage.free()
	return true


## Los sonidos de fondo se repiten sin corte (S22, 10-dic: las grabaciones de Benja; el viento de las escenas 2 y 3 se
## cortaba casi 1 s cada 12,6 s), y los golpes, los crujidos y la música de los créditos suenan una vez.
const LOOPING_SOUNDS := ["Rain", "Sea", "Wind", "Typing", "DoorBang", "DoorCreak", "Drips", "ChantFar", "Chant",
		"ChantLow", "Fire", "Crackle"]
const ONE_SHOT_SOUNDS := ["Wings", "WingsRoof", "WingsFall", "PcHit", "Sparks", "Burst", "CreditsMusic",
		"Creak1", "Creak2", "Creak3", "Creak4", "Crack1", "Crack2", "Crack3", "Crack4", "NeckCrack", "Ash", "Candle",
		"CandleOut"]


func test_los_sonidos_de_fondo_van_en_bucle() -> bool:
	var stage: Node = FINAL.instantiate()
	for sound_name: String in LOOPING_SOUNDS:
		var stream := (stage.get_node("Sound/" + sound_name) as AudioStreamPlayer).stream as AudioStreamWAV
		check(stream != null and stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, sound_name + " va en bucle")
	for sound_name: String in ONE_SHOT_SOUNDS:
		var stream := (stage.get_node("Sound/" + sound_name) as AudioStreamPlayer).stream as AudioStreamWAV
		check(stream != null and stream.loop_mode == AudioStreamWAV.LOOP_DISABLED, sound_name + " suena una vez")
	stage.free()
	return true


## El corte a negro después del estallido es seco (guion): lo que todavía sonaría en ese momento (el eco de los
## crujidos en la caverna dura más de 1 s; S22, 10-dic) se corta con él.
func test_el_corte_a_negro_queda_en_silencio() -> bool:
	var stage: Node = FINAL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(stage)
	var animation_player: AnimationPlayer = stage.get(&"animation_player")
	var animation := animation_player.get_animation(&"scene_5")
	var cut := -1.0
	var burst_track := animation.find_track(NodePath("Sound/Burst"), Animation.TYPE_METHOD)
	for index in animation.track_get_key_count(burst_track):
		if animation.method_track_get_name(burst_track, index) == &"stop":
			cut = animation.track_get_key_time(burst_track, index)
	check(cut > 0.0, "el estallido se corta (%.2f s)" % cut)
	# Los que seguirían sonando en el corte: su último play() + lo que dura su archivo pasa del corte.
	var would_sound: Array[String] = []
	for index in animation.get_track_count():
		var path := String(animation.track_get_path(index))
		if not path.begins_with("Sound/") or animation.track_get_type(index) != Animation.TYPE_METHOD:
			continue
		var last_play := -1.0
		for key in animation.track_get_key_count(index):
			var at := animation.track_get_key_time(index, key)
			if animation.method_track_get_name(index, key) == &"play" and at <= cut:
				last_play = at
		var player := stage.get_node(path) as AudioStreamPlayer
		if player == null:
			continue
		if last_play >= 0.0 and (player.stream.get_length() == 0.0 or last_play + player.stream.get_length() > cut
				or (player.stream as AudioStreamWAV).loop_mode != AudioStreamWAV.LOOP_DISABLED):
			would_sound.append(path)
	check(would_sound.has("Sound/Crack1") or would_sound.has("Sound/Crack2") or would_sound.has("Sound/Crack3")
			or would_sound.has("Sound/Crack4"), "el eco de algún crujido llega al corte (%s)" % str(would_sound))
	stage.set(&"sequence", PackedStringArray(["scene_5"]))
	stage.call(&"start")
	var t := 0.0
	while t < cut + 0.05:
		animation_player.advance(0.05)
		t += 0.05
	for path in would_sound:
		check(not (stage.get_node(path) as AudioStreamPlayer).playing, "%s calla en el corte" % path)
	var storm_sound := stage.get_node("Sound/Storm") as CineStormSound
	check(not storm_sound.active and not storm_sound.is_playing(), "los rayos callan en el corte")
	stage.free()
	return true


## Cada rayo de la tormenta suena según su largo (Benja, 10-dic): los chicos con un chispazo breve y bajo, los medianos
## con el chasquido de un rayo y los grandes con un trueno, más fuerte mientras más largo.
func test_los_rayos_suenan_segun_su_largo() -> bool:
	var stage: Node = FINAL.instantiate()
	(Engine.get_main_loop() as SceneTree).root.add_child(stage)
	var storm_sound := stage.get_node("Sound/Storm") as CineStormSound
	check(storm_sound.storm != null, "escucha a la tormenta de León")
	check_eq([storm_sound.zaps.size(), storm_sound.bolts.size(), storm_sound.thunders.size()], [4, 3, 2],
			"chispazos, chasquidos y truenos")
	check_eq([storm_sound.kind_for(12.0), storm_sound.kind_for(45.0), storm_sound.kind_for(120.0)],
			[CineStormSound.Kind.ZAP, CineStormSound.Kind.BOLT, CineStormSound.Kind.THUNDER], "según su largo")
	check(storm_sound.zap_volume.y < storm_sound.bolt_volume.x + 6.0 and storm_sound.bolt_volume.y
			< storm_sound.thunder_volume.y, "los chicos suenan más bajo que los grandes")
	check(storm_sound.weight(storm_sound.bolt_from) < storm_sound.weight(storm_sound.thunder_from - 1.0),
			"en su tipo, más largo es más fuerte")
	# La escena entera: los rayos suenan desde que salen de León hasta el corte a negro, y de los 3 tipos.
	var animation_player: AnimationPlayer = stage.get(&"animation_player")
	stage.set(&"sequence", PackedStringArray(["scene_5"]))
	stage.call(&"start")
	var cut := animation_player.get_animation(&"scene_5").length - 1.31
	var t := 0.0
	var quiet_until := -1.0
	while t < cut - 0.2:
		animation_player.advance(1.0 / 30.0)
		t += 1.0 / 30.0
		if storm_sound.played == [0, 0, 0]:
			quiet_until = t
	check(quiet_until > 5.0, "antes de los rayos, nada (hasta %.1f s)" % quiet_until)
	check(storm_sound.played[CineStormSound.Kind.ZAP] > 5, "chispazos: %d" % storm_sound.played[0])
	check(storm_sound.played[CineStormSound.Kind.BOLT] > 5, "chasquidos: %d" % storm_sound.played[1])
	check(storm_sound.played[CineStormSound.Kind.THUNDER] > 1, "truenos: %d" % storm_sound.played[2])
	stage.free()
	return true


func test_las_claves_existen_en_los_2_idiomas() -> bool:
	var stage: Node = FINAL.instantiate()
	var keys := _keys(stage)
	check(keys.size() >= 12, "encuentra las claves (%d)" % keys.size())
	var locale := TranslationServer.get_locale()
	for language in ["es", "en"]:
		TranslationServer.set_locale(language)
		for key in keys:
			var text := String(TranslationServer.translate(key))
			check(text != key and not text.is_empty(), "%s tiene texto en %s" % [key, language])
	TranslationServer.set_locale(locale)
	stage.free()
	return true
