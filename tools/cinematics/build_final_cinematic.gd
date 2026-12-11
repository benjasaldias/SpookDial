extends SceneTree
## Arma la primera versión de la cinemática final (docs/46): los 4 escenarios (scenes/cinematics/cabin.tscn,
## cave_entrance.tscn, cave_tunnel.tscn y ritual_hall.tscn) y final_cinematic.tscn, con los personajes, las luces, los
## sonidos y un AnimationPlayer con una animación por escena (scene_1 a scene_5 y credits), según el guion (docs/45).
##
## Se corre una vez; después, las escenas son la fuente de verdad y se editan en Godot (correrlo de nuevo las pisa).
##   $G --headless --path "$PWD" -s res://tools/cinematics/build_final_cinematic.gd
## Antes, los sprites tienen que estar importados (~/tools/godot-wsl.sh --headless --path "$PWD" --import).

const OUT := "res://scenes/cinematics/"
const SPRITES := "res://art/cinematics/sprites/%s_sprite.aseprite"
const CHARACTERS := "res://art/cinematics/characters/%s_%s_frames.tres"
const SORCERER_EYES := "res://art/cinematics/characters/sorcerer_eyes.png"
const SFX := "res://audio/cinematics/%s.wav"
## El largo de una animación mientras se arma (ver _final()).
const BUILD_LENGTH := 600.0
const LIT := preload("res://shaders/cine_lit.tres")
const AIR := preload("res://shaders/cine_air.tres")
const CineSpriteScript := preload("res://scripts/cinematics/cine_sprite.gd")
const CineCharacterScript := preload("res://scripts/cinematics/cine_character.gd")
const CineLightScript := preload("res://scripts/cinematics/cine_light.gd")
const CineCameraScript := preload("res://scripts/cinematics/cine_camera.gd")
const CineStageScript := preload("res://scripts/cinematics/cine_stage.gd")
const CineLightingScript := preload("res://scripts/cinematics/cine_lighting.gd")
const CineStormScript := preload("res://scripts/cinematics/cine_storm.gd")
const CineStormSoundScript := preload("res://scripts/cinematics/cine_storm_sound.gd")
const CineBloodScript := preload("res://scripts/cinematics/cine_blood.gd")

## Dónde queda cada escenario dentro de la cinemática (uno al lado del otro, para verlos en el editor).
const OFFSETS := {
	"Cabin": Vector2(0, 0),
	"Entrance": Vector2(1000, 0),
	"Tunnel": Vector2(2000, 0),
	"Hall": Vector2(3000, 0),
	"Credits": Vector2(4000, 0),
}
## Dónde está León en el salón (sus pies, antes de levitar) y su pecho, de donde sale la tormenta.
const LEON_SPOT := Vector2(90, 130)
## En la cabaña (escena 3), León se deshace amarrado en su silla (TiedDisappear: la animación disappear de Benja, sus
## 12 cuadros en 0,9 s, pasada a la pose sentada), y en ese tiempo se apagan él y su sombra (Benja, 10-dic).
const LEON_DISAPPEAR := 0.9
## Los crujidos de la levitación (S22, 10-dic: las grabaciones de Benja): 4 quiebres para los tirones con la cara
## tranquila (Creak1 a Creak4) y 4 crujidos más violentos para los de la cara asustada (Crack1 a Crack4), en un orden
## fijo que no se repite seguido.
const CREAK_ORDER := [1, 3, 2, 4, 3, 1, 4, 2]
const CRACK_ORDER := [1, 3, 2, 4, 2, 1, 4, 3]
## Los brujos del salón (el sprite de Benja, 10-dic): su capa neutral sola o con un accesorio, y dónde están sus pies.
## Rodean el círculo por detrás y por los lados, sin tapar el altar: los de las puntas, sin accesorio; los del medio,
## con cuernos y sombrero, y junto al altar, la calavera y la máscara. Se repite solo el neutral (Benja: si se
## repite, 2 neutrales o 2 con sombrero).
const BRUJOS := [
	["Brujo1", "neutral", Vector2(22, 140)],
	["Brujo2", "horns", Vector2(36, 118)],
	["Brujo3", "skull", Vector2(62, 106)],
	["Brujo4", "mask", Vector2(118, 106)],
	["Brujo5", "hat", Vector2(144, 118)],
	["Brujo6", "neutral", Vector2(158, 140)],
]
const LEON_CHEST := 16
## La cabeza de Matías en los créditos: dónde va y a qué escala (Benja, 9-dic: ×4, excepción a la regla 10).
const HEAD_SPOT := Vector2(90, 40)
const HEAD_SCALE := 4
## Los colores de las luces.
const SCREEN_BLUE := Color(0.45, 0.65, 1.0)
const FLAME := Color(1.0, 0.68, 0.38)
const FIRE_RED := Color(1.0, 0.42, 0.24)
const MOON := Color(0.45, 0.55, 0.85)
const LAMP := Color(0.92, 0.94, 1.0)
const RAY_RED := Color(1.0, 0.2, 0.18)

var _owner: Node
var _anim: Animation
## Si una llamada pisó a otra (call_at): la cinemática no se guarda.
var _failed := false


func _init() -> void:
	var tilesets := {
		"cabin": _tileset("res://art/cinematics/tiles/cabin_tiles.png", "res://art/cinematics/tiles/cabin_tileset.tres"),
		"cave": _tileset("res://art/cinematics/tiles/cave_tiles.png", "res://art/cinematics/tiles/cave_tileset.tres"),
	}
	_save(_cabin(tilesets["cabin"]), "cabin.tscn")
	_save(_entrance(tilesets["cave"]), "cave_entrance.tscn")
	_save(_tunnel(tilesets["cave"]), "cave_tunnel.tscn")
	_save(_hall(tilesets["cave"]), "ritual_hall.tscn")
	_save(_credits(), "credits_face.tscn")
	var final := _final()
	if _failed:
		push_error("final_cinematic.tscn no se guardó: hay llamadas que se pisan (arriba).")
		final.free()
		quit(1)
		return
	_save(final, "final_cinematic.tscn")
	print("listo")
	quit()


# --- Herramientas ---------------------------------------------------------------------------------------------------

func _tileset(texture_path: String, save_path: String) -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(16, 16)
	var source := TileSetAtlasSource.new()
	source.texture = load(texture_path)
	source.texture_region_size = Vector2i(16, 16)
	var size := source.texture.get_size()
	for y in int(size.y) / 16:
		for x in int(size.x) / 16:
			source.create_tile(Vector2i(x, y))
	tileset.add_source(source, 0)
	ResourceSaver.save(tileset, save_path, ResourceSaver.FLAG_CHANGE_PATH)
	return load(save_path)


func _save(root: Node, file: String) -> void:
	var packed := PackedScene.new()
	var error := packed.pack(root)
	assert(error == OK, "no se pudo empaquetar " + file)
	error = ResourceSaver.save(packed, OUT + file)
	assert(error == OK, "no se pudo guardar " + file)
	print("escena ", file)
	root.free()


func _add(parent: Node, child: Node, child_name: String) -> Node:
	child.name = child_name
	parent.add_child(child)
	child.owner = _owner
	return child


func _node(parent: Node, child_name: String, z := 0, y_sort := false) -> Node2D:
	var node := Node2D.new()
	node.z_index = z
	node.y_sort_enabled = y_sort
	return _add(parent, node, child_name)


## Un objeto animado de Claude (art/cinematics/sprites/), con su pie en `spot`. Lo que brilla va en el grupo cine_glow.
func _sprite(parent: Node, child_name: String, asset: String, anim: String, spot: Vector2, glow := false,
		once: PackedStringArray = []) -> AnimatedSprite2D:
	var sprite: AnimatedSprite2D = CineSpriteScript.new()
	sprite.sprite_frames = load(SPRITES % asset)
	sprite.centered = false
	var size := sprite.sprite_frames.get_frame_texture(anim, 0).get_size()
	sprite.offset = Vector2(-floorf(size.x / 2.0), -size.y)
	sprite.set(&"once", once)
	sprite.set(&"anim", StringName(anim))
	sprite.set(&"spot", spot)
	if glow:
		sprite.add_to_group(&"cine_glow", true)
	return _add(parent, sprite, child_name)


func _light(parent: Node, child_name: String, at: Vector2, radius: float, energy: float, color: Color,
		flicker := 0.0, cone := 0.0, direction := 90.0, halo := 0.0) -> Node2D:
	var light: Node2D = CineLightScript.new()
	light.position = at
	light.set(&"radius", radius)
	light.set(&"energy", energy)
	light.set(&"color", color)
	light.set(&"flicker", flicker)
	light.set(&"cone_degrees", cone)
	light.set(&"direction_degrees", direction)
	light.set(&"halo", halo)
	return _add(parent, light, child_name)


func _marker(parent: Node, marker_name: String, at: Vector2) -> void:
	var marker := Marker2D.new()
	marker.position = at
	_add(parent, marker, marker_name)


func _rect_polygon(parent: Node, child_name: String, rect: Rect2, color: Color, material: Material = null,
		z := 0) -> Polygon2D:
	var polygon := Polygon2D.new()
	polygon.polygon = PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end,
			Vector2(rect.position.x, rect.end.y)])
	polygon.color = color
	polygon.z_index = z
	if material != null:
		polygon.material = material
	return _add(parent, polygon, child_name)


func _tiles(parent: Node, child_name: String, tileset: TileSet, cells: Dictionary, z: int) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.tile_set = tileset
	layer.z_index = z
	for cell: Vector2i in cells:
		layer.set_cell(cell, 0, cells[cell])
	return _add(parent, layer, child_name)


func _root(root_name: String) -> Node2D:
	var root := Node2D.new()
	root.name = root_name
	_owner = root
	return root


