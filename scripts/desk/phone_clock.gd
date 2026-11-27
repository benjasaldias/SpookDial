extends Node2D
## La hora del celular del escritorio (pedido de Benja, 26 de noviembre): 4 dígitos que dibujó Benja con la inclinación
## del celular, para no romper la perspectiva (art/sprites/digits_sprite.aseprite, una animación por dígito, con el
## dígito de nombre). Los dos puntos están dibujados en el celular. Cada hijo es un dígito, de izquierda a derecha, y
## sus posiciones están en la escena del escritorio.


## Muestra `text`, con la forma "HH:MM".
func show_time(text: String) -> void:
	var digits := text.replace(":", "")
	for index in mini(get_child_count(), digits.length()):
		(get_child(index) as AnimatedSprite2D).animation = StringName(digits[index])


## La hora que se ve, con la forma "HH:MM".
func shown_time() -> String:
	var digits := ""
	for child in get_children():
		digits += String((child as AnimatedSprite2D).animation)
	return digits.substr(0, 2) + ":" + digits.substr(2)
