# Sonidos

Todos los sonidos del juego, dónde suena cada uno y qué falta. Actualizado el 10 de diciembre de 2026 (la cinemática final con las grabaciones de Freesound de Benja, `docs/46`, versión 7).

## Cómo se hacen

- **Ya no son de relleno.** Desde el 10 de noviembre los genera `tools/make_sounds.py` para que suenen reales y vayan con el terror del juego. Reemplazó a `make_placeholder_sounds.py`.
- **Casi todo se sintetiza:** el viento, la estática, los golpes en el vidrio, la tela, la vibración del celular, el agua, los pasos, los pájaros y los grillos.
- **Lo que la síntesis no logra** sale de 5 grabaciones de dominio público o CC0 de Wikimedia Commons: el gallo, la oveja, el llanto de guagua y dos de gruñidos. Están en `audio/source/`, con su ficha y sus créditos en `audio/source/creditos.md`.
- **Ningún sonido dice palabras** (decisión de Benja, 10 de noviembre).
- **El balance se fija en el script,** no en el volumen de cada nodo: cada sonido tiene su sonoridad (en LUFS) y ningún pico pasa de -1 dBFS.
- **Los audios de los amigos pasan por el micrófono de un celular**, y las voces y la estática, por un parlante chico.

**Para volver a generarlos** (desde la carpeta del proyecto):

```bash
/usr/bin/python3 tools/make_sounds.py              # todos
/usr/bin/python3 tools/make_sounds.py scare_slam   # solo los que se nombran
```

Usa `/usr/bin/python3`, que tiene numpy y scipy, y necesita `ffmpeg`.

**Para cambiar uno:**

- **Si lo pide Benja:** dile a Claude cómo debería sonar, y Claude ajusta su receta en el script.
- **Si Benja tiene su propio archivo:**
  1. Cópialo a `audio/sfx/` (o a `audio/clues/`, si es un audio de un amigo) con **el mismo nombre**.
  2. Vuelve a abrir Godot.
  3. **No vuelvas a correr `make_sounds.py`**, porque escribiría encima del tuyo.
  4. Si el tuyo dura distinto, avísale a Claude: `test/test_sounds.gd` anota cuántos segundos dura cada uno.

El ambiente va en el canal `Ambience` y todo lo demás en `Effects` (opciones, diseño §19). El ambiente y la respiración de la criatura se repiten en bucle: su importación lo dice (`edit/loop_mode`) y la prueba lo revisa.

---

## Los audios que mandan los amigos (`audio/clues/`)

Duran 3 s, con el lugar de fondo. **Son parte del juego:** lo que se oye cambia la acción correcta, así que hay que distinguirlos de oído. Los de una misma entidad comparten el fondo y el volumen; solo cambia lo que hay que distinguir.

| Archivo | Se oye | Fondo |
| --- | --- | --- |
| `tue_tue_cries_one.wav` | Un grito de dos notas, áspero y lúgubre, a la distancia | El patio de la cabaña: grillos y brisa |
| `tue_tue_cries_three.wav` | El mismo grito, tres veces seguidas | Ídem |
| `tue_tue_cries_none.wav` | Ningún grito | Ídem |
| `calchona_bleat_tone_weeping.wav` | Dos balidos reales, más graves y temblando, como si llorara | El campo: viento en el pasto |
| `calchona_bleat_tone_snorting.wav` | Tres bufidos fuertes y la pata que golpea la tierra | Ídem |
| `cuero_whistle_yes.wav` | Un silbido de dos notas que suben, como alguien que llama del otro lado del agua | El lago: el agua en la orilla |
| `cuero_whistle_no.wav` | Ningún silbido | Ídem |
| `viuda_heels_slow.wav` | **Desde S21x:** los pasos del pasillo que dejó Benja (`freesound_community-footsteps_hallway-6417.mp3`, de 25 a 30 s). Dura **5 s** | Un camino junto a un estero |
| `viuda_heels_fast.wav` | **Desde S21x:** el mismo tramo al doble de rápido, sin cambiar la altura (pedido de Benja). Dura **2,5 s** | Ídem |
| `trauco_ground_muddy.wav` | **Desde S21x:** los primeros 3 s de los pasos en agua y barro que dejó Benja (`freesound_community-wet-steps-on-liquid-and-dirt-59506.mp3`) | El bosque de noche |
| `trauco_ground_dry.wav` | 4 pasos que crujen en tierra seca y hojas | Ídem |
| `basilisco_crows_once.wav` | Un canto de gallo real, apagado, como bajo el piso | Adentro de una casa: un zumbido y un reloj |
| `basilisco_crows_twice.wav` | El mismo canto dos veces, con un silencio claro entre los dos | Ídem |
| `imbunche_baby_cry_yes.wav` | Gruñidos roncos y, entre ellos, el llanto de una guagua, lejos | La cueva: retumbo, viento y gotas |
| `imbunche_baby_cry_no.wav` | Solo gruñidos | Ídem |

**Los pasos grabados** (S21x, pedido de Benja): se igualan a la sonoridad de los pasos sintetizados que reemplazan y sus picos se limitan a 9 dB sobre ella (`STEPS_CREST_DB`), porque el celular normaliza cada audio a su pico y un golpe suelto bajaba todo lo demás. Así los 2 de la Viuda y los 2 del Trauco quedan a menos de 0,5 dB entre sí, y el volumen no delata la respuesta. Los tramos son `HALLWAY_SPAN` y `WET_SPAN` en `make_sounds.py`. Para escucharlos: `C:\dev\capturas\s21x\pista_*.mp3`. Los pasos sintetizados de antes (`heel()` y `squelch()`) siguen en el script.

**El tutorial** (S21j): León manda un audio de las tripas de Gonzalo, para enseñar a escucharlos. Es la observación "¿Tiene hambre?" de su página.

| Archivo | Se oye | Fondo |
| --- | --- | --- |
| `tutorial_stomach_yes.wav` | Dos gruñidos de tripas: un crujido grave y lento, aire que se mueve y gorgoteos | La cabaña: un rumor grave |
| `tutorial_stomach_no.wav` | Nada (no se usa en el tutorial, pero cada valor necesita su audio) | Ídem |

**El Imbunche ya no dice "Matías"** (decisión de Benja, 10 de noviembre): la observación pasó de `called_name` a `baby_cry` ("¿Se oye un llanto?"), con sus textos, su regla y una frase nueva en su lore. Son borradores para corregir.

