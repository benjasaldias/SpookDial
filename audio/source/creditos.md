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
