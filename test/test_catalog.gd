extends "res://test/test_case.gd"
## Revisa el contenido real del juego. Si falla después de editar un .tres o un CSV,
## el mensaje dice qué hay que arreglar.

const ContentValidator := preload("res://scripts/core/content_validator.gd")
const RuleEvaluator := preload("res://scripts/core/rule_evaluator.gd")
const RequestGenerator := preload("res://scripts/core/request_generator.gd")
const CATALOG_PATH := "res://data/catalog.tres"
const ENTITIES_DIR := "res://data/entities"


## Si el catálogo no carga, las pruebas fallan aquí en vez de pasar sin revisar nada.
func _load_catalog() -> ContentCatalog:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	check(catalog != null, "no se pudo cargar " + CATALOG_PATH)
	return catalog


## Los 3 amigos se distinguen de oído: cada uno tiene su sonido, su altura y su ritmo (decisión de Benja, 8 de
## noviembre).
func test_cada_amigo_tiene_su_voz() -> bool:
	var catalog := _load_catalog()
	var streams := {}
	var cadences := {}
	for friend: FriendData in catalog.friends:
		check(friend.voice is AudioStreamWAV, "%s tiene voz" % friend.id)
		streams[friend.voice] = true
		cadences[friend.voice_every] = true
	check_eq(streams.size(), catalog.friends.size(), "un sonido por amigo")
	check_eq(cadences.size(), catalog.friends.size(), "un ritmo por amigo")
	return true


func test_el_catalogo_es_valido() -> bool:
	var catalog := _load_catalog()
	if catalog == null:
		return true
	var errors := ContentValidator.validate_catalog(catalog)
	check(errors.is_empty(), "\n".join(PackedStringArray(errors)))
	return true


func test_todos_los_textos_existen() -> bool:
	var catalog := _load_catalog()
	if catalog == null:
		return true
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	var errors := ContentValidator.validate_texts(catalog, Callable(TranslationServer, "translate"))
	TranslationServer.set_locale(previous)
	check(errors.is_empty(), "\n".join(PackedStringArray(errors)))
	return true


func test_cada_entidad_esta_en_una_noche() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	var paths := catalog.all_entities().map(func(entity: EntityData) -> String: return entity.resource_path)
	for file_name: String in DirAccess.get_files_at(ENTITIES_DIR):
		if file_name.ends_with(".tres"):
			check(paths.has(ENTITIES_DIR.path_join(file_name)),
					"%s no está en las entidades nuevas de ninguna noche" % file_name)
	return true


## Normal y Difícil (decisiones de Benja, 11 de noviembre): Normal va primero, empieza en el tutorial y guía la
## identificación; Difícil empieza en la noche 1, se identifica leyendo y se desbloquea al terminar Normal.
func test_normal_y_dificil() -> bool:
	var catalog := _load_catalog()
	check(catalog.difficulties.size() >= 2, "Normal y Difícil")
	if catalog.difficulties.size() < 2:
		return true
	var normal := catalog.difficulties[0]
	var hard := catalog.difficulties[1]
	check_eq(normal.id, &"normal", "Normal primero")
	check_eq(hard.id, &"hard", "después Difícil")
	check_eq(normal.first_night, 1, "Normal empieza en la noche 1: el tutorial es aparte (25-nov)")
	check_eq(hard.first_night, 1, "Difícil, en la noche 1")
	check(normal.highlights, "Normal guía la identificación")
	check(not hard.highlights, "en Difícil se lee")
	check(normal.unlocked_by == null, "Normal está siempre disponible")
	check_eq(hard.unlocked_by, normal, "Difícil se desbloquea al terminar Normal")
	for difficulty: DifficultyData in catalog.difficulties:
		check_eq(difficulty.nights.size(), 5, "%s: 5 noches" % difficulty.id)
		for night: NightData in difficulty.nights:
			check(night.resource_path.begins_with("res://data/nights/%s/" % difficulty.id),
					"%s: %s está en su carpeta" % [difficulty.id, night.resource_path])
	return true


## Extremo (pedido de Benja, 12 de noviembre; docs/30): la tercera dificultad, que se desbloquea al terminar Difícil,
## empieza en la noche 1, se identifica leyendo, cobra ×1,5 de Trust por error y hiere a un amigo cada noche.
func test_extremo() -> bool:
	var catalog := _load_catalog()
	check_eq(catalog.difficulties.size(), 3, "3 dificultades")
	if catalog.difficulties.size() != 3:
		return true
	var extreme := catalog.difficulties[2]
	check_eq(extreme.id, &"extreme", "Extremo, la tercera")
	check_eq(extreme.unlocked_by, catalog.find_difficulty(&"hard"), "se desbloquea al terminar Difícil")
	check_eq(extreme.first_night, 1, "empieza en la noche 1")
	check(not extreme.highlights, "se lee")
	check_eq(extreme.error_trust_scale, 1.5, "Trust por error ×1,5")
	check_eq([extreme.wounded_friends, extreme.wounded_health], [1, 1], "un amigo herido, con 1 de vida")
	for difficulty: DifficultyData in [catalog.difficulties[0], catalog.difficulties[1]]:
		check_eq([difficulty.error_trust_scale, difficulty.wounded_friends], [1.0, 0], "%s, sin castigos" % difficulty.id)
	return true


