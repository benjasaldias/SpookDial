# Plan 9.11: la historia de las noches 3 a 5

> Sesión S21r, 17 de noviembre de 2026 (Opus 5.5). Se escribe y se ejecuta en la misma sesión. Sale de `docs/21` §6 y §7 y
> de los guiones del documento compartido "Spook Dial — Guiones de las 5 noches" (versión 1019, con los borradores de F3:
> Benja todavía no marcó nada en "Por confirmar"). Los pasos usan casillas (`- [ ]`) para llevar la cuenta.

**Objetivo:** las noches 3, 4 y 5 se juegan con su historia en los 3 modos; la noche 4 tiene su interferencia breve, la
noche 5 pasa en la cueva con sus 4 lugares, la cueva no sale antes de la noche 5 y el Imbunche tiene su acción letal.

**Cómo:** la historia sigue siendo un dato de la noche (`StoryData`) que cuenta `StoryRunner` y cumple `RequestManager`,
como la noche 1 (Plan 9.7). Lo nuevo son 3 piezas chicas y separadas: un paso de historia que interfiere (con líneas que
aparecen de golpe), los lugares de la cueva por noche (`EntityData.cave_place_keys` y `NightData.in_cave`) y un resultado
nuevo de las reglas (`RuleEvaluator.Outcome.LETHAL`), con su marca en el cuaderno.

**Con qué:** Godot 4.7.2 y GDScript con tipos; pruebas con `test/run_tests.gd`; los `.tres` de la historia los escribe un
script de Python de una sola vez (en el scratchpad, no queda en el proyecto) y después se editan en el Inspector.

---

## 1. Lo que decide este plan (sin volver a preguntar)

Lo de `docs/21` §6 y §7 ya está decidido por Benja (F3). Lo que quedaba "Por confirmar" se implementa con la propuesta de
Claude, y Benja lo cambia después en los datos:

| Punto | Cómo queda | Dónde se cambia |
| --- | --- | --- |
| Los castigos de las decisiones (noches 3 y 5) | Los del guion: Trust −10 o −20, 10 s menos y 1 de daño | `data/story/night_3.tres` y `night_5.tres`, en el Inspector |
| La interferencia de la noche 4 | 3 s, y las 4 líneas de la llamada aparecen de golpe, sin escribirse y sin voz | `StoryStepData.seconds` y `instant` |
| Los lugares de la cueva | Los 4 del guion, cada uno de 2 criaturas | `cave_place_keys` de cada criatura |
| Los señuelos de la cueva | Gotea agua (ya existía), el eco, los murciélagos y las paredes mojadas, en los 4 lugares | `data/catalog.tres` |
| "El pasto está mojado" | Ya no sale en la cueva: se le dan los 11 lugares que no son de la cueva | `data/catalog.tres` |
| El símbolo de la acción letal | Una lápida roja de 9×9 (`art/ui/mark_lethal.png`), con su leyenda bajo la tabla: "letal: mata a tu amigo" | `tools/make_ui_art.py` y `notebook.csv` |
| El último mensaje de la noche 5 | Abre el chat de León si el chat está abierto, para que se lea antes de que termine la noche | `StoryStepData.opens_chat` |
| La pantalla final de una muerte letal | Agrega "Esa acción siempre mata: es la lápida del cuaderno." | `ui.csv` (`END_LETHAL`) |
| Los nombres de las noches en el resumen | Noche 4, "Casa abandonada"; noche 5, "La cueva de los brujos" | `ui.csv` |

Los textos son los del documento compartido, tal cual; las respuestas de Matías a las decisiones salen de la columna
"Efecto". Benja los corrige en `messages.csv` (regla 8).

## 2. Archivos

