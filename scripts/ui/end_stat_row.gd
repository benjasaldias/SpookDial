extends HBoxContainer
## Una línea del resumen de la pantalla de victoria (S21aa), como en Cuphead: el nombre, una fila de puntos, el valor que
## sube contando y, si la línea da puntos a la nota, 3 rombos que se llenan uno a uno con el metal de la nota. La pantalla
## de victoria la va mostrando (EndScreen); antes, no se ve.

const PIP_FULL := preload("res://art/ui/end_pip_full.png")
const PIP_EMPTY := preload("res://art/ui/end_pip_empty.png")

## Cuántos puntos llena (0 a 3), o -1 si la línea no da puntos a la nota: entonces sus rombos no se ven.
var points := -1

## Cuenta hasta este número.
var _target := 0
## Recibe un número y devuelve el texto del valor.
var _format := func(value: int) -> String: return str(value)
## El número que se muestra ahora, o -1 antes de contar.
var _shown := -1
## Los rombos llenos.
var _filled := 0
var _color := Color.WHITE

@onready var _name: Label = $Name
@onready var _value: Label = $Value
@onready var _pips: Array[TextureRect] = [$Pips/Pip0, $Pips/Pip1, $Pips/Pip2]


## Prepara la línea, todavía oculta: su nombre (`label`), hasta dónde cuenta (`target`), cómo se escribe cada número
## (`format`) y, si da puntos a la nota, cuántos (`line_points`) y en qué color se llenan.
func setup(label: String, target: int, format: Callable, line_points := -1, color := Color.WHITE) -> void:
	_name.text = label
	_target = target
	_format = format
	points = line_points
	_color = color
	_shown = -1
	_filled = 0
	_value.text = format.call(0)
	for pip: TextureRect in _pips:
		pip.texture = PIP_EMPTY
		pip.modulate = Color.WHITE
		pip.visible = line_points >= 0
	modulate.a = 0.0


## Aparece, con el valor en 0.
func reveal() -> void:
	modulate.a = 1.0


func is_revealed() -> bool:
	return modulate.a >= 1.0


## Muestra el valor a `progress` (0 a 1) de su cuenta. Devuelve true si cambió el número: así suena un tic por número.
func show_count(progress: float) -> bool:
	var value := roundi(lerpf(0.0, _target, clampf(progress, 0.0, 1.0)))
	if value == _shown:
		return false
	_shown = value
	_value.text = _format.call(value)
	return true


## Llena el rombo `index`, si la línea tiene ese punto. Devuelve true si lo llenó.
func fill_pip(index: int) -> bool:
	if index >= points or index < _filled:
		return false
	_pips[index].texture = PIP_FULL
	_pips[index].modulate = _color
	_filled = index + 1
	return true


## Cuántos rombos están llenos.
func filled() -> int:
	return _filled


## Queda como al final: a la vista, con el valor completo y sus rombos llenos.
func finish() -> void:
	reveal()
	show_count(1.0)
	for index in maxi(points, 0):
		fill_pip(index)


## El texto del valor, como se ve ahora.
func value_text() -> String:
	return _value.text
