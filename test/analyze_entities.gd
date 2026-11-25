extends SceneTree
## Mide las 7 criaturas como puzzles (sesión F2, docs/36). No es una prueba: imprime un informe para leer.
##
##   ~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/analyze_entities.gd | tr -d '\r' > criaturas.md
##
## Con `-- out=<ruta>` lo guarda Godot mismo; la ruta es de Windows o de Godot (user://criaturas.md), no de Linux.
##
## Cuenta exacto, sin azar: enumera cada criatura, cada par de características, la pista, el lugar y cada situación,
## con las probabilidades del generador (RequestGenerator.build) y lo que cuenta cada pregunta (MessageBuilder.answer).
## Supone valores uniformes y la criatura uniforme entre las conocidas (sin contar las que la historia fuerza).
##
## Secciones:
##   1. Decidir, con la criatura ya conocida: cuánto sale cada fila, cuánto se acierta a ciegas, si la calavera se
##      adivina sin leer, qué filas se tapan, si el audio decide y cuántas preguntas hacen falta (la mejor estrategia).
##   2. Identificar, por modo y noche: cuántas veces el primer mensaje ya la delata (lugar y pista), cuántas un señuelo
##      de un lugar la delata, y las preguntas totales de 2 jugadores: el de Normal (marca las 2 características y
##      después decide) y el experto, que la reconoce con la primera respuesta (el audio o una observación son de una
##      sola criatura) y pregunta solo lo que pide la página.
##   3. Textos: lo que sale en una misma respuesta (para leer si se contradice) y las palabras que comparten una frase
##      de una criatura con otra criatura o con un señuelo (candidatos a confusión: hay que leerlos).

const RuleEvaluator := preload("res://scripts/core/rule_evaluator.gd")
const RequestGenerator := preload("res://scripts/core/request_generator.gd")

const CATEGORY_NAMES := ["Vista", "Sonido", "Ambiente", "Rastro"]
const SOUND := ClueCategory.Kind.SOUND
## Palabras que no cuentan al buscar palabras compartidas.
const STOPWORDS := ["como", "esta", "estan", "esto", "pero", "algo", "todo", "nada", "aunque", "desde", "hasta",
		"donde", "cuando", "porque", "sobre", "entre", "tiene", "hay", "unos", "unas", "una", "uno", "para", "detras",
		"despues", "otra", "otro", "mismo", "siempre", "juro", "quedaron", "veces", "parte", "partes", "solo", "sola",
		"igual", "cerca", "allá", "aca", "alla", "mucho", "muy", "dice", "veo", "oigo", "siento", "escucha", "escuche",
		"vez", "estoy", "deja", "dejo", "suenan", "suena", "sus", "son", "las", "los", "del", "que", "con", "por",
		"mas", "les", "ese", "esa", "eso", "este", "aqui", "ahi", "abajo", "arriba", "adentro"]

var _lines := PackedStringArray()


func _init() -> void:
	TranslationServer.set_locale("es")
	var out_path := ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("out="):
			out_path = arg.trim_prefix("out=")
	var catalog: ContentCatalog = load("res://data/catalog.tres")
	_out("# Medición de las criaturas (test/analyze_entities.gd)")
	_decision_section(catalog)
	_identification_section(catalog)
	_text_section(catalog)
	if not out_path.is_empty():
		var file := FileAccess.open(out_path, FileAccess.WRITE)
		if file != null:
			file.store_string("\n".join(_lines) + "\n")
	quit()


func _out(line: String) -> void:
	_lines.append(line)
	print(line)


func _t(key: String) -> String:
	return String(TranslationServer.translate(key))


func _pct(value: float) -> String:
	return "%d %%" % roundi(value * 100.0)


# --- 1. Decidir -------------------------------------------------------------------------------------------------------


