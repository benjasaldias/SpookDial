# El juego en inglés (F6): glosario, decisiones y lo que revisa Benja

Sesión F6, 30 de noviembre de 2026, en Opus 5.5. Los 802 textos de `data/text/*.csv` tienen su columna `en`, el idioma se elige la primera vez que se abre el juego y se cambia en las Opciones del menú. El guion en inglés está en el documento compartido **"Spook Dial — Scripts of the 5 nights (English)"** (https://claude.ai/artifact/1YPC9gHCT6swLF35xyB5Hw), el gemelo del guion en español.

## Decisiones de Benja (30-nov)

| Qué | Decisión |
| --- | --- |
| Las criaturas | **Tue Tué, Calchona, Trauco e Imbunche** conservan su nombre, sin artículo; **El Cuero, La Viuda y El Basilisco** se traducen: **the Hide, the Widow y the Basilisk** (en el cuaderno, "The Hide", "The Widow" y "The Basilisk"). |
| El canal | **Dead Air** (en vez de "Acá Penan"; Benja pidió un nombre que suene bien en inglés, no una traducción). |
| Dónde se cambia el idioma | **Solo en las Opciones del menú principal**: en la pausa no aparece, porque lo que ya está escrito en el chat quedaría en el idioma de antes. |
| La primera vez | Una pantalla negra con **"Language"** en ámbar y la lista de idiomas, uno bajo otro, con su bandera: **English** con la de EE. UU. y **Español** con la chilena (cada idioma en su propio nombre). |

## Glosario (propuesta de Claude, salvo lo de arriba)

| Español | Inglés | Por qué |
| --- | --- | --- |
| los brujos (de Chiloé) | the warlocks (of Chiloé) | Es como se los llama en inglés |
| kalkutún, velichiche, quilineja | igual | Palabras del folclore |
| mandaos | "mandaos": the sent ones | Se agregó la glosa dentro de la misma línea: el juego con "mandan" se pierde en inglés |
| Mati, el Gonza, el Agus, el Agu | Mati, Gonza, Agus, Agu | Los apodos se quedan, sin el "el" chileno |
| wn, weón, broder, cabros, chiquillos | dude, idiot, bro, guys | Según el tono: un insulto de amigos sigue siendo uno |
| a la cresta, cagado de susto, nos cagó, wea, qué mierda | getting the hell out, scared shitless, screwed us over, shit, what the hell | La misma fuerza |
| la peor pálida de mi vida | the worst bad trip of my life | |
| te voy a penar | I'm gonna haunt you | |
| un oxxo | a 7-Eleven | La tienda que conoce un jugador en inglés |
| Bob Esponja | SpongeBob | |
| guagua, puchos, polerón | baby, smokes, hoodie | |
| Holaaa | Hellooo | León deja de decirlo en la noche 5, igual que en español |
| Características (cuaderno) | Traits | |
| ¿Qué ves? / ¿Qué oyes? / ¿Ambiente? / ¿Rastros? (botones) | Sights? / Sounds? / Atmosphere? / Traces? | "WHAT DO YOU SEE?" no cabía junto a su costo; Matías igual pregunta "What do you see?" |
| La Mano | The Hand | |
| Normal, Difícil, Extremo | Normal, Hard, Extreme | |
| Temporizadores ×1,5 | Timers ×1.5 | Con punto decimal |
| 10 % | 10% | Sin espacio, como en inglés |
| menos de un metro | under three feet tall | |

Los pronombres de las criaturas en las reglas y las acciones: **it** para Tue Tué, Calchona, the Hide, the Basilisk e Imbunche; **she** para the Widow y **he** para Trauco (es un hombrecito).

## Lo que cambió para que cupiera o para el equilibrio

- **Textos acortados para que quepan** (revisado con capturas a 1280×720): los botones "Sights?" y "Sounds?"; el título de la tabla del cuaderno ("Rules: the first row that applies wins", que ocupaba 2 líneas); 3 acciones que se partían en 2 líneas en el chat ("Back away while facing it", "Back out while facing it" y "Talk loud, as if others were coming").
- **La noche 5, más corta que una traducción literal.** Las líneas de la historia duran lo que se tarda en leerlas (por sus palabras), y en inglés la noche 5 de Extremo pedía 100,7 % de batería (en español, 99,9 %). Se acortaron 16 líneas de la noche 5 a la cantidad de palabras del español, con el mismo sentido: ahora pide 99,9 %, igual que en español. **Si Benja alarga una línea de la noche 5 en inglés, hay que volver a correr `test_balance.gd`** (`test_en_ingles_tambien_se_gana`).
- **Ninguna línea nueva.** La única glosa agregada es "the sent ones" en la línea de los "mandaos" (noche 4).

## Lo que revisa Benja

Igual que con el español (regla 8): Claude escribió un borrador real de cada texto, y Benja lo corrige.

1. **El guion** en el documento compartido en inglés (las 5 noches). Si cambia una línea, Claude la copia a `messages.csv` (columna `en`).
2. **Los textos de la interfaz** en `data/text/ui.csv` y `phone.csv` (columna `en`): el menú, las opciones, el chat, el mixer, el final de la noche y las tarjetas del tutorial.
3. **El cuaderno** en `data/text/notebook.csv`: el lore de las 7 criaturas, sus características, acciones y reglas.
4. **Las consultas** en `data/text/messages.csv`: lugares, características y sus variantes, observaciones, señuelos, saludos, reacciones y el tutorial de León.
5. Las capturas en inglés están en `C:\dev\capturas\f6\` (`f6_en_*.png` y `plan95_1280_en_*.png`).

## Cómo funciona en el código

- **Los CSV:** cada uno tiene las columnas `keys,es,en`, y Godot genera un `.translation` por idioma (`messages.en.translation`, etc.), registrados en `project.godot` (Internacionalización). Al cambiar un CSV hay que reimportar (`~/tools/godot-wsl.sh --headless --path "$PWD" --import`, con el editor cerrado).
- **El idioma:** `GameSettings.language` ("en", "es" o vacío si no se eligió) se guarda en `user://settings.cfg`; `GameSettings.LANGUAGES` es la lista (código, nombre y bandera) y `apply_language()` lo pasa al `TranslationServer`. Sin elegir, el juego está en español.
- **La primera vez:** la escena principal es `scenes/menu/language_select.tscn` (`scripts/ui/language_select.gd`); si el idioma ya está elegido, abre el menú al tiro.
- **Cambiar el idioma:** la fila "Language" de `OptionsPanel` (`open(settings, true)` en el menú principal). El menú y las opciones vuelven a escribir sus textos con `NOTIFICATION_TRANSLATION_CHANGED`.
- **Las banderas:** `art/ui/flag_us.png` y `flag_cl.png` (41×28, pixel art de Claude, `/usr/bin/python3 tools/make_ui_art.py flags`). Benja las puede redibujar.
- **Los videos del tutorial:** muestran textos del escritorio ("Videos: 0 of 3"), así que hay una copia en inglés en `video/tutorial/en/` (`VIDEO_LANG=en tools/make_tutorial_videos.sh`); cada tarjeta la tiene en `TutorialCardData.localized_videos`.
- **Las pruebas:** `test_translations.gd` revisa que cada texto tenga inglés y lleve lo mismo que el español ({valores}, frases entre `*`, lo azul entre `~`, BBCode, líneas y viñetas) y que el validador pase en los 2 idiomas; `test_balance.gd` corre las noches también en inglés; la prueba al azar acepta `lang=en` (`tools/play_random.sh 400 12 1 lang=en`); `test/capture_f6.gd` captura las pantallas en un idioma.