| Archivo | Qué cambia |
| --- | --- |
| `scripts/data/story_step_data.gd` | `Kind.INTERFERENCE` con `seconds`; `instant` y `opens_chat` en las líneas |
| `scripts/core/story_runner.gd` | `Command.INTERFERENCE`; las líneas `instant` salen juntas; `Item.instant`, `Item.seconds` y `Item.opens_chat`; `beat_seconds` cuenta la interferencia |
| `scripts/core/chat_message.gd` | `instant` y `opens_chat` |
| `scripts/ui/chat_message_view.gd` | un mensaje `instant` se ve entero de una vez, sin voz |
| `scripts/desk/request_manager.gd` | cumple la interferencia (`story_jammed()`) y marca los mensajes `instant` y `opens_chat` |
| `scripts/ui/chat_panel.gd` y `shaders/static_noise.gdshader` | la estática sobre la conversación mientras dura la interferencia; el chat que se abre con `opens_chat` |
| `scripts/desk/desk.gd` | las 3 entradas titilan y suena la estática al empezar la interferencia |
| `scripts/data/entity_data.gd`, `night_data.gd` | `cave_place_keys`, `places_for(night)` e `in_cave` |
| `scripts/core/request_generator.gd` | el lugar sale de `places_for(night)` |
| `scripts/data/rule_data.gd`, `scripts/core/rule_evaluator.gd`, `consequence.gd` | `lethal_action_id`, `Outcome.LETHAL` y la consecuencia que mata |
| `scripts/core/message_builder.gd`, `ending_text.gd`, `notebook_page.gd` | la reacción, la pantalla final y la marca de la acción letal |
| `scripts/core/content_validator.gd` | la acción letal, los lugares de la cueva y los señuelos por noche |
| `tools/make_ui_art.py` → `art/ui/mark_lethal.png` | la lápida |
| `data/entities/*.tres`, `data/catalog.tres`, `data/nights/*/night_{3,4,5}.tres` | lugares, reglas del Imbunche, señuelos, `in_cave` y la historia |
| `data/story/night_3.tres`, `night_4.tres`, `night_5.tres` | los guiones |
| `data/text/messages.csv`, `notebook.csv`, `ui.csv` | `STORY_N3_*`, `STORY_N4_*`, `STORY_N5_*`, los lugares y señuelos de la cueva, y los textos nuevos |
| `test/analyze_entities.gd` | cuenta la acción letal y usa los lugares de cada noche |
| Pruebas | `test_story_runner`, `test_request_manager`, `test_chat_message_view`, `test_chat_panel`, `test_rule_evaluator`, `test_consequence`, `test_notebook_page`, `test_message_builder`, `test_ending_text`, `test_request_generator`, `test_validator_entity`, `test_validator_decoys`, `test_catalog` |

## 3. Tareas

Las pruebas se corren con `~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/run_tests.gd -- <suites>` (con
`--import` antes cuando cambian los CSV o el arte, con el editor cerrado). Benja autorizó en F3 los commits directo en
`main`; en esta sesión se le pregunta antes de cada commit (regla 11).

### Tarea 1: la acción letal del Imbunche

**Archivos:** `rule_data.gd`, `rule_evaluator.gd`, `consequence.gd`, `message_builder.gd`, `ending_text.gd`,
`notebook_page.gd`, `content_validator.gd`, `tools/make_ui_art.py`, `data/entities/imbunche.tres`, los CSV y sus pruebas.

- [x] **Pruebas primero:**
  - `test_rule_evaluator`: con `rule.lethal_action_id = &"a4"`, responder `a4` da `Outcome.LETHAL`, y `a1`/`a2` siguen
    dando correcta y calavera.
  - `test_consequence`: `Consequence.new(Outcome.LETHAL, true, balance, rng)` tiene `lethal`, un daño que mata
    (`damage >= LETHAL_DAMAGE`), `trust_change == balance.wrong_trust` y no es `risky`; sin respuesta suma
    `no_answer_trust`; en el tutorial (`harmless`) no hace nada.
  - `test_notebook_page`: `marks()` da `Mark.LETHAL` en la columna letal, y `bbcode()` trae `mark_lethal.png` y la leyenda
    `NOTEBOOK_LETHAL_LEGEND` solo si alguna fila tiene acción letal.
  - `test_message_builder`: la reacción de un resultado letal es `REACTION_LETHAL`.
  - `test_ending_text`: si murió por la acción letal, el cuerpo agrega `END_LETHAL`.
  - `test_validator_entity`: una acción letal que no existe, o que es la correcta o la calavera, es un error.
  - `test_catalog`: el Imbunche tiene `go_deeper` letal en sus 4 filas y las calaveras del borrador de `docs/21` §7.
- [x] **Código:**