func _decision_section(catalog: ContentCatalog) -> void:
	_out("\n## 1. Decidir, con la criatura ya conocida\n")
	_out("| Criatura | Filas (cuánto sale cada una) | A ciegas | Calavera a ciegas | El audio decide | Preguntas (media / peor) | Primera pregunta | Pide Sonido |")
	_out("| --- | --- | --- | --- | --- | --- | --- | --- |")
	for entity: EntityData in catalog.all_entities():
		var situations := RuleEvaluator.all_situations(entity)
		var rows := PackedStringArray()
		for index in entity.rules.size():
			var count := situations.filter(func(s: Dictionary) -> bool:
				return RuleEvaluator.applicable_rule(entity, s) == entity.rules[index]).size()
			rows.append(_pct(float(count) / situations.size()))
		var policy := _solve(entity, situations, 0, true)
		var first := _first_question(entity, situations, 0)
		_out("| %s | %s | %s | %s | %s | %.2f / %d | %s | %s |" % [_t(entity.name_key), " · ".join(rows),
				_pct(_blind_rate(entity, situations, true)), _pct(_blind_rate(entity, situations, false)),
				_pct(_audio_decides(entity, situations)), policy.x, int(policy.y),
				CATEGORY_NAMES[first] if first >= 0 else "—", _pct(_sound_needed(entity, situations))])
	_out("\n- **Filas:** de cada 100 consultas de esa criatura, cuántas caen en cada fila (vale la primera que se cumple).")
	_out("- **A ciegas:** cuánto acierta quien responde la acción correcta más común sin preguntar nada.")
	_out("- **Calavera a ciegas:** cuánto acierta la calavera quien elige siempre la más común, sin leer la fila.")
	_out("- **El audio decide:** en cuántas situaciones cambiar solo lo que se oye cambia la acción correcta.")
	_out("- **Preguntas:** las que hacen falta para saber la acción correcta con la mejor estrategia (sabiendo ya la criatura).")
	_out("- **Pide Sonido:** en cuántas consultas esa estrategia necesita preguntar \"¿Qué oyes?\".")
	_out("\n### Filas que se tapan (una de abajo también se cumple, pero manda la de arriba)\n")
	var any := false
	for entity: EntityData in catalog.all_entities():
		var situations := RuleEvaluator.all_situations(entity)
		for i in entity.rules.size():
			for j in range(i + 1, entity.rules.size() - 1):
				var both := situations.filter(func(s: Dictionary) -> bool:
					return entity.rules[i].matches(s) and entity.rules[j].matches(s))
				if both.is_empty():
					continue
				var differs := both.any(func(s: Dictionary) -> bool:
					return entity.rules[i].correct_action_id != entity.rules[j].correct_action_id)
				any = true
				_out("- %s: la fila %d tapa a la %d en %s de las situaciones%s." % [_t(entity.name_key), i + 1, j + 1,
						_pct(float(both.size()) / situations.size()),
						" (con otra acción correcta: el orden importa)" if differs else " (misma acción)"])
	if not any:
		_out("- Ninguna.")
	_out("\n### Acciones de cada página\n")
	for entity: EntityData in catalog.all_entities():
		var situations := RuleEvaluator.all_situations(entity)
		var parts := PackedStringArray()
		for action: ActionData in entity.actions:
			var correct := 0
			var risky := 0
			var lethal := 0
			for situation: Dictionary in situations:
				var rule := RuleEvaluator.applicable_rule(entity, situation)
				if rule.correct_action_id == action.id:
					correct += 1
				elif rule.risky_action_id == action.id:
					risky += 1
				elif rule.lethal_action_id == action.id:
					lethal += 1
			# La acción letal (solo el Imbunche, S21r) se marca con ⚰ y su porcentaje.
			var lethal_text := ", ⚰ %s" % _pct(float(lethal) / situations.size()) if lethal > 0 else ""
			parts.append("%s (✓ %s, ☠ %s%s)" % [_t(action.label_key), _pct(float(correct) / situations.size()),
					_pct(float(risky) / situations.size()), lethal_text])
		_out("- %s: %s" % [_t(entity.name_key), "; ".join(parts)])