## Un personaje de Benja con sus poses.
func _character(parent: Node, child_name: String, who: String, anim: String, spot: Vector2) -> Node2D:
	var character: Node2D = CineCharacterScript.new()
	character.set(&"body_frames", load(CHARACTERS % [who, "body"]))
	if ResourceLoader.exists(CHARACTERS % [who, "face"]):
		character.set(&"face_frames", load(CHARACTERS % [who, "face"]))
	if ResourceLoader.exists(CHARACTERS % [who, "gear"]):
		character.set(&"gear_frames", load(CHARACTERS % [who, "gear"]))
	if ResourceLoader.exists(SPRITES % (who + "_poses")):
		character.set(&"pose_frames", load(SPRITES % (who + "_poses")))
	character.set(&"anim", StringName(anim))
	character.set(&"spot", spot)
	if who == "matias":
		# Hacia dónde mira y dónde lleva el celular en las poses que lo tienen en la mano (Benja, 9-dic: la linterna
		# alumbra hacia donde mira).
		var facing: Dictionary[StringName, float] = {&"FloorPhone": -90.0, &"PhoneUp": -90.0, &"HoldCam": 90.0}
		var hand: Dictionary[StringName, Vector2] = {
			&"FloorPhone": Vector2(13, -21), &"PhoneUp": Vector2(13, -17), &"HoldCam": Vector2(0, -12),
		}
		character.set(&"pose_facing", facing)
		character.set(&"pose_hand", hand)
	return _add(parent, character, child_name)


## Un brujo de Benja (sorcerer_sprite: tags idle y eyes), con el pie en `spot` y la luz de la escena, como los demás
## personajes (sin borde: Benja, 10-dic). Sus ojos rojos van aparte, en el grupo cine_glow (la luz de la escena no los
## apaga), escondidos hasta que miran a Matías.
func _brujo(parent: Node, child_name: String, variant: String, spot: Vector2) -> AnimatedSprite2D:
	var brujo: AnimatedSprite2D = CineSpriteScript.new()
	brujo.sprite_frames = load(CHARACTERS % ["sorcerer", variant])
	brujo.centered = false
	var image := brujo.sprite_frames.get_frame_texture(&"idle", 0).get_image()
	var used := image.get_used_rect()
	# El pie es la última fila con píxeles (la hoja tiene aire abajo) y el centro, el de la hoja.
	brujo.offset = Vector2(-floorf(image.get_width() / 2.0), -used.end.y)
	brujo.set(&"anim", &"idle")
	brujo.set(&"spot", spot)
	_add(parent, brujo, child_name)
	var eyes := Sprite2D.new()
	eyes.texture = load(SORCERER_EYES)
	eyes.centered = false
	eyes.offset = brujo.offset
	eyes.visible = false
	eyes.add_to_group(&"cine_glow", true)
	_add(brujo, eyes, "Eyes")
	return brujo


# --- Los escenarios -----------------------------------------------------------------------------------------------

## La cabaña de las escenas 1 y 3 (y de la intro): el muro del fondo con la puerta y la ventana, el piso, las literas,
## el escritorio de Matías, la silla de León, la vela, la sombra y la viga del techo.
func _cabin(tileset: TileSet) -> Node2D:
	var root := _root("Cabin")
	var walls := {}
	var floor_cells := {}
	for x in 13:
		walls[Vector2i(x, 0)] = Vector2i(0, 2)
		walls[Vector2i(x, 1)] = Vector2i(x % 4, 1)
		walls[Vector2i(x, 2)] = Vector2i((x + 2) % 4, 1)
		walls[Vector2i(x, 3)] = Vector2i(1, 2)
		for y in range(4, 12):
			floor_cells[Vector2i(x, y)] = Vector2i((x * 3 + y) % 4, 0)
	for y in range(4, 12):
		walls[Vector2i(0, y)] = Vector2i(2, 2)
		walls[Vector2i(12, y)] = Vector2i(3, 2)
	_tiles(root, "Floor", tileset, floor_cells, -6)
	_tiles(root, "Walls", tileset, walls, -5)
	var wall := _node(root, "Wall", -4)
	_sprite(wall, "Door", "cabin_door", "Closed", Vector2(34, 64))
	_sprite(wall, "Window", "cabin_window", "Idle", Vector2(160, 40))
	_sprite(wall, "Glass", "cabin_window_glass", "Day", Vector2(160, 37), true)
	var shadow := _sprite(wall, "LeonShadow", "leon_shadow", "Still", Vector2(90, 64), false, ["Grow", "Wings"])
	shadow.visible = false
	var world := _node(root, "World", 0, true)
	_sprite(world, "Bunk", "cabin_bunk", "Idle", Vector2(30, 150))
	var desk := _sprite(world, "Desk", "cabin_desk", "Day", Vector2(164, 92))
	_sprite(desk, "Screen", "cabin_screen", "Off", Vector2(1, -31), true, ["Cracked"])
	_sprite(desk, "Notebook", "notebook_prop", "Open", Vector2(-17, -27)).visible = false
	_sprite(desk, "Sparks", "pc_sparks", "None", Vector2(1, -22), true, ["Burst"]).add_to_group(&"cine_flash", true)
	_sprite(desk, "Smoke", "pc_smoke", "Rise", Vector2(3, -30), false).visible = false
	_sprite(desk, "Piuchen", "piuchen", "None", Vector2(10, -26), false, ["Fall", "Hit"])
	_sprite(world, "DeskChair", "desk_chair", "Fallen", Vector2(150, 110)).visible = false
	_sprite(world, "FloorNotebook", "notebook_prop", "Closed", Vector2(138, 120)).visible = false
	_sprite(world, "LeonChair", "leon_chair", "Tied", Vector2(92, 122))
	_sprite(world, "CutRopes", "cut_ropes", "Idle", Vector2(92, 127)).visible = false
	# Las cuerdas de León, aparte, para que se queden mientras él se deshace (su fila 55 coincide con los pies de León).
	_sprite(world, "TiedRopes", "leon_ropes", "Tied", Vector2(92, 132)).visible = false
	_sprite(world, "Candle", "candle", "Idle", Vector2(110, 131), false, ["Out"]).visible = false
	var front := _node(root, "Front", 5)
	_sprite(front, "Beam", "cabin_beam", "Idle", Vector2(104, 18))
	_sprite(front, "PiuchenEyes", "piuchen_eyes", "Closed", Vector2(60, 15), true, ["Open"])
	var lights := _node(root, "Lights")
	_light(lights, "WindowLight", Vector2(160, 34), 170.0, 0.55, Color(0.78, 0.82, 0.92), 0.0, 70.0, 100.0)
	_light(lights, "ScreenLight", Vector2(165, 60), 90.0, 0.0, SCREEN_BLUE, 0.04, 80.0, 95.0)
	_light(lights, "CandleLight", Vector2(110, 120), 160.0, 0.0, FLAME, 0.18)
	_light(lights, "DoorLight", Vector2(34, 52), 60.0, 0.0, MOON, 0.0, 70.0, 90.0)
	var markers := _node(root, "Markers")
	for pair in [["MatiasDesk", Vector2(164, 102)], ["LeonChair", Vector2(92, 123)], ["AgustinBunk", Vector2(30, 153)],
			["GonzaloDoor", Vector2(54, 74)], ["Door", Vector2(34, 66)], ["MatiasStart", Vector2(126, 100)]]:
		_marker(markers, pair[0], pair[1])
	return root


## La entrada trasera de la cueva (escena 2): la pared del acantilado con la grieta, el suelo de roca mojada, el
## sendero, las rocas, la neblina y la espuma del mar que revienta abajo.
func _entrance(tileset: TileSet) -> Node2D:
	var root := _root("Entrance")
	_rect_polygon(root, "Sky", Rect2(-16, -16, 212, 64), Color(0.035, 0.04, 0.07), null, -8)
	var walls := {}
	var floor_cells := {}
	for x in range(-1, 13):
		walls[Vector2i(x, 1)] = Vector2i(0, 2)
		for y in range(2, 6):
			walls[Vector2i(x, y)] = Vector2i((x + y) % 4, 1)
		walls[Vector2i(x, 6)] = Vector2i(1, 2)
		for y in range(7, 12):
			floor_cells[Vector2i(x, y)] = Vector2i((x * 5 + y * 3) % 4, 0)
	# El sendero, de abajo a la izquierda hasta la grieta.
	for step in 6:
		var cell := Vector2i(2 + step, 11 - step)
		if step == 5:
			cell = Vector2i(7, 6)
		floor_cells[cell] = Vector2i(2, 2)
	floor_cells[Vector2i(3, 9)] = Vector2i(3, 2)
	floor_cells[Vector2i(10, 8)] = Vector2i(3, 2)
	_tiles(root, "Floor", tileset, floor_cells, -6)
	_tiles(root, "Walls", tileset, walls, -5)
	var wall := _node(root, "Wall", -4)
	_sprite(wall, "Crack", "cave_crack", "Idle", Vector2(112, 101))
	_sprite(wall, "CrackGlow", "crack_glow", "Flicker", Vector2(114, 88), true).modulate.a = 0.0
	var world := _node(root, "World", 0, true)
	_sprite(world, "RockBig", "cave_rock", "Big", Vector2(26, 138))
	_sprite(world, "RockPointy", "cave_rock", "Pointy", Vector2(152, 120))
	_sprite(world, "RockSmall", "cave_rock", "Small", Vector2(66, 114))
	_sprite(world, "RockSmall2", "cave_rock", "Small", Vector2(142, 152))
	_sprite(world, "RockBig2", "cave_rock", "Big", Vector2(170, 178))
	_sprite(world, "RockPointy2", "cave_rock", "Pointy", Vector2(10, 106))
	var front := _node(root, "Front", 5)
	var fog := _sprite(front, "Fog", "fog_band", "Idle", Vector2(90, 54), true)
	fog.modulate.a = 0.35
	_sprite(front, "FogLow", "fog_band", "Idle", Vector2(70, 186), true).modulate.a = 0.3
	_sprite(front, "Spray", "sea_spray", "None", Vector2(150, 183), true, ["Burst"]).modulate.a = 0.55
	var lights := _node(root, "Lights")
	_light(lights, "CrackLight", Vector2(114, 82), 26.0, 0.0, FLAME, 0.3)
	_light(lights, "Moon", Vector2(40, -30), 280.0, 0.55, MOON)
	var markers := _node(root, "Markers")
	for pair in [["PathStart", Vector2(36, 196)], ["GonzaloStop", Vector2(98, 128)], ["AgustinStop", Vector2(122, 134)],
			["CaveMouth", Vector2(112, 101)]]:
		_marker(markers, pair[0], pair[1])
	return root


