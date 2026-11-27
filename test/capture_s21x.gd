extends SceneTree
## Capturas de S21x para revisar a ojo el menú con zoom y la cinta VHS (pedido de Benja, 27 de noviembre). No es una
## prueba: corre con ventana.
## Uso: timeout 150 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_s21x.gd -- /mnt/c/dev/capturas/s21x
## Guarda en esa carpeta: menu_calma_N.png (sin glitch, en 3 cuadros de la estática), menu_glitch_N.png (con la imagen
## descompuesta del todo, con 3 semillas), menu_rafaga.png (entre dos tirones de un glitch largo), menu_dificultad.png
## (la lista de dificultades) y menu_detalle.png (un trozo de la calma ampliado ×3).

const MENU := preload("res://scenes/menu/main_menu.tscn")
const GameSettings := preload("res://scripts/core/game_settings.gd")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var menu := MENU.instantiate()
	menu.use_game_state = false
	root.add_child(menu)
	menu.setup(2, GameSettings.new())
	# La captura elige el glitch: el menú no avanza solo.
	menu.set_process(false)
	var material := (menu.get_node("Vhs") as ColorRect).material as ShaderMaterial
	material.set_shader_parameter(&"glitch", 0.0)
	for index in 3:
		await create_timer(0.3).timeout
		var image := await _screen()
		image.save_png("%s/menu_calma_%d.png" % [folder, index + 1])
		if index == 0:
			var crop := image.get_region(Rect2i(140, 160, 320, 180))
			crop.resize(960, 540, Image.INTERPOLATE_NEAREST)
			crop.save_png(folder + "/menu_detalle.png")
	for index in 3:
		material.set_shader_parameter(&"glitch", 1.0)
		material.set_shader_parameter(&"glitch_seed", 137.0 * (index + 1))
		await create_timer(0.1).timeout
		(await _screen()).save_png("%s/menu_glitch_%d.png" % [folder, index + 1])
	material.set_shader_parameter(&"glitch", 0.25)
	(await _screen()).save_png(folder + "/menu_rafaga.png")
	material.set_shader_parameter(&"glitch", 0.0)
	menu._show_choice()
	await create_timer(0.2).timeout
	(await _screen()).save_png(folder + "/menu_dificultad.png")
	menu.free()
	await create_timer(0.2).timeout
	print("Capturas guardadas en ", folder)
	quit()


func _screen() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()