## Las voces de los amigos (`audio/sfx/`)

Suenan mientras el amigo escribe, como en Undertale. Desde el 10 de noviembre cada letra es **una sílaba murmurada ("mə") que llega por un micrófono barato**, ya no un pitido de consola. El chat les cambia la altura con cada letra. Tienen que durar muy poco, porque se repiten muchas veces por segundo.

| Archivo | Quién | Cómo suena | Dura |
| --- | --- | --- | --- |
| `voice_leon.wav` | León | Tono medio, vocal abierta | 0,05 s |
| `voice_gonzalo.wav` | Gonzalo | Grave y redondo | 0,066 s |
| `voice_agustin.wav` | Agustín | Agudo y nasal | 0,034 s |

Sin cambiar los archivos, se ajustan en `data/friends/*.tres`, en el Inspector, grupo **Voice**: `Voice Pitch`, `Voice Spread` y `Voice Every`. Su volumen es `Volume Db` del nodo `Voice` en `scenes/ui/chat_panel.tscn` (−8).

## La alarma de las entradas del PC (Plan 9.8: que suene a alarma)

Una entrada en alerta (una consulta, un accidente, una decisión o un video que espera) pita **cada medio segundo, desde el instante en que entra en alerta**, cada una con su propio ritmo, y su luz se enciende en rojo con el pitido (pedido de Benja, 12 de noviembre, después de probar la noche 1; antes pitaban juntas, una vez por segundo, en un acorde). Se callan durante Audio Sync y mientras suena un audio de un amigo.

| Archivo | Quién | Cómo suena | Dura |
| --- | --- | --- | --- |
| `alarm_leon.wav` | León | Un doble bip agudo, como un monitor | 0,27 s |
| `alarm_gonzalo.wav` | Gonzalo | Un zumbido grave y áspero, como un timbre viejo | 0,25 s |
| `alarm_agustin.wav` | Agustín | Un trino rápido entre 2 notas agudas | 0,25 s |

Suenan por el parlante del PC, a un RMS de −24 dB (como el aplauso de Audio Sync; la alarma de antes estaba a −34). Las recetas son `alarm_double_beep()`, `alarm_buzz()` y `alarm_trill()` en `make_sounds.py`, y su volumen es `ALARM_RMS`. El ritmo es `ALARM_PERIOD` en `scripts/ui/chat_entry.gd` (0,5 s).

## El aviso suave y el golpe de la ola (Plan 9.8)

| Archivo | Cuándo | Cómo suena | Dura |
| --- | --- | --- | --- |
| `chat_notify.wav` | Llega una línea que no es una emergencia a un chat que no se está mirando (a lo más uno cada 2 s) | Un "pop" suave de 2 notas que suben, a RMS −30 dB | 0,3 s |
| `wave_stinger.wav` | Empieza una ola | Un golpe grave con un acorde disonante que se apaga, a −18 LUFS | 2,2 s |

Las recetas son `chat_notify()` y `wave_stinger()` en `make_sounds.py`. Para generar solo estos: `/usr/bin/python3 tools/make_sounds.py alarm_leon alarm_gonzalo alarm_agustin chat_notify wave_stinger`.

## Respuestas del chat (Plan 9.10)

| Archivo | Cuándo | Cómo suena | Dura |
| --- | --- | --- | --- |
| `request_correct.wav` | Matías completa bien una consulta (la acción correcta) o un accidente | Dos notas de campanilla que suben (A5 y E6), suaves, a RMS −26 dB | 0,5 s |
| `photo_shutter.wav` | Matías elige la opción de la calavera (la de mayor riesgo, que da un video) | El golpe seco del espejo de una cámara y el doble clic de su obturador, a RMS −22 dB | 0,4 s |

Si el amigo decide solo (se acabó el tiempo), no suena ninguno. Las recetas son `request_correct()` y `photo_shutter()`; para generar solo estos: `/usr/bin/python3 tools/make_sounds.py request_correct photo_shutter`.

## La pantalla de victoria (S21aa): provisionales, para cambiar por sonidos de pueblos originarios

Benja busca sonidos de pueblos originarios para estos 5 (pedido del 28 de noviembre). Mientras tanto, los sintetiza `make_sounds.py` imitando instrumentos mapuche: el kultrún (el tambor de cuero sobre un cuenco de madera), las chapitas de plata de una trapelakucha y una trutruka lejana. Todos van por el canal "Efectos". Para cambiar uno, deja tu archivo en `audio/sfx/` **con el mismo nombre** (en `.wav`; si es `.ogg` o `.mp3`, avísale a Claude para cambiar la ruta en `scenes/ui/end_screen.tscn`) y avisa si dura distinto (`test/test_sounds.gd`).

| Archivo | Cuándo | Cómo suena hoy | Dura | Qué buscar |
| --- | --- | --- | --- | --- |
| `end_stat.wav` | Aparece cada línea del resumen (Tiempo, Espera, Vidas y Contenido) | Un golpe seco de kultrún, a −20 LUFS | 0,8 s | Un golpe de kultrún o de otro tambor de cuero |
| `end_tick.wav` | El valor de una línea sube contando: uno por número, como mucho cada 45 ms, con la altura un poco al azar | Una semilla que golpea dentro de una calabaza, muy breve, a RMS −32 dB | 0,05 s | Un solo golpe de una wada (sonajero de calabaza) o de semillas, muy corto |
| `end_pip.wav` | Se llena un rombo de los puntos de la nota; cada rombo suena un poco más agudo | Dos chapitas de plata que tintinean, a RMS −33 dB | 0,5 s | Una chapita de plata o un cascabel (kaskawilla), suave |
| `end_medal.wav` | Aparece el medallón de la nota, después de medio segundo de silencio | Dos golpes graves de kultrún y una lluvia de chapitas de plata que se apaga, a −17 LUFS | 3,2 s | Un golpe grave de kultrún con cascabeles o una trapelakucha que se sacude |
| `end_dawn.wav` | Al final, cuando aparecen lo que viene y los botones: el alivio | Una trutruka lejana que sube una quinta y se queda, sobre un zumbido grave, a −24 LUFS | 9 s | Una trutruka o una pifilka lejanas, o un canto suave; algo que diga "amaneció" sin ser alegre |

