@tool
class_name CineSprite
extends AnimatedSprite2D
## Un objeto animado de las cinemáticas (docs/46): la vela, la pantalla, la puerta, el Piuchén, los rayos… Se anima
## desde el AnimationPlayer con `anim` (cambia de tag y lo reproduce desde su primer cuadro) y `spot` (dónde está su
## pie, siempre en píxeles enteros). Los tags de `once` se ven una sola vez y se quedan en su último cuadro (las
## chispas, la vela que se enciende, el rayo que sube).

## Los tags que no se repiten.
@export var once: PackedStringArray = []
## El tag que se ve.
@export var anim: StringName = &"":
	set(value):
		anim = value
		_play()
## Dónde está su pie (el centro de su fila de abajo), en píxeles del escenario.
@export var spot := Vector2.ZERO:
	set(value):
		spot = value
		position = value.round()


func _ready() -> void:
	position = spot.round()
	if not Engine.is_editor_hint() and not once.is_empty() and sprite_frames != null:
		# Una copia, para no cambiar el recurso importado.
		sprite_frames = sprite_frames.duplicate()
		for tag in once:
			if sprite_frames.has_animation(tag):
				sprite_frames.set_animation_loop(tag, false)
	_play()


func _play() -> void:
	if sprite_frames == null or anim == &"" or not sprite_frames.has_animation(anim):
		return
	stop()
	play(anim)
