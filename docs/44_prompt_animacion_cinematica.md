# Prompt: la cinemática final, de los escenarios a la animación

Prompt de la sesión que arma la cinemática final completa (pedido de Benja, 9-dic). Incluye los escenarios de `docs/41`, que no se llegaron a hacer. **Modelo: Opus 5.5. Esfuerzo: xhigh.** Corre **sin Benja**, de noche, así que no hace preguntas.

**Antes de lanzarla:**

1. Cierra el editor de Godot. La sesión tiene que importar los `.aseprite`.
2. Abre Claude Code en la carpeta del proyecto, en **modo automático** (Shift+Tab hasta que diga "auto"). Así ningún permiso la deja esperando.

Se copia entero, desde la línea siguiente.

---

Lee CLAUDE.md, docs/00_log.md y resumen.md. Esta es una sesión aparte de S22: **la cinemática final de KALKU, completa y reproducible**. Abarca:

- los escenarios (lo que pedía `docs/41_prompt_escenarios_cinematicas.md`, que no se hizo);
- los placeholders de lo que falta;
- la animación;
- los textos;
- los sonidos provisionales;
- un reproductor.

## Esta sesión corre sola: no preguntes nada

Benja está durmiendo. **No uses AskUserQuestion ni dejes la sesión esperando una respuesta**, ni siquiera en lo que CLAUDE.md o `docs/41` dicen que se pregunta: la regla 3, la hoja de contacto "para mostrársela a Benja" y la regla 11 de los commits.

En su lugar:

- **Decide tú.** Ante cualquier duda, elige lo que el guion y CLAUDE.md sostienen mejor y sigue. Cada decisión que Benja no tomó va a la lista **"Supuestos para revisar"** de `docs/46_plan_cinematica_final.md`, con lo que elegiste, por qué y cómo se cambia.
- **No hagas commits ni push.** Deja todo en el árbol de trabajo. Al final, deja en `resumen.md` el mensaje de commit propuesto y la lista de archivos; Benja commitea al despertar.
- **No te quedes atascado.** Si algo falla 3 veces de la misma forma (un import, una captura, un script de Aseprite), anótalo en "Errores encontrados", usa la alternativa más simple y sigue con lo demás.
- **Ninguna orden queda colgada.** Todo Godot con ventana va con `timeout 150`, y las pruebas largas también llevan `timeout`. Nunca cierres un Godot por nombre: podría ser el editor de Benja.
- **Lo de Benja es de solo lectura:** sus `.aseprite` y PNG, los packs y el documento compartido. Tampoco toques el juego fuera de lo que pide esta sesión.

## El guion manda

El guion con acotaciones que aprobó Benja es "KALKU — Guion de la cinemática final", en https://claude.ai/artifact/XaJKSJcr7DFopaZp65Bb6h:

- Léelo con las herramientas de Claude Docs: `read` del proyecto `f7986071-0043-4d83-929c-7ba54c98aac2`, o `export` de su pestaña en markdown. No uses WebFetch.
- La copia del 9-dic está en `docs/45_guion_cinematica_final.md`. Si el conector no responde, usa la copia. Si el documento compartido difiere de la copia, manda el compartido: actualiza la copia y anota la diferencia.
- **No cambies el guion** ni escribas en el documento compartido. Si una acotación no se puede animar tal cual, simplifícala y anótalo en los supuestos.
- **La `\*` marca una acotación opcional** (decisión de Benja, 9-dic): la acción del párrafo que la lleva (Gonzalo que se detiene frente a León en la escena 1; Gonzalo que prende el encendedor y mira la llama en la escena 2). Se hace solo si sobra tiempo al final; si no, se salta o queda en una pose. El diálogo que sigue se queda siempre.

Lee también:

- `docs/21` §1 y §6;
- la cinemática final en el diseño v2;
- la decisión del 01-12-2026 en CLAUDE.md;
- `docs/40` (el glosario en inglés).

## Lo que ya está decidido (no se discute)

- **El cuadro:** pixel art en vista 3/4, en un cuadro de 180×180 que se ve a ×3 (540×540), centrado sobre negro. El diálogo va debajo, como texto. Es la excepción a la regla 10, ya anotada.
- **Nada se escala salvo ese ×3:** 1 píxel de arte = 1 unidad de Godot, con posiciones enteras y filtro Nearest. La cámara se puede desplazar dentro del escenario, siempre en píxeles enteros.
- **La escala:** la ponen los personajes de Benja, en `art/sprites/`: `leon_sprite`, `gonzalo_sprite`, `agustin_sprite` y `matias_sprite` (`.aseprite`).
  - Cuadros de 36×64, figura chibi de unos 30 px, con los pies en la fila 55.
  - Tags IU, WU, WD (wD en Gonzalo y Agustín), ID, IR e IL. León y Matías tienen además Levitate.
  - Matías tiene una capa Wings que **no** debe verse.
  - León y Matías tienen las capas Neutral y Scared.