Al ganar, **el cuarto se calla** en 1,5 s (la música, el viento, el ambiente y la criatura), así que estos suenan solos. Para escuchar la secuencia completa: `C:\dev\capturas\s21aa\victoria_a.mp4`. Las recetas son `end_stat()`, `end_tick()`, `end_pip()`, `end_medal()` y `end_dawn()`; para generar solo estos: `/usr/bin/python3 tools/make_sounds.py end_stat end_tick end_pip end_medal end_dawn`.

## La criatura en la ventana

| Archivo | Dura | Cómo suena |
| --- | --- | --- |
| `creature_breathing_monster.ogg` | 59,4 s, en bucle | **Desde S21x** (pedido de Benja): la respiración de zombie que dejó Benja (`freesound_community-zombie-breathing-54693.mp3`, sus primeros 50 s), **6 semitonos más grave, un 15 % más lenta** (como de pulmones más grandes), con los agudos 9 dB más bajos sobre 1800 Hz y los graves 4 dB más altos bajo 160 Hz, para que suene menos a zombie y más a monstruo. Un compresor suave la deja pareja, para que detrás de un panel siempre se oiga algo. Cada visita empieza en un punto al azar del archivo, y su final empalma con su comienzo. |
| `scare_creature_breathing.wav` | 8 s, en bucle | **Ya no se usa** (era la respiración sintetizada): tres respiros pesados con un gruñido ronco al exhalar. Para volver a ella, en Godot: `scenes/desk/desk.tscn` > `Screamers` > `CreatureBreathing` > **Stream**. |
| `scare_creature_knocks.wav` | 7 s | Golpes en el vidrio en tres tandas, cada vez más fuertes, en los mismos segundos de siempre (0,6, 1,1, 2,9, 3,35, 3,8, 5,4, 5,8, 6,2 y 6,5). Entre la segunda y la tercera tanda, las garras raspan el vidrio. |

## La Mano y el flash (Plan 9.1)

| Archivo | Dura | Cómo suena |
| --- | --- | --- |
| `hand_snap_1.wav` y `hand_snap_2.wav` | 0,46 s | **Desde el 10-dic, 2 quiebres de hueso** (tu pedido: un par, no muchos, para que se reconozca la Mano): 2 quiebres del apio de ericnorcross81 (Freesound, CC0) con una copia más grave debajo y el eco corto del cuarto. Son los mismos quiebres que el primer y el tercer crujido de la levitación de León en la cinemática, que sube a tirones como la Mano. Se alternan en cada tirón (`audio/sfx/hand_snap.tres`, en orden: uno, el otro), con apenas un ±5 % de altura, sutiles (−26 LUFS) y a la derecha, con o sin el cuaderno. Los hace `tools/process_recordings.py`. Reemplazan al crujido sintetizado (`hand_creak.wav`, que se borró). |
| `phone_flash.wav` | 0,5 s | El clic doble del obturador de un celular, el zumbido agudo del flash que sube y un golpe de aire |

El volumen de los quiebres se ajusta en `Volume Db` del nodo `Hands/CreakSound` de `scenes/desk/desk.tscn`, y el del flash, en `Hands/FlashSound`.

## Screamers del escritorio

| Archivo | Dura | Cómo suena |
| --- | --- | --- |
| `scare_curtains.wav` | 1,2 s | La tela que roza y las argollas que corren por el fierro |
| `scare_window.wav` | 1,5 s | Una mano que golpea el vidrio y un chillido (un gruñido acelerado) |
| `scare_phone.wav` | 1,2 s | El celular que vibra tres veces sobre la madera |
| `scare_lights.wav` | 1,5 s | El zumbido de la corriente (50 Hz, como en Chile) que se corta y vuelve con chasquidos |
| `scare_slam.wav` | 0,5 s | El aire de las hojas, el golpe de la tapa y el escritorio que retumba |
| `scare_ink.wav` | 0,6 s | Algo húmedo que se aplasta y unas gotas que saltan |

## Ambiente y alucinaciones

| Archivo | Dura | Cómo suena |
| --- | --- | --- |
| `ambient_room.wav` | 24 s, en bucle, estéreo | El viento afuera, con ráfagas y un silbido por las rendijas, un zumbido eléctrico muy bajo, el ventilador del PC y la casa que cruje dos veces. Antes duraba 8 s y se notaba que se repetía. |
| `hallucination_knock.wav` | 1 s | Tres golpes de nudillos en la ventana |
| `hallucination_steps.wav` | 2 s | Pasos lentos sobre el piso de madera, en otra pieza, con una tabla que cruje |
| `hallucination_whisper.wav` | 2 s | Un susurro pegado al oído, sin palabras |
| `hallucination_scratch.wav` | 1,5 s | Uñas que raspan la madera, tres veces |
| `hallucination_door_knock.wav` | 1,85 s | **Desde S21x:** golpes en una puerta, la grabación de Benja (`soundreality-door-knock-175164.mp3`) con el volumen de los golpes en la ventana (-20 LUFS). Se suma a la lista (decisión de Benja). |
| `hallucination_breath_stinger.wav` | 6 s | **Desde S21x:** una respiración con eco que se apaga, el breath stinger de Benja (`freesound_community-breath-stinger1-96164.mp3`) hasta que su eco casi no se oye, a -22 LUFS, como el susurro y los pasos. |

Las alucinaciones también reusan `interference_static.wav` y `scare_phone.wav`. La lista está en `scenes/desk/desk.tscn` > `Screamers` > **Hallucination Sounds** (cada vez suena una al azar). Si empieza un audio de un amigo o una ronda de Audio Sync mientras suena una, se apaga en 0,3 s, sin cortarse de golpe (`HALLUCINATION_FADE` en `screamer_manager.gd`).

**El viento de las ráfagas** (S21w, pedido de Benja): `dragon-studio-cemetery-wind-467488.mp3`, que dejó Benja (12,6 s, estéreo, −16 LUFS). No lo genera `tools/make_sounds.py`. Suena mientras dura una ráfaga, en las noches y en el menú: empieza en un punto al azar del archivo, sube en 1 s y se apaga en los últimos 1,5 s, y se repite si la ráfaga dura más que el archivo (está importado en bucle). Va al canal `Wind`, que pasa por Ambiente (lo regula el volumen "Ambiente" de las opciones), a −13 dB (el nodo `Wind/WindSound`; queda en unos −29 LUFS, más fuerte que el ambiente del cuarto y más bajo que los screamers). **Con las cortinas cerradas se oye apagado** (decisión de Benja, 27 de noviembre): un pasa bajos en 200 Hz, que en 0,3 s baja el aullido del viento (está entre 350 y 500 Hz) y deja el rumor grave. No suena durante una ronda de Audio Sync ni un audio de un amigo. Para escucharlo sin jugar: `C:\dev\capturas\s21w\viento_abierto.mp3`, `viento_cerrado.mp3` y `viento_abierto_y_cerrado.mp3` (grabados del juego, se cierra a los 3 s). **Para cambiar el volumen:** en Godot, abre `scenes/desk/desk.tscn`, selecciona `Wind` > `WindSound` y cambia **Volume dB** en el Inspector (más cerca de 0 es más fuerte); en el menú es `scenes/menu/main_menu.tscn`, el mismo nodo. **Para que suene más o menos apagado:** selecciona `Wind` y cambia **Muffled Cutoff Hz** (más bajo, más apagado) o **Muffled Db** (lo baja además). **Cada cuánto sopla y cuánto dura:** `wind_gap` y `wind_loops` en `data/balance.tres` (grupo Viento).

