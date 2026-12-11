# Plan: la cinemática final de KALKU

Sesión aparte de S22 (9-dic, de noche, sin Benja), con el prompt de `docs/44`. Arma la cinemática final completa a partir del guion aprobado (`docs/45`, copia del documento compartido; el 9-dic se comparó con el documento y no difieren, salvo un espacio al final de "Agustín dobla el mapa."). Absorbe `docs/41`.

## Cómo queda armada

- **Los escenarios** son 4 escenas: `scenes/cinematics/cabin.tscn`, `cave_entrance.tscn`, `cave_tunnel.tscn` y `ritual_hall.tscn`. Cada una es un `Node2D` ordenado por Y, con el suelo y los muros en `TileMapLayer`, los objetos como sprites en posiciones enteras, sus luces (`CineLight`) y un `Marker2D` en cada punto donde alguien entra, se para o sale.
- **La luz** sale de `shaders/cine_light.gdshader`, a partir de la del título: cada sprite se ilumina según las luces que tiene cerca (la pantalla, la vela, las linternas, el fuego, las velas del túnel, la luz gris de las ventanas), y la luz baja a escalones con la trama de Bayer. Las luces son nodos (`CineLight`) que se mueven, tiemblan y se prenden desde el `AnimationPlayer`. Lo que brilla (las llamas, la pantalla, la luz REC, los rayos, los ojos) no se oscurece.
- **Los personajes** son los sprites de Benja, exportados por capa con el CLI de Aseprite (`tools/cinematics/export_characters.py`): el cuerpo y, aparte, la cara asustada, para elegir en cada momento cuál se ve. La capa Wings de Matías nunca se ve. `CineCharacter` junta el cuerpo, la cara y las poses nuevas en un solo nodo, y su posición siempre es entera.
- **El arte nuevo** (los placeholders) lo genera `tools/make_cinematic_art.py` y lo arma como `.aseprite` de verdad, con capas, cuadros y tags (`tools/cinematics/build_aseprite.lua`), en `art/cinematics/sprites/`. Godot lo importa con Aseprite Wizard, como los sprites de Benja: Benja lo reemplaza con un archivo del mismo nombre.
- **La animación** está en `scenes/cinematics/final_cinematic.tscn`: los 4 escenarios, los personajes y un `AnimationPlayer` con una animación por escena (`scene_1` a `scene_5` y `credits`), con pistas de posición, animación, luces, cámara, sonido y una pista de métodos para el texto. La primera versión la arma un script (`tools/cinematics/build_final_cinematic.gd`); después, la escena es la fuente de verdad y se edita en el panel de animación.
- **El reproductor** es `scenes/cinematics/cinematic_player.tscn`: el cuadro de 180×180 a ×3 arriba, el texto debajo, saltar con Esc o el clic mantenidos 1 s y la señal `finished`. La cinemática se puede lanzar sola. Desde el 10-dic, se salta con una pregunta (ver "Cómo se conecta al juego").
- **Los textos** van en `data/text/messages.csv` (`CINE_FINAL_*`), y **los sonidos**, en `audio/cinematics/`: desde la v7, casi todos salen de las grabaciones de Freesound de Benja con `tools/cinematics/cine_sounds.py`, y lo que no tiene grabación, de `tools/make_sounds.py cine` (`sonidos_pendiente.md`).

## Orden

1. Los personajes, la luz y el reproductor, con una escena de prueba.
2. Los 4 escenarios y los placeholders, primero simples.
3. Las 5 escenas y los créditos, de punta a punta, con los textos y los sonidos.
4. La calidad: el arte, la luz, los tiempos. Las acotaciones con `\*`, si sobra tiempo.
5. Pruebas, capturas, el video y los documentos.

## Supuestos para revisar

Lo que la sesión decidió sola (Benja estaba durmiendo). Cada uno dice qué se hizo, por qué y cómo se cambia. Los 5 primeros son los que más conviene mirar.