## Las 7 entidades y la noche en que aparecen (diseño §13).
func test_las_7_entidades_y_su_noche() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	var expected := [[&"tue_tue", &"calchona"], [&"cuero", &"viuda"], [&"trauco"], [&"basilisco", &"imbunche"], []]
	for index in catalog.nights().size():
		var ids := catalog.nights()[index].new_entities.map(func(entity: EntityData) -> StringName: return entity.id)
		check_eq(ids, expected[index], "noche %d" % (index + 1))
	check_eq(catalog.all_entities().size(), 7, "7 entidades")
	return true


## Las características de cada entidad salen en 2 preguntas distintas o más: así, identificarla nunca cuesta
## una sola pregunta (decisión de Benja, 3-nov).
func test_las_caracteristicas_de_cada_entidad_salen_en_2_preguntas() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for entity: EntityData in catalog.all_entities():
		var categories := {}
		for trait_data: TraitData in entity.traits:
			categories[trait_data.category] = true
		check(categories.size() >= 2, "'%s' tiene todas sus características en una sola categoría" % entity.id)
	return true


## La noche 0, el tutorial (Plan 9.5): León describe a Gonzalo, con el hambre en un audio, y Gonzalo muestra qué pasa si
## nadie contesta.
func test_el_tutorial() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	var tutorial := catalog.tutorial
	check(tutorial != null, "existe")
	if tutorial == null:
		return true
	check_eq(tutorial.number, 0, "es la noche 0")
	# León enseña en su chat describiendo a Gonzalo (decisión de Benja, 11 de noviembre), en 3 rondas con Agustín
	# (Plan 9.13).
	check_eq(tutorial.tutorial_requests.size(), 4, "las 3 rondas y la demostración de Gonzalo")
	if tutorial.tutorial_requests.size() != 4:
		return true
	var data := tutorial.tutorial_requests[0]
	check_eq(data.demo_seconds, 0.0, "la de León se responde")
	var demo := tutorial.tutorial_requests[3]
	check_eq(demo.friend.id, &"gonzalo", "la demostración es de Gonzalo")
	check_eq(demo.demo_seconds, 10.0, "con 10 s que corren de verdad (D6)")
	var hungry: ObservationData = data.entity.observations.filter(func(observation: ObservationData) -> bool:
		return observation.id == &"hungry")[0]
	check_eq(hungry.category, ClueCategory.Kind.SOUND, "el hambre se oye: las tripas (observación 9)")
	check(hungry.audio_for(&"yes") != null, "con su audio")
	check_eq(data.friend.id, &"leon", "la pide León")
	check_eq(data.entity.id, &"gonzalo", "describe a Gonzalo")
	check_eq(data.decoys.size(), 1, "con un señuelo fijo")
	check_eq(RuleEvaluator.applicable_rule(data.entity, data.situation).text_key, "TUTORIAL_RULE_ANGRY",
			"enojado y con hambre: vale la primera fila")
	# Las rondas: la primera fila (León), la última (Agustín) y la segunda (León), y la calavera al final (Benja, 3-dic).
	var rows := tutorial.tutorial_requests.slice(0, 3).map(func(round_data: TutorialRequestData) -> int:
		return round_data.entity.rules.find(RuleEvaluator.applicable_rule(round_data.entity, round_data.situation)))
	check_eq(rows, [0, data.entity.rules.size() - 1, 1], "la primera, la última y la segunda fila")
	check_eq(tutorial.tutorial_requests.slice(0, 3).map(func(round_data: TutorialRequestData) -> StringName:
		return round_data.friend.id), [&"leon", &"agustin", &"leon"], "León, Agustín y León")
	check(tutorial.tutorial_requests[2].asks_risky, "la ronda 3 pide la calavera")
	check(tutorial.tutorial_requests[1].identified and tutorial.tutorial_requests[2].identified,
			"las rondas 2 y 3 llegan identificadas")
	check_eq(catalog.known_entities(0).map(func(entity: EntityData) -> StringName: return entity.id), [&"gonzalo"],
			"el cuaderno solo tiene su página")
	check_eq(tutorial.scripted_scare_time, 0.0, "sin susto guionado")
	check(tutorial.scripted_chat == null, "sin chat guionado")
	check_eq(tutorial.audio_sync_beats, 4, "León enseña a sincronizar")
	return true


func test_el_celular_tiene_publicaciones() -> bool:
	var catalog := _load_catalog()
	if catalog == null:
		return true
	check_eq(catalog.phone_posts.size(), 12, "12 fotos de gatitos")
	check_eq(catalog.phone_disturbing_posts.size(), 4, "4 fotos perturbadoras")
	var posts: Array[PhonePostData] = []
	posts.append_array(catalog.phone_posts)
	posts.append_array(catalog.phone_disturbing_posts)
	for post: PhonePostData in posts:
		check(post.picture != null, "cada publicación tiene su foto")
		if post.picture != null:
			check_eq(post.picture.get_size(), Vector2(232, 232), "la foto se muestra sin escalar: " + post.picture.resource_path)
	return true


func test_hay_accidentes() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	check(catalog.incidents.size() >= 5, "varios accidentes: %d" % catalog.incidents.size())
	return true