## Las grabaciones procesadas (`tools/process_recordings.py`, S21x)

La respiración de la criatura, el golpe en la puerta y el stinger de las alucinaciones salen de las grabaciones de Benja con `tools/process_recordings.py`, que **no toca los originales**: recorta el tramo, ecualiza y deja cada uno en su sonoridad, igual que `make_sounds.py`. Desde el 10-dic hace también los 2 quiebres de la Mano (arriba) y **la música de las calmas** (`audio/music/calm.ogg`, abajo), de las grabaciones de Freesound de `audio/source/freesound/`. Para volver a generarlos (con el editor cerrado, y después volver a importar):

```bash
/usr/bin/python3 tools/process_recordings.py                              # todos
/usr/bin/python3 tools/process_recordings.py creature_breathing_monster   # solo la respiración
/usr/bin/python3 tools/process_recordings.py calm                         # solo la música de las calmas
```

**La música de las calmas** (10-dic, tu pedido: el zumbido de Matio888, bajo para no saturar, ecualizado y sin saltos de volumen): `audio/music/calm.ogg`, 74 s en bucle sin costura, del tramo de 10 a 88 s del original (el más parejo: después tiene barridos agudos sueltos). Casi toda su energía eran 2 notas graves (71 y 141 Hz) que a poco volumen retumban y tapan lo demás: se bajaron (−5 y −9 dB), se quitó lo que no se oye (bajo 50 Hz) y el brillo de arriba, y subieron un poco sus armónicos del medio, que son los que se oyen bajito. Un nivelador aplana sus oleadas (en ventanas de 3 s queda entre −33 y −30 LUFS, y nunca pasa de −29 en un instante) y un limitador le pone techo en −14 dBFS (sus picos quedan en −21). Queda en **−31 LUFS**: más fuerte que el ambiente del cuarto (unos −36) y más bajo que una ráfaga de viento (unos −26). Suena **solo en las calmas y el silencio**, con un fundido de 2 s; en las olas se apaga, porque todavía no hay pista para ellas (`wave.ogg`). **Para cambiar su volumen:** `CALM_LUFS` en `tools/process_recordings.py` (más cerca de 0, más fuerte) y volver a generarla; o, sin regenerar, el volumen "Ambiente" de las opciones (la música va en ese canal). `CALM_CEILING_DB` es el techo y `CALM_SWELL_RATIO`, cuánto se aplanan las oleadas.

**Qué tan grave suena la criatura** se cambia arriba del script: `MONSTER_SEMITONES` (-6; más negativo, más grave), `MONSTER_TEMPO` (0,85; más bajo, más lenta) y `MONSTER_HIGH_CUT_DB` (-9; más negativo, menos agudos). Para escuchar antes de elegir: `C:\dev\capturas\s21x\respiracion_zombie_original.mp3` (el original), `respiracion_monstruo.mp3` (la que quedó), `respiracion_monstruo_menos_grave.mp3` (-4 semitonos, 0,9, -7 dB) y `respiracion_monstruo_mas_grave.mp3` (-9 semitonos, 0,8, -11 dB). El archivo procesado va en bucle: si lo regeneras, revisa que su `.import` siga con `loop=true`.

## El menú (S21x, pedido de Benja)

El fondo del menú es una cinta VHS vieja (`shaders/vhs.gdshader`) y suena así. Todos van en el canal Effects (volumen "Efectos" de las opciones) y usan los archivos de Benja tal cual.

| Archivo | Cuándo | Cómo |
| --- | --- | --- |
| `freesound_community-vhs-glitch-84951.mp3` | En cada glitch corto (cada 4 a 10 s) | Suena un trozo al azar de 0,08 a 0,26 s, solo de donde el archivo tiene sonido (0 a 0,3 s y 1 a 1,27 s), y **se corta de golpe cuando la imagen se arregla** |
| `soundreality-glitch-effect-3-530928.mp3` | En cada glitch largo (cada 18 a 35 s) | Suena entera una de sus 6 ráfagas (de 1,5 a 1,9 s, separadas por silencios), mientras la imagen se descompone a tirones. A -16 dB, porque el archivo es muy fuerte (-10 LUFS) |
| `tanweraman-horror-ghost-breath-392363.mp3` | Una presencia (cada 15 a 30 s desde la anterior), 2 de cada 3 veces | Suena uno de sus 6 respiros con su eco (de 6,6 a 12,5 s), desde 1 s antes del respiro: el volumen sube suave en 2,5 s, como si se acercara, y baja suave hasta 0 al final, como si se alejara, mientras pasa de un lado al otro. Nunca se corta de golpe. A -3 dB |
| `freesound_community-breath-stinger1-96164.mp3` | Una presencia, 1 de cada 3 veces | Igual, con sus primeros 6 s y una subida de 1,2 s (su golpe está al principio). A 0 dB |

Medido en una grabación del menú: el glitch largo queda en unos -24 LUFS, la respiración y el stinger entre -24 y -30, y el trozo de VHS en unos -28, cerca del viento (-29). Para escuchar una muestra (con las esperas acortadas, así que pasa todo mucho más seguido que en el juego): `C:\dev\capturas\s21x\menu_sonidos_muestra.mp3`.

**Para ajustarlo en Godot:** abre `scenes/menu/main_menu.tscn` y selecciona `Vhs`. En el Inspector, los grupos **Glitch Corto**, **Glitch Largo** y **Respiración** tienen cada cuánto pasa cada cosa (x: lo menos, y: lo más, en segundos), cuánto dura, los tramos de cada archivo y qué tan seguido sale el stinger (`Stinger Chance`). El volumen de cada sonido es **Volume dB** de su nodo, hijo de `Vhs`: `ClipSound`, `BurstSound`, `GhostBreath` y `BreathStinger`.

