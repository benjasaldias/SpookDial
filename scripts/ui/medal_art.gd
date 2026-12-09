extends RefCounted
## Los medallones de Benja (art/sprites/medallion_sprite.aseprite, 28-nov) como texturas sueltas: los usan la pantalla de
## victoria y la Colección del menú. Cada nota (S, A, B y C) es un tag con un cuadro de 36×36.


## El medallón de la nota `grade` en `frames`, como una textura suelta (el cuadro viene recortado de la hoja, un
## AtlasTexture, y el brillo del shader de la victoria cuenta los píxeles de la textura que recibe), con las esquinas
## transparentes. Null si no hay medallón.
static func texture(frames: SpriteFrames, grade: String) -> Texture2D:
	if frames == null or not frames.has_animation(grade):
		return null
	var image := frames.get_frame_texture(grade, 0).get_image()
	image.convert(Image.FORMAT_RGBA8)
	clear_outer_black(image)
	return ImageTexture.create_from_image(image)


## La silueta de `medal`: cada píxel visible en `color`, para una noche que todavía no tiene medallón.
static func silhouette(medal: Texture2D, color: Color) -> Texture2D:
	if medal == null:
		return null
	var image := medal.get_image()
	image.convert(Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.0:
				image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


## El medallón trae debajo una capa negra que llena el cuadro: adentro es el negro de los detalles, pero en las esquinas,
## fuera del medallón, se vería como un cuadrado. Se vuelve transparente solo el negro que toca el borde del cuadro
## (relleno por inundación desde los bordes); el de adentro, rodeado de metal, se queda.
static func clear_outer_black(image: Image) -> void:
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