## Desde la noche 3 hay entidades que se confunden: comparten 2 características, y solo se distinguen por otra
## (decisión de Benja, 7 de noviembre).
func test_entidades_que_comparten_2_caracteristicas() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for pair: Array in [[&"trauco", &"calchona"], [&"imbunche", &"basilisco"]]:
		var first := _entity(catalog, pair[0])
		var second := _entity(catalog, pair[1])
		var shared := 0
		for trait_data: TraitData in first.traits:
			if second.traits.any(func(other: TraitData) -> bool: return other.id == trait_data.id):
				shared += 1
		check_eq(shared, 2, "%s y %s comparten 2" % pair)
		var known := catalog.all_entities()
		check(not RequestGenerator.distinguishing_pairs(first, known).is_empty(), "%s se puede distinguir" % pair[0])
		check(not RequestGenerator.distinguishing_pairs(second, known).is_empty(), "%s se puede distinguir" % pair[1])
	return true


func _entity(catalog: ContentCatalog, entity_id: StringName) -> EntityData:
	for entity: EntityData in catalog.all_entities():
		if entity.id == entity_id:
			return entity
	return null


## Cada entidad tiene una observación que el amigo manda como audio, y lo que se oye cambia la acción correcta: 1
## grito no es lo mismo que 3 (decisión de Benja, 7 de noviembre).
func test_cada_entidad_tiene_un_audio_que_cambia_la_accion() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for entity: EntityData in catalog.all_entities():
		var with_audio := entity.observations.filter(func(observation: ObservationData) -> bool:
			return not observation.audio_values.is_empty())
		check_eq(with_audio.size(), 1, "'%s' tiene una observación con audio" % entity.id)
		if with_audio.size() == 1:
			check(_audio_changes_the_action(entity, with_audio[0]), "en '%s', el audio no cambia nada" % entity.id)
	return true


## Hay dos situaciones que solo difieren en `observation` y que piden acciones distintas.
func _audio_changes_the_action(entity: EntityData, observation: ObservationData) -> bool:
	for situation: Dictionary in RuleEvaluator.all_situations(entity):
		var correct := RuleEvaluator.applicable_rule(entity, situation).correct_action_id
		for value: StringName in observation.value_ids():
			var other := situation.duplicate()
			other[observation.id] = value
			if RuleEvaluator.applicable_rule(entity, other).correct_action_id != correct:
				return true
	return false


# --- Las criaturas como puzzles (sesión F2, docs/36). test/analyze_entities.gd mide el resto.


## Cada criatura trae sus 3 reacciones: al acertar, con la calavera y al equivocarse (A6 de docs/22).
func test_cada_criatura_tiene_sus_reacciones() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for entity: EntityData in catalog.all_entities():
		for key: String in [entity.reaction_correct_key, entity.reaction_risky_key, entity.reaction_wrong_key]:
			check(not key.is_empty(), "a '%s' le falta una reacción" % entity.id)
	return true


## Quien responde sin preguntar nada (la acción correcta más común de la página) acierta a lo más la mitad de las veces:
## si no, la tabla no hace falta.
func test_ninguna_criatura_se_acierta_a_ciegas() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for entity: EntityData in catalog.all_entities():
		var situations := RuleEvaluator.all_situations(entity)
		var counts := {}
		for situation: Dictionary in situations:
			var correct := RuleEvaluator.applicable_rule(entity, situation).correct_action_id
			counts[correct] = counts.get(correct, 0) + 1
		var best: int = counts.values().max()
		check(best * 2 <= situations.size(), "'%s' se acierta a ciegas %d de %d veces" % [entity.id, best, situations.size()])
	return true


## Los señuelos no ayudan a identificar (decisión de Benja, 26-oct): uno que solo sale en ciertos lugares no puede
## delatar a la criatura, así que en cada noche sus lugares son de 2 criaturas conocidas o más (o de ninguna). En la noche 5,
## con los lugares de la cueva.
func test_ningun_senuelo_delata_a_la_criatura() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	for difficulty: DifficultyData in catalog.difficulties:
		for night: NightData in difficulty.nights:
			var known := catalog.known_entities(night.number, difficulty)
			for decoy: DecoyData in catalog.decoys:
				if decoy.place_keys.is_empty():
					continue
				var owners := known.filter(func(entity: EntityData) -> bool:
					return decoy.place_keys.any(func(place: String) -> bool: return entity.places_for(night).has(place)))
				check(owners.size() != 1, "%s, noche %d: el señuelo '%s' solo sale donde está '%s'"
						% [difficulty.id, night.number, decoy.id, owners[0].id if owners.size() == 1 else ""])
	return true


# --- La historia de la noche 1 (aprobada por Benja en S21b, docs/21 §4; Plan 9.7).

const STORY_PATH := "res://data/story/night_1.tres"


func _story_1() -> StoryData:
	return load(STORY_PATH) as StoryData


func _friend(catalog: ContentCatalog, friend_id: StringName) -> FriendData:
	for friend: FriendData in catalog.friends:
		if friend.id == friend_id:
			return friend
	return null


