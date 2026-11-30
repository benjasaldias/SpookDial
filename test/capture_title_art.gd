extends SceneTree
## Captura el arte del título (S22, 30 de noviembre) para revisarlo: la pantalla entera, de 1280×720, y las portadas de
## itch.io, recortes de 630×500 a escala 1 (itch.io las muestra a 315×250 en las listas). No es una prueba: corre con
## ventana. Los encuadres están en test/title_covers.gd. tools/export_title_art.sh las agranda sin suavizar.
## Uso: timeout 150 ~/tools/godot-wsl.sh --path "$PWD" -s res://test/capture_title_art.gd -- C:/dev/capturas/titulo
## Guarda, en esa carpeta: titulo.png (la pantalla) y, por cada portada, portada_<nombre>.png (630×500) y
## portada_<nombre>_lista.png (a 315×250, como en las listas de itch.io).

const TITLE_ART := preload("res://scenes/menu/title_art.tscn")
const TitleCovers := preload("res://test/title_covers.gd")


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var art := TITLE_ART.instantiate()
	root.add_child(art)
	for _frame in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	_save(_screen(), folder.path_join("titulo.png"))
	var homes := {}
	for cover_name: String in TitleCovers.COVERS:
		var rect := TitleCovers.apply(art, cover_name, homes)
		for _frame in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := _screen().get_region(rect)
		_save(image, folder.path_join("portada_%s.png" % cover_name))
		var small := image.duplicate() as Image
		small.resize(rect.size.x / 2, rect.size.y / 2, Image.INTERPOLATE_LANCZOS)
		_save(small, folder.path_join("portada_%s_lista.png" % cover_name))
	quit()


func _screen() -> Image:
	return root.get_texture().get_image()


func _save(image: Image, path: String) -> void:
	image.save_png(path)
	print("Captura guardada en ", path)