## Lo que hay que saber: la acción correcta (`by_action`) o la fila exacta (para la calavera).
func _target(entity: EntityData, situation: Dictionary, by_action: bool) -> Variant:
	var rule := RuleEvaluator.applicable_rule(entity, situation)
	return rule.correct_action_id if by_action else entity.rules.find(rule)


func _settled(entity: EntityData, situations: Array, by_action: bool) -> bool:
	var first: Variant = _target(entity, situations[0], by_action)
	return situations.all(func(s: Dictionary) -> bool: return _target(entity, s, by_action) == first)


func _observations_in(entity: EntityData, category: int) -> Array:
	return entity.observations.filter(func(o: ObservationData) -> bool: return o.category == category)


## Separa `situations` por lo que cuenta la pregunta `category` (los valores de sus observaciones).
func _split(entity: EntityData, situations: Array, category: int) -> Array:
	var groups := {}
	for situation: Dictionary in situations:
		var key := PackedStringArray()
		for observation: ObservationData in _observations_in(entity, category):
			key.append(String(situation[observation.id]))
		var id := ",".join(key)
		if not groups.has(id):
			groups[id] = []
		groups[id].append(situation)
	return groups.values()


## La mejor estrategia de preguntas (la de menos preguntas en promedio, y en empate la de menor peor caso):
## Vector2(media, peor caso). `asked` es la máscara de las categorías ya preguntadas.
func _solve(entity: EntityData, situations: Array, asked: int, by_action: bool) -> Vector2:
	if _settled(entity, situations, by_action):
		return Vector2.ZERO
	var best := Vector2(INF, INF)
	for category in 4:
		if asked & (1 << category) or _observations_in(entity, category).is_empty():
			continue
		var groups := _split(entity, situations, category)
		var result := Vector2(1.0, 1.0)
		for group: Array in groups:
			var sub := _solve(entity, group, asked | (1 << category), by_action)
			result.x += sub.x * group.size() / situations.size()
			result.y = maxf(result.y, 1.0 + sub.y)
		if result.x < best.x - 0.0001 or (absf(result.x - best.x) < 0.0001 and result.y < best.y):
			best = result
	return best


## La categoría que la mejor estrategia pregunta primero, o -1 si no hace falta preguntar.
func _first_question(entity: EntityData, situations: Array, asked: int) -> int:
	if _settled(entity, situations, true):
		return -1
	var best := Vector2(INF, INF)
	var chosen := -1
	for category in 4:
		if asked & (1 << category) or _observations_in(entity, category).is_empty():
			continue
		var result := Vector2(1.0, 1.0)
		for group: Array in _split(entity, situations, category):
			var sub := _solve(entity, group, asked | (1 << category), true)
			result.x += sub.x * group.size() / situations.size()
			result.y = maxf(result.y, 1.0 + sub.y)
		if result.x < best.x - 0.0001 or (absf(result.x - best.x) < 0.0001 and result.y < best.y):
			best = result
			chosen = category
	return chosen


## En cuántas situaciones la mejor estrategia pregunta por Sonido.
func _sound_needed(entity: EntityData, situations: Array) -> float:
	var count := 0
	for situation: Dictionary in situations:
		var known := situations.duplicate()
		var asked := 0
		while not _settled(entity, known, true):
			var category := _first_question(entity, known, asked)
			if category == SOUND:
				count += 1
				break
			asked |= 1 << category
			for group: Array in _split(entity, known, category):
				if group.has(situation):
					known = group
	return float(count) / situations.size()


func _blind_rate(entity: EntityData, situations: Array, correct: bool) -> float:
	var counts := {}
	for situation: Dictionary in situations:
		var rule := RuleEvaluator.applicable_rule(entity, situation)
		var action_id := rule.correct_action_id if correct else rule.risky_action_id
		counts[action_id] = counts.get(action_id, 0) + 1
	return float(counts.values().max()) / situations.size()