## Audio Sync e interferencias

| Archivo | Dura | Cómo suena |
| --- | --- | --- |
| `sync_kick.wav` | 0,22 s | Un bombo, con el golpe de la maza |
| `sync_tick.wav` | 0,06 s | Un platillo cerrado |
| `sync_clap.wav` | 0,25 s | El aplauso del amigo, que llega por su celular |
| `sync_tap.wav` | 0,12 s | Los nudillos de Matías contra el escritorio de madera |
| `sync_success.wav` | 0,4 s | Cuatro notas que suben, con el timbre suave de un aparato viejo |
| `sync_fail.wav` | 0,44 s | Dos notas graves que bajan, ásperas |
| `sync_count.wav` | 0,13 s | La cuenta regresiva antes del turno de Matías («3», «2» y «1»; S22): un bip corto y seco del mixer en La (880 Hz), casi cuadrado y con los agudos limados. Cabe en la corchea más corta (0,17 s) |
| `sync_go.wav` | 0,34 s | El «YA» de la cuenta: el mismo bip una octava más alto, más largo y con un brillo encima |
| `interference_static.wav` | 3 s | Estática de radio con chasquidos, cortes y un silbido que se mueve |

**El volumen de los sonidos del mixer:** en Godot, abre `scenes/ui/mixer_view.tscn`, selecciona `Kick`, `Tick`, `Clap`, `Tap`, `Success`, `Fail`, `Count` (el «3», el «2» y el «1») o `Go` (el «YA») y cambia **Volume dB** en el Inspector (más cerca de 0 es más fuerte; `Count` y `Go` están en −3). Para cambiar un sonido, deja tu archivo en `audio/sfx/` con el mismo nombre o arrástralo al casillero **Stream**.

---

## La cinemática final (`docs/46`): las grabaciones de Benja y lo que sigue provisional

**Desde el 10-dic (S22, la versión 7), casi todo lo que más se oye son grabaciones de Freesound que buscó Benja**, y desde la versión 8 (ese mismo día), también el teclado, las cenizas de León, la puerta que golpea, las velas, el fuego del altar y **cada rayo de la tormenta**. Los originales están en `audio/source/freesound/` (Godot no los ve) y no se tocan: `tools/cinematics/cine_sounds.py` saca de cada uno el tramo que se usa, lo ecualiza, lo deja en bucle sin costura si suena de fondo y lo iguala de volumen (LUFS), y lo escribe en `audio/cinematics/` con el mismo nombre del provisional que reemplazó (o uno nuevo). Las licencias y los autores, en `audio/source/creditos.md`; los autores van en los créditos de la cinemática (`CINE_CREDITS_SOUND`). Lo que todavía no tiene grabación sigue siendo de Claude: lo genera `/usr/bin/python3 tools/make_sounds.py cine`, que ya no toca los que salen de las grabaciones.

**Para volver a generarlos** (desde la carpeta del proyecto, y después importar con `~/tools/godot-wsl.sh --headless --path "$PWD" --import` con el editor cerrado; uno nuevo que va en bucle necesita `edit/loop_mode=2` en su `.import`):

```bash
/usr/bin/python3 tools/cinematics/cine_sounds.py              # todos los de las grabaciones
/usr/bin/python3 tools/cinematics/cine_sounds.py cine_sea     # solo los que se nombran
```

Cada escena empieza callando lo anterior. El volumen de cada sonido está en su nodo (`final_cinematic.tscn`, `Sound/…`, que arma `tools/cinematics/build_final_cinematic.gd`), y cuándo suena, en la animación de su escena. Medido en el video v7, cada escena queda a menos de 1,5 dB de la v6, salvo los créditos, que ahora tienen música (-27 LUFS; antes, un zumbido a -33). En la v8, las escenas 1 a 3 y los créditos quedan igual que en la v7; la 4 sube 1,4 dB (las velas) y la 5, 1,5 dB (los rayos; sus últimos 3 s, 4 dB, hasta el estallido).

**Los rayos de la tormenta** (v8, tu pedido: que se oigan, los chicos breves y bajos y los grandes intensos) no van en la animación: los hace sonar el nodo `Sound/Storm` (`CineStormSound`, `scripts/cinematics/cine_storm_sound.gd`), que escucha a la tormenta de León y, **por cada rayo que nace, suena según su largo**: bajo 30 px, un **chispazo** (`cine_zap_1` a `_4`); de 30 a 62 px, el **chasquido** de un rayo (`cine_bolt_1` a `_3`); desde 62 px (los del final y los de la descarga), un **trueno** (`cine_thunder_1` y `_2`). Dentro de cada tipo, mientras más largo, más fuerte y más grave. Si nacen varios a la vez suena el más largo, y entre 2 del mismo tipo pasa un mínimo (0,05, 0,16 y 0,9 s), porque al final nacen cientos por segundo. En la escena 5 suenan unos 21 chispazos, 37 chasquidos y 4 truenos: en la calma, chispazos y algún chasquido; al subir León, de 2 a 6 chasquidos por segundo, y en los últimos 4 s, un trueno por segundo. Se apagan con el corte a negro. **Para ajustarlos,** en Godot, selecciona `Sound` > `Storm` en `final_cinematic.tscn`: **Zap/Bolt/Thunder Volume** (el volumen del rayo más corto y del más largo de cada tipo, en dB), **Bolt From** y **Thunder From** (desde qué largo cambia el tipo) y los **Gap** (cada cuánto puede sonar uno). Ojo: volver a correr el armador pisa lo que se cambie a mano ahí; dime los valores y los dejo en el armador.

### Con las grabaciones de Benja (`cine_sounds.py`)

