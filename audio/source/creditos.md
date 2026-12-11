# Grabaciones usadas en los sonidos

Casi todos los sonidos del juego se sintetizan con `tools/make_sounds.py`. Estas cinco grabaciones son la excepción: la síntesis no logra un gallo, una oveja, una guagua ni un gruñido creíbles. Todas son de **dominio público o CC0**, así que no obligan a dar crédito. Igual se nombran aquí, y conviene ponerlas en los créditos del juego (Plan 10).

Las bajó Claude de Wikimedia Commons el 10 de noviembre de 2026. Junto a cada archivo hay un `.json` con su ficha completa. Godot no ve esta carpeta (`.gdignore`).

| Archivo | Dónde suena | Licencia | Autor | Origen |
| --- | --- | --- | --- | --- |
| `small_rooster_crowing.ogg` | El gallo del Basilisco (`basilisco_crows_*`), apagado como si cantara bajo el piso | Dominio público | alys (pdsounds.org) | [Commons](https://commons.wikimedia.org/wiki/File:Small_rooster_crowing.ogg) |
| `sheep_bleating.ogg` | Los balidos que lloran de La Calchona (`calchona_bleat_tone_weeping`), más graves y temblando | Dominio público | earthcalling (pdsounds.org) | [Commons](https://commons.wikimedia.org/wiki/File:Sheep_bleating.ogg) |
| `crying_newborn_baby.ogg` | El llanto de guagua del Imbunche (`imbunche_baby_cry_yes`), lejos, en la cueva | CC0 | the_yura (Freesound) | [Commons](https://commons.wikimedia.org/wiki/File:Crying_newborn_baby.ogg) |
| `monster_growls.ogg` | Los gruñidos del Imbunche (`imbunche_baby_cry_*`) y el chillido de la figura de la ventana (`scare_window`), acelerado | Dominio público | stilgar (pdsounds.org) | [Commons](https://commons.wikimedia.org/wiki/File:Monster_growls.ogg) |
| `monster_growls_2.ogg` | El gruñido ronco al exhalar de la criatura de la ventana (`scare_creature_breathing`), más lento | Dominio público | stilgar (pdsounds.org) | [Commons](https://commons.wikimedia.org/wiki/File:Monster_growls_2.ogg) |

Para reemplazar una, deja el archivo nuevo con el mismo nombre y vuelve a correr `tools/make_sounds.py`: los tramos que se usan están en el código (los segundos de inicio y fin).

## Sonidos que dejó Benja

No pasan por `tools/make_sounds.py`. Los que el juego usa recortados, con otro volumen o, en el caso de la respiración de la criatura, más graves, salen de `tools/process_recordings.py` (S21x), que deja el original sin tocar y escribe el resultado en `audio/sfx/` con otro nombre.

| Archivo | Dónde suena | Licencia | Autor | Origen |
| --- | --- | --- | --- | --- |
| `audio/sfx/dragon-studio-cemetery-wind-467488.mp3` | El viento de las ráfagas (S21w), en las noches y en el menú | Licencia de contenido de Pixabay: gratis, sin obligación de dar crédito | Dragon Studio | Pixabay (lo confirmó Benja el 27 de noviembre; su número es el 467488) |
| `audio/sfx/freesound_community-vhs-glitch-84951.mp3` | El menú (S21x): un trozo breve en cada glitch corto | **Por confirmar.** Por el nombre, de Pixabay, cuya licencia no obliga a dar crédito | freesound_community, según el nombre | **Por confirmar** (Benja); su número sería el 84951 |
| `audio/sfx/soundreality-glitch-effect-3-530928.mp3` | El menú (S21x): una de sus 6 ráfagas en cada glitch largo | **Por confirmar.** Por el nombre, de Pixabay | SoundReality, según el nombre | **Por confirmar** (Benja); 530928 |
| `audio/sfx/tanweraman-horror-ghost-breath-392363.mp3` | El menú (S21x): la respiración que se acerca y se aleja | **Por confirmar.** Por el nombre, de Pixabay | tanweraman, según el nombre | **Por confirmar** (Benja); 392363 |
| `audio/sfx/freesound_community-breath-stinger1-96164.mp3` | El menú (S21x), tal cual, y las alucinaciones, recortado a 6 s (`hallucination_breath_stinger.wav`) | **Por confirmar.** Por el nombre, de Pixabay | freesound_community, según el nombre | **Por confirmar** (Benja); 96164 |
| `audio/sfx/freesound_community-zombie-breathing-54693.mp3` | La respiración de la criatura de la ventana (`creature_breathing_monster.ogg`): sus primeros 50 s, 6 semitonos más grave, más lenta y con menos agudos | **Por confirmar.** Por el nombre, de Pixabay | freesound_community, según el nombre | **Por confirmar** (Benja); 54693 |
| `audio/sfx/soundreality-door-knock-175164.mp3` | Las alucinaciones (`hallucination_door_knock.wav`), con el volumen de los golpes en la ventana | **Por confirmar.** Por el nombre, de Pixabay | SoundReality, según el nombre | **Por confirmar** (Benja); 175164 |
| `audio/sfx/freesound_community-footsteps_hallway-6417.mp3` | Los pasos de La Viuda (`viuda_heels_slow` y `viuda_heels_fast`, de 25 a 30 s, el rápido al doble), con `tools/make_sounds.py` | **Por confirmar.** Por el nombre, de Pixabay | freesound_community, según el nombre | **Por confirmar** (Benja); 6417 |
| `audio/sfx/freesound_community-wet-steps-on-liquid-and-dirt-59506.mp3` | Los pasos en el barro del Trauco (`trauco_ground_muddy`, sus primeros 3 s), con `tools/make_sounds.py` | **Por confirmar.** Por el nombre, de Pixabay | freesound_community, según el nombre | **Por confirmar** (Benja); 59506 |

## Música del tráiler (S21y)

Las dos pistas que dejó Benja en `audio/music/` para el tráiler de KALKU. El juego no las usa (busca `calm.ogg` y `wave.ogg`). `tools/trailer/edl.py` reordena el coro por sus frases y usa el soundscape solo en sus graves.

| Archivo | Dónde suena | Licencia | Autor | Origen |
| --- | --- | --- | --- | --- |
| `audio/music/tomas_herudek-creepy-female-choir-singing-amp-breathing-247697.mp3` | La música del tráiler: un coro de mujeres con respiraciones | Licencia de contenido de Pixabay, según el nombre: gratis, sin obligación de dar crédito. **Guardar su certificado de licencia** por si YouTube reclama (Content ID) | tomas_herudek | Pixabay, número 247697 (**por confirmar**, Benja) |
| `audio/music/universfield-dark-horror-soundscape-345814.mp3` | Debajo del comienzo y del cuarto en el tráiler, solo sus graves | Igual que el anterior | Universfield | Pixabay, número 345814 (**por confirmar**, Benja) |

## Grabaciones de Freesound para la cinemática final (S22, 10 de diciembre de 2026)

Las buscó Benja con el desglose de `sonidos_pendiente.md` y las dejó en `audio/`; Claude las movió a `audio/source/freesound/` (Godot no ve esta carpeta, así que no las importa) con su nombre original, que empieza con su número de Freesound. **No se tocan:** `tools/cinematics/cine_sounds.py` recorta, ecualiza y deja en su sonoridad lo que usa la cinemática, en `audio/cinematics/`. Las licencias las leyó Claude en la página de cada una (`https://freesound.org/s/<número>/`) el 10 de diciembre.

- **CC0:** no obliga a nada. **CC BY:** hay que nombrar al autor; van en los créditos de la cinemática (`CINE_CREDITS_SOUND`). **CC BY-NC (No comercial):** solo sirven mientras KALKU no se venda ni gane dinero; si se vende, hay que reemplazarlas.
- **El original del mar (170 MB) no va a git** (GitHub no acepta archivos de más de 100 MB; está en `.gitignore`). Si se pierde, se vuelve a bajar de su página.

| Número y archivo | Dónde suena | Licencia | Autor |
| --- | --- | --- | --- |
| 346642 `rain-on-windows-interior-a.wav` | La lluvia (`cine_rain`), escenas 1 y 2 | CC BY 4.0 | InspectorJ |
| 411509 `waves-crashing-on-the-rocks-in-veracruz.wav` | El mar (`cine_sea`), escena 2: 4 olas del original | CC0 | felix.blume |
| 483095 `dragon_wing.wav` | La sombra abre las alas (`cine_wings`) y la caída del Piuchén (`cine_wings_fall`) | CC BY 4.0 | Brsjak |
| 572216 `giant-wings-flapping.mp3` | El roce en el techo (`cine_wings_roof`) y la caída (`cine_wings_fall`) | CC0 | shatterstars |
| 418194 `hard-glass-impact.wav` | El golpe al monitor (`cine_pc_hit`) | CC0 | deleted_user_3656686 (cuenta borrada) |
| 203368 `glass-shattering-hit_01.ogg` | Los trozos del vidrio (`cine_pc_hit`) | CC0 | C_Rogers |
| 849772 `electric-sparks.wav` | Las chispas del monitor (`cine_sparks`), un chispazo de los rayos chicos (`cine_zap_3`) y el que va encima de los chasquidos (`cine_bolt_1` a `_3`) | CC BY 4.0 | mikiko850 |
| 871766 `elecarc_sparking-electricity-bed.wav` | El zumbido de las chispas (`cine_sparks`) y la tormenta roja (`cine_crackle`) | CC0 | harrisonlace |
| 881275 `tesla-coil-arc.wav` | Los arcos de la tormenta roja (`cine_crackle`) y 3 chispazos de los rayos chicos (`cine_zap_1`, `_2` y `_4`) | CC0 | Qvantor |
| 574752 `bone-breaks-celery-snaps.aiff` | Los 4 crujidos con la cara tranquila (`cine_creak_1` a `_4`) y uno con la asustada (`cine_crack_4`). **En el juego:** los 2 quiebres de la Mano (`audio/sfx/hand_snap_1` y `_2`, con `tools/process_recordings.py`) | CC0 | ericnorcross81 |
| 369601 `bone-crunchcrack-2-mixed.wav` | Crujido con la cara asustada (`cine_crack_1`) | CC BY 3.0 | EvanBoyerman |
| 578874 `bonesnaping.mp3` | Crujido con la cara asustada (`cine_crack_2`) | CC0 | samueleunimancer |
| 621977 `multiple-bones-cracking.wav` | Crujidos con la cara asustada (`cine_crack_3` y `_4`) y el cuello de León en la escena 1 (`cine_neck_crack`) | CC0 | rydra_wong |
| 155973 `zombie-flesh-bites.mp3` | La carne debajo de 2 crujidos (`cine_crack_1` y `_4`) | CC0 | MrPokephile |
| 826627 `custom_powerful_thunderous_speed_boost_09152025.wav` | El estallido (`cine_burst`): la subida y el golpe | CC BY 4.0, pero **su autor dice que usó un sonido CC BY-NC** (610972, de newlocknew): tratarlo como No comercial | Artninja |
| 243614 `thunderstorm-lightning-strike.wav` | El chasquido del rayo en el estallido (`cine_burst`), un chasquido de los rayos medianos (`cine_bolt_3`) y un trueno de los grandes (`cine_thunder_1`) | CC0 | foad |
| 619558 `myst-men-choir-dark-atmo-drone-thriller-mood-cinematic.wav` | El canto de los brujos (`cine_chant`), el más grave (`cine_chant_low`) y el lejano (`cine_chant_far`) | CC0 | szegvari |
| 793490 `ritual-of-the-damned-atmosphere.mp3` | El peso grave del canto más grave (`cine_chant_low`). **En el juego:** la música de las calmas (`audio/music/calm.ogg`, con `tools/process_recordings.py`) | CC BY 4.0 | Matio888 |
| 505432 `[credits]…witches-ritual-invocation.mp3` | La música de los créditos (`cine_credits_music`) | **CC BY-NC 4.0** | humanfobia |
| 185147 `bone-crack.wav` | No se usa (muy bajo; los otros crujidos alcanzan) | CC BY 4.0 | Afilion |
| 326415 `bone-breaking-realistic-breaking-bone-crack-sfx.wav` | No se usa | CC BY-NC 4.0 | mickfire |
| 434359 `close-lightning-strike-2018-07-07.wav` | 2 chasquidos de los rayos medianos (`cine_bolt_1` y `_2`) y un trueno de los grandes (`cine_thunder_2`), desde la versión 8 | CC0 | csengeri |
| 245448 `tribe-of-savage-creatures.wav` | No se usa (el guion pide una sola nota sostenida, sin ritmo) | CC0 | Thanra |
| 262709 `xxl-remix-of-15362__djgriffin__tibetan-chant-1.flac` | No se usa (el coro de szegvari es CC0 y calza con el guion) | CC BY-NC 4.0 (remezcla de 15362, de djgriffin, también CC BY-NC) | Timbre |

**Las de la versión 8** (las dejó Benja el 10 de diciembre, después de ver la versión 7; Claude leyó sus licencias ese día):

| Número y archivo | Dónde suena | Licencia | Autor |
| --- | --- | --- | --- |
| 561697, 561698 y 561699 `keyboard-computer-mechanical-typing-individual-keys-…-008`, `-007` y `-006 (1).wav` | El tecleo de Matías (`cine_typing`), escena 3: las 3 teclas alternadas | CC BY 4.0 | MattRuthSound |
| 70099 `ricetrickle.wav` | León se hace ceniza (`cine_ash`), escena 3 | CC BY 4.0 | julesibulesi |
| 791151 `fire-flames.wav` | Las velas del túnel (`cine_candle`), la vela de la cabaña que se apaga (`cine_candle_out`) y el fuego del altar (`cine_fire`) | CC0 | Zeinel-2-and-Hope-sounds-3 |
| 537737 `closet-door-close-01.wav` | La puerta que queda golpeando (`cine_door_bang`), escena 3 | CC0 | steeltowngaming |
| 813652 `wooddoor_creak_03.wav` | Las bisagras de esa puerta (`cine_door_creak`) | CC BY 4.0 | Wavewire |

**El viento de las escenas 2 y 3** sigue siendo el de Benja (`audio/sfx/dragon-studio-cemetery-wind-467488.mp3`), en un bucle sin corte que hace el mismo script (`cine_wind`).