```gdscript
# rule_data.gd
## id de la acción letal: mata al amigo (solo el Imbunche; decisión de Benja en F3). Vacío: ninguna.
@export var lethal_action_id: StringName

# rule_evaluator.gd
enum Outcome { CORRECT, RISKY, WRONG, LETHAL }
	# en outcome(), después de la calavera:
	if not rule.lethal_action_id.is_empty() and action.id == rule.lethal_action_id:
		return Outcome.LETHAL

# consequence.gd
## Lo que quita la acción letal: toda la vida (FriendState.hurt no baja de 0).
const LETHAL_DAMAGE := 99
var lethal := false
		RuleEvaluator.Outcome.LETHAL:
			lethal = true
			trust_change = balance.wrong_trust
			damage = LETHAL_DAMAGE
```

  - `MessageBuilder`: `REACTION_KEYS[LETHAL]` y `HURT_REACTION_KEYS[LETHAL]` son `"REACTION_LETHAL"`.
  - `NotebookPage`: `Mark.LETHAL`, `MARK_TEXTURES[Mark.LETHAL] = "res://art/ui/mark_lethal.png"`, en `marks()` la
    letal antes de las incorrectas, y bajo la leyenda de la calavera, si hay acción letal, la de la lápida.
  - `EndingText._request_lines()`: si `request.outcome == Outcome.LETHAL`, agrega `END_LETHAL`.
  - `ContentValidator._check_rule()`: la letal, si está, existe y no es la correcta ni la calavera.
  - `tools/make_ui_art.py`: `"mark_lethal"` en `MARKS`, una lápida roja (`#a32222`) de 9×9 con una cruz.
  - `imbunche.tres`: las 4 reglas con `lethal_action_id = &"go_deeper"` y las calaveras de `docs/21` §7 (fila 1, dejarle
    pan; filas 2, salir retrocediendo; filas 3 y 4, quedarse afuera).
  - Textos: `REACTION_LETHAL` (messages), `NOTEBOOK_LETHAL_LEGEND`, `ACTION_IMBUNCHE_GO_DEEPER` = "Entrar a grabar hasta
    el fondo" y `OBS_IMBUNCHE_TORCHES_Q` = "¿Hay luces adentro?" (notebook), `END_LETHAL` (ui).
- [x] Correr `/usr/bin/python3 tools/make_ui_art.py`, `--import` y las suites de la tarea; después `test/analyze_entities.gd`
  para medir a ciegas (debe seguir en 50 %).

### Tarea 2: los lugares por noche y la cueva

**Archivos:** `entity_data.gd`, `night_data.gd`, `request_generator.gd`, `content_validator.gd`, `analyze_entities.gd`,
las 7 criaturas, `catalog.tres`, las noches 5 de los 3 modos y `messages.csv`.

- [x] **Pruebas primero:**
  - `test_request_generator`: en una noche con `in_cave`, el lugar sale de `cave_place_keys`; sin `in_cave`, de
    `place_keys`; una criatura sin lugares de cueva usa los suyos.
  - `test_validator_entity` / `test_validator_decoys`: una noche `in_cave` con una criatura conocida sin lugares de cueva
    es un error; un lugar de cueva que no es de exactamente 2 criaturas es un error; los señuelos se cuentan con los
    lugares de cada noche.
  - `test_catalog`: antes de la noche 5 ninguna criatura dice la cueva (`PLACE_CAVE*`, `PLACE_CLIFF`); en la noche 5 de
    los 3 modos solo salen los 4 lugares de la cueva; cada lugar común y cada lugar de la cueva es de 2 criaturas; los 4
    señuelos de la cueva salen en los 4 lugares; `test_ningun_senuelo_delata_a_la_criatura` usa `places_for(night)`.
- [x] **Código:**