1. **Los créditos son un borrador.** Dicen "Benjamín Saldías" en diseño, arte y diálogos (v2: decisión de Benja; Claude no va en los créditos), el pack Cult Basement (v5: ya no, porque no queda arte del pack), las grabaciones con autor confirmado de `audio/source/creditos.md` (las "por confirmar" no van), las 2 tipografías, Godot y Aseprite, y "A quienes probaron el juego". **Cómo cambiarlo:** los textos son `CINE_CREDITS_*` en `data/text/messages.csv` (las claves que terminan en `_TITLE` son títulos), y su orden es `credit_keys` del nodo raíz de `final_cinematic.tscn` (en el Inspector).
2. **La cabaña de día se ve muy roja.** La luz gris de la lluvia multiplica la madera café rojiza, y la madera con la trama se ve cargada. **Por qué:** es la paleta de los troncos de Claude; la luz se dejó pareja para que la escena se lea. **Cómo cambiarlo:** la luz ambiente de cada escena es la pista `Lighting:ambient` de su animación, y la de la ventana, `Cabin/Lights/WindowLight` (`energy`, `color`). Si Benja dibuja los tiles (`art/cinematics/tiles/cabin_tiles.png`), se reemplazan con el mismo nombre.
3. **(Reemplazado en v5: los brujos son los de Benja; ver "Versión 5".)** **Los brujos "giran la cabeza" con 2 brillos en la capucha**, porque los cultistas del pack son un solo dibujo de frente. Aparecen todos a la vez después del grito. **Cómo cambiarlo:** los nodos `Hall/World/BrujoN/Eyes` (2 `ColorRect` de 1 px); su pista es `...Eyes:visible` en `scene_5`.
4. **(Reemplazado en v2: ver "Versión 2".)** **La levitación:** 17 tirones, cada 0,7 s al principio y cada 0,5 s al final, de 3 px cada uno, con un temblor de 1 a 2 px y el crujido de la Mano en cada uno. Con el 1.º sale un rayo, con el 3.º dos más y con el 5.º cuatro más (7 en total), y suben cada vez más rápido. El grito llega en el tirón 14; los 3 últimos van en silencio y León abre los ojos (su capa Scared) antes del estallido. **León pasa de tendido a Levitate en el primer tirón** (Levitate no tiene cuadros acostado). El corte a negro va 0,29 s después de empezar el estallido, en su último cuadro. **Cómo cambiarlo:** las pistas `Hall/World/Leon:lift` (cuánto flota, sin cambiar su orden por Y) y `Hall/Front/Rays:position` van juntas; los tirones se generan en `_scene_5()` de `tools/cinematics/build_final_cinematic.gd`.
5. **La voz de Matías es nueva:** un murmullo grave, como las de los amigos (`audio/cinematics/voice_matias.wav`, de `make_sounds.py`; su color y su ritmo en `data/cinematics/matias.tres`). En el juego Matías no tiene voz. **Cómo cambiarlo:** otra voz en ese `.tres`, o `voice` vacía para que no suene.
6. **Los personajes se exportan con el CLI de Aseprite**, no con Aseprite Wizard: así la cara asustada (la capa Scared) va aparte del cuerpo y se elige en cada momento, y la capa Wings de Matías no se ve nunca. El `.import` de Matías igual excluye Wings (`layer/exclude_layers_pattern="^Wings$"`), como pedía el prompt; la cinemática no lo usa. **Si Benja cambia un sprite**, correr `/usr/bin/python3 tools/cinematics/export_characters.py` e importar.
7. **León conserva su capa Wings en Levitate** (solo se le quita Scared al cuerpo). **Cómo cambiarlo:** agregar "Wings" a `BODY_IGNORE["leon"]` en `export_characters.py`.
8. **León "levanta la cabeza y lo mira"** con 2 poses (cabeza gacha y levantada) y, 1,4 s después, su cara asustada (los ojos rojos), mientras la cámara se le acerca un poco. No hay una animación de la cabeza que sube.
9. **Matías se ve de espaldas en el escritorio**, así que "la pantalla le ilumina la cara" es la luz azul sobre él.
10. **La luz es propia de las cinemáticas** (`shaders/cine_light.gdshader`): cada sprite recibe hasta 16 luces (`CineLight`) y la luz baja a 6 escalones con la trama de Bayer. El material se pone al empezar (`CineLighting`), así que **en el editor la escena se ve sin luz**; para verla con luz, F6 o las capturas. Lo que brilla solo (la pantalla, las llamas, la luz REC, los rayos, los ojos, la cara de los créditos) va en el grupo `cine_glow`. Cerca de una linterna la luz se derrama 12 px, para que se vea quien la lleva.
11. **Las escenas las armó un script, una vez** (`tools/cinematics/build_final_cinematic.gd`). Ahora la fuente de verdad son los `.tscn`: se editan en Godot. Volver a correr el script **pisa lo que se haya editado a mano**.
12. **Los créditos suben a la derecha del cuadro**, fuera de los 180×180, en el reproductor. (v2: en el cuadro, la cabeza de Matías a ×4 y la sangre que cae hasta el borde; ver "Versión 2".)
13. **Gonzalo, "apoyado en la puerta",** está de pie junto a la puerta, mirando a León (IR). **Matías "se esconde tras una roca"** de 28 px: se le ve la cabeza.
14. **Lo que llevan en la mano** (el bidón, el celular y el mapa de la escena 2) son sprites hijos del personaje, que se prenden y se apagan: no hay animación de tomarlos. (v2: la hoja y el mapa de la escena 1 son los tags holdingSheet y holdingMap de Benja, y la mochila puesta es la capa backpack de Gonzalo.)
15. **Acotaciones simplificadas** (no se animan, se resuelven con poses, cortes o cámara): "Matías le quita la hoja" (Agustín pasa a sentado sin hoja y la hoja aparece frente a Matías), "saca el mapa del bolsillo y lo desdobla" (aparece abierto), "se echa un encendedor al bolsillo" (no se ve), "se miran" (se giran: IR e IL), "Agustín dobla el mapa" (se ve doblado 0,6 s y lo guarda), "retrocediendo" (se arrastra 8 px), "agarra el cuaderno del suelo" (el cuaderno desaparece), "la levanta, la mira" (la pose con la cámara), "mira hacia atrás" (de frente), "sale de detrás de la roca sin darse cuenta" (camina 20 px). Caminan con WU y WD, también de lado (los sprites no caminan a la izquierda ni a la derecha).
16. **Las acotaciones con `\*`:** Gonzalo se detiene frente a León antes de salir (hecho). **Gonzalo prende el encendedor y mira la llama** (escena 2) **no se hizo:** a esta escala la llama sería de 2 px y no cabía en el tiempo; su línea sigue.
17. **Una sola ventana** en la cabaña (el guion dice "las ventanas"), sobre el escritorio, para dejar libre el muro donde crece la sombra de León.
18. **La escena 3 no tiene lluvia** (el guion no la nombra de noche): suena el viento de afuera y la puerta golpea con él.
19. **Sonidos que el guion no nombra:** el tecleo, el PC que se enciende, la vela que se apaga, las gotas del túnel, el fuego del altar, la silla que cae, las chispas y el estallido (`make_sounds.py cine`). **Se reusan** el flash del celular (`phone_flash`, la linterna), el portazo de los sustos (`scare_slam`, la puerta que se cierra en la escena 1), el crujido de la Mano (`hand_creak`, los tirones) y el viento de Benja (`dragon-studio-cemetery-wind`).
20. **El tiempo de cada línea:** unas 3 palabras por segundo más 0,8 s, nunca menos de 2 s; se escribe a 38 letras por segundo con la voz de quien habla. Lo que se lee en el PC (CHAT) va en un recuadro con el color del amigo y suena el aviso del chat; lo que se oye por el celular (V.O.) va en gris con "(por el celular)"; el susurro va en gris y sin voz. (v2: todo va en el mismo recuadro con la cabeza de quien habla, y lo del PC y del celular empieza con un asterisco.) La línea "(escribiendo)" de Matías en la escena 3 va como CHAT.
21. **"Reducir destellos"** deja las chispas, los rayos y el estallido al 45 % y a la mitad de su velocidad (grupo `cine_flash`).
22. **Los textos en inglés** son un borrador con el glosario de `docs/40` (`CINE_FINAL_*`, `CINE_SKIP` y `CINE_CREDITS_*` en `messages.csv`; v2: sin `CINE_TAG_PHONE` ni los créditos de programación).
23. **El Piuchén se ve 1,15 s**, a la luz de la pantalla: cae en 0,25 s, golpea a los 0,65 s y se va cuando la pantalla muere.

## Versión 2 (9-dic, con Benja)

Las 9 correcciones de Benja tras ver la primera versión, y lo que respondió a las preguntas de la sesión.