const TUNNEL_CANDLES := [236, 208, 180, 152, 124, 96, 68, 40]


## El túnel (escena 4): angosto, de roca húmeda, que sube hacia el fondo, con la fila de velas apagadas y la cámara del
## vlog tirada en el suelo.
func _tunnel(tileset: TileSet) -> Node2D:
	var root := _root("Tunnel")
	_rect_polygon(root, "Dark", Rect2(-16, -40, 212, 500), Color(0.01, 0.01, 0.016), null, -8)
	var walls := {}
	var floor_cells := {}
	for y in range(0, 27):
		for x in range(-1, 12):
			if x >= 3 and x <= 7:
				floor_cells[Vector2i(x, y)] = Vector2i((x * 7 + y * 3) % 4, 0)
				if (x * 13 + y * 5) % 11 == 0:
					floor_cells[Vector2i(x, y)] = Vector2i(3, 2)
			elif y < 2:
				walls[Vector2i(x, y)] = Vector2i(0, 2)
			else:
				walls[Vector2i(x, y)] = Vector2i((x + y * 3) % 4, 1)
	_tiles(root, "Floor", tileset, floor_cells, -6)
	_tiles(root, "Walls", tileset, walls, -5)
	var world := _node(root, "World", 0, true)
	for index in TUNNEL_CANDLES.size():
		_sprite(world, "Candle%d" % (index + 1), "tunnel_candle", "Off", Vector2(70, TUNNEL_CANDLES[index]), false,
				["Ignite"])
	var camera := _sprite(world, "VlogCamera", "vlog_camera", "Idle", Vector2(104, 262))
	_sprite(camera, "Rec", "rec_light", "Blink", Vector2(4, -5), true)
	_sprite(world, "Rock", "cave_rock", "Small", Vector2(58, 312))
	_sprite(world, "Rock2", "cave_rock", "Small", Vector2(122, 186))
	var lights := _node(root, "Lights")
	for index in TUNNEL_CANDLES.size():
		_light(lights, "CandleLight%d" % (index + 1), Vector2(70, TUNNEL_CANDLES[index] - 8), 38.0, 0.0, FLAME, 0.2)
	var markers := _node(root, "Markers")
	for pair in [["Entry", Vector2(90, 420)], ["Listen", Vector2(90, 330)], ["Camera", Vector2(94, 266)],
			["TunnelEnd", Vector2(90, 30)]]:
		_marker(markers, pair[0], pair[1])
	return root


## El salón del ritual (escena 5): la caverna con el altar y su fuego al fondo, el círculo de piedras, los brujos y la
## roca donde se esconde Matías. La tormenta de la levitación va en León (_final).
func _hall(tileset: TileSet) -> Node2D:
	var root := _root("Hall")
	_rect_polygon(root, "Air", Rect2(-16, -16, 212, 212), Color(0, 0, 0), AIR, -8)
	var walls := {}
	var floor_cells := {}
	for x in range(-1, 13):
		walls[Vector2i(x, 1)] = Vector2i(0, 2)
		for y in range(2, 5):
			walls[Vector2i(x, y)] = Vector2i((x * 3 + y) % 4, 1)
		walls[Vector2i(x, 5)] = Vector2i(1, 2)
		for y in range(6, 12):
			floor_cells[Vector2i(x, y)] = Vector2i((x * 5 + y) % 4, 0)
	_tiles(root, "Floor", tileset, floor_cells, -6)
	_tiles(root, "Walls", tileset, walls, -5)
	var world := _node(root, "World", 0, true)
	var altar := _sprite(world, "Altar", "altar", "Idle", Vector2(90, 90))
	_sprite(altar, "Fire", "altar_fire", "Burn", Vector2(0, -26), true)
	for index in 12:
		var angle := TAU * index / 12.0
		var at := Vector2(90 + roundf(cos(angle) * 46), 128 + roundf(sin(angle) * 15))
		_sprite(world, "Stone%d" % (index + 1), "ritual_stone", ["A", "B", "C"][index % 3], at)
	for brujo in BRUJOS:
		_brujo(world, brujo[0], brujo[1], brujo[2])
	_sprite(world, "Flashlight", "handheld", "Flashlight", Vector2(116, 172), true)
	_sprite(world, "LitRock", "cave_rock", "Small", Vector2(94, 178))
	_sprite(world, "HideRock", "cave_rock", "Big", Vector2(28, 180))
	var lights := _node(root, "Lights")
	_light(lights, "FireLight", Vector2(90, 58), 160.0, 1.1, FIRE_RED, 0.2, 0.0, 90.0, 0.25)
	# La linterna que se les cayó alumbra a Gonzalo y a Agustín, tendidos.
	_light(lights, "FlashlightLight", Vector2(114, 170), 60.0, 0.8, LAMP, 0.0, 34.0, 210.0)
	# Las velas del túnel, que se ven por su boca: alumbran apenas a Matías escondido y cuando sale de la roca (ahí
	# empieza la tormenta, así que tiene que verse).
	_light(lights, "TunnelLight", Vector2(-12, 166), 100.0, 0.95, FLAME, 0.12)
	var markers := _node(root, "Markers")
	for pair in [["TunnelMouth", Vector2(-14, 172)], ["HideRock", Vector2(28, 172)], ["LeonRitual", LEON_SPOT],
			["DownSpot1", Vector2(76, 160)], ["DownSpot2", Vector2(122, 151)], ["StepOut", Vector2(52, 158)]]:
		_marker(markers, pair[0], pair[1])
	for brujo in BRUJOS:
		_marker(markers, String(brujo[0]).replace("Brujo", "BrujoSpot"), brujo[2])
	return root


## Los créditos: la cabeza de Matías al centro, a ×4, con su animación Levitate (se aclara y llora sangre), y la
## sangre que sigue cayendo de su cara hasta el borde del cuadro (Benja, 9-dic).
func _credits() -> Node2D:
	var root := _root("CreditsFace")
	_rect_polygon(root, "Black", Rect2(-16, -16, 212, 212), Color(0, 0, 0), null, -8)
	var face := _node(root, "Face")
	face.position = HEAD_SPOT
	face.scale = Vector2(HEAD_SCALE, HEAD_SCALE)
	face.add_to_group(&"cine_glow", true)
	var head := AnimatedSprite2D.new()
	head.sprite_frames = load(CHARACTERS % ["matias", "head"])
	head.animation = &"Levitate"
	head.centered = false
	# La tira es de 48 px de ancho: su centro queda en el centro del cuadro.
	head.offset = Vector2(-24, 0)
	_add(face, head, "Head")
	var blood: Node2D = CineBloodScript.new()
	# Los hilos siguen las 2 líneas de sangre de su cara asustada (las columnas 19 y 27), desde la última fila de la
	# cara, cuando la sangre llega ahí: en el cuadro 4 de su Levitate, que se ve a los 4 + 4 × 0,4 = 5,6 s.
	blood.set(&"starts", PackedVector2Array([Vector2(-5, 19), Vector2(3, 19)]))
	blood.set(&"start_times", PackedFloat32Array([5.6, 5.8]))
	blood.set(&"bottom", (180.0 - HEAD_SPOT.y) / HEAD_SCALE)
	blood.set(&"speed", 1.6)
	_add(face, blood, "Blood")
	return root


# --- La cinemática ------------------------------------------------------------------------------------------------

