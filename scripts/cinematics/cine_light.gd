@tool
class_name CineLight
extends Node2D
## Una luz de las cinemáticas (docs/46): la pantalla del PC, una vela, una linterna, el fuego. CineLighting le pasa a
## la luz de las cinemáticas (shaders/cine_light.gdshader) las que se ven. Todo se anima desde el AnimationPlayer: la
## posición, la energía (0 la apaga), el color y hacia dónde alumbra una linterna.

## Hasta dónde llega, en píxeles del arte.
@export var radius := 60.0
## Qué tan fuerte es: 1 deja el color del arte tal cual junto a la luz.
@export var energy := 1.0
@export var color := Color(1.0, 0.8, 0.55)
## Cuánto resplandor deja en el aire, sobre lo negro (0, nada).
@export var halo := 0.0
## Una linterna: la mitad de su cono, en grados (0: alumbra en todas direcciones), y qué tan suave es su borde.
@export_range(0.0, 180.0) var cone_degrees := 0.0
@export_range(0.0, 1.0) var cone_softness := 0.15
## Hacia dónde alumbra la linterna, en grados (0: a la derecha; 90: hacia abajo).
@export var direction_degrees := 90.0
## Cuánto tiembla la luz (una llama: 0,1 a 0,3) y qué tan rápido.
@export_range(0.0, 1.0) var flicker := 0.0
@export var flicker_speed := 9.0
## Cuántos grados tiembla el cono (la linterna en una mano asustada).
@export var aim_shake_degrees := 0.0
## Una linterna en la mano de su padre (un CineCharacter): alumbra siempre hacia donde él mira y gira de golpe cuando
## él se da vuelta, sin barrer ni temblar (Benja, 9-dic), y va en su mano (`position` es la mano mirando a la
## derecha; CineCharacter.hand_position() la cambia de lado). Mientras su tag no diga hacia dónde mira, alumbra hacia
## `direction_degrees`, desde `position`.
@export var held := false

var _time := 0.0


func _ready() -> void:
	add_to_group(&"cine_light")


func _process(delta: float) -> void:
	_time += delta


## La energía en este momento, con el temblor de la llama.
func current_energy() -> float:
	if flicker <= 0.0:
		return energy
	var wobble := sin(_time * flicker_speed) * 0.5 + sin(_time * flicker_speed * 2.3 + 1.7) * 0.3 \
			+ sin(_time * flicker_speed * 5.1 + 0.4) * 0.2
	return energy * (1.0 + wobble * flicker)


## Dónde está en este momento, en coordenadas globales.
func current_position() -> Vector2:
	var holder := _holder()
	if holder == null:
		return global_position
	return holder.global_position + holder.hand_position(position)


## Hacia dónde alumbra en este momento, con el temblor de la mano.
func current_direction() -> Vector2:
	var degrees := direction_degrees
	var holder := _holder()
	if holder != null and not is_nan(holder.facing_degrees()):
		degrees = holder.facing_degrees()
	if aim_shake_degrees > 0.0:
		degrees += (sin(_time * 13.0) * 0.6 + sin(_time * 29.0 + 0.8) * 0.4) * aim_shake_degrees
	return Vector2.from_angle(deg_to_rad(degrees))


## Quien la lleva en la mano, si es una linterna en la mano (`held`).
func _holder() -> CineCharacter:
	if not held:
		return null
	return get_parent() as CineCharacter