1. **Sus sprites corregidos y sus tags nuevos.** `export_characters.py` los vuelve a exportar: Matías y Agustín con **holdingSheet** (la hoja) y Agustín con **holdingMap** (el mapa), que reemplazan a los sprites de la hoja y el mapa en la escena 1; León con **unconcious** (tendido en el salón: ese cuadro girado 90°, la pose Lying; decisión de Benja) y **disappear** y **basura**, que no se usan todavía (Benja). **La mochila es de Gonzalo** desde que salen de la cabaña (Benja): la recoge del suelo junto al bidón y desde ahí se ve su capa backpack (`CineCharacter.gear`, con `gear_frames`). La mochila del suelo (placeholder de Claude) tiene ahora sus colores azules. Agustín sentado leyendo (SitRead) sale de su holdingSheet.
2. **La levitación de León, en 2 partes.** Primero, **quieto en el primer cuadro de Levitate y con la cara tranquila** (el tag `LevitateStart` que arma `export_characters.py`): 11 tirones de 3 px, cada 0,7 a 0,6 s. Matías sale de detrás de la roca en el 7.º y grita en el 11.º. **Después del grito, la animación Levitate entera de Benja con la cara asustada** (7,8 s, termina con las alas abiertas): tirones de 2 px cada 0,6 a 0,45 s, y **el estallido empieza con su último cuadro** (a los 7,4 s), con el corte a negro 0,29 s después.
3. **La tormenta roja** (lo "importantísimo"): los rayos ya no son sprites. Los dibuja `CineStorm` (`scripts/cinematics/cine_storm.gd`), un nodo hijo de León que lo sigue al levitar: cada rayo es un zigzag de píxeles con ramas que nace en su pecho, sale en cualquier dirección y dura de 0,06 a 0,16 s (blanco, rojo y se apaga; algunos parpadean). Va de pocos y cortos (1,5 por segundo, de 6 a 12 px) a muchos y largos (40 por segundo, hasta 90 px), y en el estallido salen todos a la vez hasta los bordes, con un fogonazo rojo. Su luz (`StormLight`) se enciende con los rayos que se ven. Todo sale de su `time`, que avanza la animación: cada cuadro dibuja siempre lo mismo. Las pistas de `scene_5` son `Hall/World/Leon/Storm:rate`, `reach`, `burst` y `flash`; con "Reducir destellos", al 45 %.
4. **Gonzalo y Agustín, inconscientes en el suelo y sin mostrar la cara**: su cuadro de espaldas (IU), acostado (las poses Down), delante del círculo, donde ningún brujo los tapa.
5. **Los créditos:** **la cabeza de Matías al centro, a ×4** (decisión de Benja; excepción a la regla 10), con su animación Levitate recortada a la cabeza (`matias_head`, de `export_characters.py`), que avanza despacio (16 cuadros entre los 4 y los 10 s): se aclara y le aparece la sangre. **La sangre sigue cayendo hasta el borde del cuadro:** la dibuja `CineBlood` (`scripts/cinematics/cine_blood.gd`), 2 hilos que continúan las líneas de sangre del sprite (sus columnas 18 y 28) desde el mentón, con una gota más gruesa en la punta y gotas que siguen bajando. Se reemplazaron la silueta y la sangre de Claude (`matias_face` y `face_blood`, borradas).
6. **Los créditos dicen "Benjamín Saldías"** en diseño, arte y diálogos, y **Claude no aparece** (se borraron `CINE_CREDITS_CODE_TITLE` y `CINE_CREDITS_CODE`).
7. **La cabeza de quien habla en el recuadro del diálogo** (como en Undertale): el texto va en un recuadro negro con borde claro, con la cabeza a la izquierda a ×3 (los sprites `*_talk_sprite` de Benja, exportados a `art/cinematics/characters/*_talk_frames.tres`), que **mueve la boca mientras la línea se escribe** (talk_neutral) y la cierra al terminar (su primer cuadro). León no habla en la cinemática, así que no necesita la suya.
8. **El desglose de los sonidos y la música para buscar** está en `sonidos_pendiente.md` ("Para buscar online"), con prioridad, momento, duración y términos de búsqueda en inglés.
9. **Lo que llega por el celular o el PC empieza con un asterisco** ("\* Mati, ¿me escuchas?") y ya no dice "(por el celular)" (se borró `CINE_TAG_PHONE`). Va en el mismo recuadro que lo demás; lo del chat suena con el aviso del chat.

### Supuestos de la versión 2

1. **"Luego de que Matías llega"** se tomó como **después del grito**: la levitación tranquila es lo que Matías ve escondido, y la entera (con la cara asustada) empieza cuando lo descubren. **Cómo cambiarlo:** en `_scene_5()` de `build_final_cinematic.gd`, `rise` (hoy, 2,2 s después del grito) y `CALM_JERKS`.
2. **El silencio después del grito** (el guion: "León sigue subiendo en el silencio"): solo suenan los crujidos, la tormenta casi se apaga (0,8 rayos por segundo) y su chisporroteo (`cine_crackle`, nuevo) vuelve recién en los últimos 2 s, subiendo hasta el estallido. Bajo el canto suena muy bajo. **Cómo cambiarlo:** la pista `Sound/Crackle:volume_db` de `scene_5`.
3. **El nombre de quien habla sigue arriba de su línea**, junto a la cabeza, en su color. **Cómo cambiarlo:** `show_line()` de `scripts/cinematics/cinematic_player.gd` (la variable `head`).
4. **Gonzalo tendido va sin la mochila,** que quedó tirada a su lado: con ella puesta, su pelo negro y la mochila negra se leían como un bloque. **La linterna que se les cayó** los alumbra un poco (`Hall/Lights/FlashlightLight`).
5. **La cabeza de los créditos** llega hasta el mentón (la cara se une a la polera sin contorno, así que se le agregó una fila de contorno en el recorte, que sobre el negro no se nota) y queda un poco sobre el centro, para que la sangre tenga dónde caer. **Cómo cambiarlo:** `HEAD_SPOT` y `HEAD_SCALE` en `build_final_cinematic.gd`; los tiempos, en la animación `credits` (`Credits/Face/Head:frame` y `Credits/Face/Blood:time`), y la velocidad de la sangre, en el nodo `Blood` (`speed`, `drop_every`).
6. **La tormenta, la sangre y el canto quedan en código o provisionales**, no como `.aseprite`: un rayo de tormenta cambia en cada cuadro y no se puede dibujar a mano en una hoja. Si Benja quiere dibujar los rayos, se pueden mezclar (sus rayos como sprites encima de la tormenta). Lo que más se puede ajustar sin código: `rate`, `reach`, los colores y `light_per_bolt` del nodo `Storm`.

## Versión 3 (9-dic, con Benja)

Las 5 correcciones de Benja tras ver la segunda versión ("me gusta más ahora"), y lo que respondió en la sesión.

1. **En los créditos, la cara de Matías asustada.** `export_characters.py` le pone encima a la cabeza de los créditos su cara asustada (los ojos abiertos, la boca abierta y la sangre que baja de los ojos). **Su archivo de hoy ya no tiene la capa Scared** (solo Wings y Neutral), así que sale de una copia de esa capa tal como estaba en el commit `6144ddd`: `art/cinematics/characters/source/matias_scared_levitate.png` (los 16 cuadros de su Levitate; la cabeza calza píxel a píxel con la de hoy). Si Benja vuelve a poner una capa Scared en `matias_sprite.aseprite`, se usa esa. La sangre de `CineBlood` sigue ahora las 2 líneas de esa cara (las columnas 19 y 27) desde el mentón, cuando la sangre llega ahí (el cuadro 4, a los 5,6 s).
2. **Los rayos empiezan cuando Matías sale de la roca** (Benja eligió entre las opciones de la sesión): León sube tranquilo y sin rayos mientras Matías mira escondido; cuando Matías sale y camina hacia el círculo (el 7.º tirón), nacen los primeros, pocos y cortos, que crecen hasta el estallido como antes. Para que eso se vea, **las velas del túnel alumbran apenas la boca del túnel** (`Hall/Lights/TunnelLight`): Matías se ve escondido tras la roca y cuando sale.
3. **Los rayos salen de detrás de León**, para no taparle las animaciones: `CineStorm` no dibuja nada donde se ve su sprite (lo lee de `CineCharacter.silhouette()`, cuadro a cuadro), ni el resplandor ni el fogonazo del estallido. Los rayos asoman desde sus bordes.
4. **Sin diálogo:** los personajes solo actúan y lo demás queda a la interpretación de quien la ve. Se quitaron las 24 líneas de las escenas y **se rehicieron las pausas** para que la falta de diálogo se sienta cómoda (ver los supuestos). Los textos siguen en `messages.csv` (`CINE_FINAL_*`, sin usarse) y los comentarios de cada escena en `build_final_cinematic.gd` dicen dónde iba cada línea; el reproductor sigue sabiendo mostrar diálogo. **Sin diálogo, el reproductor centra el cuadro** en la pantalla (y los créditos a su lado; `CineStage.speaks()`).
5. **Sin el mapa ni la lucecita celeste de Agustín** en la entrada de la cueva (el mapa abierto y el celular que brillaba en su espalda, los 2 placeholders de Claude). El mapa de la escena 1 (su tag holdingMap) se queda.

**Arreglos que aparecieron en la sesión** (estaban desde la versión 1):