## Lo que pasa en un momento: el tipo de cada paso y, en las líneas, quién habla.
func _steps(beat: StoryBeatData) -> Array:
	return beat.steps.map(func(step: StoryStepData) -> String:
		match step.kind:
			StoryStepData.Kind.LINE:
				return String(step.speaker.id)
			StoryStepData.Kind.SEPARATE:
				return "separarse"
			StoryStepData.Kind.JOIN:
				return "reunirse"
			StoryStepData.Kind.INTERFERENCE:
				return "interferencia"
			StoryStepData.Kind.KNOCK_OUT:
				return "inconsciente " + String(step.friend.id)
			StoryStepData.Kind.WAKE:
				return "despierta " + String(step.friend.id)
			StoryStepData.Kind.SIGNAL_CUT:
				return "sin señal " + String(step.friend.id)
			StoryStepData.Kind.AWAIT_SIGNAL:
				return "espera la señal de " + String(step.friend.id)
		return ("mensaje a " if step.decision.single else "decisión de ") + String(step.decision.friend.id))


## La misma historia en Normal, Difícil y Extremo (decisión 4 de S21b). Las noches 3 a 5 tienen la suya desde S21r
## (test_las_noches_3_a_5_tienen_su_historia_en_los_3_modos), y la 2 desde S21m (test_la_historia_de_la_noche_2).
func test_la_noche_1_tiene_su_historia_en_los_3_modos() -> bool:
	var catalog := _load_catalog()
	var story := _story_1()
	check(story != null, "existe " + STORY_PATH)
	if catalog == null or story == null:
		return true
	for difficulty: DifficultyData in catalog.difficulties:
		check_eq(difficulty.nights[0].story, story, "%s, noche 1" % difficulty.id)
	check(catalog.tutorial.story == null, "la noche 0 no tiene")
	var moment := StoryBeatData.Moment
	check_eq(story.beats.map(func(beat: StoryBeatData) -> int: return beat.moment), [moment.NIGHT_START,
			moment.BEFORE_FIRST_WAVE, moment.AFTER_FIRST_WAVE, moment.BEFORE_LAST_WAVE, moment.AFTER_LAST_WAVE,
			moment.BEFORE_FINALE, moment.AFTER_FINALE], "los 7 momentos, en orden")
	check_eq([story.beats[1].lead_seconds, story.beats[3].lead_seconds, story.beats[5].lead_seconds], [25.0, 15.0, 15.0],
			"la anticipación de los momentos 'antes de'")
	return true


func test_la_historia_de_la_noche_1_empieza_juntos_y_se_separa_antes_de_la_ola_1() -> bool:
	var story := _story_1()
	if story == null or story.beats.size() != 7:
		check(false, "falta la historia de la noche 1")
		return true
	check(story.starts_together, "empiezan juntos, en la llamada")
	check_eq(_steps(story.beats[0]), ["leon", "leon", "gonzalo", "agustin", "leon"], "la intro del vlog")
	check_eq(_steps(story.beats[1]), ["agustin", "leon", "agustin", "gonzalo", "leon", "agustin", "gonzalo", "separarse",
			"gonzalo", "leon", "agustin"], "el susto y cada uno donde se escondió")
	check_eq(_steps(story.beats[2]), ["leon", "leon", "gonzalo", "gonzalo", "agustin", "leon"],
			"al terminar la ola 1, con la pista del pórtico")
	check_eq(_steps(story.beats[3]), ["gonzalo", "leon", "agustin"], "antes de la ola 2")
	check_eq(_steps(story.beats[4]), ["gonzalo", "decisión de leon", "decisión de agustin", "decisión de agustin",
			"reunirse", "gonzalo", "agustin", "leon"], "la reunión")
	check_eq(_steps(story.beats[5]), ["leon", "gonzalo", "agustin"], "antes de la final")
	check_eq(_steps(story.beats[6]), ["leon", "gonzalo", "agustin", "leon"], "el cierre del vlog")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(TranslationServer.translate(story.beats[0].steps[0].text_key), "Holaaa a todos y bienvenidos a Acá Penan!!",
			"el texto aprobado")
	check_eq(TranslationServer.translate(story.beats[2].steps[3].text_key),
			"Prendí la luz del pórtico pa que me encuentren. La ampolleta está parpadeando, pero funciona",
			"la pista de la decisión de León, en el chat de Gonzalo")
	check_eq(TranslationServer.translate(story.beats[6].steps[3].text_key), "Gracias Mati!! Nos vamos a la base",
			"hasta el final")
	check_eq(TranslationServer.translate("STORY_N1_AGUSTIN_NO_ANSWER"),
			"No contestaste y corrí. Era más rápido que yo, me atacó antes de llegar",
			"Agustín solo, sin respuesta: como en el guion oficial (S21m)")
	TranslationServer.set_locale(previous)
	return true


