extends SceneTree
## Mide cuánto le sobra o le falta a la página de cada criatura del cuaderno para verse sin scroll, con la letra por
## defecto (125 %) y en los 2 idiomas (pedido de Benja, 9-dic: resumir el lore para que la página no se scrollee).
## Las criaturas se miden con las 7 pestañas de la noche 5 (la que más ocupa), y la página de Gonzalo, sola, como en
## el tutorial. Por cada página dice el alto de su contenido, el alto visible y cuántas líneas ocupa el lore.
## Con un archivo JSON ({"tue_tue": {"es": "…", "en": "…"}, …}), mide ese lore en lugar del de notebook.csv, para
## probar un resumen sin tocar los textos; con su clave "strip_articles" en true, las pestañas van sin "El" ni "La".
## Uso:
##   $G --headless --path "$PWD" -s res://test/measure_notebook_pages.gd [-- escala [lore.json [carpeta]]]
## Con una carpeta (y sin --headless), guarda también una captura de cada página: <idioma>_<criatura>.png. Con
## "-" en lugar del JSON, usa los textos de notebook.csv.

const PANEL := preload("res://scenes/ui/notebook_panel.tscn")
const NotebookMemory := preload("res://scripts/core/notebook_memory.gd")
const PixelText := preload("res://scripts/ui/pixel_text.gd")
const CREATURES := ["tue_tue", "calchona", "cuero", "viuda", "trauco", "basilisco", "imbunche"]

var _capture_dir := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var scale := PixelText.DEFAULT_TEXT_SCALE
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		scale = float(args[0])
	var overrides := {}
	if args.size() > 1 and args[1] != "-":
		overrides = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
	_capture_dir = args[2] if args.size() > 2 else ""
	root.size = Vector2i(1280, 720)
	var catalog: ContentCatalog = load("res://data/catalog.tres")
	var creatures: Array[EntityData] = []
	for id: String in CREATURES:
		creatures.append(load("res://data/entities/%s.tres" % id))
	var tutorial: Array[EntityData] = [load("res://data/tutorial/gonzalo.tres")]
	_override_lore(creatures + tutorial, overrides)
	for locale: String in ["es", "en"]:
		TranslationServer.set_locale(locale)
		print("== %s, letra al %d %%" % [locale, roundi(scale * 100.0)])
		for group: Array[EntityData] in [creatures, tutorial]:
			await _measure(group, catalog, scale, overrides.get("strip_articles", false))
	quit()


## Cambia el lore de las páginas que trae `overrides` por una clave propia con ese texto, en cada idioma.
func _override_lore(entities: Array[EntityData], overrides: Dictionary) -> void:
	var translations := {}
	for entity: EntityData in entities:
		if not overrides.has(String(entity.id)):
			continue
		var key := "MEASURE_%s_LORE" % String(entity.id).to_upper()
		entity.lore_key = key
		for locale: String in overrides[String(entity.id)]:
			if not translations.has(locale):
				var translation := Translation.new()
				translation.locale = locale
				translations[locale] = translation
			(translations[locale] as Translation).add_message(key, overrides[String(entity.id)][locale])
	for translation: Translation in translations.values():
		TranslationServer.add_translation(translation)


func _measure(entities: Array[EntityData], catalog: ContentCatalog, scale: float, strip_articles: bool) -> void:
	var memory := NotebookMemory.new(catalog.friends.size())
	var panel: Control = PANEL.instantiate()
	root.add_child(panel)
	root.get_node("PixelTextSizer").apply(scale)
	panel.setup(memory, entities, catalog.friends)
	if strip_articles:
		for tab: Button in panel.get_node("Page/Layout/Index").get_children():
			tab.text = tab.text.trim_prefix("El ").trim_prefix("La ")
	for entity: EntityData in entities:
		memory.open_page(0, entity)
		panel.open_for(0)
		for i in 4:
			await process_frame
		var scroll: ScrollContainer = panel.get_node("Page/Layout/Scroll")
		var content: Control = panel.get_node("Page/Layout/Scroll/Content")
		var body: RichTextLabel = panel.get_node("Page/Layout/Scroll/Content/Body")
		var lore_end := body.get_parsed_text().find("\n")
		var lore_lines := 0
		for line in body.get_line_count():
			if body.get_line_range(line).x >= lore_end:
				break
			lore_lines += 1
		var spare := scroll.size.y - content.size.y
		if not _capture_dir.is_empty():
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(_capture_dir.path_join("%s_%s.png" % [
					TranslationServer.get_locale(), entity.id]))
		print("%-10s contenido %4d, visible %4d, %s %3d px · lore en %d líneas" % [entity.id, content.size.y,
				scroll.size.y, "sobran" if spare >= 0 else "faltan", absi(roundi(spare)), lore_lines])
	panel.free()