- **Cada escena seguía con los sonidos de la anterior:** el mar de la entrada sonaba en toda la escena 3 (la cabaña), y las gotas del túnel seguían en el salón y en los créditos. Al comienzo de cada escena había 2 llamadas en el mismo momento (callar los sonidos y borrar la línea), y una pista de Godot guarda una sola clave por momento: la segunda borraba a la primera. Ahora `hush()` hace las 2 cosas, `call_at()` avisa y no guarda la escena si 2 llamadas se pisan, y la escena 2 vuelve a empezar la lluvia (antes seguía la de la escena 1 por ese error).
- **5 sonidos tenían una onda bajo los 20 Hz que no se oye** (el mar y el fuego, más del 99 % de su energía; la vela, las gotas y las alas, del 60 al 92 %): el ruido café sin filtrar, que la sonoridad K de `master()` no cuenta. Llenaba casi toda la onda (en la escena 3 de la v2, el promedio daba −7 dB por eso) y podía sonar a golpe al empezar o cortarse. `make_sounds.py` los pasa ahora por `cine_master()`, con un pasa altos de 25 Hz (de fase cero y en círculo en los bucles, para que el empalme siga sin costura).
- **El fogonazo del estallido no cubría la mitad izquierda alrededor de León** (un rectángulo oscuro): el dibujo marcaba con −1 "ningún tramo abierto", y a la izquierda de León las coordenadas son negativas.

### Supuestos de la versión 3

1. **Las pausas sin diálogo.** Escena 1: 2,8 s de lluvia con los 3 mirando a León antes de que Matías se dé vuelta; Matías lee la hoja 3,4 s; Agustín saca el mapa y Gonzalo los mira (2,8 s); Matías mira a León (2,2 s); Gonzalo se detiene 2 s frente a León antes de salir. Escena 2: llegan, 1,2 s, Gonzalo alumbra la grieta, se miran y entran. Escena 4: Matías busca con la linterna a un lado y al otro antes de avanzar (en vez de susurrar). Escena 5: el plano de lejos dura 4,6 s antes de que el canto cambie. **Cómo cambiarlo:** los `t +=` de cada `_scene_N()` en `build_final_cinematic.gd` (cada comentario dice qué pasa), y volver a correrlo.
2. **Los mensajes de la escena 3 se oyen, no se leen:** 3 avisos del chat del juego (`Sound/Notify`, `audio/sfx/chat_notify.wav`) cada 1,3 s, y después Matías se da vuelta. Así se entiende que le contestaron sin decir qué.
3. **Sin el grito, lo que corta el canto es que Matías se acerca:** camina de la roca hacia el círculo durante 2,6 s (antes, 1,6 s y se detenía), y al llegar el canto se corta y los brujos lo miran. **Cómo cambiarlo:** `STEP_OUT_JERK` y el `walk()` de Matías en `_scene_5()`.
4. **Los rayos tempranos son un poco más largos** (de 8 a 16 px, antes de 6 a 12): detrás de León, los más cortos no asomaban.

## Versión 4 (9-dic, con Benja)

Las 4 correcciones de Benja tras ver la tercera versión ("me gusta más").

1. **La linterna del celular alumbra siempre hacia donde mira Matías**, gira de golpe 90° o 180° cuando él se da vuelta y no tiembla ni barre de lado a lado. Ya no hay pistas de dirección ni de temblor: la linterna en la mano (`CineLight.held`) lee hacia dónde mira quien la lleva (`CineCharacter.facing_degrees()`: IU y WU arriba, ID y WD abajo, IR a la derecha, IL a la izquierda, y las poses con el celular según `pose_facing`) y va en su mano (`hand_position()`). Vale también para las linternas de Gonzalo y Agustín en la entrada de la cueva (supuesto 2).
2. **Sin los objetos de Claude pegados a los personajes:** se quitaron las 3 mochilas de relleno (la del suelo de la cabaña, que Gonzalo recogía; una segunda junto al escritorio de Matías, que nunca se escondía, y la del salón, junto a Gonzalo tendido) y el bidón, el del suelo y el que Gonzalo llevaba pegado al costado. La mochila de Gonzalo es solo la capa backpack de Benja.
3. **Matías ya no se desliza a la izquierda antes de sentarse:** `jump()` le pedía a Godot el valor justo antes del salto, y mientras se armaba la escena la animación medía 1 s (lo de por defecto), así que Godot devolvía el valor del primer segundo: Matías volvía 0,3 s hacia donde estaba al empezar. Ahora se arma con un largo de 600 s (`BUILD_LENGTH`) y se corta al final, y una prueba revisa que nadie vaya a más de 60 px/s entre 2 claves.
4. **León se desvanece en la cabaña con su animación disappear,** que se va apagando mientras dura (la opacidad baja de 1 a 0 en sus 0,9 s). Ver el supuesto 1.

**Los sprites de Benja cambiaron:** ~~León ya no tiene la capa Scared~~ (error de la sesión, corregido en la v6: la capa estaba oculta, y el exportador no veía las capas ocultas) y Matías volvió a tener la suya. `export_characters.py` ahora salta una capa que el archivo no tiene y borra lo que se había exportado de ella (`leon_face`), deja la cara asustada de Matías fuera de su cuerpo y la usa para la cabeza de los créditos (la copia del commit `6144ddd` queda de respaldo). disappear se ve una vez y se queda en su último cuadro, como Levitate.

### Supuestos de la versión 4

1. **(Reemplazado en v5: León se deshace sentado y amarrado; ver "Versión 5".)** **León se para antes de desaparecer.** Su disappear está dibujado de pie y de espaldas, y en la cabaña estaba sentado y amarrado de frente. Así que, cuando la vela se inclina, León levanta la cabeza; 1 s después las cuerdas caen y él queda de pie delante de la silla, de espaldas, frente a su sombra, que crece; 1,2 s después se deshace (0,9 s), y a los 0,3 s de empezar, la sombra que queda en la pared abre las alas. Matías no lo ve: sigue mirando el PC, y después de 2,4 s de silencio llegan los 3 avisos y se da vuelta a la silla vacía. La escena 3 dura 2,1 s más. **Cómo cambiarlo:** `LEON_STANDS` (dónde se para), `LEON_DISAPPEAR` (lo que dura su animación) y los tiempos del comienzo de `_scene_3()` en `build_final_cinematic.gd`.
2. **Las linternas de Gonzalo y Agustín siguen la misma regla** que la de Matías: alumbran hacia donde miran, también cuando se miran entre ellos. Para que la de Gonzalo siga alumbrando la grieta, se detiene 6 px más a la derecha, frente a ella. **Cómo cambiarlo:** `held` en sus `Flashlight` (`_final()`); sin él, alumbran hacia `direction_degrees`.
3. **En el túnel, Matías avanza hasta quedar frente a la cámara del vlog** (en x 102, antes 94), para que su linterna, que mira hacia arriba, la encuentre; después la deja a su lado (108, 284).
4. **Dónde lleva el celular:** con los tags de Benja, en la mano derecha (de espaldas, a la derecha de la pantalla; de frente o mirando a la izquierda, al otro lado), y en las poses de Claude, donde está dibujado: en el suelo (13, −21), al pararse (13, −17) y con la cámara del vlog (0, −12). Matías en el suelo sigue casi a oscuras, como en la v3: la luz sale delante de él.
5. **Gonzalo se pone la mochila junto a la litera** sin que se vea de dónde sale: la capa backpack solo está dibujada de espaldas, así que aparece cuando camina hacia la puerta. **Sin el bidón** no se ve que van a quemar el altar (sin diálogo, nada lo decía). `backpack_sprite` y `jerrycan_sprite` quedan en `art/cinematics/sprites/` sin usarse. **La linterna tirada en el salón se queda:** está en el suelo, no pegada a nadie, y es la que alumbra a Gonzalo y a Agustín.

