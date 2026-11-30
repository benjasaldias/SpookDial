extends RefCounted
## Los encuadres del arte del título (S22, 30 de noviembre): la pantalla de título y las portadas de itch.io. Los usan
## test/capture_title_art.gd (las imágenes) y test/record_title_art.gd (los GIF), para que salgan iguales.

const SCREEN := Vector2i(1280, 720)
const COVER_SIZE := Vector2i(630, 500)
## Lo que forma la ventana, que una portada puede correr entera.
const WINDOW_PARTS: Array[String] = ["Window", "ExteriorClip", "Enemy", "GlassPane", "Curtains"]
const DIALS: Array[String] = ["DialConnection", "DialSanity", "DialTrust", "NeedleConnection", "NeedleSanity",
		"NeedleTrust"]
## Cada portada: dónde se recorta (en la pantalla), cuánto se corre la ventana, si se ven los diales, y el tamaño y el
## lugar del título dentro del recorte. La A es la elegida (Benja, 30-nov).
const COVERS := {
	"a": {"from": Vector2i(325, 140), "window": 60, "dials": false, "title_size": 88, "title": Vector2(330, 10)},
	"b": {"from": Vector2i(190, 100), "window": 0, "dials": false, "title_size": 88, "title": Vector2(345, 22)},
}


## Deja el arte `art` (scenes/menu/title_art.tscn, ya en el árbol) con el encuadre de la portada `cover_name`, y devuelve
## el recorte. `homes` guarda dónde estaba la ventana la primera vez, para poder pasar de una portada a otra.
static func apply(art: Node, cover_name: String, homes: Dictionary) -> Rect2i:
	var cover: Dictionary = COVERS[cover_name]
	var room := art.get_node("Room") as Node2D
	for part: String in WINDOW_PARTS:
		var item := room.get_node(part) as CanvasItem
		if not homes.has(part):
			homes[part] = item.get(&"position")
		item.set(&"position", homes[part] + Vector2(cover["window"], 0))
	art.set(&"window_rect", Rect2(273 + cover["window"], 121, 251, 297))
	for dial: String in DIALS:
		(room.get_node(dial) as CanvasItem).visible = cover["dials"]
	var title := art.get_node("Title") as Label
	title.label_settings.font_size = cover["title_size"]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.size = Vector2.ZERO
	title.position = Vector2(cover["from"]) + cover["title"]
	return Rect2i(cover["from"], COVER_SIZE)
