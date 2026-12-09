extends "res://test/test_case.gd"

const Fixtures := preload("res://test/content_fixtures.gd")
const EndingText := preload("res://scripts/core/ending_text.gd")
const FriendRequest := preload("res://scripts/core/friend_request.gd")
const NightState := preload("res://scripts/core/night_state.gd")

const FORMATS := {
	"END_WON": "Ganaste con {received} de {quota}.",
	"END_NEW_PAGES": "Noche {night}: {pages}.",
	"END_QUOTA": "Faltó: {received} de {quota}.",
	"END_FRIEND_DIED": "Murió {friend}.",
	"END_UNLOCKED": "Desbloqueaste {difficulty}.",
}
const FRIENDS: Array[String] = ["León", "Gonzalo", "Agustín"]


## Traducción falsa: los formatos de FORMATS, y cualquier otra clave tal cual.
func _translate(key: String) -> String:
	return FORMATS.get(key, key)


## El texto como se ve: sin etiquetas BBCode y con [lb] convertido en corchete.
func _plain(bbcode: String) -> String:
	return RegEx.create_from_string("\\[(?!lb\\])[^\\]]*\\]").sub(bbcode, "", true).replace("[lb]", "[")


## Estado de la noche 1 del catálogo de prueba: cuota de 2 videos.
func _make_state() -> NightState:
	var catalog := Fixtures.make_catalog()
	return NightState.new(catalog.nights()[0], catalog.balance, 3, RandomNumberGenerator.new())


## Gonzalo y "beast", con o1 = no y o2 = yes: se aplica la regla 2 (correcta a3, mayor riesgo a4).
func _fatal_request(action_id: StringName, by_player: bool) -> FriendRequest:
	var request := FriendRequest.new()
	request.friend_index = 1
	request.entity = Fixtures.make_entity()
	request.situation = {&"o1": &"no", &"o2": &"yes"}
	request.finish(request.entity.find_action(action_id), by_player)
	return request


func test_titulos() -> bool:
	check_eq(EndingText.title(NightState.Ending.WON, _translate), "END_WON_TITLE", "ganó")
	for ending: NightState.Ending in [NightState.Ending.FRIEND_DIED, NightState.Ending.SANITY, NightState.Ending.QUOTA]:
		check_eq(EndingText.title(ending, _translate), "END_LOST_TITLE", "perdió (%d)" % ending)
	return true


func test_los_videos_al_ganar_o_al_faltar() -> bool:
	var state := _make_state()
	state.videos.received = 2
	check_eq(EndingText.body(NightState.Ending.WON, state, null, FRIENDS, _translate), "Ganaste con 2 de 2.", "ganó")
	state.videos.received = 1
	check_eq(EndingText.body(NightState.Ending.QUOTA, state, null, FRIENDS, _translate), "Faltó: 1 de 2.", "faltó")
	return true


func test_un_dial_en_0() -> bool:
	var state := _make_state()
	var expected := {
		NightState.Ending.SANITY: "END_SANITY",
		NightState.Ending.TRUST: "END_TRUST",
		NightState.Ending.CONNECTION: "END_CONNECTION",
	}
	for ending: NightState.Ending in expected:
		check_eq(EndingText.body(ending, state, null, FRIENDS, _translate), expected[ending], "dial %d" % ending)
	return true


## Al perder, solo la causa (pedido de Benja, 9-dic): ya no explica la consulta en que murió el amigo.
func test_si_murio_un_amigo_solo_dice_quien() -> bool:
	for by_player: bool in [true, false]:
		var body := EndingText.body(NightState.Ending.FRIEND_DIED, _make_state(), _fatal_request(&"a4", by_player), FRIENDS,
				_translate)
		check_eq(_plain(body), "Murió Gonzalo.", "solo la causa")
	return true


func test_los_corchetes_se_ven_como_texto() -> bool:
	var proto := func(key: String) -> String: return "[PROTO] " + _translate(key)
	var body := EndingText.body(NightState.Ending.FRIEND_DIED, _make_state(), _fatal_request(&"a4", true), FRIENDS, proto)
	check(not body.contains("[PROTO]"), "[PROTO] no se lee como etiqueta")
	check(_plain(body).begins_with("[PROTO] Murió Gonzalo."), "se ve el corchete")
	return true