## La decisión de León (diseño de Benja) y la de Agustín, que depende de si León fue con él (docs/21 §4). Desde el 25-nov
## no se responden con sentido común: la pista está en otro chat o antes, y el botón dice poco y Matías lo amplía.
func test_las_decisiones_de_la_noche_1() -> bool:
	var catalog := _load_catalog()
	var story := _story_1()
	if catalog == null or story == null or story.beats.size() != 7 or story.beats[4].steps.size() != 8:
		check(false, "falta la reunión de la noche 1")
		return true
	var leon := _friend(catalog, &"leon")
	var gonzalo := _friend(catalog, &"gonzalo")
	var agustin := _friend(catalog, &"agustin")
	var steps := story.beats[4].steps
	var decision: StoryDecisionData = steps[1].decision
	var effect := func(option: StoryOptionData) -> Array:
		return [option.good, option.trust_change, option.penalty_seconds, option.penalized, option.damage,
				option.damage_candidates, option.sets_flag]
	var none: Array[FriendData] = []
	var all: Array[FriendData] = [leon, gonzalo, agustin]
	check_eq(decision.options.map(effect), [
		[true, 0.0, 10.0, [agustin], 0, none, &""],
		[true, -10.0, 10.0, [leon], 0, none, &"leon_with_agustin"],
		[false, -20.0, 10.0, all, 0, none, &""],
	], "la que parpadea, la blanca y la amarilla quieta")
	check_eq(effect.call(decision.no_answer), [false, -20.0, 10.0, all, 0, none, &""], "sin respuesta, como la mala")
	check(decision.options.all(func(option: StoryOptionData) -> bool: return not option.said_key.is_empty()),
			"cada botón se amplía al enviarse")
	var alone: StoryDecisionData = steps[2].decision
	var duo: StoryDecisionData = steps[3].decision
	check_eq([steps[2].unless_flag, steps[3].requires_flag], [&"leon_with_agustin", &"leon_with_agustin"],
			"Agustín decide solo o con León")
	var caught := [false, -10.0, 0.0, none, 1, [agustin], &""]
	check_eq(alone.options.map(effect), [[true, 0.0, 0.0, none, 0, none, &""], caught, caught],
			"quedarse quieto, esconderse y correr")
	check_eq(effect.call(alone.no_answer), caught, "sin respuesta, como correr")
	var caught_duo := [false, -10.0, 0.0, none, 1, [agustin, leon], &""]
	check_eq(duo.options.map(effect), [[true, 0.0, 0.0, none, 0, none, &""], caught_duo, caught_duo],
			"con León, el daño es para el que tenga más vida")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(TranslationServer.translate(alone.options[0].label_key), "Quieto", "el botón dice poco")
	check_eq(TranslationServer.translate(alone.options[0].said()), "Quédate quieto. Si te mueves, se mueve",
			"y Matías lo amplía")
	TranslationServer.set_locale(previous)
	return true


## Con los 3 juntos, nadie dice "Me perdí" ni "Me separé de los demás" (docs/21 §2).
func test_lo_que_le_pasa_a_uno_solo() -> bool:
	var catalog := _load_catalog()
	if catalog != null:
		check_eq(catalog.alone_predicament_keys, ["PREDICAMENT_1", "PREDICAMENT_4"], "las 2 de uno solo")
	return true


## La acción letal del Imbunche (decisión de Benja en F3; docs/21 §7): "Entrar a grabar hasta el fondo" en sus 4 filas, con
## las calaveras del borrador de Claude y las correctas de F2. Ninguna otra criatura tiene acción letal.
func test_el_imbunche_tiene_su_accion_letal() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	var imbunche: EntityData = null
	for entity: EntityData in catalog.all_entities():
		if entity.id == &"imbunche":
			imbunche = entity
		else:
			for rule: RuleData in entity.rules:
				check(rule.lethal_action_id.is_empty(), "'%s' no tiene acción letal" % entity.id)
	if imbunche == null:
		check(false, "falta el Imbunche")
		return true
	check_eq(imbunche.rules.map(func(rule: RuleData) -> StringName: return rule.correct_action_id),
			[&"back_out", &"stay_outside", &"offer_bread", &"back_out"], "las correctas de F2")
	check_eq(imbunche.rules.map(func(rule: RuleData) -> StringName: return rule.risky_action_id),
			[&"offer_bread", &"back_out", &"stay_outside", &"stay_outside"], "las calaveras")
	check_eq(imbunche.rules.map(func(rule: RuleData) -> StringName: return rule.lethal_action_id),
			[&"go_deeper", &"go_deeper", &"go_deeper", &"go_deeper"], "entrar hasta el fondo mata en todas las filas")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(TranslationServer.translate("ACTION_IMBUNCHE_GO_DEEPER"), "Entrar a grabar hasta el fondo", "sin la cueva")
	check_eq(TranslationServer.translate("OBS_IMBUNCHE_TORCHES_Q"), "¿Hay luces adentro?", "sin la cueva")
	TranslationServer.set_locale(previous)
	return true