```gdscript
# entity_data.gd
## Claves de sus lugares en la cueva de los brujos (messages.csv): los usa la noche que pasa en la cueva (decisión de
## Benja en F3). Cada lugar de la cueva es de 2 criaturas, como los demás.
@export var cave_place_keys: Array[String] = []

## Los lugares donde aparece en `night`: los de la cueva si la noche pasa ahí y tiene, y si no, los de siempre.
func places_for(night: NightData) -> Array[String]:
	if night != null and night.in_cave and not cave_place_keys.is_empty():
		return cave_place_keys
	return place_keys

# night_data.gd
## La noche pasa en la cueva de los brujos (noche 5; decisión de Benja en F3): las consultas dicen sus lugares.
@export var in_cave := false

# request_generator.gd, build():
	var places := entity.places_for(night)
	request.place_key = places[rng.randi_range(0, places.size() - 1)]
```

  - Validador: `_text_keys` suma `cave_place_keys`; `_check_decoys` acepta los lugares de la cueva y cuenta los señuelos
    con `places_for(night)`; `validate_catalog` revisa que en una noche `in_cave` cada criatura conocida tenga lugares de
    cueva y que cada lugar de la cueva sea de exactamente 2 criaturas.
  - Datos: `place_keys` sin `PLACE_CAVE` ni `PLACE_CLIFF` (Trauco: bosque, claro y leñera; Cuero: orilla, muelle y
    puente; Imbunche: casa y muelle) y `cave_place_keys` por la tabla de `docs/21` §7; `in_cave = true` en las 3 noches 5;
    `PLACE_CAVE_TUNNEL`, `PLACE_CAVE_LAGOON` y `PLACE_CAVE_HALL` en `messages.csv` (se borra `PLACE_CLIFF`); el señuelo
    `dripping_water` pierde el acantilado y gana los 4 lugares; 3 señuelos nuevos (`echo`, `bats` y `wet_walls`) con
    `DECOY_ECHO`, `DECOY_BATS` y `DECOY_WET_WALLS`; `wet_grass` con los 11 lugares que no son de la cueva;
    `NIGHT_4_PLACE` y `NIGHT_5_PLACE`.
  - `analyze_entities.gd`: `places_for(night)` en `_first_message_identifies` y `_decoy_leak`.
- [x] `--import`, las suites de la tarea y `analyze_entities.gd`.

### Tarea 3: la interferencia breve y las líneas que aparecen de golpe

**Archivos:** `story_step_data.gd`, `story_runner.gd`, `chat_message.gd`, `chat_message_view.gd`, `request_manager.gd`,
`chat_panel.gd`, `desk.gd`, `shaders/static_noise.gdshader`, `content_validator.gd`.

- [x] **Pruebas primero:**
  - `test_story_runner`: un paso `INTERFERENCE` de 3 s devuelve `Command.INTERFERENCE` con `seconds == 3.0` y lo que sigue
    espera 3 s; 3 líneas `instant` seguidas salen en el mismo paso, con `instant`, y lo que sigue espera lo que se tarda en
    leerlas; `beat_seconds` cuenta la interferencia y la lectura de las líneas de golpe; una línea con `opens_chat` lleva
    `opens_chat`.
  - `test_request_manager`: con una interferencia en la historia, `story_jammed()` es true durante 3 s y después false;
    la señal y Trust no cambian; una línea `instant` llega a la llamada con `message.instant`.
  - `test_chat_message_view`: un mensaje `instant` está terminado al entrar al árbol y no emite letras.
  - `test_chat_panel`: mientras `story_jammed()`, la estática tapa la conversación; un mensaje con `opens_chat` deja
    elegido el chat de su amigo cuando la llamada se cierra.
- [x] **Código:**

```gdscript
# story_step_data.gd
enum Kind { LINE, SEPARATE, JOIN, DECISION, INTERFERENCE }
## LINE: aparece de golpe, sin escribirse ni sonar (las líneas que se dijeron durante una interferencia).
@export var instant := false
## LINE: abre el chat de quien habla (el último mensaje de la noche 5).
@export var opens_chat := false
## INTERFERENCE: cuánto dura: las entradas y el chat con estática, sin nada nuevo de la historia.
@export var seconds := 3.0

# story_runner.gd
enum Command { LINE, CALL_LINE, DECISION, INTERFERENCE }
# Item: var instant := false, var opens_chat := false, var seconds := 0.0
## Lo que se tarda en leer una línea que aparece de golpe: sus palabras y la pausa.
static func read_seconds(text: String) -> float:
	return maxf(text.split(" ", false).size() / READING_WORDS_PER_SECOND + LINE_PAUSE, MIN_LINE_SECONDS)
# advance(): INTERFERENCE → Item con seconds y _wait = seconds; LINE instant → junta las líneas instant seguidas que
# aplican, las devuelve todas y _wait = la suma de read_seconds.
```

  - `RequestManager`: `_jam_left`, `story_jammed()`; en `_do_story`, `INTERFERENCE` pone `_jam_left = item.seconds`, y
    las líneas copian `instant` y `opens_chat` al mensaje. `advance()` descuenta `_jam_left`.
  - `ChatMessageView._ready()`: con `message.instant`, `visible_ratio = 1.0` y terminado, sin escribir.
  - `ChatPanel`: un `ColorRect` con `shaders/static_noise.gdshader` sobre la conversación, visible mientras
    `story_jammed()` (quieta con "Reducir destellos"); `_focus_friend` para `opens_chat`.
  - `Desk`: con `story_jammed()`, las 3 entradas titilan como en el aviso de una interferencia y suena la estática una vez.
  - Validador: una interferencia dura más de 0 s.