## Versión 5 (10-dic, con Benja)

Las 3 correcciones de Benja tras ver la cuarta versión.

1. **León desaparece justo antes de que Matías se dé vuelta, sin soltarse de las cuerdas.** En la v4 se paraba, se le caían las cuerdas y se deshacía cuando su sombra empezaba a crecer, y la sombra se quedaba en la pared. Ahora va en el orden de Benja: la sombra de León se transforma en el Piuchén (crece en 1,5 s y abre las alas en 0,8 s); 0,6 s después, León se deshace en su silla, todavía amarrado (así se libra de las cuerdas), y su sombra se apaga con él (los 2 bajan de 1 a 0 de opacidad en 0,9 s); las cuerdas caen al suelo cuando él ya no está, y 0,3 s después Matías se da vuelta. Lo que sigue (la vela que se apaga, el Piuchén que cae) no cambió.
2. **La sombra de León la anima Benja:** las medidas están abajo, en "La sombra de León, para que la dibujes".
3. **Los brujos son los de Benja** (`art/sprites/sorcerer_sprite.aseprite`): **6** alrededor del círculo, cada uno con su capa neutral sola o con un solo accesorio. `export_characters.py` exporta las 5 combinaciones (neutral, hat, skull, horns y mask) a `art/cinematics/characters/sorcerer_<combinación>_frames.tres`, con sus tags idle y eyes, y sus ojos rojos aparte (`sorcerer_eyes.png`), que brillan sin la luz de la escena. Desde las puntas hacia el altar van 2 neutrales, después los cuernos y el sombrero, y la calavera y la máscara a cada lado del altar. Cuando Matías se acerca, todos lo miran a la vez (su tag eyes, con los ojos encendidos), como antes. **Son 6 y no 4** (decisión de la sesión, que Benja pidió avisar): los de Benja miden unos 43 px de alto, contra los 80 de los cultistas, y con 4 el círculo se veía vacío. Con 6 lo rodean por detrás y por los lados sin tapar el altar ni a los que están en el suelo, y caben las 5 combinaciones con una sola repetida, la neutral, como pidió Benja.

**Sin el pack Cult Basement:** los créditos ya no dicen "Arte adicional" (se borraron `CINE_CREDITS_ART_TITLE` y `CINE_CREDITS_ART`), y ninguna escena usa `art/cinematics/vendor/`. La carpeta sigue en el proyecto, porque a la sesión no le dieron permiso para borrarla; se borra cuando Benja lo diga.

### Supuestos de la versión 5

1. **El desvanecimiento sentado.** El disappear de Benja está dibujado de pie y de espaldas, y León se deshace sentado y amarrado. La pose `TiedDisappear` (`leon_poses_sprite.aseprite`: 12 cuadros en 0,9 s, como el de Benja) pasa su disappear cuadro a cuadro a la pose sentada. Compara cada cuadro con el primero (que es su IU), parte por parte (los pies, el torso y la cabeza, que en la pose están en otro lugar): lo que la animación deja igual conserva el color de la pose, lo que cambia toma el color de Benja y lo que borra se borra. Las partículas sueltas suben con la parte de donde salen. **Las cuerdas van aparte** (`leon_ropes_sprite.aseprite`, tag Tied, encima de León), para que se queden enteras mientras él se apaga, y cuando ya no está caen al suelo (las cuerdas cortadas de antes). **Cómo cambiarlo:** Benja puede dibujar o retocar `TiedDisappear` en `leon_poses_sprite`, con el mismo nombre de tag (se ve una vez); lo genera `dissolving()` en `tools/cinematics/art_poses.py`.
2. **Los mensajes de los amigos llegan antes:** los 3 avisos del chat suenan mientras Matías lee de espaldas (a los 4,6, 5,9 y 7,2 s de la escena), antes de la sombra. Ya no van entre la desaparición y el giro, porque Benja pidió que Matías se diera vuelta casi al instante. La escena 3 dura 2,9 s menos (38,1 s).
3. **León se queda con la cabeza gacha** (TiedDown) mientras su sombra se transforma: no la levanta, porque eso ya pasa al final de la escena 1.
4. **(Quitado en v6: Benja no quiere el borde.)** **Los brujos tienen un borde con la luz del fuego** (`shaders/cine_silhouette.tres`, el material de los cultistas, ahora sin oscurecerlos y con un borde más suave): sus túnicas son casi negras, y solo con la luz de la escena los cuernos, el sombrero y la máscara se perdían contra la pared (se leía solo la calavera). **Cómo cambiarlo:** `albedo_scale` (cuánto se aclaran, 1,8) y `rim_power` (el borde, 0,45) de ese material. Sin el material (vacío en el Inspector de cada brujo), se ven solo con la luz de la escena.
5. **Dónde está cada brujo** (sus pies, en píxeles del salón): neutral en (22, 140), cuernos en (36, 118), calavera en (62, 106), máscara en (118, 106), sombrero en (144, 118) y neutral en (158, 140). **Cómo cambiarlo:** `BRUJOS` en `build_final_cinematic.gd`, o su `spot` en `ritual_hall.tscn`.

### La sombra de León, para que la dibujes

- **El archivo:** `art/cinematics/sprites/leon_shadow_sprite.aseprite` (el tuyo reemplaza al de Claude si tiene el mismo nombre), con los tags **Still**, **Grow** y **Wings**.
- **El lienzo:** hoy es de **72×56**. Puede llegar a **88×64**, que es la pared libre entre la puerta y la ventana, desde el piso hasta arriba.
- **El punto de apoyo** es el centro de la fila de abajo, que queda en el pie del muro, detrás de la silla de León: la fila de abajo del lienzo es el piso.
- **La viga del techo** tapa la pared entre 47 y 58 px sobre el piso: lo que dibujes a esa altura queda detrás de ella.
- **Lo que hay hoy:**
  - Still: 1 cuadro, la sombra de León sentado (unos 16×31 px).
  - Grow: 5 cuadros de 300 ms (1,5 s); crece hasta unos 22×47 px, con la cabeza en la viga.
  - Wings: 5 cuadros de 160 ms (0,8 s); abre las alas hasta unos 68×47 px.
  
  Grow y Wings se ven una vez y se quedan en su último cuadro.
- **Los tiempos de la escena:**
  - Grow empieza 0,6 s después de que la vela se inclina.
  - Wings empieza 1,8 s después de Grow.
  - León se deshace 1,4 s después de que empiezan las alas.
  
  Si tu Grow dura más de 1,8 s o tu Wings más de 1,4 s, avísame y muevo esos tiempos, o muévelos tú en la animación `scene_3` (las claves de `Cabin/Wall/LeonShadow:anim`).
- **El color:** casi negro y un poco transparente, para que se vean los troncos detrás. El de Claude es (8, 6, 12) con 80 % de opacidad. La escena la ilumina (no brilla sola), así que en la cinemática se ve más oscura que en Aseprite.
- **No dibujes cómo se apaga:** se apaga junto con León, con la opacidad de 1 a 0 en 0,9 s.

## Versión 6 (10-dic, con Benja)

Las 2 correcciones de Benja tras ver la quinta versión.