func _final() -> Node2D:
	var root := Node2D.new()
	root.name = "FinalCinematic"
	root.set_script(CineStageScript)
	_owner = root
	var scenes := {
		"Cabin": "cabin.tscn", "Entrance": "cave_entrance.tscn", "Tunnel": "cave_tunnel.tscn",
		"Hall": "ritual_hall.tscn", "Credits": "credits_face.tscn",
	}
	for scene_name in scenes:
		var instance: Node2D = load(OUT + scenes[scene_name]).instantiate()
		instance.position = OFFSETS[scene_name]
		instance.visible = scene_name == "Cabin"
		_add(root, instance, scene_name)
		# Hijos editables: los personajes van dentro del mundo de cada escenario.
		root.set_editable_instance(instance, true)
	# Los personajes, dentro del mundo de cada escenario (ordenados por Y con los objetos).
	var cabin := root.get_node("Cabin/World")
	_character(cabin, "Leon", "leon", "TiedDown", Vector2(92, 123))
	_character(cabin, "Matias", "matias", "Notebook", Vector2(126, 100))
	_character(cabin, "Gonzalo", "gonzalo", "IR", Vector2(54, 74))
	_character(cabin, "Agustin", "agustin", "SitRead", Vector2(30, 153))
	# Las linternas en la mano alumbran hacia donde mira quien las lleva y giran de golpe con él (Benja, 9-dic).
	_light(root.get_node("Cabin/World/Matias"), "PhoneLight", Vector2(5, -18), 130.0, 0.0, LAMP, 0.0, 24.0, -90.0) \
			.set(&"held", true)
	var entrance := root.get_node("Entrance/World")
	_character(entrance, "Gonzalo", "gonzalo", "WU", Vector2(30, 200))
	_character(entrance, "Agustin", "agustin", "WU", Vector2(52, 210))
	_light(root.get_node("Entrance/World/Gonzalo"), "Flashlight", Vector2(5, -20), 110.0, 0.9, LAMP, 0.0, 22.0, -90.0) \
			.set(&"held", true)
	_light(root.get_node("Entrance/World/Agustin"), "Flashlight", Vector2(-5, -20), 100.0, 0.85, LAMP, 0.0, 22.0,
			-90.0).set(&"held", true)
	var tunnel := root.get_node("Tunnel/World")
	_character(tunnel, "Matias", "matias", "WU", Vector2(90, 440))
	_light(root.get_node("Tunnel/World/Matias"), "PhoneLight", Vector2(4, -18), 120.0, 0.95, LAMP, 0.0, 24.0, -90.0) \
			.set(&"held", true)
	var hall := root.get_node("Hall/World")
	var leon := _character(hall, "Leon", "leon", "Lying", LEON_SPOT)
	# La tormenta roja sale de León y lo sigue al levitar; su luz la enciende CineStorm con los rayos que se ven.
	var storm_light := _light(leon, "StormLight", Vector2(0, -LEON_CHEST), 150.0, 0.0, RAY_RED, 0.0, 0.0, 90.0, 0.35)
	var storm: Node2D = CineStormScript.new()
	storm.z_index = 6
	storm.z_as_relative = false
	storm.set(&"chest", LEON_CHEST)
	storm.set(&"light", storm_light)
	storm.add_to_group(&"cine_glow", true)
	storm.add_to_group(&"cine_flash", true)
	_add(leon, storm, "Storm")
	_character(hall, "Matias", "matias", "WU", Vector2(-14, 172))
	# Gonzalo y Agustín, inconscientes en el suelo, sin que se les vea la cara (Benja, 9-dic).
	_character(hall, "Gonzalo", "gonzalo", "Down", Vector2(76, 160))
	_character(hall, "Agustin", "agustin", "Down", Vector2(122, 151))
	var camera: Camera2D = CineCameraScript.new()
	camera.set(&"spot", Vector2(104, 90))
	_add(root, camera, "Camera")
	var fade := CanvasLayer.new()
	fade.layer = 10
	_add(root, fade, "Fade")
	var black := ColorRect.new()
	black.color = Color(0, 0, 0, 1)
	black.size = Vector2(180, 180)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(fade, black, "Black")
	var sound := _node(root, "Sound")
	for pair in [
		["Rain", "cine_rain", "Ambience", -4.0], ["Sea", "cine_sea", "Ambience", -2.0],
		["Wind", "", "Ambience", -14.0], ["Typing", "cine_typing", "Effects", -10.0],
		["PcOn", "cine_pc_on", "Effects", -8.0], ["Door", "", "Effects", -6.0],
		["DoorBang", "cine_door_bang", "Effects", -6.0], ["Wings", "cine_wings", "Effects", -4.0],
		["WingsRoof", "cine_wings_roof", "Effects", -4.0], ["WingsFall", "cine_wings_fall", "Effects", -4.0],
		["PcHit", "cine_pc_hit", "Effects", -2.0], ["Sparks", "cine_sparks", "Effects", -6.0],
		["ChairFall", "cine_chair_fall", "Effects", -4.0], ["Flash", "", "Effects", -8.0],
		["Candle", "cine_candle", "Effects", -8.0], ["Drips", "cine_drips", "Ambience", -6.0],
		["ChantFar", "cine_chant_far", "Ambience", -12.0], ["Chant", "cine_chant", "Ambience", -3.0],
		["ChantLow", "cine_chant_low", "Ambience", -2.0], ["Fire", "cine_fire", "Ambience", -12.0],
		["Creak1", "cine_creak_1", "Effects", -10.0], ["Creak2", "cine_creak_2", "Effects", -10.0],
		["Creak3", "cine_creak_3", "Effects", -10.0], ["Creak4", "cine_creak_4", "Effects", -10.0],
		["Crack1", "cine_crack_1", "Effects", -7.0], ["Crack2", "cine_crack_2", "Effects", -7.0],
		["Crack3", "cine_crack_3", "Effects", -7.0], ["Crack4", "cine_crack_4", "Effects", -7.0],
		["Burst", "cine_burst", "Effects", 3.0], ["Crackle", "cine_crackle", "Effects", -6.0],
		["CreditsMusic", "cine_credits_music", "Ambience", -6.0], ["Notify", "", "Effects", -4.0],
		# La versión 8 (Benja, 10-dic): el cuello de León, las cenizas, las bisagras y la vela que se apaga.
		["NeckCrack", "cine_neck_crack", "Effects", -8.0], ["Ash", "cine_ash", "Effects", -6.0],
		["DoorCreak", "cine_door_creak", "Effects", -8.0], ["CandleOut", "cine_candle_out", "Effects", -8.0],
	]:
		var player := AudioStreamPlayer.new()
		var path: String = SFX % pair[1] if pair[1] != "" else ""
		match pair[0]:
			"Wind":
				# El viento de Benja en bucle sin corte (tools/cinematics/cine_sounds.py; S22, 10-dic).
				path = SFX % "cine_wind"
			"Door":
				path = "res://audio/sfx/scare_slam.wav"
			"Flash":
				path = "res://audio/sfx/phone_flash.wav"
			"Notify":
				path = "res://audio/sfx/chat_notify.wav"
		player.stream = load(path)
		player.bus = pair[2]
		player.volume_db = pair[3]
		_add(sound, player, pair[0])
	# Los rayos de la tormenta, cada uno con su sonido según su largo (Benja, 10-dic).
	var storm_sound: Node = CineStormSoundScript.new()
	storm_sound.set(&"storm", storm)
	for pair in [["zaps", "cine_zap_%d", 4], ["bolts", "cine_bolt_%d", 3], ["thunders", "cine_thunder_%d", 2]]:
		var streams: Array[AudioStream] = []
		for index in pair[2]:
			streams.append(load(SFX % (pair[1] % (index + 1))))
		storm_sound.set(StringName(pair[0]), streams)
	_add(sound, storm_sound, "Storm")
	var lighting: Node = CineLightingScript.new()
	lighting.set(&"root", root)
	var extra: Array[ShaderMaterial] = [AIR]
	lighting.set(&"materials", extra)
	_add(root, lighting, "Lighting")
	var animation_player := AnimationPlayer.new()
	# Los métodos (el diálogo, los sonidos) se llaman en el momento justo, no al final del cuadro.
	animation_player.callback_mode_method = AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
	_add(root, animation_player, "AnimationPlayer")
	var library := AnimationLibrary.new()
	for pair in [["scene_1", _scene_1], ["scene_2", _scene_2], ["scene_3", _scene_3], ["scene_4", _scene_4],
			["scene_5", _scene_5], ["credits", _scene_credits]]:
		_anim = Animation.new()
		# Mientras se arma, la animación es larga: value_track_interpolate() (jump) no mira más allá de su largo, y con
		# el de por defecto (1 s) devolvía el valor del primer segundo (Matías se deslizaba hacia la izquierda antes de
		# sentarse al escritorio; Benja, 9-dic).
		_anim.length = BUILD_LENGTH
		var length: float = pair[1].call()
		_anim.length = length
		library.add_animation(pair[0], _anim)
		print(pair[0], ": ", length, " s")
	animation_player.add_animation_library("", library)
	root.set(&"animation_player", animation_player)
	root.set(&"sequence", PackedStringArray(["scene_1", "scene_2", "scene_3", "scene_4", "scene_5", "credits"]))
	root.set(&"credit_keys", PackedStringArray([
		"CINE_CREDITS_GAME_TITLE",
		"CINE_CREDITS_DESIGN_TITLE", "CINE_CREDITS_DESIGN",
		"CINE_CREDITS_SOUND_TITLE", "CINE_CREDITS_SOUND",
		"CINE_CREDITS_FONTS_TITLE", "CINE_CREDITS_FONTS",
		"CINE_CREDITS_ENGINE_TITLE", "CINE_CREDITS_ENGINE",
		"CINE_CREDITS_THANKS_TITLE", "CINE_CREDITS_THANKS",
	]))
	return root


# --- Las pistas ----------------------------------------------------------------------------------------------------

func _track(path: String, continuous: bool) -> int:
	var index := _anim.find_track(NodePath(path), Animation.TYPE_VALUE)
	if index == -1:
		index = _anim.add_track(Animation.TYPE_VALUE)
		_anim.track_set_path(index, NodePath(path))
		_anim.value_track_set_update_mode(index,
				Animation.UPDATE_CONTINUOUS if continuous else Animation.UPDATE_DISCRETE)
		_anim.track_set_interpolation_type(index,
				Animation.INTERPOLATION_LINEAR if continuous else Animation.INTERPOLATION_NEAREST)
	return index


## Un valor que cambia de golpe en `t`.
func k(t: float, path: String, value: Variant) -> void:
	_anim.track_insert_key(_track(path, false), t, value)


## Un valor que llega de a poco: se interpola desde la llave anterior de la misma pista.
func lin(t: float, path: String, value: Variant) -> void:
	_anim.track_insert_key(_track(path, true), t, value)


## Un valor que se interpola, pero que cambia de golpe en `t` (lo deja como estaba justo antes).
func jump(t: float, path: String, value: Variant) -> void:
	var index := _track(path, true)
	if _anim.track_get_key_count(index) > 0:
		_anim.track_insert_key(index, maxf(t - 0.01, 0.0), _anim.value_track_interpolate(index, maxf(t - 0.01, 0.0)))
	_anim.track_insert_key(index, t, value)