- **Los brujos** son los cultistas encapuchados del pack Cult Basement, tal cual, a 80 px. Que sean más del doble de alto es a propósito. Úsalos casi en silueta.
- **Los packs de Nasha's Horror Tales:**
  - `/mnt/c/Users/benja/OneDrive/Desktop/nashas_horror_tales_free_forest_cabin_v1.0`
  - `/mnt/c/Users/benja/OneDrive/Desktop/nashas_horror_tales_cult_basement_v1.0`
  - Su LICENSE permite el uso comercial y la edición, pero no redistribuir los archivos sueltos ni usarlos para entrenar IA.
  - Las personas del pack miden 80 px: lo hecho por personas (puertas, camas, muebles) queda unas 2,7 veces grande al lado de los chicos. Sirve directo lo natural: rocas, tierra, agua, musgo, cristales, estalactitas, hongos y quizá el círculo de piedras.
  - La inconsistencia de colores entre los packs y los sprites de Benja **se acepta por ahora**: no la resuelvas ni la menciones como problema.
- **Lo que no existe lo hace Claude, con calidad de entrega final.** El guion lo pide así: "Los placeholders deben ser de la mejor calidad posible que Claude pueda entregar, tal que sean de calidad de entrega final".
  - Van al tamaño y en la posición definitivos. Benja los reemplaza con un archivo del mismo nombre sin tocar la escena.
  - Lo que falta: la tabla "Para la animación" del guion y todo lo que la acción pida y no esté en el material.
- **Los rayos rojos de la levitación los dibuja Benja después.** Los tuyos son provisionales, pero igual de buenos.
- **Matías no espanta al Piuchén:** toma el cuaderno y la linterna del celular, y huye.
- **La levitación:**
  - León sube a tirones de 0,5 a 0,7 s, que se acortan hacia el final.
  - En cada tirón tiembla 1 o 2 px y suena un crujido, como la Mano del juego (`scripts/desk/hand_manager.gd`; mira cómo lo hace ahí).
  - Mientras sube, su tag Levitate corre en loop.
  - Los rayos van en capas aparte que se suman: 1 rayo en el primer tirón, 2 más en el tercero, después 4, y todos a la vez en el último cuadro antes del corte a negro.
- **Solo las animaciones esenciales** (Benja, 9-dic: el plazo es acotado). Se anima cuadro a cuadro solo lo que la historia necesita que se mueva: caminar y entrar o salir (con los tags de Benja), la levitación y los rayos, la caída del Piuchén y el golpe al monitor, las chispas, la vela que se inclina y se apaga, las velas que se encienden, el fuego, la linterna que tiembla, la luz REC, la sangre de los créditos y los ojos en la viga. **Todo lo demás se resuelve con poses, cortes o cámara:** una pose fija que cambia en un corte (León que levanta la cabeza, Matías que se da vuelta, Gonzalo y Agustín de rodillas), un acercamiento o un paneo, un corte a negro. Ante la duda, pose y corte. Anota en los supuestos qué acotación resolviste así.
- **Los créditos:** la silueta de la cara de Matías, de frente, negra sobre negro y con un borde de luz tenue. Le caen gotas rojas de los ojos hasta el borde, mientras los créditos suben a un lado.

## Cómo trabajar

**Orden:** primero que la cinemática **se reproduzca de punta a punta** con las animaciones esenciales y lo demás en poses, cortes y cámara, todo en su lugar (aunque tosco). Después, la calidad; las acotaciones con `\*`, solo si sobra tiempo al final. Si se acaba el tiempo, mejor una cinemática completa con placeholders sencillos que 2 escenas perfectas y 3 vacías.

Escribe primero un plan corto en `docs/46_plan_cinematica_final.md` y, al final, su sección "Resultado". Ese archivo lleva también la lista "Supuestos para revisar" (ver "Esta sesión corre sola"). Desde ahí, ejecútalo sin parar.

### 1. Importar los personajes