1. **León levita con su cara asustada desde que empieza Levitate** (después de los tirones quietos en su primer cuadro, que siguen con la cara tranquila), como desde la v2. **Por qué se había perdido:** desde la v4, `export_characters.py` buscaba las capas con `--list-layers`, que no nombra las capas ocultas, y la capa Scared de León está oculta en su archivo. El script creyó que no existía, borró `leon_face` y León levitaba con la cara neutral. Ahora busca las capas con un script de Lua y exporta una capa aparte aunque esté oculta (`--all-layers`); el cuerpo sigue llevando solo las capas visibles.
2. **Los brujos, sin el borde:** van con la luz de la escena, como los demás personajes. Se borraron el material `shaders/cine_silhouette.tres` y el modo de silueta de `cine_light.gdshader`, que ya nada usa.

## Versión 7 (10-dic, con Benja): el sonido

Benja buscó en Freesound 24 grabaciones para la cinemática, con el desglose de `sonidos_pendiente.md`, varias opciones por cosa, y pidió que Claude eligiera, recortara, ecualizara y nivelara. Claude no puede escuchar: eligió con lo que mide (la sonoridad en el tiempo, los picos, dónde empieza cada golpe y el espectrograma de cada una, que sí puede ver), con lo que dice la página de cada grabación y con el guion. El detalle de cada sonido, en `sonidos_pendiente.md`; las licencias, en `audio/source/creditos.md`.

1. **Los originales**, en `audio/source/freesound/` (Godot no los ve: no importa 271 MB). **`tools/cinematics/cine_sounds.py`** saca de cada uno lo que usa y lo escribe en `audio/cinematics/` con el nombre del provisional que reemplaza; `make_sounds.py cine` ya no hace esos. Se reemplazaron la lluvia, el mar, las alas, el golpe al monitor, las chispas, los 3 cantos, la tormenta y el estallido; quedan provisionales el teclado, el PC, las puertas, la silla, la vela, las goteras y el fuego.
2. **Las alas son 3 sonidos distintos** (antes, el mismo 3 veces): la sombra que las abre (`Wings`), el roce en el techo (`WingsRoof`) y la caída del Piuchén (`WingsFall`).
3. **Los crujidos de la levitación son 8**, en un orden fijo que no repite seguido (`CREAK_ORDER` y `CRACK_ORDER` en el armador): 4 quiebres para los tirones con la cara tranquila (`Creak1` a `Creak4`) y 4 más violentos, con carne, para los de la cara asustada, en el silencio (`Crack1` a `Crack4`). Ya no usan el crujido de la Mano.
4. **El mar revienta con la espuma:** las 3 olas grandes caen en los segundos 3, 11 y 19 de la escena 2, cuando revienta la espuma (se armó con 4 olas del original, unidas durante la resaca).
5. **La música de los créditos es la que eligió Benja** (`[credits]`, humanfobia) y reemplaza al zumbido y al canto lejano: sus primeros 15 s son un zumbido grave, como pide el guion, y después entra la percusión. Se apaga con el último crédito.
6. **Los créditos nombran a los autores de Freesound** (`CINE_CREDITS_SOUND`): los CC BY lo exigen.
7. **Arreglos que salieron al medir:**
   - **El viento se cortaba casi 1 s cada 12,6 s** en las escenas 2 y 3 (desde la v1): el archivo de Benja sube desde el silencio y se apaga, así que repetido dejaba un hueco. La cinemática usa ahora un bucle sin corte del mismo viento (`cine_wind.wav`); el juego sigue con el original (sus ráfagas suben y bajan, así que no se nota).
   - **El eco de los crujidos seguía sonando después del corte a negro** (dura más de 1 s en la caverna): ahora se corta con el estallido.

### Supuestos de la versión 7

1. **Qué grabación va en cada cosa** (de las opciones de Benja). Las que no se usaron: el crujido de Afilion, el de mickfire, el rayo de csengeri, la tribu de Thanra y el canto tibetano (por qué, en `audio/source/creditos.md`). **Se prefirió lo que no es No comercial** cuando había otra opción que calzaba igual (el canto tibetano y el hueso de mickfire lo son).
2. **El canto más grave es el mismo coro 3 semitonos abajo**, con el zumbido ritual de Matio888 debajo para darle peso.
3. **La lluvia de la escena 2 va más baja** (-11 dB; en la escena 1, -4): la grabación es de lluvia en las ventanas, oída desde adentro, y en la costa manda el mar. **El viento de la escena 2, 3 dB más bajo** que antes, por lo mismo.
4. **Los volúmenes:** cada escena queda a menos de 1,5 dB de la v6, salvo el salón (el canto 3 dB más fuerte, para que "llene todo", y cada crujido unos 5 dB encima del canto) y los créditos (-27 LUFS con la música; antes, -33).
5. **El corte a negro sigue seco** (el estallido se corta 0,29 s después de reventar, como en el guion), aunque el trueno de verdad tiene cola.

## Versión 8 (10-dic, con Benja): los rayos, el fuego y la puerta

Las correcciones de Benja tras ver la séptima versión, con 7 grabaciones nuevas de Freesound (sus licencias, en `audio/source/creditos.md`). El detalle de cada sonido, en `sonidos_pendiente.md`.

1. **Le cruje el cuello a León** cuando levanta la cabeza en la escena 1 (`NeckCrack`): breve y leve, 2 crujidos chicos.
2. **Cada rayo de la tormenta suena** ("no usaste nada de los sonidos de tormenta y rayos"): un nodo nuevo, `Sound/Storm` (`CineStormSound`, `scripts/cinematics/cine_storm_sound.gd`), escucha a la tormenta (`CineStorm` avisa cada rayo que nace, con su largo, en la señal `bolts_born`) y hace sonar cada uno según su largo: los chicos, un **chispazo** corto y bajo (arcos de la bobina de Tesla y chispas); los medianos, el **chasquido** de un rayo (el desgarro de los rayos de csengeri y de foad), y los grandes, un **trueno** entero. Mientras más largo, más fuerte y más grave. Como los rayos salen siempre iguales, el sonido también. Se apaga con el corte a negro. El chisporroteo de fondo (`Crackle`) y el estallido (`Burst`) siguen como estaban.
3. **León se hace ceniza** al deshacerse en la escena 3 (`Ash`, el arroz que cae de julesibulesi).
4. **El teclado de Matías** son las 3 teclas que dejó Benja, alternadas a la velocidad de alguien que escribe (`cine_typing`).
5. **La puerta que golpea es la del clóset** (`cine_door_bang`, en un bucle que calza con la animación de la puerta: el portazo al cerrarse y un golpe más suave cuando casi se cierra), con **las bisagras que crujen bajo detrás**, en el mismo bucle (`DoorCreak`).
6. **El fuego**, de la grabación de llamas: cada vela del túnel que se enciende (`cine_candle`), la vela de la cabaña que se apaga (`CandleOut`, un sonido aparte; antes era el mismo de encender) y el fuego del altar (`cine_fire`).
7. **El PC que se enciende** sigue igual (a Benja le gusta).

### Supuestos de la versión 8

1. **Los largos que cambian el tipo de rayo** (30 y 62 px), sus volúmenes y cada cuánto puede sonar uno de cada tipo (0,05, 0,16 y 0,9 s). Con eso, en la escena 5 suenan unos 21 chispazos, 37 chasquidos y 4 truenos.
2. **"El bang actual de la puerta" es la puerta que golpea en la escena 3.** La puerta que se cierra en la escena 1 (cuando salen Gonzalo y Agustín) sigue con el portazo del juego (`scare_slam`); la del clóset podría reemplazarlo.
3. **Las bisagras crujen cuando la puerta se mueve** (al abrirse y al volver a abrirse), no todo el tiempo, en el mismo bucle que los golpes.
4. **La vela que se apaga tiene su propio sonido**, también de las llamas.