## Una llamada en `t`. Una pista no guarda 2 claves en el mismo momento (la segunda reemplaza a la primera, y así se
## perdía el hush() del comienzo de cada escena): si ya hay una, se avisa y no se arma la escena.
func call_at(t: float, path: String, method: String, args: Array = []) -> void:
	var index := _anim.find_track(NodePath(path), Animation.TYPE_METHOD)
	if index == -1:
		index = _anim.add_track(Animation.TYPE_METHOD)
		_anim.track_set_path(index, NodePath(path))
	var taken := _anim.track_find_key(index, t, Animation.FIND_MODE_APPROX)
	if taken != -1:
		push_error("%s ya llama a %s en %.2f s: no cabe %s" % [path, _anim.method_track_get_name(index, taken), t, method])
		_failed = true
	_anim.track_insert_key(index, t, {"method": StringName(method), "args": args})


func sfx(t: float, sound_name: String) -> void:
	call_at(t, "Sound/" + sound_name, "play", [0.0])


func stop_sfx(t: float, sound_name: String) -> void:
	call_at(t, "Sound/" + sound_name, "stop")


## Una línea del guion: se muestra en `t` y dura según sus palabras (unas 3 por segundo, nunca menos de 2 s, más el
## tiempo de leerla). Devuelve cuándo termina. Desde la versión 3 la cinemática no tiene diálogo (Benja, 9-dic: los
## personajes solo actúan y el resto queda a la interpretación); las líneas siguen en messages.csv (CINE_FINAL_*) y
## los comentarios de cada escena dicen dónde iban.
func say(t: float, key: String, speaker: String, words: int, style := "talk") -> float:
	call_at(t, ".", "say", [key, StringName(speaker), StringName(style)])
	var seconds := maxf(2.0, words / 3.0 + 0.8)
	call_at(t + seconds, ".", "clear_line")
	return t + seconds


## Lo común al comienzo de cada escena: se callan los sonidos (y se borra la línea), se ve solo su escenario, la cámara
## y la luz ambiente.
func begin(scene_name: String, camera: Vector2, ambient: Color, black := 0.0) -> void:
	call_at(0.0, ".", "hush")
	for other in OFFSETS:
		k(0.0, other + ":visible", other == scene_name)
	lin(0.0, "Camera:spot", OFFSETS[scene_name] + camera)
	lin(0.0, "Lighting:ambient", ambient)
	lin(0.0, "Fade/Black:color", Color(0, 0, 0, black))


## Camina de `from` a `to` en `seconds` con la animación `walk`, y queda en `end`.
func walk(t: float, who: String, from: Vector2, to: Vector2, seconds: float, walk_anim: String, end_anim: String) -> float:
	k(t, who + ":anim", StringName(walk_anim))
	lin(t, who + ":spot", from)
	lin(t + seconds, who + ":spot", to)
	k(t + seconds, who + ":anim", StringName(end_anim))
	return t + seconds


func fade(t: float, seconds: float, to_black: bool) -> void:
	lin(t, "Fade/Black:color", Color(0, 0, 0, 0.0 if to_black else 1.0))
	lin(t + seconds, "Fade/Black:color", Color(0, 0, 0, 1.0 if to_black else 0.0))


# --- Escena 1: la cabaña, de día ----------------------------------------------------------------------------------

func _scene_1() -> float:
	const C := "Cabin/"
	const W := "Cabin/World/"
	begin("Cabin", Vector2(104, 90), Color(0.64, 0.66, 0.7), 1.0)
	# El estado de la cabaña de día.
	k(0.0, W + "Desk:anim", &"Day")
	k(0.0, W + "Desk/Screen:anim", &"Off")
	k(0.0, W + "Desk/Notebook:visible", false)
	k(0.0, W + "Desk/Smoke:visible", false)
	k(0.0, W + "Desk/Piuchen:anim", &"None")
	k(0.0, W + "Desk/Sparks:anim", &"None")
	k(0.0, W + "DeskChair:visible", false)
	k(0.0, W + "FloorNotebook:visible", false)
	k(0.0, W + "LeonChair:anim", &"Tied")
	k(0.0, W + "CutRopes:visible", false)
	k(0.0, W + "Candle:visible", false)
	k(0.0, C + "Wall/Glass:anim", &"Day")
	k(0.0, C + "Wall/Glass:modulate", Color(1, 1, 1, 1))
	k(0.0, C + "Wall/Door:anim", &"Closed")
	k(0.0, C + "Wall/LeonShadow:visible", false)
	lin(0.0, C + "Wall/LeonShadow:modulate", Color(1, 1, 1, 1))
	k(0.0, W + "TiedRopes:visible", false)
	k(0.0, C + "Front/PiuchenEyes:anim", &"Closed")
	lin(0.0, C + "Lights/WindowLight:energy", 0.55)
	lin(0.0, C + "Lights/ScreenLight:energy", 0.0)
	lin(0.0, C + "Lights/CandleLight:energy", 0.0)
	lin(0.0, C + "Lights/DoorLight:energy", 0.0)
	lin(0.0, W + "Matias/PhoneLight:energy", 0.0)
	for who in ["Leon", "Matias", "Gonzalo", "Agustin"]:
		k(0.0, W + who + ":visible", true)
	k(0.0, W + "Leon:scared", false)
	lin(0.0, W + "Leon:modulate", Color(1, 1, 1, 1))
	k(0.0, W + "Gonzalo:gear", false)
	k(0.0, W + "Leon:anim", &"TiedDown")
	jump(0.0, W + "Leon:spot", Vector2(92, 123))
	k(0.0, W + "Matias:anim", &"Notebook")
	jump(0.0, W + "Matias:spot", Vector2(126, 100))
	k(0.0, W + "Gonzalo:anim", &"IR")
	jump(0.0, W + "Gonzalo:spot", Vector2(54, 74))
	k(0.0, W + "Agustin:anim", &"SitRead")
	jump(0.0, W + "Agustin:spot", Vector2(30, 153))
	sfx(0.0, "Rain")
	lin(0.0, "Sound/Rain:volume_db", -4.0)
	fade(0.0, 1.8, false)
	# Sin diálogo (Benja, 9-dic): lo que deciden se ve en lo que hacen. Primero, la lluvia y León que no se mueve
	# (iban AGUSTIN_1 y GONZALO_1). Matías se da vuelta hacia sus amigos (MATIAS_1).
	var t := 4.6
	k(t, W + "Matias:anim", &"IL")
	# Matías le quita la hoja a Agustín y la lee otra vez (MATIAS_2, GONZALO_2 y MATIAS_3).
	t = walk(t + 1.0, W + "Matias", Vector2(126, 100), Vector2(54, 154), 2.8, "WD", "IL")
	k(t + 0.4, W + "Agustin:anim", &"Sit")
	k(t + 0.4, W + "Matias:anim", &"holdingSheet")
	t += 3.4
	# Agustín se para, saca el mapa del bolsillo y lo desdobla (AGUSTIN_2). Gonzalo los mira (GONZALO_3).
	k(t, W + "Agustin:anim", &"ID")
	jump(t, W + "Agustin:spot", Vector2(30, 156))
	k(t + 0.7, W + "Agustin:anim", &"holdingMap")
	k(t + 1.0, W + "Gonzalo:anim", &"ID")
	t += 2.8
	# Matías mira a León: él se queda (MATIAS_4 y MATIAS_5).
	k(t, W + "Matias:anim", &"IR")
	t += 2.2
	# Gonzalo saca su mochila de debajo de la litera y se la pone (Benja, 9-dic: la lleva él desde que salen; su capa
	# backpack solo se ve de espaldas, así que aparece cuando camina hacia la puerta); Agustín guarda el mapa. Sin
	# objetos de Claude pegados a los personajes (Benja, 9-dic, v4): ni la mochila en el suelo ni el bidón.
	var g := walk(t + 0.4, W + "Gonzalo", Vector2(54, 74), Vector2(62, 148), 2.0, "WD", "IL")
	k(g + 0.5, W + "Gonzalo:gear", true)
	k(g + 0.9, W + "Gonzalo:anim", &"IR")
	k(t + 0.6, W + "Agustin:anim", &"ID")
	walk(t + 0.9, W + "Agustin", Vector2(30, 156), Vector2(46, 142), 1.2, "WD", "IR")
	# En la puerta, Gonzalo se detiene frente a León (\*) y lo mira un momento (GONZALO_4).
	t = walk(g + 1.8, W + "Gonzalo", Vector2(62, 148), Vector2(70, 128), 1.0, "WU", "IR")
	t += 2.0
	# Salen. La puerta se cierra.
	var out := walk(t + 0.3, W + "Gonzalo", Vector2(70, 128), Vector2(38, 70), 2.2, "WU", "IU")
	walk(t + 0.6, W + "Agustin", Vector2(46, 142), Vector2(30, 72), 2.4, "WU", "IU")
	k(out - 0.6, C + "Wall/Door:anim", &"Open")
	k(out + 0.2, W + "Gonzalo:visible", false)
	k(t + 3.3, W + "Agustin:visible", false)
	k(t + 3.8, C + "Wall/Door:anim", &"Closed")
	sfx(t + 3.8, "Door")
	t += 4.6
	# Quedan Matías y León solos. Matías se sienta al escritorio y enciende el PC.
	t = walk(t, W + "Matias", Vector2(54, 154), Vector2(164, 104), 3.4, "WU", "IU")
	jump(t + 0.3, W + "Matias:spot", Vector2(164, 102))
	k(t + 0.3, W + "Matias:anim", &"SitStill")
	k(t + 1.0, W + "Desk/Screen:anim", &"On")
	sfx(t + 1.0, "PcOn")
	lin(t + 1.0, C + "Lights/ScreenLight:energy", 0.0)
	lin(t + 1.6, C + "Lights/ScreenLight:energy", 0.85)
	t += 2.6
	# Detrás de él, León levanta la cabeza, muy despacio, y lo mira. Matías no se da vuelta.
	lin(t, "Camera:spot", Vector2(104, 90))
	lin(t + 4.0, "Camera:spot", Vector2(98, 96))
	k(t + 2.2, W + "Leon:anim", &"TiedUp")
	# Al levantar la cabeza le cruje el cuello, breve y leve (Benja, 10-dic).
	sfx(t + 2.2, "NeckCrack")
	k(t + 3.6, W + "Leon:scared", true)
	t += 6.0
	fade(t, 2.0, true)
	lin(t, "Sound/Rain:volume_db", -4.0)
	lin(t + 2.0, "Sound/Rain:volume_db", -40.0)
	return t + 2.6


