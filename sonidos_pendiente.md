# Sonidos

Todos los sonidos del juego, dónde suena cada uno y qué falta. Actualizado el 28 de noviembre de 2026 (sesión S21aa).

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
| `hand_creak.wav` | 0,45 s | Algo que se retuerce: un crujido grave de tendones, dos chasquidos de nudillos y un roce húmedo. Suena en cada tirón de la Mano, sutil (−26 LUFS) y a la derecha, con o sin el cuaderno: tú pediste que se pudiera notar aunque el cuaderno la tape. |
| `phone_flash.wav` | 0,5 s | El clic doble del obturador de un celular, el zumbido agudo del flash que sube y un golpe de aire |

El volumen del crujido se ajusta en `Volume Db` del nodo `Hands/CreakSound` de `scenes/desk/desk.tscn`, y el del flash, en `Hands/FlashSound`.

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

La respiración de la criatura, el golpe en la puerta y el stinger de las alucinaciones salen de las grabaciones de Benja con `tools/process_recordings.py`, que **no toca los originales**: recorta el tramo, ecualiza y deja cada uno en su sonoridad, igual que `make_sounds.py`. Para volver a generarlos (con el editor cerrado, y después volver a importar):

```bash
/usr/bin/python3 tools/process_recordings.py                              # los 3
/usr/bin/python3 tools/process_recordings.py creature_breathing_monster   # solo la respiración
```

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

## Faltan (todavía no existen)

Son del Plan 10 (sonido y pulido):

- Cuando llega un video y cuando se recibe.
- Los clics del menú, de los botones y del chat.
- La música del menú principal (desde S21x tiene viento, glitches y respiraciones, pero no música).
- **La música de la noche** (Plan 9.8, la consigue Benja): `audio/music/calm.ogg` (eerie, para el silencio y las calmas) y `audio/music/wave.ogg` (tensa, para las olas). Que se puedan repetir sin corte, de 1 a 3 minutos, en Ogg Vorbis, con una licencia que permita publicar el juego (CC0 o similar; anota de dónde salen en `audio/source/creditos.md`). Basta con dejarlas ahí con esos nombres: el escritorio las encuentra solo y cambia entre las 2 con un fundido de 2 s. Van en el volumen "Ambiente" de las opciones.
- La pantalla final al perder una noche (ganarla, también la noche 5, tiene sus sonidos provisionales desde S21aa, arriba).
- Los pasos de los amigos, si los quieres.
- **La cinemática final** (1-dic; guion en "KALKU — Guion de la cinemática final", https://claude.ai/artifact/XaJKSJcr7DFopaZp65Bb6h): lluvia, mar contra las rocas, el roce de alas del Piuchén, el golpe y las chispas del PC, la puerta que golpea con el viento, el canto de los brujos (muchas voces graves en una nota, que cambia y se corta de golpe), un crujido por cada tirón de la levitación de León y el zumbido grave de los créditos.