| Archivo | Dónde suena | De qué sale y cómo se arregló |
| --- | --- | --- |
| `cine_rain.wav` | Escena 1 (la cabaña de día), en loop; vuelve en la escena 2, más baja (-11 dB): es lluvia oída desde adentro | La lluvia en las ventanas de InspectorJ, sin el retumbo grave de la grabación (casi el 80 % de su energía, bajo los 200 Hz), con las gotas un poco más claras. Bucle de 28,5 s |
| `cine_sea.wav` | Escena 2 (la entrada de la cueva), en loop | 4 olas grandes del original de felix.blume (10 minutos), unidas durante la resaca, para que revienten **en los segundos 3, 11 y 19, justo con la espuma**. Más graves y con menos espuma (está abajo del acantilado). Bucle de 24 s |
| `cine_wind.wav` | Escenas 2 y 3, en loop. En la escena 2, 3 dB más bajo que antes, para que mande el mar | **Tu viento** de Pixabay, en un bucle sin corte de 7,2 s con sus 2 ráfagas: el archivo sube desde el silencio y se apaga, así que repetido se cortaba casi 1 s cada 12,6 s (desde la v1). El juego sigue usando el original |
| `cine_wings.wav` | Escena 3: la sombra de León abre las alas | El primer aletazo del dragón de Brsjak, 3 semitonos más grave y más lento |
| `cine_wings_roof.wav` | Escena 3: el roce en el techo, en lo oscuro | 2 aletazos de las alas gigantes de shatterstars, apagados, como detrás de las vigas |
| `cine_wings_fall.wav` | Escena 3: el Piuchén se deja caer | Un aletazo gigante y el roce del dragón, que se apagan justo antes del golpe |
| `cine_pc_hit.wav` | Escena 3: el golpe al monitor | El golpe al vidrio (CC0) con su cuerpo grave y, 12 ms después, el vidrio que se rompe de C_Rogers |
| `cine_sparks.wav` | Escena 3: las chispas del monitor | Un chasquido con el golpe, un arco que zumba y **se corta en seco cuando muere la pantalla**, y 2 chispas sueltas en lo negro (mikiko850, con el zumbido grave de harrisonlace) |
| `cine_creak_1.wav` a `cine_creak_4.wav` | Escena 5: los 11 tirones con la cara tranquila, en un orden fijo que no repite seguido | 4 quiebres del apio de ericnorcross81 (lo clásico para huesos), con una copia más grave debajo y el eco de la caverna |
| `cine_crack_1.wav` a `cine_crack_4.wav` | Escena 5: los tirones con la cara asustada, en el silencio | Más violentos: el hueso de EvanBoyerman, los quiebres seguidos de samueleunimancer, los huesos de rydra_wong y un quiebre con huesos encima, 2 de ellos con un mordisco de carne debajo (MrPokephile). **Se cortan con el negro** (su eco dura más de 1 s) |
| `cine_crackle.wav` | Escena 5: la tormenta roja, en loop (muy baja desde que Matías sale de la roca; vuelve fuerte en los últimos 2 s) | La electricidad pareja de harrisonlace con arcos sueltos de la bobina de Tesla de Qvantor, de un lado y del otro. Bucle de 7,5 s |
| `cine_burst.wav` | Escena 5: el estallido, justo antes del corte | El golpe atronador de Artninja, que sube 0,45 s y revienta con la tormenta, con el chasquido del rayo de foad encima. Se oyen sus primeros 0,74 s |
| `cine_chant.wav` | Escena 5: el canto de los brujos, en loop | El coro de hombres de szegvari: muchas voces graves en un solo acorde, que respiran (el tramo antes de que cambie, a los 36 s). Bucle de 30,5 s |
| `cine_chant_low.wav` | Escena 5: el canto cambia de nota, más grave; se corta en seco cuando los brujos ven a Matías | El mismo coro 3 semitonos abajo (sin que las voces cambien de cuerpo), con el zumbido ritual de Matio888 debajo |
| `cine_chant_far.wav` | Escena 4: al fondo del túnel, sube al avanzar | El coro sin agudos y con el eco largo de la cueva |
| `cine_neck_crack.wav` | Escena 1: León levanta la cabeza (v8, tu pedido: breve y leve) | 2 crujidos chicos de los huesos de rydra_wong, sin graves, con el eco corto de la cabaña |
| `cine_typing.wav` | Escena 3: Matías escribe, en loop | **Las 3 teclas de MattRuthSound**, alternadas sin repetir la misma 2 veces seguidas, a la velocidad de alguien que escribe: ráfagas de 2 a 7 teclas cada 0,08 a 0,17 s, la barra espaciadora (una tecla más grave) entre palabras y alguna pausa. Cada tecla con su volumen y su altura. Bucle de 4 s |
| `cine_ash.wav` | Escena 3: León se hace ceniza en su silla | El arroz que cae de julesibulesi, sin el retumbo del embudo: empieza cuando León se deshace y la ceniza sigue cayendo 1,5 s más |
| `cine_candle_out.wav` | Escena 3: la vela de la cabaña se apaga sola | Las llamas de Zeinel-2-and-Hope-sounds-3, que chisporrotean y se mueren, un poco más graves |
| `cine_door_bang.wav` | Escena 3: la puerta que queda golpeando, en loop | **La puerta del clóset de steeltowngaming**, en un bucle de 3,22 s que calza con la animación de la puerta: el portazo cuando se cierra del todo y un golpe más suave cuando casi se cierra (a los 1,68 s) |
| `cine_door_creak.wav` | Escena 3: debajo de la puerta, bajo, en loop | Las bisagras de Wavewire, en el mismo bucle de 3,22 s: crujen cuando la puerta se abre y cuando vuelve a abrirse |
| `cine_candle.wav` | Escena 4: cada vela del túnel que se enciende | Un chasquido y el soplo de las llamas que prenden (dura menos que lo que tarda la vela siguiente) |
| `cine_fire.wav` | Escena 5: el fuego del altar, en loop bajo el canto | La grabación de las llamas dura 4 s: el bucle de 8 s se teje con trozos de sus llamas que se solapan, con sus chasquidos repartidos encima. Era muy baja (−61 LUFS) y se subió |
| `cine_zap_1.wav` a `cine_zap_4.wav` | Escena 5: los rayos chicos | 3 arcos sueltos de la bobina de Tesla de Qvantor (de uno, 2 y 3 chispazos) y un chispazo de mikiko850, de menos de 0,15 s |
| `cine_bolt_1.wav` a `cine_bolt_3.wav` | Escena 5: los rayos medianos | El primer desgarro de los rayos de verdad de **csengeri** (2) y de **foad**, casi sin trueno, con un chispazo encima al comienzo |
| `cine_thunder_1.wav` y `cine_thunder_2.wav` | Escena 5: los rayos grandes | Los 2 rayos enteros (foad y csengeri), con su golpe y el comienzo del retumbo que llena el salón, en estéreo |
| `cine_credits_music.wav` | Los créditos; se apaga con el último crédito | **La que elegiste** (`[credits]`, humanfobia), desde su comienzo: sus primeros 15 s son un zumbido grave (el guion pide "silencio, apenas un zumbido grave") y después entra la percusión. Reemplaza al zumbido (`cine_drone`) y al canto lejano de los créditos |