# --- Escena 2: la entrada trasera de la cueva -------------------------------------------------------------------

func _scene_2() -> float:
	const E := "Entrance/"
	const W := "Entrance/World/"
	begin("Entrance", Vector2(90, 90), Color(0.08, 0.085, 0.12), 1.0)
	# La lluvia de la cabaña sigue en la costa (cada escena empieza callando todo, así que vuelve a empezar), más baja:
	# la grabación es de lluvia en las ventanas, oída desde adentro, y afuera manda el mar.
	sfx(0.0, "Rain")
	lin(0.0, "Sound/Rain:volume_db", -11.0)
	k(0.0, W + "Gonzalo:visible", true)
	k(0.0, W + "Gonzalo:gear", true)
	k(0.0, W + "Agustin:visible", true)
	lin(0.0, W + "Gonzalo/Flashlight:energy", 0.9)
	lin(0.0, W + "Agustin/Flashlight:energy", 0.85)
	lin(0.0, W + "Gonzalo/Flashlight:radius", 110.0)
	lin(0.0, W + "Agustin/Flashlight:radius", 100.0)
	lin(0.0, E + "Lights/CrackLight:energy", 0.15)
	lin(0.0, E + "Wall/CrackGlow:modulate", Color(1, 1, 1, 0.35))
	lin(0.0, E + "Front/Fog:spot", Vector2(80, 54))
	lin(24.0, E + "Front/Fog:spot", Vector2(96, 54))
	sfx(0.0, "Sea")
	sfx(0.0, "Wind")
	# En la costa manda el mar (S22, 10-dic: con el viento en su volumen de siempre, el mar casi no se oía).
	lin(0.0, "Sound/Wind:volume_db", -17.0)
	fade(0.0, 1.6, false)
	for burst in [3.0, 11.0, 19.0]:
		k(burst, E + "Front/Spray:anim", &"None")
		k(burst + 0.05, E + "Front/Spray:anim", &"Burst")
	# Gonzalo y Agustín llegan por el sendero, con linternas, y se detienen frente a la grieta (iban AGUSTIN_1 y, por
	# el celular, MATIAS_1).
	var t := walk(1.0, W + "Gonzalo", Vector2(30, 200), Vector2(104, 128), 5.4, "WU", "IU")
	walk(1.6, W + "Agustin", Vector2(52, 210), Vector2(122, 134), 5.2, "WU", "IU")
	t += 1.2
	# Gonzalo alumbra la grieta (se detiene frente a ella: la linterna alumbra hacia donde mira): muy al fondo, una
	# luz naranja que tiembla (GONZALO_1 y AGUSTIN_2).
	lin(t + 1.0, E + "Wall/CrackGlow:modulate", Color(1, 1, 1, 0.35))
	lin(t + 2.2, E + "Wall/CrackGlow:modulate", Color(1, 1, 1, 1))
	lin(t + 1.0, E + "Lights/CrackLight:energy", 0.15)
	lin(t + 2.2, E + "Lights/CrackLight:energy", 0.75)
	t += 3.4
	# Se miran. Y miran la grieta otra vez (GONZALO_2).
	k(t, W + "Gonzalo:anim", &"IR")
	k(t, W + "Agustin:anim", &"IL")
	k(t + 1.6, W + "Gonzalo:anim", &"IU")
	k(t + 1.7, W + "Agustin:anim", &"IU")
	t += 2.4
	# Entran. La oscuridad de la grieta se los traga y las linternas se achican hasta desaparecer.
	var g := walk(t + 0.2, W + "Gonzalo", Vector2(104, 128), Vector2(110, 102), 2.2, "WU", "IU")
	var a := walk(t + 0.7, W + "Agustin", Vector2(122, 134), Vector2(114, 103), 2.4, "WU", "IU")
	k(g, W + "Gonzalo:visible", false)
	k(a, W + "Agustin:visible", false)
	for who in ["Gonzalo", "Agustin"]:
		var end := g if who == "Gonzalo" else a
		lin(end - 1.2, W + who + "/Flashlight:energy", 0.9)
		lin(end - 1.2, W + who + "/Flashlight:radius", 100.0)
		lin(end + 1.8, W + who + "/Flashlight:energy", 0.0)
		lin(end + 1.8, W + who + "/Flashlight:radius", 10.0)
	# Solo el mar. La cámara se queda en la entrada vacía.
	return a + 5.0


# --- Escena 3: la cabaña, de noche --------------------------------------------------------------------------------

