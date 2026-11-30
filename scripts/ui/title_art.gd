@tool
extends Node2D
## El arte del título (S22, 30 de noviembre, pedido de Benja): la portada de itch.io y, quizás, la pantalla de título. El
## cuarto a oscuras, con Matías de espaldas frente al PC y la criatura en la ventana, iluminado solo por la pantalla (azul
## y potente) y por la ventana (tenue, blanca azulina). Las siluetas son casi negras y el foco es el título.
## Cada sprite lleva un material con shaders/title_light.gdshader, que dice cómo se ilumina; este script les pasa a
## todos las mismas luces y la paleta, también en el editor, así que se pueden ajustar en el Inspector y verse al tiro.
## El viento mueve las cortinas como en el juego (Wind), con la sombra de la criatura en el escritorio.

const LIGHT_SHADER := preload("res://shaders/title_light.gdshader")
const BALANCE := preload("res://data/balance.tres")

## Se ve el título (el nodo Title). El menú lo esconde, porque pone el logo de Benja (S22, 30-nov).
@export var show_title := true:
	set(value):
		show_title = value
		var title := get_node_or_null(^"Title") as CanvasItem
		if title != null:
			title.visible = value
## La paleta: una fila por luz (la pantalla y la ventana), de lo más oscuro a lo más claro. Se edita en Aseprite.
@export var palette: Texture2D:
	set(value):
		palette = value
		apply()
@export_group("Pantalla")
## La pantalla del PC, en píxeles del cuarto.
@export var screen_rect := Rect2(510, 438, 260, 130):
	set(value):
		screen_rect = value
		apply()
## Qué tan fuerte ilumina y a qué distancia, en píxeles, su luz baja a la mitad.
@export_range(0.0, 6.0, 0.05) var screen_power := 1.6:
	set(value):
		screen_power = value
		apply()
@export_range(10.0, 600.0, 1.0) var screen_radius := 110.0:
	set(value):
		screen_radius = value
		apply()
## Qué tan clara brilla: el fondo de la pantalla (de 0 a 1) y cuánto suma lo que tiene dibujado.
@export_range(0.0, 1.0, 0.01) var emissive_floor := 0.72:
	set(value):
		emissive_floor = value
		apply()
@export_range(0.0, 6.0, 0.05) var emissive_gain := 3.0:
	set(value):
		emissive_gain = value
		apply()
## El borde de luz de Matías, a contraluz: qué tan fuerte y cuánto baja en cada píxel hacia adentro.
## El resplandor de la pantalla en el aire del cuarto: qué tan claro y a qué distancia baja a la mitad.
@export_range(0.0, 1.0, 0.01) var halo_power := 0.22:
	set(value):
		halo_power = value
		apply()
@export_range(10.0, 600.0, 1.0) var halo_radius := 150.0:
	set(value):
		halo_radius = value
		apply()
@export_range(0.0, 4.0, 0.05) var rim_power := 1.4:
	set(value):
		rim_power = value
		apply()
@export_range(0.0, 1.0, 0.05) var rim_falloff := 0.45:
	set(value):
		rim_falloff = value
		apply()
@export_group("Ventana")
## La ventana, en píxeles del cuarto.
@export var window_rect := Rect2(273, 121, 251, 297):
	set(value):
		window_rect = value
		apply()
@export_range(0.0, 3.0, 0.05) var window_power := 0.5:
	set(value):
		window_power = value
		apply()
@export_range(10.0, 600.0, 1.0) var window_radius := 150.0:
	set(value):
		window_radius = value
		apply()
## Qué tan claro se ve afuera (la luna, las estrellas y el bosque).
@export_range(0.0, 4.0, 0.05) var outdoor_gain := 4.0:
	set(value):
		outdoor_gain = value
		apply()
@export_group("Cuarto")
## La luz que llega a todo, aunque esté lejos de la pantalla y de la ventana.
@export_range(0.0, 0.5, 0.005) var ambient := 0.03:
	set(value):
		ambient = value
		apply()
## Cuánto se aclaran los colores de los sprites antes de iluminarlos (los de Benja son oscuros, de noche).
@export_range(0.5, 12.0, 0.1) var albedo_gain := 4.0:
	set(value):
		albedo_gain = value
		apply()

@onready var _wind: Node = $Wind


func _ready() -> void:
	($Title as CanvasItem).visible = show_title
	apply()
	if Engine.is_editor_hint():
		return
	_wind.setup(BALANCE, 0, true)
	# La criatura está en la ventana: hace sombra en el escritorio.
	_wind.shadow = true


func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		_wind.advance(delta, false)


## Les pasa a todos los sprites las luces, la paleta y dónde está el cuarto.
func apply() -> void:
	if not is_inside_tree():
		return
	var room := get_node_or_null(^"Room") as Node2D
	if room == null:
		return
	var parameters := {
		&"palette": palette,
		&"room_origin": room.position,
		&"room_scale": room.scale.x,
		&"screen_rect": Vector4(screen_rect.position.x, screen_rect.position.y, screen_rect.size.x, screen_rect.size.y),
		&"screen_power": screen_power,
		&"screen_radius": screen_radius,
		&"window_rect": Vector4(window_rect.position.x, window_rect.position.y, window_rect.size.x, window_rect.size.y),
		&"window_power": window_power,
		&"window_radius": window_radius,
		&"ambient": ambient,
		&"albedo_gain": albedo_gain,
		&"outdoor_gain": outdoor_gain,
		&"emissive_floor": emissive_floor,
		&"emissive_gain": emissive_gain,
		&"halo_power": halo_power,
		&"halo_radius": halo_radius,
		&"rim_power": rim_power,
		&"rim_falloff": rim_falloff,
	}
	for item: Node in room.find_children("*", "CanvasItem", true, false):
		var material := (item as CanvasItem).material as ShaderMaterial
		if material == null or material.shader != LIGHT_SHADER:
			continue
		for parameter: StringName in parameters:
			material.set_shader_parameter(parameter, parameters[parameter])