## Cómo se conecta al juego (10-dic)

**Conectada el 10-dic, a pedido de Benja** ("me gusta cómo quedó la animación"): **se ve al final de toda partida, en cualquier dificultad**, y **se salta con espacio o un clic, que abren "¿Saltar cinemática?" con Sí y No**.

- **Cuándo:** al ganar la noche 5 de Normal, Difícil o Extremo, la pantalla de victoria se ve entera (la nota primero) y su único botón dice **"Continuar"** (`END_FINALE`) en lugar de "Volver al menú". Ese botón lleva a la cinemática, y al terminar o saltarla, al menú. En el tutorial y en las demás noches, nada cambia.
- **En el código:** `GameState.finale_pending` se enciende en `_on_night_ended()` al ganar la última noche (después de borrar la partida y marcar la dificultad terminada) y se apaga en `prepare_night()`. El botón del menú del escritorio va a `leave_night()`, que con `finale_pending` llama a `play_finale()` y si no, a `go_to_menu()`. `next_night()` después de la última noche también va a `play_finale()`. `prepare_finale()` arma `cinematic_player.tscn` con `final_cinematic.tscn` como `content` y conecta `finished` a `go_to_menu()` (una vez). Las 2 escenas se cargan recién ahí (`load`), porque pesan.
- **Saltar** (reemplaza a mantener Esc o el clic 1 s): **espacio, un clic o Esc** llaman a `CinematicPlayer.ask_skip()`, que **congela la cinemática donde va** (su `SubViewport` pasa a `PROCESS_MODE_DISABLED`: la animación, los sprites y la tormenta se detienen, y los sonidos que suenan quedan en pausa, porque Godot pausa los `AudioStreamPlayer` que no pueden procesar; también la voz, lo que se escribe y los créditos) y muestra `SkipConfirm`: la imagen oscurecida, **"¿Saltar cinemática?"** y **Sí** y **No**, con la letra y los botones ámbar del menú (`title_menu_theme.tres`). **Sí** (`confirm_skip()`) la salta como antes (`CineStage.skip()`, que calla todo y avisa `finished`); **No** (`resume()`) o Esc la siguen desde donde quedó. **El foco queda en No**, para que apretar espacio 2 veces no la salte sin querer. Los textos son `CINE_SKIP_QUESTION`, `CINE_SKIP_YES` y `CINE_SKIP_NO` (`messages.csv`); se borraron `CINE_SKIP` ("Mantén para saltar") y el anillo (`skip_hint.gd`).
- **Supuestos de la sesión:** Esc también pregunta (y con la pregunta abierta es "No"); el botón de la victoria dice "Continuar"; al terminar la cinemática se vuelve al menú principal, no a la Colección.
- **Captura:** `test/capture_skip_confirm.gd` (`C:\dev\capturas\cinematicas\saltar_es.png` y `saltar_en.png`).

**Lo que proponía Claude antes de conectarla** (se hizo así, salvo el botón y la pregunta): que se vea al terminar la noche 5 en cualquier dificultad, después de la pantalla de victoria (para ver la nota primero), que siempre se pueda saltar y que al terminar vuelva al menú. Más adelante podría verse otra vez desde la Colección.

Son unas 6 líneas en `scripts/autoload/game_state.gd`, en `next_night()`, donde hoy vuelve al menú después de la última noche (`if next < 0: go_to_menu()`):

```gdscript
if next < 0:
	var player: Node = load("res://scenes/cinematics/cinematic_player.tscn").instantiate()
	player.content = load("res://scenes/cinematics/final_cinematic.tscn")
	player.finished.connect(go_to_menu)
	_show(player)
```

Más una prueba en `test_play_flow` o `test_game_state` que gane la noche 5 y espere el reproductor. Con eso, la música del menú y la pausa no intervienen: el reproductor es una escena aparte.

## Resultado

- **Se reproduce de punta a punta:** 6 animaciones (`scene_1` 74,9 s, `scene_2` 35,7 s, `scene_3` 48,0 s, `scene_4` 37,0 s, `scene_5` 25,3 s y `credits` 47,0 s): **4 min 28 s**. Se lanza sola con F6 sobre `final_cinematic.tscn` o con `$G --path "$PWD" res://scenes/cinematics/final_cinematic.tscn`, y se cierra al terminar.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final.mp4` (1280×720, 30 cuadros por segundo, con sonido, 4:29). Se grabó en 3 partes con el Movie Maker (`test/record_cinematic.gd`, cada una en menos de 150 s) y ffmpeg las juntó.
- **Las capturas a ×3:** `C:\dev\capturas\cinematicas\scene_N_segundo.png` y `credits_segundo.png` (`test/capture_cinematic.gd`), y **la hoja de contacto de los placeholders**, `placeholders.png` (`make_cinematic_art.py --sheet`).
- **Las pruebas:** `test/test_cinematic_player.gd` (se reproduce entera y avisa al terminar, se salta manteniendo 1 s (desde el 10-dic, con la pregunta), cada línea lleva el nombre de quien habla y todas las claves están en los 2 idiomas). `run_tests.gd`: **1029 pruebas OK**.
- **El arte:** 40 piezas nuevas en `art/cinematics/sprites/` (la lista, con sus tamaños y tags, en `arte_pendiente.md`), 2 atlas de tiles y 4 cultistas del pack. **Los sonidos:** 18 en `audio/cinematics/` más la voz de Matías (`sonidos_pendiente.md`).
- **Lo que no se alcanzó:** el encendedor de Gonzalo (`\*`), una animación de la cabeza de León que sube y de los brujos que giran, y pulir la cabaña de día (supuestos 2, 3, 8 y 16).

### Resultado de la versión 2

- **Dura 4 min 32 s:** `scene_1` 75,7 s, `scene_2` 35,7 s, `scene_3` 48,0 s, `scene_4` 37,0 s, `scene_5` 29,0 s (la levitación entera empieza a los 19,95 s, el estallido a los 27,35 s y el corte a los 27,64 s) y `credits` 47,0 s.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final_v2.mp4` (4:34, con sonido). El de la v1 se queda al lado para comparar.
- **El audio, medido en el video:** el canto, unos −17 dB de promedio; después del grito, unos −30 dB (solo los crujidos), y el estallido, −14,5 dB con picos en −1 dB: el punto más fuerte de la cinemática.
- **Las pruebas:** `test_cinematic_player.gd` revisa además la cabeza que mueve la boca, el asterisco de lo que llega por el celular o el PC y que el recuadro se esconde al borrar la línea. `run_tests.gd`: **1029 pruebas OK**.

### Resultado de la versión 3