### Tarea 4: los guiones de las noches 3 a 5

**Archivos:** `data/story/night_3.tres`, `night_4.tres` y `night_5.tres` (nuevos), `data/nights/{normal,hard,extreme}/
night_{3,4,5}.tres` y `messages.csv`.

- [x] **Pruebas primero** (`test_catalog`, como las de la noche 1): las noches 3 a 5 tienen su historia, la misma en los 3
  modos, y la noche 2 sigue sin historia; empiezan juntos; los pasos de cada momento (quién habla, separarse, reunirse,
  decisiones e interferencia) son los de la tabla de abajo; los efectos de cada decisión son los del guion; la noche 4
  tiene 3 opciones con la misma respuesta y sin efecto, y después la interferencia de 3 s y 4 líneas de golpe; la noche
  5 termina separados, con la línea de León que abre su chat.
- [x] **Datos:** un script de Python (scratchpad) escribe los 3 `.tres` con el formato de `night_1.tres`. Las claves van en
  el orden del guion:

| Noche | Momento | Pasos (L = León, G = Gonzalo, A = Agustín) |
| --- | --- | --- |
| 3 | `NIGHT_START` | `INTRO_1` L, `_2` L, `_3` G, `_4` A, `_5` L |
| 3 | `BEFORE_FIRST_WAVE` | `SCARE_1` G, `_2` L, `_3` A, `_4` G, `_5` L, separarse, `HOLE_GONZALO`, `HOLE_AGUSTIN`, `HOLE_LEON` |
| 3 | `AFTER_FIRST_WAVE` | `CALM_AGUSTIN` A, decisión de G (`ABOVE_*`), `CALM_LEON` L |
| 3 | `BEFORE_LAST_WAVE` | `BUILDUP_GONZALO`, `BUILDUP_LEON`, `BUILDUP_AGUSTIN` |
| 3 | `AFTER_LAST_WAVE` | `ROPE_FOUND` L, decisión de L (`ROPE_*`), reunirse, `OUT_1` G, `_2` A, `_3` L |
| 3 | `BEFORE_FINALE` | `FINALE_1` G, `_2` A, `_3` L |
| 3 | `AFTER_FINALE` | `OUTRO_1` L, `_2` G, `_3` A, `_4` L |
| 4 | `NIGHT_START` | `INTRO_1` L, `_2` L, `_3` G, `_4` A, `_5` L |
| 4 | `BEFORE_FIRST_WAVE` | `SPLIT_1` G, `_2` A, `_3` L, separarse, `ROOM_LEON`, `ROOM_GONZALO`, `ROOM_AGUSTIN` |
| 4 | `AFTER_FIRST_WAVE` | `CALM_LEON`, `CALM_GONZALO`, `CALM_AGUSTIN` |
| 4 | `BEFORE_LAST_WAVE` | `BUILDUP_LEON`, `BUILDUP_GONZALO`, `BUILDUP_AGUSTIN` |
| 4 | `AFTER_LAST_WAVE` | reunirse, `DOOR_1` G, `_2` A, `_3` L, decisión de L (`LIE_*`), interferencia 3 s, `LIE_1` L, `_2` G, `_3` A, `_4` L (de golpe) |
| 4 | `BEFORE_FINALE` | `BASEMENT_1` G, `_2` G, `_3` A |
| 4 | `AFTER_FINALE` | `OUTRO_1` L, `_2` G, `_3` A, `_4` L, `_5` G |
| 5 | `NIGHT_START` | `INTRO_1` L, `_2` L, `_3` G, `_4` A, `_5` L |
| 5 | `BEFORE_FIRST_WAVE` | `SPLIT_1` A, `_2` G, `_3` L, separarse, `TUNNEL_GONZALO`, `TUNNEL_AGUSTIN`, `TUNNEL_LEON` |
| 5 | `AFTER_FIRST_WAVE` | `CALM_AGUSTIN` A, decisión de G (`TRUTH_*`) |
| 5 | `BEFORE_LAST_WAVE` | `BUILDUP_LEON`, `BUILDUP_GONZALO`, `BUILDUP_AGUSTIN` |
| 5 | `AFTER_LAST_WAVE` | reunirse, `HALL_1` G, `_2` G, `_3` L, `_4` A, decisión de G (`STAY_*`), `STAY_LEON` L |
| 5 | `BEFORE_FINALE` | `FINALE_1` G, `_2` A, `_3` L |
| 5 | `AFTER_FINALE` | `OUTRO_1` G, `_2` L, `_3` A, `_4` G, separarse, `LAST` L (abre su chat) |

  Las decisiones (las claves llevan el prefijo `STORY_N3_`, `STORY_N4_` o `STORY_N5_`; "buena" es `good`):