## Los lugares (decisiones de Benja en F2 y F3, docs/21 §7): cada lugar es de 2 criaturas, también los 4 de la cueva.
## Antes de la noche 5 ninguna consulta dice la cueva, y en la noche 5 de los 3 modos todas dicen una parte de la cueva.
func test_los_lugares_de_cada_noche() -> bool:
	var catalog: ContentCatalog = load(CATALOG_PATH)
	var owners := {}
	var cave_owners := {}
	for entity: EntityData in catalog.all_entities():
		for place_key: String in entity.place_keys:
			owners[place_key] = owners.get(place_key, []) + [String(entity.id)]
		for place_key: String in entity.cave_place_keys:
			cave_owners[place_key] = cave_owners.get(place_key, []) + [String(entity.id)]
	for place_key: String in owners:
		check_eq(owners[place_key].size(), 2, "'%s' es de 2 criaturas: %s" % [place_key, owners[place_key]])
	var expected := {
		"PLACE_CAVE": ["imbunche", "trauco"],
		"PLACE_CAVE_TUNNEL": ["basilisco", "imbunche"],
		"PLACE_CAVE_LAGOON": ["cuero", "viuda"],
		"PLACE_CAVE_HALL": ["calchona", "tue_tue"],
	}
	check_eq(cave_owners.size(), expected.size(), "los 4 lugares de la cueva")
	for place_key: String in expected:
		var found: Array = cave_owners.get(place_key, [])
		found.sort()
		check_eq(found, expected[place_key], place_key)
	for difficulty: DifficultyData in catalog.difficulties:
		for night: NightData in difficulty.nights:
			var places := {}
			for entity: EntityData in catalog.known_entities(night.number, difficulty):
				for place_key: String in entity.places_for(night):
					places[place_key] = true
			var where := "%s, noche %d" % [difficulty.id, night.number]
			check_eq(night.in_cave, night.number == 5, where + ": en la cueva solo la noche 5")
			for place_key: String in places:
				var in_cave := expected.has(place_key)
				check_eq(in_cave, night.number == 5, "%s: %s" % [where, place_key])
				check(place_key != "PLACE_CLIFF", where + ": el acantilado ya no sale")
	# Los 4 señuelos de la cueva salen en sus 4 lugares, y "El pasto está mojado" no sale en la cueva.
	for decoy: DecoyData in catalog.decoys:
		for place_key: String in expected:
			if decoy.id in [&"dripping_water", &"echo", &"bats", &"wet_walls"]:
				check(decoy.fits_place(place_key), "'%s' sale en %s" % [decoy.id, place_key])
			elif decoy.id == &"wet_grass":
				check(not decoy.fits_place(place_key), "'wet_grass' no sale en %s" % place_key)
	return true


# --- La historia de las noches 3 a 5 (decisiones de Benja en F3, docs/21 §6 y §7; S21r, docs/37). Los textos son los del
# documento compartido, versión 1019.

func _story_n(number: int) -> StoryData:
	return load("res://data/story/night_%d.tres" % number) as StoryData


## Lo que pasa en cada momento de la noche `number`, con los 7 momentos en orden.
func _story_steps(number: int) -> Array:
	var story := _story_n(number)
	if story == null:
		return []
	return story.beats.map(func(beat: StoryBeatData) -> Array: return _steps(beat))


func _effect(option: StoryOptionData) -> Array:
	return [option.good, option.trust_change, option.penalty_seconds, option.penalized, option.damage,
			option.damage_candidates]


## La decisión del paso `step` del momento `beat` de la noche `number`.
func _decision_of(number: int, beat: int, step: int) -> StoryDecisionData:
	return _story_n(number).beats[beat].steps[step].decision


func test_las_noches_3_a_5_tienen_su_historia_en_los_3_modos() -> bool:
	var catalog := _load_catalog()
	if catalog == null:
		return true
	var moment := StoryBeatData.Moment
	for number in [3, 4, 5]:
		var story := _story_n(number)
		check(story != null, "existe la historia de la noche %d" % number)
		if story == null:
			continue
		for difficulty: DifficultyData in catalog.difficulties:
			check_eq(difficulty.nights[number - 1].story, story, "%s, noche %d" % [difficulty.id, number])
		check(story.starts_together, "noche %d: empiezan juntos, en la llamada" % number)
		check_eq(story.beats.map(func(beat: StoryBeatData) -> int: return beat.moment), [moment.NIGHT_START,
				moment.BEFORE_FIRST_WAVE, moment.AFTER_FIRST_WAVE, moment.BEFORE_LAST_WAVE, moment.AFTER_LAST_WAVE,
				moment.BEFORE_FINALE, moment.AFTER_FINALE], "noche %d: los 7 momentos, en orden" % number)
	return true


