extends Control
## La Colección del menú (pedido de Benja, 7-dic): una tabla con una fila por dificultad y una columna por noche, con el
## medallón de la mejor nota que se sacó en cada una (GameProgress.best_grade). Una noche que todavía no se ganó muestra
## la silueta oscura del medallón, y una dificultad bloqueada sale igual, con su candado junto al nombre (decisiones de
## Benja). Los medallones se ven a ×MEDAL_SCALE (36×36 a 72×72; excepción a la regla 10 que decidió Benja).
## La abre el menú principal; Volver, Esc o el clic derecho la cierran.

## Se cerró la Colección.
signal closed

const MedalArt := preload("res://scripts/ui/medal_art.gd")
const PixelText := preload("res://scripts/ui/pixel_text.gd")

## Los textos (ui.csv). MENU_COLLECTION_NIGHT lleva {night}.
const TITLE_KEY := "MENU_COLLECTION"
const NIGHT_KEY := "MENU_COLLECTION_NIGHT"
const BACK_KEY := "MENU_BACK"
## Cuántas veces se agrandan los medallones: entero, para que cada píxel del arte quede parejo.
const MEDAL_SCALE := 2
const MEDAL_PIXELS := 36
## El candado de una dificultad bloqueada, como en la lista de dificultades del menú.
const LOCK_ICON := preload("res://art/ui/menu_lock.png")
const LOCK_PIXELS := 11
const NAME_FONT_SIZE := 22
const NIGHT_FONT_SIZE := 11
## El nombre de una dificultad bloqueada y el número de cada noche, en ámbar apagado.
const LOCKED_NAME_COLOR := Color(0.45, 0.34, 0.16, 1)
const NIGHT_COLOR := Color(0.72, 0.54, 0.23, 1)

## Los medallones de Benja: un tag por nota (S, A, B y C).
@export var medal_frames: SpriteFrames
## El color de la silueta de una noche sin medallón: apenas más clara que el cuarto a oscuras.
@export var silhouette_color := Color(0.13, 0.16, 0.23, 1)

var _medals: Dictionary[String, Texture2D] = {}
var _silhouette: Texture2D

@onready var _title: Label = $Center/Box/Title
@onready var _grid: GridContainer = $Center/Box/Grid
@onready var _back: Button = $Center/Box/Back


func _ready() -> void:
	hide()
	_back.pressed.connect(close)


## Esc o el clic derecho cierran la Colección, como los paneles del juego.
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var right_click: bool = event is InputEventMouseButton and event.pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT
	if event.is_action_pressed(&"ui_cancel") or right_click:
		close()
		get_viewport().set_input_as_handled()


## Abre la Colección con `difficulties` en orden, de las que `locked` todavía no se pueden elegir. `grades` dice, por id
## de dificultad, la nota de cada noche (un Array con `nights` notas, la de la noche 1 primero; "" sin medallón).
func open(difficulties: Array[DifficultyData], locked: Array[DifficultyData], grades: Dictionary, nights: int) -> void:
	_title.text = tr(TITLE_KEY)
	_back.text = tr(BACK_KEY)
	_build(difficulties, locked, grades, nights)
	show()
	_back.grab_focus()


func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()


## El medallón de la nota `grade` ya recortado, o la silueta si `grade` es "".
func medal_texture(grade: String) -> Texture2D:
	if grade == "":
		if _silhouette == null:
			_silhouette = MedalArt.silhouette(MedalArt.texture(medal_frames, "C"), silhouette_color)
		return _silhouette
	if not _medals.has(grade):
		_medals[grade] = MedalArt.texture(medal_frames, grade)
	return _medals[grade]


## La celda del medallón de la noche `night` en la dificultad `difficulty_id` (para las pruebas).
func medal_cell(difficulty_index: int, night: int) -> TextureRect:
	return _grid.get_child((difficulty_index + 1) * _grid.columns + night) as TextureRect


## La tabla: una fila de números de noche y, debajo, una fila por dificultad con su nombre y sus medallones.
func _build(difficulties: Array[DifficultyData], locked: Array[DifficultyData], grades: Dictionary,
		nights: int) -> void:
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_grid.columns = nights + 1
	_grid.add_child(Control.new())
	for night in range(1, nights + 1):
		var header := Label.new()
		header.text = tr(NIGHT_KEY).format({"night": night})
		header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		header.add_theme_font_size_override(&"font_size", NIGHT_FONT_SIZE)
		header.add_theme_color_override(&"font_color", NIGHT_COLOR)
		_grid.add_child(header)
	for difficulty: DifficultyData in difficulties:
		_grid.add_child(_name_cell(difficulty, locked.has(difficulty)))
		var row: Array = grades.get(difficulty.id, [])
		for night in range(1, nights + 1):
			var grade: String = row[night - 1] if night - 1 < row.size() else ""
			_grid.add_child(_medal_cell(grade))


## El nombre de la dificultad, alineado a la derecha; bloqueada, apagado y con el candado.
func _name_cell(difficulty: DifficultyData, is_locked: bool) -> Control:
	var box := HBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_END
	box.add_theme_constant_override(&"separation", 6)
	if is_locked:
		var lock := TextureRect.new()
		lock.texture = LOCK_ICON
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var side := PixelText.icon_size_for(LOCK_PIXELS, PixelText.size(NAME_FONT_SIZE))
		lock.custom_minimum_size = Vector2(side, side)
		lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box.add_child(lock)
	var label := Label.new()
	label.text = tr(difficulty.name_key)
	label.add_theme_font_size_override(&"font_size", NAME_FONT_SIZE)
	if is_locked:
		label.add_theme_color_override(&"font_color", LOCKED_NAME_COLOR)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(label)
	return box


func _medal_cell(grade: String) -> TextureRect:
	var cell := TextureRect.new()
	cell.texture = medal_texture(grade)
	cell.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cell.stretch_mode = TextureRect.STRETCH_SCALE
	cell.custom_minimum_size = Vector2.ONE * MEDAL_PIXELS * MEDAL_SCALE
	cell.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cell.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cell.set_meta(&"grade", grade)
	return cell
