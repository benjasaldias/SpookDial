@tool
class_name CineCamera
extends Camera2D
## La cámara de las cinemáticas (docs/46): se mueve dentro del escenario desde el AnimationPlayer con `spot`, que se
## redondea para que el arte nunca quede en medio píxel.

## El centro del cuadro de 180×180, en píxeles del escenario.
@export var spot := Vector2(90, 90):
	set(value):
		spot = value
		position = value.round()


func _ready() -> void:
	position = spot.round()