## Noche 2 (S21m, el guion oficial de Benja): Agustín arranca al bosque y queda inconsciente hasta que termina la ola 1;
## al empezar la ola 2, Gonzalo se queda sin señal y León pregunta dónde está (la pista, en el chat de Gonzalo: el muelle).
## Si Matías lo sincroniza, Gonzalo escribe; si llega la calma antes, León dice que su celular no conecta. La misma en los 3
## modos, y nada en ella hiere a nadie.
func test_la_historia_de_la_noche_2() -> bool:
	var catalog := _load_catalog()
	var story := _story_n(2)
	check(story != null, "existe la historia de la noche 2")
	if catalog == null or story == null:
		return true
	for difficulty: DifficultyData in catalog.difficulties:
		check_eq(difficulty.nights[1].story, story, "%s, noche 2" % difficulty.id)
	check(story.starts_together, "empiezan juntos, en la llamada")
	var moment := StoryBeatData.Moment
	check_eq(story.beats.map(func(beat: StoryBeatData) -> int: return beat.moment), [moment.NIGHT_START,
			moment.BEFORE_FIRST_WAVE, moment.AFTER_FIRST_WAVE, moment.BEFORE_LAST_WAVE, moment.DURING_LAST_WAVE,
			moment.AFTER_LAST_WAVE, moment.BEFORE_FINALE, moment.AFTER_FINALE], "los 8 momentos, en orden")
	check_eq(_story_steps(2), [
		["leon", "leon", "gonzalo", "agustin", "gonzalo", "leon"],
		["agustin", "agustin", "leon", "gonzalo", "leon", "separarse", "inconsciente agustin", "gonzalo", "leon", "leon"],
		["despierta agustin", "agustin", "agustin", "agustin", "leon", "agustin", "leon"],
		["gonzalo", "gonzalo"],
		["sin señal gonzalo", "decisión de leon", "agustin", "espera la señal de gonzalo", "gonzalo", "gonzalo", "leon"],
		["leon", "reunirse", "gonzalo", "agustin", "leon"],
		["gonzalo", "agustin", "leon"],
		["gonzalo", "agustin", "leon", "gonzalo", "agustin", "gonzalo", "leon", "gonzalo"],
	], "los momentos de la noche 2")
	if _story_steps(2).size() != 8:
		return true
	var leon := _friend(catalog, &"leon")
	var agustin := _friend(catalog, &"agustin")
	var none: Array[FriendData] = []
	var where := _decision_of(2, 4, 1)
	var where_bad := [false, -10.0, 10.0, [leon, agustin], 0, none]
	check_eq(where.options.map(_effect), [[true, 0.0, 0.0, none, 0, none], where_bad, where_bad],
			"el muelle es la buena; el bosque y más adelante, Trust −10 y 10 s menos a León y Agustín")
	check_eq(_effect(where.no_answer), where_bad, "sin respuesta, como las malas")
	check_eq(where.options[0].sets_flag, &"dock", "el muelle deja su marca")
	check_eq(story.beats[4].steps[2].requires_flag, &"dock", "y con ella contesta Agustín")
	check_eq(story.beats[4].steps[3].sets_flag, &"gonzalo_found", "sincronizado, Gonzalo deja su marca")
	check_eq(story.beats[5].steps[0].unless_flag, &"gonzalo_found", "sin ella, León dice que no conecta")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(TranslationServer.translate("STORY_N2_INTRO_1"), "Bienvenidos a otro capítulo de Acá Penan!!", "el texto del guion")
	check_eq(TranslationServer.translate("STORY_N2_DOCK_1"), "Escucho algo en el muelle. Voy a ver",
			"la pista, en el chat de Gonzalo")
	check_eq(TranslationServer.translate(where.options[0].said()), "En el muelle. Escuchó algo por allá", "el botón se amplía")
	check_eq(TranslationServer.translate("STORY_N2_OUTRO_8"), "Gracias por tu ayuda Mati, nos vamos a la base", "hasta el final")
	TranslationServer.set_locale(previous)
	return true


## Noche 3: caen al hoyo Gonzalo y Agustín; alguien camina arriba ("Sí" o "No", con la pista en el chat de León) y Matías
## le escribe a León con su mensaje único; León se pierde (lo enlesan) y los saca solo, sin decisión (Benja, 24-nov).
func test_la_historia_de_la_noche_3() -> bool:
	check_eq(_story_steps(3), [
		["leon", "leon", "gonzalo", "agustin", "leon"],
		["gonzalo", "leon", "agustin", "gonzalo", "leon", "separarse", "gonzalo", "agustin", "leon", "leon"],
		["agustin", "decisión de gonzalo", "mensaje a leon"],
		["gonzalo", "leon", "agustin"],
		["leon", "leon", "leon", "leon", "leon", "reunirse", "gonzalo", "agustin", "leon"],
		["gonzalo", "agustin", "leon"],
		["leon", "gonzalo", "agustin", "leon", "gonzalo", "leon"],
	], "los momentos de la noche 3")
	var catalog := _load_catalog()
	if catalog == null or _story_steps(3).size() != 7:
		return true
	var gonzalo := _friend(catalog, &"gonzalo")
	var agustin := _friend(catalog, &"agustin")
	var none: Array[FriendData] = []
	var above := _decision_of(3, 2, 1)
	var above_bad := [false, -10.0, 10.0, [gonzalo, agustin], 0, none]
	check_eq(above.options.map(_effect), [above_bad, [true, 0.0, 0.0, none, 0, none]], "sí y no")
	check_eq(_effect(above.no_answer), above_bad, "sin respuesta, como la mala")
	var message := _decision_of(3, 2, 2)
	check(message.single and message.options.size() == 1 and message.message_key.is_empty(),
			"el mensaje único de Matías: una opción y sin pregunta")
	check_eq(message.seconds, 5.0, "5 s para enviarlo")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(TranslationServer.translate("STORY_N3_INTRO_1"), "Holaaa y bienvenidos a un nuevo capítulo de Acá Penan!!",
			"el texto del guion")
	check_eq(TranslationServer.translate(above.options[1].said()), "No es él, no hagan ruido", "el botón se amplía")
	TranslationServer.set_locale(previous)
	return true