func _audio_decides(entity: EntityData, situations: Array) -> float:
	var audio: ObservationData
	for observation: ObservationData in entity.observations:
		if not observation.audio_values.is_empty():
			audio = observation
	if audio == null:
		return 0.0
	var count := 0
	for situation: Dictionary in situations:
		var correct := RuleEvaluator.applicable_rule(entity, situation).correct_action_id
		for value: StringName in audio.value_ids():
			var other := situation.duplicate()
			other[audio.id] = value
			if RuleEvaluator.applicable_rule(entity, other).correct_action_id != correct:
				count += 1
				break
	return float(count) / situations.size()


# --- 2. Identificar ---------------------------------------------------------------------------------------------------


func _identification_section(catalog: ContentCatalog) -> void:
	_out("\n## 2. Identificar, por modo y noche\n")
	_out("Columnas: **1.er mensaje** = el lugar o la pista ya dejan una sola criatura posible; **señuelo** = algún señuelo "
			+ "de la consulta es de un lugar que deja una sola criatura posible (sale al preguntar su categoría); "
			+ "**Normal** = preguntas de quien pregunta lo que falta para marcar las 2 características y después decide "
			+ "(media / peor); **experto** = reconoce a la criatura con la primera respuesta (el audio o una "
			+ "observación) y pregunta solo lo que pide la página (media / peor); "
			+ "**tiempo** = segundos para responder con Trust 100 y con Trust 0.\n")
	for difficulty: DifficultyData in catalog.difficulties:
		_out("### %s\n" % _t(difficulty.name_key) if not difficulty.name_key.is_empty() else "### %s\n" % difficulty.id)
		_out("| Noche | Criatura | Pares posibles | Pares de combinación | 1.er mensaje | Señuelo | Normal | Experto | Tiempo |")
		_out("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
		for night: NightData in difficulty.nights:
			var known := catalog.known_entities(night.number, difficulty)
			for entity: EntityData in known:
				var row := _identification_row(catalog, night, entity, known)
				_out("| %d | %s | %d | %d | %s | %s | %.2f / %d | %.2f / %d | %d / %d s |" % [night.number,
						_t(entity.name_key), row.pairs, row.combo, _pct(row.first), _pct(row.decoy), row.normal.x,
						int(row.normal.y), row.expert.x, int(row.expert.y), roundi(night.base_decision_time),
						roundi(night.base_decision_time * 0.6)])
		_out("")
	_out("**Pares de combinación:** pares en que ninguna de las 2 características es única entre las conocidas: "
			+ "solo la combinación la delata.\n")


func _identification_row(catalog: ContentCatalog, night: NightData, entity: EntityData, known: Array[EntityData]) -> Dictionary:
	var pairs := RequestGenerator.distinguishing_pairs(entity, known)
	var situations := RuleEvaluator.all_situations(entity)
	var combo := 0
	var first := 0.0
	var normal := Vector2.ZERO
	var hint := night.first_hint_chance
	for pair: Array in pairs:
		if not _unique(pair[0], entity, known) and not _unique(pair[1], entity, known):
			combo += 1
		# La pista: ninguna, la primera o la segunda característica.
		for option in [[-1, 1.0 - hint], [0, hint / 2.0], [1, hint / 2.0]]:
			var hinted: int = option[0]
			var weight: float = option[1] / pairs.size()
			if weight <= 0.0:
				continue
			first += weight * _first_message_identifies(entity, known, night, null if hinted < 0 else pair[hinted])
			var mask := 0
			for index in 2:
				if index != hinted:
					mask |= 1 << (pair[index] as TraitData).category
			var cost := _with_asked(entity, situations, mask)
			normal.x += weight * cost.x
			normal.y = maxf(normal.y, cost.y)
	return {"pairs": pairs.size(), "combo": combo, "first": first, "normal": normal,
			"expert": _expert(entity, situations), "decoy": _decoy_leak(catalog, night, entity, known)}


## El experto reconoce a la criatura con la primera respuesta (el audio o una observación son de una sola criatura) y
## sigue la mejor estrategia de la página: lo mejor entre preguntar "¿Qué oyes?" primero y lo que pide la página.
func _expert(entity: EntityData, situations: Array) -> Vector2:
	var by_sound := _with_asked(entity, situations, 1 << SOUND)
	var by_page := _solve(entity, situations, 0, true)
	return by_page if by_page.x < by_sound.x else by_sound


## Preguntas totales si se preguntan primero las categorías de `mask` y después lo que falte para decidir.
func _with_asked(entity: EntityData, situations: Array, mask: int) -> Vector2:
	var groups: Array = [situations]
	for category in 4:
		if mask & (1 << category):
			var next: Array = []
			for group: Array in groups:
				next.append_array(_split(entity, group, category))
			groups = next
	var asked := 0
	for category in 4:
		if mask & (1 << category):
			asked += 1
	var result := Vector2(asked, asked)
	for group: Array in groups:
		var sub := _solve(entity, group, mask, true)
		result.x += sub.x * group.size() / situations.size()
		result.y = maxf(result.y, asked + sub.y)
	return result


func _unique(trait_data: TraitData, entity: EntityData, known: Array[EntityData]) -> bool:
	return not known.any(func(other: EntityData) -> bool:
		return other != entity and other.traits.any(func(t: TraitData) -> bool: return t.id == trait_data.id))


## Probabilidad de que el mensaje inicial deje una sola criatura posible: el lugar (si lo dice) y la pista.
func _first_message_identifies(entity: EntityData, known: Array[EntityData], night: NightData, hint: TraitData) -> float:
	var total := 0.0
	var places := entity.places_for(night)
	for place_key: String in places:
		for says in [true, false]:
			var weight := (night.place_chance if says else 1.0 - night.place_chance) / places.size()
			var candidates := known.filter(func(other: EntityData) -> bool:
				if says and not other.places_for(night).has(place_key):
					return false
				return hint == null or other.traits.any(func(t: TraitData) -> bool: return t.id == hint.id))
			if candidates.size() == 1:
				total += weight
	return total


## Probabilidad de que entre los señuelos de la consulta haya uno de un lugar que solo tiene una criatura conocida.
func _decoy_leak(catalog: ContentCatalog, night: NightData, entity: EntityData, known: Array[EntityData]) -> float:
	var total := 0.0
	var places := entity.places_for(night)
	for place_key: String in places:
		var pool := catalog.decoys_for_place(place_key)
		var leaky := pool.filter(func(decoy: DecoyData) -> bool:
			if decoy.place_keys.is_empty():
				return false
			var owners := known.filter(func(other: EntityData) -> bool:
				return decoy.place_keys.any(func(p: String) -> bool: return other.places_for(night).has(p)))
			return owners.size() == 1).size()
		var taken := mini(night.decoys_per_request, pool.size())
		# 1 - C(n - k, d) / C(n, d): al menos un señuelo que delata entre los `taken` elegidos.
		var none := 1.0
		for i in taken:
			none *= float(pool.size() - leaky - i) / float(pool.size() - i)
		total += (1.0 - maxf(none, 0.0)) / places.size()
	return total


# --- 3. Textos --------------------------------------------------------------------------------------------------------


func _text_section(catalog: ContentCatalog) -> void:
	_out("\n## 3. Textos\n")
	_out("### Lo que sale en una misma respuesta\n")
	_out("Cada forma de una característica junto a los valores de las observaciones de su misma categoría. Hay que leer "
			+ "si alguna combinación se contradice.\n")
	for entity: EntityData in catalog.all_entities():
		for category in 4:
			var observations := _observations_in(entity, category)
			var traits := entity.traits.filter(func(t: TraitData) -> bool: return t.category == category)
			if observations.is_empty() or traits.is_empty():
				continue
			_out("- **%s, %s:**" % [_t(entity.name_key), CATEGORY_NAMES[category]])
			for trait_data: TraitData in traits:
				for key: String in trait_data.text_keys():
					_out("  - «%s»" % _t(key))
			for observation: ObservationData in observations:
				for value: StringName in observation.value_ids():
					_out("  - + «%s»%s" % [_t(observation.values[value]),
							" (audio)" if observation.audio_values.has(value) else ""])
	_out("\n### Palabras compartidas con otra criatura o con un señuelo\n")
	_out("Candidatos a confusión, para leerlos: la frase destacada de una forma de una característica o de un señuelo "
			+ "comparte una palabra (por su raíz) con una característica u observación de otra criatura.\n")
	var items := _text_items(catalog)
	var seen := {}
	for a: Dictionary in items:
		if not a.clickable:
			continue
		for b: Dictionary in items:
			if a.owner == b.owner or (a.owner == "señuelo" and b.owner == "señuelo") or a.trait_id == b.trait_id:
				continue
			var shared := PackedStringArray()
			for stem: String in a.stems:
				if b.stems.has(stem):
					shared.append(stem)
			if shared.is_empty():
				continue
			var id := "%s|%s" % [a.text, b.text]
			if seen.has(id):
				continue
			seen[id] = true
			_out("- [%s] «%s» ↔ [%s] «%s» (%s)" % [a.owner, a.text, b.owner, b.text, ", ".join(shared)])


## Las frases de todas las criaturas y señuelos, con las raíces de sus palabras.
func _text_items(catalog: ContentCatalog) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	var added := {}
	for entity: EntityData in catalog.all_entities():
		var owner := _t(entity.name_key)
		for trait_data: TraitData in entity.traits:
			for key: String in trait_data.text_keys():
				items.append(_item(owner, _t(key), true, trait_data.id, CATEGORY_NAMES[trait_data.category]))
		for observation: ObservationData in entity.observations:
			for value: StringName in observation.value_ids():
				items.append(_item(owner, _t(observation.values[value]), false, &"", CATEGORY_NAMES[observation.category]))
	for decoy: DecoyData in catalog.decoys:
		if not added.has(decoy.id):
			added[decoy.id] = true
			items.append(_item("señuelo", _t(decoy.text_key), true, decoy.id, CATEGORY_NAMES[decoy.category]))
	return items


func _item(owner: String, text: String, clickable: bool, trait_id: StringName, category: String) -> Dictionary:
	# De una frase clickeable solo cuenta lo destacado; de una observación, todo.
	var source := text
	if clickable:
		var start := text.find("*")
		var end := text.find("*", start + 1)
		if start >= 0 and end > start:
			source = text.substr(start + 1, end - start - 1)
	return {"owner": "%s, %s" % [owner, category] if owner != "señuelo" else owner, "text": text.replace("*", ""),
			"clickable": clickable, "trait_id": trait_id if not trait_id.is_empty() else StringName(text),
			"stems": _stems(source)}


func _stems(text: String) -> PackedStringArray:
	var plain := text.to_lower()
	for pair: Array in [["á", "a"], ["é", "e"], ["í", "i"], ["ó", "o"], ["ú", "u"], ["ü", "u"], ["ñ", "n"]]:
		plain = plain.replace(pair[0], pair[1])
	var stems := PackedStringArray()
	for word: String in plain.split(" ", false):
		var clean := ""
		for character: String in word:
			if character >= "a" and character <= "z":
				clean += character
		if clean.length() < 4 or STOPWORDS.has(clean):
			continue
		var stem := clean.substr(0, 5)
		if not stems.has(stem):
			stems.append(stem)
	return stems