| Decisión | Opciones de Matías | Efecto |
| --- | --- | --- |
| N3, Gonzalo: `ABOVE_ASK` | `ABOVE_QUIET` (buena) · `ABOVE_LEON` · `ABOVE_SHOUT`; sin respuesta `ABOVE_NO_ANSWER` | Las malas y sin respuesta: Trust −10 y 10 s menos para Gonzalo y Agustín |
| N3, León: `ROPE_ASK` | `ROPE_TREE` (buena: León −10 s) · `ROPE_GONZALO` (buena: Agustín −10 s y Trust −10) · `ROPE_PULL` · `ROPE_JUMP`; sin respuesta `ROPE_NO_ANSWER` | Las malas y sin respuesta: Trust −10 y 1 de daño al que tenga más vida entre Gonzalo y Agustín |
| N4, León: `LIE_ASK` | `LIE_NO` 3 veces (las 3 buenas); sin respuesta, nada | Ninguno |
| N5, Gonzalo: `TRUTH_ASK` | `TRUTH_NO` (buena) · `TRUTH_YES` · `TRUTH_FORGOT`; sin respuesta `TRUTH_NO_ANSWER` | Las malas y sin respuesta: Trust −10 |
| N5, Gonzalo: `STAY_ASK` | `STAY_PULL` (buena) · `STAY_LEAVE` · `STAY_FILM`; sin respuesta `STAY_NO_ANSWER` | Las malas y sin respuesta: Trust −20 |

  Cada opción responde con su `<OPCIÓN>_REPLY` (la N4 no responde). Las 9 noches 3 a 5 apuntan a su historia.
- [x] `--import` y `test_catalog`, `test_validator_*` y `test_translations`.

### Tarea 5: equilibrio y prueba al azar

- [x] `test_balance` completo. Las calmas de las noches 3 a 5 se alargan con la historia (el director lo hace solo). Si una
  prueba falla, se mira con `test/dump_night_lengths.gd` qué noche y por qué, y se corrige el dato (no la prueba), salvo
  que la prueba describa algo que la historia cambia a propósito (por ejemplo, una noche más larga).
- [x] `tools/play_random.sh 400 12 1`, y además `night=3`, `night=4` y `night=5` con 100 noches cada una.
- [x] Una noche de cada una jugada de verdad (`--fixed-fps` con el jugador ideal de `play_random.gd`), y capturas del
  cuaderno del Imbunche y de la interferencia para revisarlas a ojo.

### Tarea 6: documentos

- [x] La sección "Resultado" de este plan; `docs/21` §6 y §7 (implementado), `docs/36` "Tu lista" (los textos nuevos),
  `docs/04` (cómo probarlo), `docs/05` (10ter), el diseño v2, `CLAUDE.md` (el entorno técnico), `resumen.md` y
  `docs/00_log.md`.

## 4. Revisión del plan contra `docs/21`

- Los guiones (§7, "Los guiones"): tarea 4. La noche 5 termina con separarse y la línea de León en su chat: tarea 4 (y
  `opens_chat`, tarea 3).
- La decisión sin efecto: tarea 4, con `StoryDecisionData` tal como está (3 opciones buenas sin efecto).
- La interferencia breve: tarea 3, sin cambiar la señal, Trust ni la espera de la nota (la interferencia no abre nada).
- Los lugares por noche y la cueva: tarea 2, con el validador.
- La acción letal: tarea 1. El amigo que decide solo ya elige al azar entre las 4 (sin respuesta) o entre las 3 que no son
  la correcta (sin señal), así que la puede elegir sin cambiar `FriendRequest`. El modelo de equilibrio no elige acciones
  y la prueba al azar elige correcta, calavera o incorrecta, nunca la letal; un amigo muerto por la letal tiene su
  `fatal_request`, así que la prueba al azar no lo cuenta como un error de la historia.