- **Dura 3 min 32 s:** `scene_1` 43,2 s, `scene_2` 21,5 s, `scene_3` 38,9 s, `scene_4` 35,2 s, `scene_5` 26,0 s (los rayos empiezan a los 12,15 s, la levitación entera a los 16,95 s, el estallido a los 24,35 s y el corte a los 24,64 s) y `credits` 47,0 s.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final_v3.mp4` (3:33, con sonido), junto al de la v1 y el de la v2.
- **El audio, medido en el video:** sin la onda bajo los 20 Hz (el promedio de cada segundo, bajo 0,001; en la v2 llegaba a 0,5). Por escena, de promedio: la cabaña de día −36 dB, la costa −30, la cabaña de noche −29 (los avisos del chat, −31 sobre un fondo de −40 a −57), el túnel −40, el salón −26 con el estallido en −2,7 dB de pico, y los créditos −31.
- **Las pruebas:** `test_cinematic_player.gd` revisa además que no tiene diálogo y centra el cuadro, que los rayos no se dibujan sobre León y que la silueta sube con él, y que cada escena empieza callando lo anterior (el mar no sigue en la cabaña) y empieza los sonidos a los que les cambia el volumen. `run_tests.gd`: **1032 pruebas OK**.

### Resultado de la versión 4

- **Dura 3 min 34 s:** `scene_1` 43,2 s, `scene_2` 21,5 s, `scene_3` 41,0 s (León se para a los 7,0 s y se deshace de los 8,2 a los 9,1 s), `scene_4` 35,2 s, `scene_5` 26,0 s y `credits` 47,0 s.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final_v4.mp4` (3:35, con sonido), junto a los de las versiones 1 a 3. Revisado cuadro a cuadro: León se deshace y se apaga y quedan la silla vacía y las cuerdas; Matías llega al escritorio y se sienta sin moverse de lado; la mochila de Benja se ve en la espalda de Gonzalo al salir, sin bidón; la linterna gira de golpe en el túnel (izquierda, derecha, arriba y abajo).
- **El audio:** igual que en la v3 (no cambió ningún sonido); el promedio de cada segundo, bajo 0,0012.
- **Las pruebas:** `test_cinematic_player.gd` revisa además que nadie se desliza, que las linternas en la mano alumbran hacia donde mira quien las lleva y no tienen pistas de dirección ni de temblor, que ningún personaje lleva objetos de Claude pegados (solo luces y la tormenta) y que León se para, se deshace en 0,9 s apagándose y desaparece antes de que Matías se dé vuelta. `run_tests.gd`: **1036 pruebas OK**.

### Resultado de la versión 5

- **Dura 3 min 31 s:**
  - `scene_1`: 43,2 s.
  - `scene_2`: 21,5 s.
  - `scene_3`: 38,1 s. La sombra crece a los 8,6 s y abre las alas a los 10,4 s; León se deshace de los 11,8 a los 12,7 s, y Matías se da vuelta a los 13,0 s.
  - `scene_4`: 35,2 s.
  - `scene_5`: 26,0 s.
  - `credits`: 47,0 s.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final_v5.mp4` (3:32, con sonido), junto a los de las versiones anteriores. Revisado cuadro a cuadro:
  - la sombra crece y abre las alas;
  - León se deshace amarrado mientras él y la sombra se apagan, las cuerdas caen y Matías se da vuelta;
  - los 6 brujos se ven en todo el salón, cada uno con su accesorio, y sus ojos se encienden en rojo cuando miran a Matías.
- **El audio:** los 3 avisos suenan a los 69,3, 70,6 y 71,9 s del video, y las alas a los 75,2 s. A los 12,4 s de la escena, la grabación del viento tiene un silencio que viene del archivo y coincide con la desaparición de León.
- **Las pruebas:** `test_cinematic_player.gd` revisa además:
  - que León sigue amarrado hasta deshacerse, con su `TiedDisappear` de 0,9 s que se ve una vez;
  - que él y su sombra se apagan juntos, después de que la sombra crece y abre las alas;
  - que las cuerdas se quedan mientras se deshace y caen cuando ya no está;
  - que Matías se da vuelta a lo más 0,5 s después y que los avisos llegan antes de la sombra;
  - que los brujos son los de Benja: las 5 combinaciones, repetidas solo la neutral o el sombrero (2 a lo más), con los ojos que brillan solos y miran todos a la vez.
  
  `run_tests.gd`: **1037 pruebas OK**.

### Resultado de la versión 6

- **Dura lo mismo que la v5** (3 min 31 s): no cambió ningún tiempo.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final_v6.mp4` (3:32, con sonido). Revisado cuadro a cuadro: León sube quieto con la cara tranquila y, desde que empieza Levitate, tiene la boca abierta y los ojos que sangran hasta el estallido. Los brujos van sin borde: casi en silueta a la luz del fuego, con la calavera clara y los ojos rojos cuando miran a Matías.
- **Las pruebas:** `test_cinematic_player.gd` revisa además que León tiene su cara asustada en Levitate, tranquila en los tirones quietos y asustada justo desde que empieza Levitate, y que los brujos no llevan un material propio. `run_tests.gd`: **1038 pruebas OK**.

### Resultado de la versión 7

- **Dura lo mismo** (3 min 31 s): no cambió ningún tiempo.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final_v7.mp4` (3:32, con sonido), grabado en 3 partes. **La mezcla, medida escena por escena** (BS.1770) contra la v6: la cabaña de día -29,7 LUFS (antes -28,9), la costa -24,4 (-22,3), la cabaña de noche -22,5 (-23,0), el túnel -31,6 (-31,5), el salón -19,4 (-20,8) y los créditos -26,8 (-33,0, con la música). Ningún pico pasa de -1,3 dBFS. En los espectrogramas: las olas revientan en 3, 11 y 19 s, el viento ya no tiene huecos, cada crujido queda unos 5 dB sobre el canto y el corte a negro es silencio.
- **Las pruebas:** `test_cinematic_player.gd` revisa además que los sonidos de fondo van en bucle y los golpes no, y que lo que todavía sonaría en el corte a negro (el eco de los crujidos) se calla con él. `run_tests.gd`: **1040 pruebas OK**.

### Resultado de la versión 8

- **Dura lo mismo** (3 min 31 s): no cambió ningún tiempo.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final_v8.mp4` (3:32, con sonido), grabado en 3 partes. **La mezcla, contra la v7:** las escenas 1 a 3 y los créditos quedan igual (-29,7, -24,4, -22,5 y -26,8 LUFS); el túnel sube a -30,2 (antes -31,6, las velas) y el salón a -17,9 (antes -19,4, los rayos: sus últimos 3 s suben 4 dB hasta el estallido). El pico más alto es el del estallido, -0,7 dBFS (antes -1,3), sin saturar. Las cenizas se oyen a -29 LUFS mientras León se deshace (antes, nada).
- **Las pruebas:** `test_cinematic_player.gd` revisa además que cada rayo suena según su largo, que en la escena 5 suenan los 3 tipos y que se callan en el corte a negro. `run_tests.gd`: **1043 pruebas OK**.

### Resultado de la conexión al juego (10-dic)

- **Se ve al ganar la noche 5 de las 3 dificultades** y vuelve al menú al terminar: lo revisa `test_game_state.gd` (`test_ganar_la_noche_5_muestra_la_cinematica_final`, en Normal, Difícil y Extremo, y que perder la noche 5 o salir de la 4 van directo al menú). `test_end_screen.gd` revisa que el botón de la victoria final dice "Continuar".
- **Saltar:** `test_cinematic_player.gd` (`test_espacio_o_clic_preguntan_si_saltar`) revisa que espacio y el clic preguntan, que la cinemática se detiene con sus sonidos en pausa, que Esc y No la siguen con sus sonidos, que Sí la salta, la calla y avisa una vez, y que terminada ya no pregunta.
- **La captura:** `C:\dev\capturas\cinematicas\saltar_es.png` (y `saltar_en.png`). `run_tests.gd`: **1045 pruebas OK**.