**Las que no se usaron** (están en `audio/source/freesound/` por si las quieres): el crujido de Afilion (muy bajo), el de mickfire (No comercial), la tribu de Thanra (el guion pide una sola nota sostenida, sin ritmo) y el canto tibetano (No comercial; el coro de szegvari es CC0 y calza con el guion).

**Ojo con la licencia:** la música de los créditos es **No comercial** (CC BY-NC), y el estallido de Artninja usa un sonido No comercial. Sirven mientras KALKU sea gratis; si se vende, hay que cambiarlos (`audio/source/creditos.md`).

### Siguen provisionales (Claude, `make_sounds.py cine`)

| Archivo | Dónde suena | Cómo es |
| --- | --- | --- |
| `cine_pc_on.wav` | Escena 1: Matías enciende el PC | El ventilador que arranca y un bip (te gusta como está, 10-dic) |
| `cine_chair_fall.wav` | Escena 3: la silla de Matías cae en lo negro | Madera que golpea el piso |
| `cine_drips.wav` | Escena 4 (el túnel), en loop | Gotas en la roca, con eco |
| `voice_matias.wav` | **No se usa desde la v3** (sin diálogo) | Un murmullo grave |

**Se reusan del juego:** `phone_flash.wav` (la linterna del celular), `scare_slam.wav` (la puerta que se cierra en la escena 1, cuando salen Gonzalo y Agustín; la puerta del clóset podría reemplazarlo también, si quieres) y el aviso del chat (`chat_notify.wav`, 3 veces en la escena 3). Desde la v7, los tirones de la levitación ya no usan el crujido de la Mano; desde la v8, la Mano usa 2 de sus quiebres.

### Lo que falta buscar (pedido a Benja, 10-dic)

Lo mismo de antes: déjalos en `audio/` (o en `audio/source/freesound/`) y yo los proceso con `cine_sounds.py`. CC0 o CC BY, sin palabras. Los términos de búsqueda, en el desglose de abajo. Desde la v8 ya están el teclado, las cenizas, las velas, el fuego y la puerta que golpea.

| Prioridad | Qué | Dónde |
| --- | --- | --- |
| ★★ | **Las goteras** de una cueva, con eco, en loop | Escena 4 |
| ★★ | **La silla que cae** al piso de madera | Escena 3 |
| ★ | Pasos (en madera, en roca mojada, corriendo), Matías sin aire, el clic de la linterna | Escenas 1 a 4 |

### El desglose de la cinemática para buscar online (pedido de Benja, 9-dic)

Lo marcado con ✅ ya está con las grabaciones de Benja (10-dic).

#### Música

El guion no pide música: **el canto de los brujos es la música** de las escenas 4, 5 y los créditos, y el zumbido de los créditos la cierra.

| Prioridad | Qué buscar | Dónde suena | Duración y loop | Cómo tiene que ser | Términos de búsqueda |
| --- | --- | --- | --- | --- | --- |
| ★★★ ✅ | **El canto de los brujos** (`cine_chant`) | Escena 5 entera, hasta que los brujos ven a Matías. De él salen también el canto más grave (`cine_chant_low`, cuando cambia de nota) y el lejano (`cine_chant_far`, escena 4 y créditos) | 30 s o más, en loop | Muchas voces masculinas graves sosteniendo **una sola nota**, sin palabras ni melodía, que respiran a destiempo. Se corta en seco: mejor sin reverberación larga | `low male choir drone`, `monks chant drone`, `ritual chant low voices`, `throat singing drone`, `gregorian drone` |
| ★★ ✅ | El zumbido de los créditos (`cine_drone`; lo reemplazó la música) | Los créditos (47 s), se apaga al final | 20 s o más, en loop | Casi nada: un aire grave que vibra | `dark ambient drone`, `low drone horror`, `sub bass rumble loop` |
| ★ ✅ | Una música para los créditos | Los créditos, debajo del canto lejano | 45 s | Solo si quieres: algo lento y mínimo (un piano o un cello grave) | `sad horror piano`, `dark cello ambient` |

#### Escena 1: la cabaña, de día

| Prioridad | Qué buscar | Momento | Duración y loop | Cómo tiene que ser | Términos de búsqueda |
| --- | --- | --- | --- | --- | --- |
| ★★★ ✅ | La lluvia (`cine_rain`) | Toda la escena (43 s) y la escena 2 | 30 s o más, en loop | Lluvia oída desde adentro de una cabaña de madera: en el techo y en la ventana | `rain on wooden roof interior`, `rain cabin interior`, `rain on window inside` |
| ★★ | La puerta que se cierra (hoy, el portazo de un screamer del juego) | Gonzalo y Agustín salen | 1 a 2 s | Una puerta de madera que se cierra firme, sin golpe de susto | `wooden door close`, `cabin door shut` |
| ★★ | El PC que se enciende (`cine_pc_on`) | Matías enciende el PC | 2 a 3 s | El ventilador que arranca y un bip | `computer startup fan`, `pc power on`, `old computer boot` |
| ★ | Pasos en el piso de madera | Cuando caminan (hoy no hay pasos) | Unos pasos sueltos | Zapatillas en tablas que crujen | `footsteps wooden floor`, `footsteps creaky floor` |

#### Escena 2: la entrada de la cueva

| Prioridad | Qué buscar | Momento | Duración y loop | Cómo tiene que ser | Términos de búsqueda |
| --- | --- | --- | --- | --- | --- |
| ★★★ ✅ | El mar contra las rocas (`cine_sea`) | Toda la escena (22 s) | 30 s o más, en loop | Olas que revientan abajo, sin verse, de noche: graves y con espuma | `waves crashing rocks`, `sea cliff waves night`, `ocean waves rocky shore` |
| — | El viento | Escenas 2 y 3 | Ya está | El tuyo de pixabay (`dragon-studio-cemetery-wind`) | — |
| ★ | Pasos en roca mojada | Cuando suben por el sendero | Unos pasos | Zapatillas en roca y grava mojada | `footsteps wet rocks`, `footsteps gravel wet` |

#### Escena 3: la cabaña, de noche