func _scene_3() -> float:
	const C := "Cabin/"
	const W := "Cabin/World/"
	begin("Cabin", Vector2(104, 90), Color(0.018, 0.02, 0.032))
	k(0.0, W + "Desk:anim", &"Night")
	k(0.0, W + "Desk/Screen:anim", &"On")
	k(0.0, W + "Desk/Notebook:visible", true)
	k(0.0, W + "Desk/Smoke:visible", false)
	k(0.0, W + "Desk/Piuchen:anim", &"None")
	jump(0.0, W + "Desk/Piuchen:spot", Vector2(10, -150))
	k(0.0, W + "Desk/Sparks:anim", &"None")
	k(0.0, W + "DeskChair:visible", false)
	k(0.0, W + "FloorNotebook:visible", false)
	k(0.0, W + "LeonChair:anim", &"Tied")
	k(0.0, W + "CutRopes:visible", false)
	k(0.0, W + "Candle:visible", true)
	k(0.0, W + "Candle:anim", &"Idle")
	k(0.0, C + "Wall/Glass:anim", &"Night")
	k(0.0, C + "Wall/Glass:modulate", Color(0.55, 0.55, 0.6, 1))
	k(0.0, C + "Wall/Door:anim", &"Closed")
	k(0.0, C + "Wall/LeonShadow:visible", true)
	k(0.0, C + "Wall/LeonShadow:anim", &"Still")
	lin(0.0, C + "Wall/LeonShadow:modulate", Color(1, 1, 1, 1))
	k(0.0, W + "TiedRopes:visible", false)
	k(0.0, C + "Front/PiuchenEyes:anim", &"Closed")
	lin(0.0, C + "Lights/WindowLight:energy", 0.1)
	lin(0.0, C + "Lights/ScreenLight:energy", 0.9)
	lin(0.0, C + "Lights/CandleLight:energy", 1.15)
	lin(0.0, C + "Lights/CandleLight:position", Vector2(110, 120))
	lin(0.0, C + "Lights/DoorLight:energy", 0.0)
	lin(0.0, W + "Matias/PhoneLight:energy", 0.0)
	k(0.0, W + "Leon:visible", true)
	k(0.0, W + "Leon:anim", &"TiedDown")
	k(0.0, W + "Leon:scared", false)
	lin(0.0, W + "Leon:modulate", Color(1, 1, 1, 1))
	jump(0.0, W + "Leon:spot", Vector2(92, 123))
	k(0.0, W + "Matias:visible", true)
	k(0.0, W + "Matias:anim", &"SitBack")
	jump(0.0, W + "Matias:spot", Vector2(164, 102))
	k(0.0, W + "Gonzalo:visible", false)
	k(0.0, W + "Agustin:visible", false)
	sfx(0.0, "Typing")
	sfx(0.0, "Wind")
	lin(0.0, "Sound/Wind:volume_db", -20.0)
	# Matías les escribe a sus amigos (MATIAS_1, en el chat) y espera la respuesta.
	var t := 3.6
	stop_sfx(t, "Typing")
	k(t, W + "Matias:anim", &"SitStill")
	# Le contestan: 3 mensajes en el PC (AGUSTIN_1, AGUSTIN_2 y GONZALO_1; lo que dicen no se ve). Los lee de espaldas
	# a León.
	t += 1.0
	for index in 3:
		sfx(t + index * 1.3, "Notify")
	t += 3.4
	# Detrás de él, la llama se inclina sin viento, y la sombra de León, en la pared, se transforma en el Piuchén: crece
	# y abre 2 alas (Benja, 10-dic). León no se mueve: sigue amarrado, con la cabeza gacha.
	k(t, W + "Candle:anim", &"Lean")
	lin(t, C + "Lights/CandleLight:position", Vector2(110, 120))
	lin(t + 1.0, C + "Lights/CandleLight:position", Vector2(113, 119))
	k(t + 0.6, C + "Wall/LeonShadow:anim", &"Grow")
	k(t + 2.4, C + "Wall/LeonShadow:anim", &"Wings")
	sfx(t + 2.4, "Wings")
	# León se deshace en su silla, todavía amarrado (así se libra de las cuerdas), y su sombra se apaga con él. Las
	# cuerdas se quedan donde estaban y caen al suelo cuando él ya no está.
	var gone := t + 3.8
	k(gone, W + "Leon:anim", &"TiedDisappear")
	# Se hace ceniza (Benja, 10-dic).
	sfx(gone, "Ash")
	k(gone, W + "TiedRopes:visible", true)
	lin(gone, W + "Leon:modulate", Color(1, 1, 1, 1))
	lin(gone + LEON_DISAPPEAR, W + "Leon:modulate", Color(1, 1, 1, 0))
	lin(gone, C + "Wall/LeonShadow:modulate", Color(1, 1, 1, 1))
	lin(gone + LEON_DISAPPEAR, C + "Wall/LeonShadow:modulate", Color(1, 1, 1, 0))
	t = gone + LEON_DISAPPEAR
	k(t, W + "Leon:visible", false)
	k(t, C + "Wall/LeonShadow:visible", false)
	k(t, W + "TiedRopes:visible", false)
	k(t, W + "LeonChair:anim", &"Empty")
	k(t, W + "CutRopes:visible", true)
	# Casi al instante, Matías nota que León ya no está y se da vuelta (MATIAS_2 iba después).
	t += 0.3
	k(t, W + "Matias:anim", &"SitTurn")
	t += 1.4
	# La silla está vacía. Las cuerdas en el suelo. La sombra ya no está. La vela se apaga sola.
	k(t + 2.2, W + "Candle:anim", &"Out")
	sfx(t + 2.2, "CandleOut")
	lin(t + 2.2, C + "Lights/CandleLight:energy", 1.15)
	lin(t + 2.5, C + "Lights/CandleLight:energy", 0.0)
	# Oscuridad. Solo la pantalla. Un roce en el techo, como alas de cuero que se pliegan.
	sfx(t + 3.6, "WingsRoof")
	# (MATIAS_2.) El Piuchén cae desde el techo sobre el escritorio y golpea el monitor.
	t += 5.0
	k(t, W + "Desk/Piuchen:anim", &"Fall")
	lin(t, W + "Desk/Piuchen:spot", Vector2(10, -150))
	lin(t + 0.25, W + "Desk/Piuchen:spot", Vector2(10, -26))
	sfx(t, "WingsFall")
	k(t + 0.55, W + "Desk/Piuchen:anim", &"Hit")
	sfx(t + 0.65, "PcHit")
	k(t + 0.65, W + "Desk/Screen:anim", &"Cracked")
	k(t + 0.65, W + "Desk/Sparks:anim", &"Burst")
	sfx(t + 0.65, "Sparks")
	lin(t + 0.65, C + "Lights/ScreenLight:energy", 1.2)
	lin(t + 0.8, C + "Lights/ScreenLight:energy", 0.3)
	lin(t + 0.95, C + "Lights/ScreenLight:energy", 0.9)
	lin(t + 1.15, C + "Lights/ScreenLight:energy", 0.0)
	k(t + 1.15, W + "Desk/Screen:anim", &"Dead")
	k(t + 1.15, W + "Desk/Piuchen:anim", &"None")
	lin(t + 1.15, C + "Lights/WindowLight:energy", 0.0)
	# Negro total. Un golpe: la silla de Matías cae.
	t += 2.0
	sfx(t, "ChairFall")
	k(t, W + "Matias:anim", &"FloorPhone")
	jump(t, W + "Matias:spot", Vector2(154, 114))
	k(t, W + "DeskChair:visible", true)
	k(t, W + "Desk:anim", &"Broken")
	k(t, W + "Desk/Notebook:visible", false)
	k(t, W + "FloorNotebook:visible", true)
	k(t, W + "Desk/Smoke:visible", true)
	k(t, W + "Desk/Smoke:anim", &"Rise")
	# Se enciende la linterna del celular: alumbra el escritorio destrozado, el PC humeando.
	t += 1.6
	sfx(t, "Flash")
	# Matías en el suelo, retrocediendo.
	lin(t, W + "Matias:spot", Vector2(154, 114))
	lin(t + 3.0, W + "Matias:spot", Vector2(146, 118))
	lin(t, W + "Matias/PhoneLight:energy", 0.0)
	lin(t + 0.1, W + "Matias/PhoneLight:energy", 1.0)
	t += 4.0
	# Agarra el cuaderno del suelo, se para y corre hacia la puerta.
	k(t, W + "FloorNotebook:visible", false)
	k(t + 0.2, W + "Matias:anim", &"PhoneUp")
	var run := walk(t + 0.7, W + "Matias", Vector2(146, 118), Vector2(36, 70), 2.4, "WU", "IU")
	k(run - 0.5, C + "Wall/Door:anim", &"Open")
	lin(run - 0.5, C + "Lights/DoorLight:energy", 0.0)
	lin(run - 0.3, C + "Lights/DoorLight:energy", 0.45)
	k(run + 0.1, W + "Matias:visible", false)
	lin(run + 0.1, W + "Matias/PhoneLight:energy", 1.0)
	lin(run + 0.2, W + "Matias/PhoneLight:energy", 0.0)
	# La puerta queda golpeando con el viento.
	k(run + 0.6, C + "Wall/Door:anim", &"Bang")
	# Los golpes van en bucle con la animación Bang (3,22 s), y las bisagras crujen bajo cuando se abre (Benja, 10-dic).
	sfx(run + 0.6, "DoorBang")
	sfx(run + 0.6, "DoorCreak")
	lin(run + 0.6, "Sound/Wind:volume_db", -20.0)
	lin(run + 1.6, "Sound/Wind:volume_db", -10.0)
	t = run + 4.0
	# Sobre la viga, 2 ojos se abren. El Piuchén lo mira irse. No lo sigue.
	k(t, C + "Front/PiuchenEyes:anim", &"Open")
	k(t + 0.6, C + "Front/PiuchenEyes:anim", &"Stare")
	return t + 4.0


# --- Escena 4: el túnel -------------------------------------------------------------------------------------------

func _scene_4() -> float:
	const T := "Tunnel/"
	const W := "Tunnel/World/"
	var at := OFFSETS["Tunnel"] as Vector2
	begin("Tunnel", Vector2(90, 340), Color(0.012, 0.012, 0.02))
	for index in TUNNEL_CANDLES.size():
		k(0.0, W + "Candle%d:anim" % (index + 1), &"Off")
		lin(0.0, T + "Lights/CandleLight%d:energy" % (index + 1), 0.0)
	k(0.0, W + "VlogCamera:visible", true)
	jump(0.0, W + "VlogCamera:spot", Vector2(104, 262))
	k(0.0, W + "Matias:visible", true)
	lin(0.0, W + "Matias/PhoneLight:energy", 0.95)
	sfx(0.0, "Drips")
	# Matías entra corriendo, sin aire. Se detiene. Escucha.
	var t := walk(0.0, W + "Matias", Vector2(90, 440), Vector2(90, 334), 2.4, "WU", "IU")
	lin(0.0, "Camera:spot", at + Vector2(90, 340))
	lin(2.4, "Camera:spot", at + Vector2(90, 300))
	# Al fondo, muy lejos: un canto.
	sfx(t + 0.6, "ChantFar")
	lin(t + 0.6, "Sound/ChantFar:volume_db", -30.0)
	lin(t + 3.0, "Sound/ChantFar:volume_db", -14.0)
	# Busca a sus amigos con la linterna, a un lado y al otro (MATIAS_1, en un susurro). Nadie. La linterna alumbra
	# hacia donde mira y gira de golpe con él (Benja, 9-dic).
	k(t + 1.0, W + "Matias:anim", &"IL")
	k(t + 2.3, W + "Matias:anim", &"IR")
	k(t + 3.6, W + "Matias:anim", &"IU")
	# Matías avanza hasta quedar frente a la cámara del vlog: la linterna la encuentra, con la luz REC.
	t += 4.6
	t = walk(t, W + "Matias", Vector2(90, 334), Vector2(102, 276), 2.6, "WU", "IU")
	lin(t - 2.6, "Camera:spot", at + Vector2(90, 300))
	lin(t, "Camera:spot", at + Vector2(90, 250))
	# La levanta. La mira. La deja en el suelo, con cuidado, todavía grabando.
	k(t + 1.0, W + "VlogCamera:visible", false)
	k(t + 1.0, W + "Matias:anim", &"HoldCam")
	k(t + 4.0, W + "Matias:anim", &"ID")
	k(t + 4.6, W + "VlogCamera:visible", true)
	jump(t + 4.6, W + "VlogCamera:spot", Vector2(108, 284))
	k(t + 5.0, W + "Matias:anim", &"IU")
	t += 6.0
	# Delante de él, la primera vela se enciende sola. Después la siguiente. Y la siguiente.
	lin(t, "Camera:spot", at + Vector2(90, 250))
	for index in TUNNEL_CANDLES.size():
		var when := t + index * 0.75
		k(when, W + "Candle%d:anim" % (index + 1), &"Ignite")
		k(when + 0.3, W + "Candle%d:anim" % (index + 1), &"Lit")
		lin(when, T + "Lights/CandleLight%d:energy" % (index + 1), 0.0)
		lin(when + 0.3, T + "Lights/CandleLight%d:energy" % (index + 1), 0.85)
		sfx(when, "Candle")
	t += TUNNEL_CANDLES.size() * 0.75
	lin(t, "Camera:spot", at + Vector2(90, 180))
	lin(t + 1.4, "Camera:spot", at + Vector2(90, 180))
	lin(t + 2.6, "Camera:spot", at + Vector2(90, 220))
	# Matías mira hacia atrás, a la salida. Mira el camino de velas.
	k(t + 1.6, W + "Matias:anim", &"ID")
	k(t + 3.4, W + "Matias:anim", &"IU")
	# Apaga la linterna. Sigue las velas.
	t += 5.0
	sfx(t, "Flash")
	lin(t, W + "Matias/PhoneLight:energy", 0.95)
	lin(t + 0.05, W + "Matias/PhoneLight:energy", 0.0)
	var end := walk(t + 1.0, W + "Matias", Vector2(102, 276), Vector2(90, 40), 7.0, "WU", "IU")
	lin(t + 1.0, "Camera:spot", at + Vector2(90, 220))
	lin(end, "Camera:spot", at + Vector2(90, 90))
	lin(t + 1.0, "Sound/ChantFar:volume_db", -14.0)
	lin(end, "Sound/ChantFar:volume_db", -6.0)
	return end + 0.6