- Los textos del Imbunche sin la cueva: tarea 1.
- Después: `test_balance`, la prueba al azar, `analyze_entities.gd` y una noche de cada una (tarea 5).

## Resultado

*Ejecutado en S21r (17 de noviembre de 2026, Opus 5.5), en la misma sesión en que se escribió.* De **886** pruebas OK al empezar a **907** al terminar (21 nuevas). Las 6 tareas se hicieron como están escritas, con lo que cambió al ejecutarlas:

- **Tarea 1.** La prueba de la lápida en el cuaderno tenía un error: en la fila 2 del contenido de prueba, la acción letal elegida era la calavera. Se corrigió la prueba. El Imbunche se sigue acertando a ciegas el 50 % de las veces, y la calavera, el 50 %, como predijo `docs/21` §7 (`test/analyze_entities.gd`). Las capturas (`test/capture_s21r.gd`) muestran la lápida distinta de la calavera: la base y la cruz calada.
- **Tarea 2.** Tal como está escrita. Los lugares quedaron así: el Trauco, bosque, claro y leñera; el Cuero, orilla, muelle y puente; el Imbunche, casa y muelle; y en la cueva, la tabla de `docs/21` §7. "El pasto está mojado" lista los 11 lugares de afuera de la cueva.
- **Tarea 3.** Tal como está escrita. La estática cubre la conversación (las pestañas y las barritas quedan a la vista), y las 4 líneas de la llamada aparecen sin escribirse y sin voz.
- **Tarea 4.** Un script de una sola vez escribió los 3 `.tres` y los **125 textos** de `messages.csv` (`STORY_N3_*`, `STORY_N4_*` y `STORY_N5_*`, en el orden del guion).
- **Tarea 5.**
  - **10 pruebas fallaron, por 2 causas.** 9 usan el escritorio suelto, cuya noche por defecto es la 3, que ahora espera a que se abra la llamada: se les agregó `call_opened()`, como ya hacía una prueba del susto con la noche 1; una de ellas, además, da la historia por contada para ganar la noche.
  - **La otra, del equilibrio:** en Extremo 3, 4 de 20 semillas dejaban vencer la última consulta de la ola final por menos de 1 s. El modelo elige la buena opción más cara de cada decisión, y la de la cuerda ("Que suba el Gonza y saque al Agus") baja Trust 10, lo que acorta un 4 % los temporizadores. **Extremo 3 pasó de 40 a 41 s para responder** (sigue entre la noche 2, con 42, y la 4, con 40, y bajo los 55 de Difícil 3), en vez de cambiar los castigos del guion, que Benja todavía tiene que revisar. Las noches 4 y 5 no tienen este problema: sus buenas opciones no cuestan nada.
  - **La prueba al azar:** 400 noches (`tools/play_random.sh 400 12 1`) sin fallas, y 100 de cada una de las noches 3, 4 y 5 (`night=3`, `4` y `5`, con `coverage=1`), también sin fallas: salen las decisiones, la historia termina y, en la noche 4, un amigo que decidió solo eligió la acción letal 3 veces (perdió la noche con su `fatal_request`, como debe).

**Cuánto se alargan las noches** (el modelo de quien juega bien, 20 semillas por noche, `test/dump_night_lengths.gd`). La historia alarga sus calmas, como predijo F3; la holgura sube en todas:

| Noche | Termina, antes (S21o) | Termina, ahora | Holgura, ahora | Batería, ahora |
| --- | --- | --- | --- | --- |
| Normal 3 | 04:37 | 04:51 | 2,71 | 26 % |
| Normal 4 | 04:37 | 05:00 | 2,17 | 56 % |
| Normal 5 | 04:50 | 05:05 | 1,11 | 61 % |
| Difícil 3 | 05:05 | 05:19 | 1,88 | 53 % |
| Difícil 4 | 05:06 | 05:29 | 1,34 | 59 % |
| Difícil 5 | 05:30 | 05:45 | 1,11 | 90 % |
| Extremo 3 | 05:45 | 06:07 | 1,32 | 62 % |
| Extremo 4 | 06:37 | 07:12 | 1,54 | 98 % |
| Extremo 5 | 06:40 | 07:05 | 1,33 | 98 % |

La batería de Extremo 4 y 5 queda justa (98 %, antes 95 %): es lo que más conviene mirar si Benja alarga algo de esas noches.