| Prioridad | Qué buscar | Momento | Duración y loop | Cómo tiene que ser | Términos de búsqueda |
| --- | --- | --- | --- | --- | --- |
| ★★ | El teclado (`cine_typing`) | Matías escribe (los primeros 3,6 s) | 10 s o más, en loop | Un teclado de PC común, tecleo parejo | `keyboard typing`, `typing on keyboard loop` |
| ★★★ ✅ | Las alas de cuero (`cine_wings`) | La sombra abre las alas, el roce en el techo y la caída del Piuchén | 2 s | 2 o 3 aletazos grandes y secos, de cuero, no de plumas | `leather wings flap`, `bat wings flapping`, `dragon wings flap` |
| ★★ | León se deshace (v4; hoy, sin sonido propio: las alas suenan a los 0,3 s) | León se para de espaldas y se deshace con su animación disappear | 1 s | Un siseo de ceniza o arena que se dispersa en el aire, muy bajo | `dust disintegrate`, `ash dissolve`, `sand scatter whoosh` |
| ★★ | La vela que se apaga (`cine_candle`) | La vela se apaga sola | Menos de 1 s | Un soplo corto, sin nadie que sople | `candle blow out`, `candle extinguish`, `flame snuff` |
| ★★★ ✅ | El golpe al monitor (`cine_pc_hit`) | El Piuchén cae sobre el escritorio | 1 s | Un golpe sordo en la madera y el vidrio que se raja | `monitor smash`, `glass crack hit`, `tv screen break` |
| ★★ ✅ | Las chispas (`cine_sparks`) | El monitor roto | 1 a 2 s | Chasquidos eléctricos y un zumbido que se corta | `electric sparks short circuit`, `electrical spark crackle` |
| ★★ | La silla que cae (`cine_chair_fall`) | En lo negro, la silla de Matías cae | 1 s | Una silla de madera que golpea el piso y rebota | `wooden chair fall`, `chair falling over` |
| ★ | La linterna del celular (hoy, la del juego) | Matías la prende y la apaga | Un clic | Un clic suave de celular | `phone flashlight click`, `smartphone click` |
| ★★ | La puerta que golpea con el viento (`cine_door_bang`) | Matías huye y la puerta queda abierta | 10 s o más, en loop | Portazos irregulares de una puerta suelta | `door banging in wind`, `door slamming wind loop` |
| ★ | Matías corre | Corre hacia la puerta | 2 s | Pasos rápidos en madera | `running footsteps wooden floor` |

#### Escena 4: el túnel

| Prioridad | Qué buscar | Momento | Duración y loop | Cómo tiene que ser | Términos de búsqueda |
| --- | --- | --- | --- | --- | --- |
| ★★ | Las goteras (`cine_drips`) | Toda la escena (35 s) | 20 s o más, en loop | Gotas sueltas en una cueva, con eco | `cave water drips`, `dripping cave ambience` |
| ★★ | Las velas que se encienden (hoy, el mismo soplo de la vela que se apaga) | Las 8 velas, una tras otra | Menos de 1 s | Una llama que prende sola: un "fuuf" suave | `candle ignite`, `flame whoosh soft`, `fire ignite small` |
| ★ | Matías sin aire | Entra corriendo y se detiene a escuchar | 3 a 5 s | Una respiración agitada de hombre joven, sin voz | `heavy breathing scared`, `out of breath male` |

#### Escena 5: el salón del ritual

| Prioridad | Qué buscar | Momento | Duración y loop | Cómo tiene que ser | Términos de búsqueda |
| --- | --- | --- | --- | --- | --- |
| ★★★ | El canto | Ver "Música", arriba | | | |
| ★★ | El fuego del altar (`cine_fire`) | Bajo el canto, hasta que los brujos ven a Matías | 10 s o más, en loop | Un fuego bajo que crepita, sin rugido | `fire crackling small`, `campfire crackle loop` |
| ★★★ ✅ | Los crujidos de la levitación (hoy, el crujido de la Mano) | Cada tirón de León (unos 25) | Menos de 1 s, **3 o 4 distintos** | Algo que se estira y cruje: huesos, cuerdas, cuero | `bone crack`, `rope creak stretch`, `bones cracking`, `body twist crunch` |
| ★★★ ✅ | La tormenta roja (`cine_crackle`) | Desde que Matías sale de la roca; vuelve fuerte en los últimos 2 s | 10 s o más, en loop | Rayos chicos y chasquidos eléctricos, como una bobina de Tesla | `electric arc crackle`, `tesla coil`, `static electricity crackle loop` |
| ★★★ ✅ | El estallido (`cine_burst`) | Los rayos estallan justo antes del corte a negro | 1 a 2 s (se corta a los 0,3 s del golpe) | Un trueno muy cerca, o un rayo que cae al lado | `thunder crack close`, `lightning strike`, `electric explosion` |

#### Las voces

Desde la v3 la cinemática no tiene diálogo, así que no suena ninguna voz. Si el diálogo vuelve: las voces de los amigos son las del juego (sus murmullos), y la de Matías (`voice_matias`) es un murmullo de Claude, más grave que el de los amigos, que se puede hacer con una grabación tuya (una vocal sostenida y murmurada, sin palabras).

## Faltan (todavía no existen)

Son del Plan 10 (sonido y pulido):

- Cuando llega un video y cuando se recibe.
- Los clics del menú, de los botones y del chat.
- La música del menú principal (desde S21x tiene viento, glitches y respiraciones, pero no música).
- **La música de las olas** (Plan 9.8, la consigue Benja): `audio/music/wave.ogg` (tensa, para las olas). **La de las calmas ya está** (10-dic: el zumbido de Matio888, `calm.ogg`; ver "Las grabaciones procesadas"), así que hoy las olas suenan sin música. Que se pueda repetir sin corte, de 1 a 3 minutos, con una licencia que permita publicar el juego (CC0 o CC BY; anota de dónde sale en `audio/source/creditos.md`). Si la dejas en `audio/` o en `audio/source/freesound/`, la proceso como la de las calmas (bajo, ecualizada y pareja); si la dejas ya lista como `audio/music/wave.ogg`, el escritorio la encuentra solo y cambia entre las 2 con un fundido de 2 s. Van en el volumen "Ambiente" de las opciones.
- La pantalla final al perder una noche (ganarla, también la noche 5, tiene sus sonidos provisionales desde S21aa, arriba).
- Los pasos de los amigos, si los quieres.
- ~~**La cinemática final**~~: hecha el 9-dic (sección "La cinemática final", arriba), con sonidos provisionales de Claude.
