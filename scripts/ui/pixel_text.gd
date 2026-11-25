extends Node
## El tamaño de la letra, que se lee en cualquier pantalla y cambia sin saltos (decisión de Benja, 25 de noviembre).
## Antes (11-nov) la letra se ajustaba a múltiplos de 11 px reales para que Departure Mono quedara nítida, pero eso la
## hacía saltar de 11 a 22 px entre una pantalla y otra, y en las laptops de 900 de alto quedaba en 11 px. Ahora:
## - el tamaño es continuo: el stretch "canvas_items" ya escala la letra con la ventana, y aquí solo se le aplica la
##   opción "Tamaño del texto" (de 100 a 145 %, 125 % por defecto), solo a la letra común (11 px o menos); los títulos no
##   crecen, para que sigan cabiendo;
## - los párrafos del chat y del cuaderno van en JetBrains Mono (fonts/body_font.tres, en sus temas), que se ve nítida en
##   cualquier tamaño, y Departure Mono queda para lo corto (nombres, botones, pestañas, títulos y entradas). Departure Mono
##   se importa con suavizado: en las escalas enteras se ve igual que antes, y en las demás, pareja en vez de dispareja.
## Como autoload (PixelTextSizer), aplica el tamaño a los temas y a cada Control con un tamaño de letra propio, y avisa
## (`changed`) cuando cambia. El texto que se dibuja por código usa size().

## Cambiaron los tamaños de letra.
signal changed

## La letra común, en píxeles del juego (1280×720).
const GRID := 11
## El tamaño del juego, que se escala a la ventana.
const BASE_SIZE := Vector2(1280, 720)
## El tamaño del texto con el que empieza el juego (decisión de Benja, 25-nov) y entre cuáles se puede elegir: con más
## de 145 %, las respuestas largas del chat ya no caben.
const DEFAULT_TEXT_SCALE := 1.25
const TEXT_SCALE_MIN := 1.0
const TEXT_SCALE_MAX := 1.45
## Los tamaños de letra que puede tener un Control propio (los de Label, Button y RichTextLabel).
const FONT_SIZE_NAMES: Array[StringName] = [&"font_size", &"normal_font_size", &"bold_font_size",
		&"italics_font_size", &"bold_italics_font_size", &"mono_font_size"]
## Los temas del juego.
const THEMES: Array[Theme] = [
	preload("res://scenes/ui/chat_theme.tres"),
	preload("res://scenes/ui/notebook_theme.tres"),
	preload("res://scenes/ui/menu_theme.tres"),
]
## Dónde guarda cada Control su tamaño base.
const META_PREFIX := "pixel_text_base_"
## Un Control con esta metadata no crece con el tamaño del texto: va sobre arte de medidas fijas (las entradas y la hora
## del PC y la del celular). Las barras, el celular y el mixer, que dibujan su texto por código, tampoco crecen.
const FIXED_META := &"fixed_text_size"

## El tamaño del texto que se aplica. Es estático para que lo lea el texto que se dibuja por código.
static var text_scale := DEFAULT_TEXT_SCALE

## Los temas que sigue, con sus tamaños base: tema → {"": por defecto, "tipo/nombre": tamaño}.
var _bases := {}


## El tamaño de la letra de `base` con el tamaño del texto `scale_factor`: la letra común crece y los títulos no.
static func scaled_size(base: int, scale_factor: float) -> int:
	if base > GRID:
		return base
	return roundi(base * clampf(scale_factor, TEXT_SCALE_MIN, TEXT_SCALE_MAX))


## La escala del juego en una ventana de `window_size`: el lado que más limita.
static func window_scale_for(window_size: Vector2) -> float:
	return minf(window_size.x / BASE_SIZE.x, window_size.y / BASE_SIZE.y)


## El lado de un ícono de pixel art de `pixels` px que acompaña a la letra de tamaño `font_size`: crece con ella.
static func icon_size_for(pixels: int, font_size: int) -> int:
	return roundi(pixels * font_size / float(GRID))


## El lado de un ícono de `pixels` px junto a la letra común, con el tamaño del texto de ahora.
static func icon_size(pixels: int) -> int:
	return icon_size_for(pixels, size(GRID))


## El tamaño de `base` con el tamaño del texto de ahora: para el texto que se dibuja por código.
static func size(base: int) -> int:
	return scaled_size(base, text_scale)


func _ready() -> void:
	for theme: Theme in THEMES:
		track_theme(theme)
	get_tree().node_added.connect(_on_node_added)
	# Al final del cuadro, con el tamaño que haya quedado (GameState lo cambia al leer las opciones).
	(func() -> void: apply(text_scale)).call_deferred()


## Cambia el tamaño del texto (la opción) y lo aplica.
func set_text_scale(value: float) -> void:
	apply(clampf(value, TEXT_SCALE_MIN, TEXT_SCALE_MAX))


## Sigue el tema `theme`: guarda sus tamaños base.
func track_theme(theme: Theme) -> void:
	var sizes := {"": theme.default_font_size}
	for type_name: StringName in theme.get_font_size_type_list():
		for size_name: StringName in theme.get_font_size_list(type_name):
			sizes["%s/%s" % [type_name, size_name]] = theme.get_font_size(size_name, type_name)
	_bases[theme] = sizes


## Aplica el tamaño del texto `new_scale` a los temas y, si está en el árbol, a cada Control con tamaño propio.
func apply(new_scale: float) -> void:
	text_scale = new_scale
	for theme: Theme in _bases:
		var sizes: Dictionary = _bases[theme]
		for key: String in sizes:
			var base: int = sizes[key]
			var scaled := scaled_size(base, text_scale) if base > 0 else base
			if key.is_empty():
				theme.default_font_size = scaled
			else:
				var parts := key.split("/")
				theme.set_font_size(StringName(parts[1]), StringName(parts[0]), scaled)
	if is_inside_tree():
		_apply_branch(get_tree().root)
	changed.emit()


## Aplica el tamaño del texto a los tamaños de letra propios de `control`. La primera vez guarda su tamaño base.
func apply_to_control(control: Control) -> void:
	if control.get_meta(FIXED_META, false):
		return
	for size_name: StringName in FONT_SIZE_NAMES:
		if not control.has_theme_font_size_override(size_name):
			continue
		var meta := META_PREFIX + size_name
		if not control.has_meta(meta):
			control.set_meta(meta, control.get_theme_font_size(size_name))
		control.add_theme_font_size_override(size_name, scaled_size(control.get_meta(meta), text_scale))


func _apply_branch(node: Node) -> void:
	if node is Control:
		apply_to_control(node)
	for child: Node in node.get_children():
		_apply_branch(child)


func _on_node_added(node: Node) -> void:
	if node is Control:
		apply_to_control(node)