`gonzalo_sprite.aseprite` y `matias_sprite.aseprite` no tienen `.import`.

1. **Antes de importar**, confirma que no hay un editor de Godot abierto: `tasklist.exe | grep -i godot`.
   - Si hay uno, no importes con él abierto.
   - En ese caso, exporta las hojas de sprites con el CLI de Aseprite (`"/mnt/c/Program Files (x86)/Steam/steamapps/common/Aseprite/Aseprite.exe" -b … --sheet … --data …`, con rutas de Windows por `wslpath -w`) a una carpeta tuya, y anótalo.
2. Importa con `~/tools/godot-wsl.sh --headless --path "$PWD" --import`. **Nunca con el Godot de Linux:** deja los `.aseprite` con `valid=false`. Si pasó, mira en CLAUDE.md cómo se arregla.
3. La capa Wings de Matías va excluida con `layer/exclude_layers_pattern` en su `.import`.
4. Las capas Neutral y Scared: decide cuál se ve en cada escena (Scared desde la escena 3, por ejemplo). Si el import las junta, resuélvelo con el patrón de exclusión o con 2 importaciones.
5. La diferencia entre WD y wD se resuelve al cargar (un mapa de nombres en el código). No cambies los archivos de Benja.

### 2. La prueba de escala y la luz

Haz una hoja de contacto con:

- los 4 personajes junto a los tiles y objetos candidatos, a ×3;
- un pedazo de cada escenario.

