extends "res://test/test_case.gd"

const SPRITES := "res://art/sprites/"


func test_sprites_importados_como_spriteframes() -> bool:
	for sprite_name in ["background", "exterior", "curtains", "window", "enemy", "glasspane", "dial",
			"arrow", "desk", "cables", "mixer", "phone", "pc", "entry", "microphone", "notebook", "digits"]:
		var resource := load(SPRITES + sprite_name + "_sprite.aseprite")
		check(resource is SpriteFrames, sprite_name + " debería importarse como SpriteFrames")
	return true


func test_pc_sin_capas_de_entradas() -> bool:
	var frames: SpriteFrames = load(SPRITES + "pc_sprite.aseprite")
	var image := frames.get_frame_texture(&"default", 0).get_image()
	# (150, 30) está dentro de Entry1: con la capa sería azul (37, 47, 153); sin ella, pantalla negra.
	check(image.get_pixel(150, 30).b < 0.4, "la zona de Entry1 no debería ser azul")
	return true


func test_panel_como_textura() -> bool:
	var panel: Variant = load(SPRITES + "screen_sprite.aseprite")
	check(panel is Texture2D, "screen_sprite debería ser Texture2D")
	if panel is Texture2D:
		check_eq(panel.get_size(), Vector2(449, 696), "tamaño del panel")
	return true


## Benja dibujó las cortinas abiertas y cerradas (tags Open y Closed), y abiertas con viento (Wind, desde el 26 de
## noviembre).
func test_las_cortinas_tienen_sus_estados() -> bool:
	var frames: SpriteFrames = load(SPRITES + "curtains_sprite.aseprite")
	check(frames.has_animation(&"Open"), "abiertas")
	check(frames.has_animation(&"Closed"), "cerradas")
	check(frames.has_animation(&"Wind") and frames.get_frame_count(&"Wind") > 1, "con viento, animadas")
	return true


## Benja dibujó el escritorio con la sombra de lo que se asoma por la ventana y sin ella, cada uno también con viento
## (desde el 26 de noviembre: Idle reemplaza a NoEnemy). Las 2 con viento tienen los mismos cuadros, así que la sombra
## puede aparecer a mitad de una ráfaga.
func test_el_escritorio_tiene_sus_estados() -> bool:
	var frames: SpriteFrames = load(SPRITES + "desk_sprite.aseprite")
	check(frames.has_animation(&"Enemy"), "con sombra")
	check(frames.has_animation(&"Idle"), "sin sombra")
	check(frames.has_animation(&"EnemyWind"), "con sombra y viento")
	check(frames.has_animation(&"IdleWind"), "sin sombra y con viento")
	check_eq(frames.get_frame_count(&"EnemyWind"), frames.get_frame_count(&"IdleWind"), "los mismos cuadros")
	return true


## Los dígitos de la hora del celular (26 de noviembre): una animación por dígito, todos del mismo tamaño.
func test_los_digitos_del_celular() -> bool:
	var frames: SpriteFrames = load(SPRITES + "digits_sprite.aseprite")
	for digit in 10:
		var animation := StringName(str(digit))
		check(frames.has_animation(animation), "el " + str(digit))
		if frames.has_animation(animation):
			check_eq(frames.get_frame_texture(animation, 0).get_size(), Vector2(11, 12), "el %d, de 11×12" % digit)
	return true


## El celular, el micrófono y el mixer se animan solos, en loop, con los tiempos de Benja (sin redondear los cuadros
## por segundo: round_fps está apagado en su importación).
func test_el_celular_el_microfono_y_el_mixer_se_animan() -> bool:
	var lengths := {"phone": 7.585, "microphone": 1.1, "mixer": 2.0}
	for sprite_name: String in lengths:
		var frames: SpriteFrames = load(SPRITES + sprite_name + "_sprite.aseprite")
		check(frames.get_frame_count(&"default") > 1, sprite_name + " tiene animación")
		check(frames.get_animation_loop(&"default"), sprite_name + " en loop")
		var total := 0.0
		for index in frames.get_frame_count(&"default"):
			total += frames.get_frame_duration(&"default", index) / frames.get_animation_speed(&"default")
		check(absf(total - lengths[sprite_name]) < 0.001, "%s dura %.3f s: %.3f" % [sprite_name, lengths[sprite_name], total])
	return true