# --- Escena 5: el salón del ritual --------------------------------------------------------------------------------

func _scene_5() -> float:
	const H := "Hall/"
	const W := "Hall/World/"
	const STORM := "Hall/World/Leon/Storm"
	begin("Hall", Vector2(90, 90), Color(0.02, 0.016, 0.022))
	for brujo in BRUJOS:
		k(0.0, W + brujo[0] + ":anim", &"idle")
		k(0.0, W + brujo[0] + "/Eyes:visible", false)
	k(0.0, W + "Leon:anim", &"Lying")
	k(0.0, W + "Leon:scared", false)
	k(0.0, W + "Leon:lift", 0)
	jump(0.0, W + "Leon:spot", LEON_SPOT)
	k(0.0, W + "Gonzalo:anim", &"Down")
	k(0.0, W + "Agustin:anim", &"Down")
	lin(0.0, STORM + ":rate", 0.0)
	lin(0.0, STORM + ":reach", 16.0)
	lin(0.0, STORM + ":burst", 0.0)
	lin(0.0, STORM + ":flash", 0.0)
	sfx(0.0, "Chant")
	sfx(0.0, "Fire")
	# Matías se asoma desde la boca del túnel y se esconde tras una roca.
	var t := walk(0.0, W + "Matias", Vector2(-14, 172), Vector2(26, 171), 1.8, "WU", "IU")
	k(t + 0.5, W + "Matias:anim", &"IR")
	# Lo que ve, en un solo plano, de lejos (MATIAS_1, en un susurro).
	t += 4.6
	# El canto cambia de nota. Más grave.
	stop_sfx(t, "Chant")
	sfx(t, "ChantLow")
	t += 1.4
	# La levitación, a tirones como la Mano, cada uno con un crujido. Primero con la cara tranquila, quieto en el
	# primer cuadro de Levitate (Benja, 9-dic), sin rayos mientras Matías mira escondido.
	const CALM_JERKS := 11
	const STEP_OUT_JERK := 6
	var lift := 0
	var storm_from := t
	var last := t
	for index in CALM_JERKS:
		last = t
		if index == 0:
			k(last, W + "Leon:anim", &"LevitateStart")
		lift += 3
		_jerk(last, W + "Leon", lift, 2 if index % 2 == 0 else -1)
		sfx(last, "Creak%d" % CREAK_ORDER[index % CREAK_ORDER.size()])
		# Matías sale de detrás de la roca sin darse cuenta y camina hacia el círculo. Ahí empieza la tormenta (Benja,
		# 9-dic): pocos rayos, cortos, que se alargan.
		if index == STEP_OUT_JERK:
			walk(last + 0.1, W + "Matias", Vector2(26, 171), Vector2(52, 158), 2.6, "WU", "IR")
			storm_from = last + 0.3
		t = last + lerpf(0.7, 0.6, float(index) / float(CALM_JERKS - 1))
	jump(storm_from, STORM + ":rate", 1.5)
	lin(storm_from, STORM + ":reach", 16.0)
	# El chisporroteo, muy bajo: entre tirón y tirón, se oye el canto (guion).
	sfx(storm_from, "Crackle")
	jump(storm_from, "Sound/Crackle:volume_db", -42.0)
	# Cada rayo suena desde que empiezan, según su largo (CineStormSound; Benja, 10-dic).
	sfx(storm_from, "Storm")
	lin(last, STORM + ":rate", 7.0)
	lin(last, STORM + ":reach", 34.0)
	lin(last, "Sound/Crackle:volume_db", -32.0)
	# Lo ven (MATIAS_2, el grito, iba aquí). El canto se corta. Todos los brujos miran a Matías: se les encienden los
	# ojos (su tag eyes).
	# Silencio: la tormenta casi se apaga.
	var shout := last + 0.4
	stop_sfx(shout + 0.35, "ChantLow")
	stop_sfx(shout + 0.35, "Fire")
	stop_sfx(shout + 0.35, "Crackle")
	lin(shout + 0.35, STORM + ":rate", 7.0)
	lin(shout + 0.7, STORM + ":rate", 0.8)
	for brujo in BRUJOS:
		k(shout + 0.9, W + brujo[0] + ":anim", &"eyes")
		k(shout + 0.9, W + brujo[0] + "/Eyes:visible", true)
	# León sigue subiendo en el silencio (solo los crujidos) y abre los ojos: la levitación entera de Benja, con la cara
	# asustada (termina con las alas abiertas). Los tirones se acortan y la tormenta crece hasta llenar el cuadro.
	var rise := shout + 2.2
	k(rise, W + "Leon:anim", &"Levitate")
	k(rise, W + "Leon:scared", true)
	# El último cuadro de Levitate (las alas abiertas del todo) empieza a los 7,4 s: ahí estalla.
	const BURST_AT := 7.4
	var burst := rise + BURST_AT
	var when := rise
	var index := 0
	while when < burst - 0.3:
		lift += 2
		_jerk(when, W + "Leon", lift, 2 if index % 2 == 0 else -1)
		sfx(when, "Crack%d" % CRACK_ORDER[index % CRACK_ORDER.size()])
		when += lerpf(0.6, 0.45, (when - rise) / BURST_AT)
		index += 1
	lin(rise, STORM + ":rate", 0.8)
	lin(rise + 0.4, STORM + ":rate", 8.0)
	lin(burst, STORM + ":rate", 40.0)
	lin(rise, STORM + ":reach", 34.0)
	lin(burst, STORM + ":reach", 90.0)
	# La tormenta se vuelve a oír recién en los últimos 2 s, y sube hasta el estallido.
	sfx(burst - 2.0, "Crackle")
	jump(burst - 2.0, "Sound/Crackle:volume_db", -40.0)
	lin(burst, "Sound/Crackle:volume_db", 2.0)
	# Los rayos estallan desde él, todos a la vez, hasta los bordes. Corte a negro.
	lin(burst, STORM + ":burst", 0.0)
	lin(burst + 0.05, STORM + ":burst", 1.0)
	jump(burst, STORM + ":flash", 0.9)
	lin(burst + 0.29, STORM + ":flash", 0.3)
	sfx(burst - 0.45, "Burst")
	k(burst + 0.29, "Fade/Black:color", Color(0, 0, 0, 1))
	print("  levitación entera en ", rise, " s; estallido en ", burst, " s; corte en ", burst + 0.29, " s")
	_anim.track_set_interpolation_type(_track("Fade/Black:color", true), Animation.INTERPOLATION_NEAREST)
	stop_sfx(burst + 0.29, "Burst")
	stop_sfx(burst + 0.29, "Crackle")
	stop_sfx(burst + 0.29, "Storm")
	# El eco de los crujidos (la caverna) dura más de 1 s: también se corta (S22, 10-dic).
	for crack in 4:
		stop_sfx(burst + 0.29, "Crack%d" % (crack + 1))
	call_at(burst + 0.29, ".", "clear_line")
	var length := burst + 1.6
	# El reloj de la tormenta.
	lin(0.0, STORM + ":time", 0.0)
	lin(length, STORM + ":time", length)
	return length


## Un tirón de la levitación: sube a `lift` píxeles de golpe, temblando a los lados, como la Mano.
func _jerk(when: float, who: String, lift: int, shake: int) -> void:
	k(when, who + ":lift", lift + 1)
	k(when, who + ":spot", LEON_SPOT + Vector2(shake, 0))
	k(when + 0.07, who + ":lift", lift - 1)
	k(when + 0.07, who + ":spot", LEON_SPOT + Vector2(-shake, 0))
	k(when + 0.14, who + ":lift", lift)
	k(when + 0.14, who + ":spot", LEON_SPOT)


# --- Los créditos -------------------------------------------------------------------------------------------------

func _scene_credits() -> float:
	const F := "Credits/Face"
	begin("Credits", Vector2(90, 90), Color(0, 0, 0))
	const ROLL := 40.0
	var length := 4.0 + ROLL + 3.0
	lin(0.0, F + ":modulate", Color(1, 1, 1, 0))
	lin(4.0, F + ":modulate", Color(1, 1, 1, 1))
	# Su cara asustada (Benja, 9-dic) se aclara, como la de León al levitar, y llora sangre: los 16 cuadros de su
	# Levitate, despacio.
	k(0.0, F + "/Head:animation", &"Levitate")
	for frame in 16:
		k(4.0 + frame * 0.4, F + "/Head:frame", frame)
	# La sangre sigue cayendo hasta el borde del cuadro.
	lin(0.0, F + "/Blood:time", 0.0)
	lin(length, F + "/Blood:time", length)
	# La música de los créditos (la eligió Benja, S22, 10-dic): la invocación de humanfobia, que empieza con unos 15 s
	# de zumbido grave (el guion: "silencio, apenas un zumbido grave") antes de que entre la percusión. Reemplaza al
	# zumbido y al canto lejano de antes. Se apaga con el último crédito.
	sfx(0.0, "CreditsMusic")
	lin(0.0, "Sound/CreditsMusic:volume_db", -6.0)
	call_at(4.0, ".", "roll_credits", [ROLL])
	lin(4.0 + ROLL, "Sound/CreditsMusic:volume_db", -6.0)
	lin(4.0 + ROLL + 2.5, "Sound/CreditsMusic:volume_db", -50.0)
	return length