func test_sus_textos_existen() -> bool:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	var keys: Array = [EndingText.WON_TITLE_KEY, EndingText.LOST_TITLE_KEY,
			EndingText.VICTORY_TITLE_KEY, EndingText.VICTORY_KEY, EndingText.NEW_PAGES_KEY,
			"END_NEXT", "END_MENU", EndingText.UNLOCKED_KEY, "END_NIGHT_LABEL", "END_STAT_WAIT", "END_STAT_WAIT_VALUE", "END_STAT_LIVES", "END_STAT_CONTENT"]
	keys.append_array(EndingText.REASON_KEYS.values())
	for key: String in keys:
		check(String(TranslationServer.translate(key)) != key, "falta %s en ui.csv" % key)
	var placeholders := {
		"END_WON": ["{received}", "{quota}"],
		"END_QUOTA": ["{time}", "{received}", "{quota}"],
		"END_WON_TITLE": ["{time}"],
		"END_FRIEND_DIED": ["{friend}"],
		"END_UNLOCKED": ["{difficulty}"],
		"END_NIGHT_LABEL": ["{night}"],
		"END_STAT_WAIT_VALUE": ["{seconds}", "{goal}"],
	}
	for key: String in placeholders:
		for placeholder: String in placeholders[key]:
			check(String(TranslationServer.translate(key)).contains(placeholder), "%s debe tener %s" % [key, placeholder])
	TranslationServer.set_locale(previous)
	return true


## Los títulos al ganar: una noche y la última (diseño §5).
func test_titulos_al_ganar() -> bool:
	check_eq(EndingText.won_title(3, _translate), "END_WON_TITLE", "una noche")
	var with_time := func(key: String) -> String: return "A las {time}" if key == "END_WON_TITLE" else key
	check_eq(EndingText.won_title(1, with_time, "06:30"), "A las 06:30", "dice la hora en que terminó (Plan 9.8)")
	check_eq(EndingText.won_title(EndingText.LAST_NIGHT, _translate), "END_VICTORY_TITLE", "la última")
	return true


## El resumen entre noches: los videos y las páginas nuevas del cuaderno para la noche siguiente.
func test_el_resumen_entre_noches() -> bool:
	var state := _make_state()
	state.videos.received = 2
	var pages: Array[String] = ["El [Cuero]", "La Viuda"]
	check_eq(_plain(EndingText.summary(2, state, pages, _translate)), "Ganaste con 2 de 2.\n\nNoche 3: El [Cuero], La Viuda.",
			"con páginas nuevas")
	var none: Array[String] = []
	check_eq(EndingText.summary(4, state, none, _translate), "Ganaste con 2 de 2.", "sin páginas, nada más")
	check_eq(EndingText.summary(EndingText.LAST_NIGHT, state, none, _translate), "Ganaste con 2 de 2.\n\nEND_VICTORY",
			"la victoria final")
	return true


## Al terminar Normal, el resumen avisa que se desbloqueó Difícil (docs/26 §3.5). Solo en la última noche.
func test_la_victoria_avisa_lo_desbloqueado() -> bool:
	var state := _make_state()
	state.videos.received = 2
	var none: Array[String] = []
	var unlocked: Array[String] = ["Difícil"]
	check_eq(_plain(EndingText.summary(EndingText.LAST_NIGHT, state, none, _translate, unlocked)),
			"Ganaste con 2 de 2.\n\nEND_VICTORY\n\nDesbloqueaste Difícil.", "la victoria y el aviso")
	check(not EndingText.summary(3, state, none, _translate, unlocked).contains("Desbloqueaste"), "no antes de la última")
	return true


## Lo que viene, sin los videos (S21aa): la pantalla de victoria lo muestra debajo del medallón.
func test_lo_que_viene() -> bool:
	var pages: Array[String] = ["El [Cuero]", "La Viuda"]
	var none: Array[String] = []
	check_eq(_plain(EndingText.outlook(2, pages, _translate)), "Noche 3: El [Cuero], La Viuda.", "las páginas")
	check_eq(EndingText.outlook(4, none, _translate), "", "sin páginas, nada (Benja, 9-dic)")
	check_eq(EndingText.outlook(EndingText.LAST_NIGHT, none, _translate), "END_VICTORY", "la victoria")
	return true