## Noche 4: León miente y es canon. Le pregunta a Matías con una única respuesta "No bajen" sin efecto (Benja, 25-nov),
## una interferencia breve congela el chat y la llamada vuelve, de golpe, con "El Mati dice que bajemos". En el sótano,
## el kalkutún y la hoja que dice cómo traer de vuelta a León.
func test_la_historia_de_la_noche_4() -> bool:
	check_eq(_story_steps(4), [
		["leon", "leon", "gonzalo", "agustin", "leon"],
		["gonzalo", "agustin", "leon", "separarse", "leon", "gonzalo", "agustin"],
		["leon", "gonzalo", "agustin", "agustin", "agustin"],
		["leon", "gonzalo", "agustin"],
		["reunirse", "gonzalo", "agustin", "leon", "decisión de leon", "interferencia", "leon", "gonzalo", "agustin",
				"leon"],
		["gonzalo", "agustin", "gonzalo", "agustin", "leon", "gonzalo", "gonzalo", "agustin"],
		["leon", "gonzalo", "gonzalo", "agustin", "leon", "gonzalo"],
	], "los momentos de la noche 4")
	if _story_steps(4).size() != 7:
		return true
	var none: Array[FriendData] = []
	var lie := _decision_of(4, 4, 4)
	check_eq(lie.options.map(_effect), [[true, 0.0, 0.0, none, 0, none]], "una opción buena, sin efecto")
	check_eq(lie.options[0].label_key, "STORY_N4_LIE_NO", "dice No bajen")
	check(lie.options[0].reply_keys.is_empty(), "León no contesta")
	check_eq(_effect(lie.no_answer), [false, 0.0, 0.0, none, 0, none], "sin respuesta, tampoco pasa nada")
	var steps := _story_n(4).beats[4].steps
	check_eq(steps[5].seconds, 3.0, "la interferencia dura 3 s")
	check_eq(steps.slice(6).map(func(step: StoryStepData) -> bool: return step.instant), [true, true, true, true],
			"las 4 líneas de la llamada aparecen de golpe")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(TranslationServer.translate("STORY_N4_LIE_NO"), "No bajen", "lo que responde Matías")
	check_eq(TranslationServer.translate("STORY_N4_LIE_1"), "El Mati dice que bajemos", "la mentira de León")
	check(TranslationServer.translate("STORY_N4_BASEMENT_SHEET").contains("Una llama a la mano trae breve claridad"),
			"la hoja del sótano, pista de la noche 5")
	TranslationServer.set_locale(previous)
	return true


## Noche 5: en la cueva. Ven al Imbunche, un canto de los brujos los duerme y despiertan separados; Matías pasa el
## mensaje de Gonzalo con su mensaje único, y también le contesta a Gonzalo que no dijo que bajaran. En la sala grande,
## el fuego trae de vuelta a León (la hoja de la noche 4), y la noche termina separados, con el último mensaje de León en
## su chat, que se abre.
func test_la_historia_de_la_noche_5() -> bool:
	check_eq(_story_steps(5), [
		["leon", "leon", "gonzalo", "agustin", "leon", "agustin", "gonzalo", "gonzalo", "agustin", "leon", "gonzalo",
				"agustin", "gonzalo", "agustin", "leon", "gonzalo", "gonzalo", "agustin"],
		["gonzalo", "agustin", "leon", "gonzalo", "agustin", "interferencia", "separarse", "gonzalo", "gonzalo",
				"agustin", "leon", "gonzalo", "mensaje a agustin", "mensaje a leon", "gonzalo", "agustin", "leon"],
		["agustin", "gonzalo", "mensaje a gonzalo"],
		["leon", "gonzalo", "agustin"],
		["reunirse", "gonzalo", "gonzalo", "leon", "agustin", "decisión de gonzalo", "leon", "leon"],
		["gonzalo", "agustin", "leon"],
		["gonzalo", "leon", "gonzalo", "agustin", "gonzalo", "separarse", "leon"],
	], "los momentos de la noche 5")
	var catalog := _load_catalog()
	if catalog == null or _story_steps(5).size() != 7:
		return true
	var gonzalo := _friend(catalog, &"gonzalo")
	var agustin := _friend(catalog, &"agustin")
	var none: Array[FriendData] = []
	var truth := _decision_of(5, 2, 2)
	check(truth.single, "la respuesta a Gonzalo es el mensaje único de Matías")
	var stay := _decision_of(5, 4, 5)
	var forced := [false, -10.0, 0.0, none, 0, none]
	check_eq(stay.options.map(_effect), [forced, [true, 0.0, 0.0, none, 0, none], forced,
			[false, -20.0, 0.0, none, 1, [gonzalo, agustin]]], "sal, fuego, crucifijo y agua")
	check_eq(_effect(stay.no_answer), forced, "sin respuesta, lo sacan a la fuerza")
	check_eq(stay.options[1].sets_flag, &"leon_burned", "el fuego deja su marca")
	var steps := _story_n(5).beats[4].steps
	check_eq([steps[6].requires_flag, steps[7].unless_flag], [&"leon_burned", &"leon_burned"],
			"León vuelve en sí distinto con el fuego")
	var last: StoryStepData = _story_n(5).beats[6].steps[6]
	check(last.opens_chat, "el último mensaje abre el chat de León")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("es")
	check_eq(TranslationServer.translate(last.text_key), "Ellos te quieren a ti, Matías", "el último mensaje")
	check_eq(TranslationServer.translate("STORY_N5_SPLIT_1"),
			"Mati, yo creo que esa wea nos toca y cagamos. Mantennos lejos de eso", "la línea de Benja, tal cual")
	TranslationServer.set_locale(previous)
	return true