Decide tú, objeto por objeto, si sirve tal cual, si sirve recortado o recoloreado, o si lo haces tú. Guárdala en `C:\dev\capturas\cinematicas\` y anota lo decidido en `docs/46`.

**La luz unifica:** son escenas de noche (salvo la 1, de día con lluvia). Ilumínalas como el arte del título:

- `shaders/title_light.gdshader`, su paleta y la trama de Bayer (CLAUDE.md, "El arte del título");
- pocas fuentes de luz: la pantalla del PC, la vela, las linternas, el fuego del altar, las velas del túnel, la luna y la luz gris de las ventanas.

Puedes hacer un shader propio para las cinemáticas a partir de ese, con luces que se mueven (la linterna que tiembla y busca, la vela que se inclina).

### 3. Los 4 escenarios

Cada uno es una escena, `scenes/cinematics/<lugar>.tscn`, con:

- `TileMapLayer` para el suelo y los muros;
- los objetos como sprites en posiciones enteras, ordenados por Y;
- la luz;
- un `Marker2D` con nombre en cada punto donde un personaje entra, se para o sale: `MatiasDesk`, `LeonChair`, `AgustinBunk`, `GonzaloDoor`, `Door`, `CaveMouth`, `TunnelEnd`, `HideRock`, `LeonRitual`, `KneelSpot1`, `BrujoSpot1`…

Los escenarios:

1. **`cabin.tscn`** (escenas 1 y 3), cerca de Puerto Montt, a la escala de los chicos. Una misma cabaña con 2 iluminaciones: de día con lluvia y de noche.
   - Lleva: literas, mochilas, la silla de León en el centro, el escritorio de Matías al fondo, la puerta, las ventanas, la pared donde cae la sombra de León y la viga del techo para los ojos del Piuchén.
   - También es el escenario de la intro: déjalo pensado para reutilizarlo.
2. **`cave_entrance.tscn`** (escena 2): la costa de noche, con rocas negras mojadas, neblina, el mar que revienta abajo sin verse, un sendero y una grieta apenas más alta que una persona, con luz naranja al fondo.
3. **`cave_tunnel.tscn`** (escena 4): angosto y húmedo, con goteras y una fila de velas derretidas en el suelo hacia el fondo.
4. **`ritual_hall.tscn`** (escena 5): enorme, con el techo perdido en la oscuridad, el círculo de piedras, el altar con un fuego bajo al fondo, una roca junto a la boca del túnel y alto libre sobre el círculo para la levitación.

**Los archivos de terceros:** copia al proyecto solo los que uses, en `art/cinematics/vendor/<pack>/`, con su `LICENSE.txt`. Anota de dónde sale cada uno en `art/cinematics/creditos.md`.

### 4. Los placeholders (calidad final)

Todo lo que Benja no dibujó lo haces tú. Lista de partida (completa la tuya leyendo el guion):

- **Muebles y objetos:**
  - el escritorio de Matías en 3/4: PC apagado, encendido y roto con chispas y humo, mixer, micrófono, audífonos, cuaderno y silla, también caída;
  - las literas, la silla de León con cuerdas y las cuerdas vacías en el suelo;
  - el bidón de parafina, la mochila, la hoja y el mapa.
- **Fuego y luces:**
  - la vela con la llama que se inclina y se apaga;
  - las velas del túnel, que se encienden una a una;
  - el fuego del altar;
  - la llama del encendedor.
- **Las poses que los sprites de Benja no tienen** (un cuadro fijo cada una, salvo que la lista de animaciones esenciales diga otra cosa), hechas a partir de sus píxeles, en archivos nuevos y sin tocar los suyos:
  - León sentado y amarrado, primero con la cabeza gacha y después levantándola;
  - León tendido y abriendo los ojos;
  - Matías sentado al escritorio de espaldas, girando, en el suelo retrocediendo y con el celular de linterna;
  - Gonzalo y Agustín de rodillas, Agustín sentado leyendo y Gonzalo apoyado.
- **El Piuchén:** una serpiente con alas de cuero y la cara de León a medio deshacerse. Su caída, el golpe al monitor y los ojos que se abren en la viga.
- **La sombra de León con alas,** en la pared.
- **La cámara del vlog,** con la luz REC que parpadea.
- **Los rayos rojos,** en capas.
- **La silueta de Matías con la sangre,** para los créditos.

Cómo se hacen:

- **El formato:** si puedes, cada placeholder es un `.aseprite` de verdad, con sus cuadros, sus tags y capas con nombre, así Benja lo abre y lo redibuja como sus propios sprites.
  - Genera los píxeles con un script tuyo, `tools/make_cinematic_art.py` (Pillow y numpy, con `/usr/bin/python3`).
  - Arma el `.aseprite` con un script Lua que corre el CLI de Aseprite (`Aseprite.exe -b --script …`).
  - Si el CLI no coopera, PNG con `SpriteFrames`, y anótalo.
- **Dónde van y cómo se llaman:** en `art/cinematics/sprites/`, con nombres definitivos en `snake_case` terminados en `_sprite` (`piuchen_sprite.aseprite`, `cabin_desk_sprite.aseprite`…) y tags en inglés. Así Benja los reemplaza con un archivo del mismo nombre.
  - Esto reemplaza lo que decía `docs/41` (los `*_placeholder.png` en `placeholders/`).
  - Qué es tuyo y qué es de Benja lo dice `arte_pendiente.md`.
- **El estilo:** la paleta y el trazo de los sprites de Benja (míralos de cerca a ×4 antes de dibujar), un contorno oscuro y la vista 3/4 de los packs. Revisa cada pieza a ×3 en una captura y corrígela antes de darla por buena.

### 5. La animación

- **`scenes/cinematics/final_cinematic.tscn`** arma las 5 escenas y los créditos sobre los escenarios. Usa un `AnimationPlayer` por escena (o uno con una animación por escena), con pistas de:
  - posición, siempre en píxeles enteros;
  - animación de cada sprite;
  - luces;
  - cámara;
  - sonido;
  - una pista de métodos para el texto.
  
  Así Benja ajusta los tiempos en el panel de animación de Godot.
- **Las transiciones del guion:** FUNDIDO A NEGRO, CORTE A y CORTE A NEGRO.
- **Los ritmos:**
  - el diálogo se lee con calma: como referencia, unas 3 palabras por segundo y al menos 2 s por línea;
  - los silencios y los golpes del guion ("Nadie contesta.", "NEGRO TOTAL. Un golpe", "EL CANTO SE CORTA") pesan;
  - el total, unos 4 a 6 minutos con los créditos.
- **Matías sin PC en la escena 3:** los mensajes *(CHAT)* van en el texto de abajo, con el estilo del chat del juego: el nombre en el color del amigo (León rosa, Gonzalo azul y Agustín lila), en terminal. *(V.O.)* va con una marca que se distinga.

### 6. El reproductor

`scenes/cinematics/cinematic_player.tscn` lleva:

- **El cuadro:** un `SubViewport` de 180×180, mostrado a ×3 en un `TextureRect` (540×540, centrado arriba sobre negro).
- **El texto:** debajo, en el espacio que queda hasta 720 px de alto, con Departure Mono para los nombres y `fonts/body_font.tres` para las líneas, que se escriben letra a letra. Los amigos usan su voz de `data/friends/*.tres` (como en el chat). Para Matías decide tú y anótalo: en el juego no tiene voz.
- **Saltar:** mantener Esc o el clic 1 s, con un indicador discreto. Avisa con la señal `finished` y respeta "Reducir destellos" (las chispas y los rayos más suaves).
- **El idioma:** sigue el del juego.
- **La prueba:** debe poder lanzarse sola: `$G … --path "$PWD" res://scenes/cinematics/final_cinematic.tscn`, o con F6 en el editor.

**No la conectes al flujo del juego** (después de ganar la noche 5). Eso lo decide Benja: deja en `docs/46` los pasos para conectarla y tu recomendación.

### 7. Los textos

- **Dónde van:** todas las líneas y los créditos, en `data/text/messages.csv` con claves `CINE_FINAL_*` (columnas `keys,es,en`).
- **El español es el del guion, palabra por palabra.**
- **El inglés:** un borrador tuyo con el glosario de `docs/40` (las criaturas, Dead Air y el tono de los chicos), que Benja corrige.
- **Los créditos:** un borrador que sale de `audio/source/creditos.md`, `art/cinematics/creditos.md`, las licencias de las fuentes, los packs de Nasha y lo que diga CLAUDE.md del equipo. Marca en `docs/46` lo que Benja tiene que completar (nombres, agradecimientos).
- **Después de cambiar el CSV:** reimporta con `godot-wsl.sh`, para regenerar los `.translation`, y corre `test_translations.gd`.

### 8. Los sonidos provisionales

- **Qué falta:** la lluvia, el mar contra las rocas, el roce de alas, el golpe y las chispas del PC, la puerta que golpea con el viento, el canto de los brujos (muchas voces graves en una nota; que cambie a una más grave y que se pueda cortar en seco), los crujidos de la levitación y el zumbido de los créditos.
- **Cómo se hacen:** con `tools/make_sounds.py` (`/usr/bin/python3`, un grupo propio, `cine`), en `audio/cinematics/`.
- **Reutiliza lo que sirva:** el viento, el crujido de la Mano, las velas, la estática.
- **Ningún sonido dice palabras.**
- **Dónde se anotan:** cada uno en `sonidos_pendiente.md`, como provisional de Claude.

### 9. Pruebas y lo que Benja ve al despertar

- **Pruebas:**
  - `test/test_cinematic_player.gd`: que se reproduce entera, que termina con `finished`, que saltar funciona y que todas las claves existen en los 2 idiomas.
  - `run_tests.gd` completo, que debe pasar entero.
  - Si no tocaste las reglas ni el contenido de las noches, la prueba al azar no hace falta.
- **Capturas:** a ×3, de cada escena en sus momentos clave, en `C:\dev\capturas\cinematicas\`.
- **Una grabación de la cinemática para revisarla** (solo para Benja: en el juego corre en Godot, no como video), con el Movie Maker de Godot y el sonido (`--write-movie … --fixed-fps 30`), convertido a MP4 con ffmpeg: `C:\dev\capturas\cinematicas\cinematica_final.mp4`. Antes de darlo por bueno, mira sus cuadros (`ffmpeg … -vf "fps=1,tile=6x4"`) y revisa que nada salga mal: personajes fuera de lugar, negro donde no va, el texto cortado o la cámara en medio píxel.
- **Una hoja de contacto de los placeholders,** a ×3: cada uno con su nombre, para que Benja vea qué tiene que redibujar.

## Al cerrar

Lo de la regla 4, sin preguntar:

- **En `resumen.md`:** una entrada con las 4 categorías, los supuestos más importantes y el commit propuesto.
- **En `docs/00_log.md`:**
  - esta sesión, marcada;
  - `docs/41` marcado como absorbido por esta sesión;
  - lo que sigue (Benja revisa el video y los supuestos, decide dónde se conecta y redibuja lo que quiera).
- **En `arte_pendiente.md`:** cada placeholder, con su tamaño, sus tags, su vista y dónde aparece.
- **En `sonidos_pendiente.md`:** los sonidos nuevos.
- **En `docs/04`:** los pasos en el editor que hagan falta, como cambiar un tiempo en el `AnimationPlayer` o reemplazar un placeholder.
- **En CLAUDE.md:**
  - `docs/44`, `docs/45` y `docs/46` en la tabla de documentos;
  - un párrafo de "Entorno técnico" sobre las cinemáticas en el código.

**El último mensaje de la sesión** es un resumen para Benja, que lo lee al despertar:

- qué quedó;
- dónde está el video;
- los 5 supuestos que más conviene revisar;
- lo que no alcanzó.
