# Resumen de sesiones — Spook Dial

La entrada más reciente va arriba, y sus listas de pendientes son la lista vigente. En cada cierre se arrastran los pendientes que siguen abiertos y se marcan con [x] los cumplidos.

---

## Sesión — 10 de diciembre de 2026 (noche, después) — La cinemática final en el juego

Con Benja (Opus 5.5), justo después de la versión 8. Benja: "Me gusta cómo quedó la animación". Pidió que se vea al final de toda partida, en cualquier dificultad, y que se salte con espacio o un clic, que abren "¿Saltar cinemática?" con Sí y No. El detalle, en `docs/46`, "Cómo se conecta al juego".

### Realizado

- **La cinemática se ve al ganar la noche 5** de Normal, Difícil o Extremo. La pantalla de victoria se ve entera, con la nota, y su botón dice **"Continuar"** (antes, "Volver al menú"). Ese botón lleva a la cinemática y, al terminarla o saltarla, al menú. En las demás noches y en el tutorial, nada cambia. En el código: `GameState.finale_pending`, `leave_night()`, `play_finale()` y `prepare_finale()`, y `END_FINALE` en `ui.csv`.
- **Saltar:**
  - **espacio o un clic detienen la cinemática donde va**, con sus sonidos en pausa, y muestran **"¿Saltar cinemática?" con Sí y No** sobre la imagen oscurecida, en la letra ámbar del menú;
  - **Sí** la salta y **No** la sigue desde donde quedó;
  - el foco queda en No, para que apretar 2 veces no la salte sin querer;
  - reemplaza a mantener Esc o el clic 1 s: se borraron el anillo (`skip_hint.gd`) y "Mantén para saltar". Los textos nuevos son `CINE_SKIP_QUESTION`, `CINE_SKIP_YES` y `CINE_SKIP_NO`, en los 2 idiomas.
- **Captura:** `C:\dev\capturas\cinematicas\saltar_es.png` y `saltar_en.png` (`test/capture_skip_confirm.gd`).
- **Pruebas:**
  - la cinemática se ve al ganar la noche 5 en las 3 dificultades y vuelve al menú, mientras que perder la noche 5 o salir de la 4 va al menú;
  - el botón de la victoria final dice "Continuar";
  - espacio y el clic preguntan, Esc y No siguen con los sonidos, y Sí la salta una vez.
  - `run_tests.gd`: **1045 pruebas OK**.

### Errores encontrados

- **Un aviso del motor al saltar enseguida:** la partida completa al azar (`play_flow.gd`), que ahora salta la cinemática con su pregunta al ganar la noche 5, mostró `!is_inside_tree()`. El foco que se le daba a "No" un cuadro después llegaba cuando ya se había cambiado al menú. Se arregló: el foco espera a que la pregunta siga abierta (`_focus_no()`). Con eso, 2 partidas que ganaron la noche 5 (Normal y Difícil) pasaron por la cinemática y volvieron al menú sin errores.

### Pendientes Código

- [x] **Conectar la cinemática al final de la noche 5.**
- [ ] **Commit de la cinemática (las 8 versiones), su conexión al juego y los sonidos del juego**, cuando Benja lo autorice (el mensaje, abajo; reemplaza al de la entrada de abajo). Sin push, **sin `art/cinematics/vendor/`** y sin el original del mar (ya está en `.gitignore`).
- [ ] Si Benja quiere, que la cinemática se pueda volver a ver (por ejemplo, desde la Colección).
- Siguen abiertos los demás pendientes de código de las entradas de abajo (la v8, la v6 y la v5).

### Pendientes Externos

- [ ] **Probarla en el juego:** ganar una noche 5 (o la partida de prueba que prefieras), apretar "Continuar", y probar espacio y el clic, el Sí y el No. Revisar los supuestos: Esc también pregunta, el botón dice "Continuar" y al terminar se vuelve al menú principal.
- Siguen abiertos los pendientes externos de la entrada de abajo (ver el video v8, probar la Mano y la música de las calmas, lo que falta buscar, lo No comercial y los créditos), y los de las anteriores.

### El commit propuesto

Reemplaza al de la entrada de abajo. Sin `art/cinematics/vendor/`:

```text
La cinemática final de KALKU (docs/44 y docs/46), al final de toda partida, y los sonidos nuevos de la Mano y las calmas

- Los 4 escenarios (la cabaña, la entrada de la cueva, el túnel y el
  salón del ritual) con tiles, luces propias y marcadores; absorbe docs/41.
- Los personajes de Benja exportados por capa, con sus tags nuevos
  (holdingSheet, holdingMap, unconcious, disappear) y la mochila de
  Gonzalo; las poses nuevas y los placeholders como .aseprite.
- Los brujos de Benja (sorcerer_sprite): 6, cada uno con un accesorio
  o ninguno, sin borde y con los ojos que se encienden; sin el pack
  Cult Basement.
- La animación, sin diálogo: 5 escenas y los créditos (3 min 31 s).
  La sombra de León se transforma en el Piuchén y él se deshace
  amarrado, apagándose con su sombra, justo antes de que Matías se dé
  vuelta; la levitación en 2 partes y la tormenta roja que sale de
  detrás de él cuando Matías sale de la roca; León levita con su cara
  asustada desde que empieza Levitate.
- Las linternas alumbran hacia donde mira quien las lleva, sin temblar;
  sin objetos de relleno pegados a los personajes; nadie se desliza.
- Los créditos con la cabeza asustada de Matías a ×4, la sangre que cae
  y la música que eligió Benja.
- El reproductor: el cuadro de 180×180 a ×3 (centrado sin diálogo), el
  diálogo con la cabeza de quien habla (como Undertale) por si vuelve, y
  espacio o un clic la detienen y preguntan "¿Saltar cinemática?" con
  Sí y No.
- En el juego: se ve al ganar la noche 5 de cualquier dificultad (el
  botón de la victoria dice "Continuar") y después vuelve al menú.
- El sonido: las grabaciones de Freesound de Benja (audio/source/freesound,
  sin el original del mar de 170 MB), procesadas con
  tools/cinematics/cine_sounds.py (la lluvia, el mar, el viento sin
  cortes, las alas, el monitor, el canto, 8 crujidos, el cuello de León,
  la ceniza, el teclado, la puerta y sus bisagras, las velas, el fuego,
  la tormenta, el estallido y la música de los créditos), sus licencias y
  sus autores en los créditos; lo que falta, provisional de Claude.
- Cada rayo de la tormenta suena según su largo (CineStormSound).
- Los textos en los 2 idiomas.
- Pruebas (test_cinematic_player, test_game_state), capturas y el video.
- Los sprites corregidos de Benja y sus cabezas que hablan.
- La Mano suena con 2 quiebres de hueso que se alternan (hand_snap), en
  lugar del crujido sintetizado, y la música de las calmas es el
  zumbido de Matio888, baja, ecualizada y pareja (audio/music/calm.ogg),
  con tools/process_recordings.py.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

---

## Sesión — 10 de diciembre de 2026 (noche) — Los rayos que suenan, el fuego y la puerta (cinemática, versión 8), la Mano y la música de las calmas

Con Benja (Opus 5.5), siguiendo la versión 7. Benja vio el video v7, dejó 7 grabaciones nuevas de Freesound (el teclado, la ceniza, el fuego, la puerta del clóset y las bisagras) y pidió correcciones a la cinemática y 2 cambios en el juego. El detalle, en `docs/46`, "Versión 8", y en `sonidos_pendiente.md`. **La cinemática sigue sin commit y sin conectar al juego.**

### Realizado

- **Cinemática, versión 8:**
  - **cada rayo de la tormenta suena según su largo** ("no usaste nada de los sonidos de tormenta y rayos"): un nodo nuevo, `Sound/Storm` (`CineStormSound`), escucha a la tormenta, que avisa cada rayo que nace (`CineStorm.bolts_born`). Los chicos suenan como un chispazo corto y bajo (Tesla y chispas), los medianos como el chasquido de un rayo (csengeri y foad) y los grandes como un trueno; mientras más largo, más fuerte y más grave. En la escena 5 suenan unos 21 chispazos, 37 chasquidos y 4 truenos, cada vez más seguidos hasta el estallido;
  - le cruje el cuello a León cuando levanta la cabeza (escena 1), breve y leve;
  - León se hace ceniza con el arroz que cae (escena 3);
  - el teclado son tus 3 teclas, alternadas a la velocidad de alguien que escribe;
  - la puerta que golpea es la del clóset, en un bucle que calza con su animación, con las bisagras que crujen bajo detrás;
  - el fuego de las velas del túnel, la vela de la cabaña que se apaga (ahora con su propio sonido) y el fuego del altar, de la grabación de llamas;
  - los créditos suman a csengeri, MattRuthSound, julesibulesi, steeltowngaming, Wavewire y Zeinel-2-and-Hope-sounds-3 (`CINE_CREDITS_SOUND`).
- **El video v8:** `C:\dev\capturas\cinematicas\cinematica_final_v8.mp4` (3:32). Las escenas 1 a 3 y los créditos suenan igual que en la v7; el túnel sube 1,4 dB y el salón 1,5 dB (los rayos). El pico más alto, en el estallido, es -0,7 dBFS, sin saturar.
- **El juego:**
  - **la Mano suena con 2 quiebres de hueso** que se alternan (`audio/sfx/hand_snap_1` y `_2`, por `hand_snap.tres`), los mismos del apio que suenan en la levitación de León, con apenas ±5 % de altura; se borró el crujido sintetizado (`hand_creak.wav`);
  - **la música de las calmas** es el zumbido de Matio888 (`audio/music/calm.ogg`, 74 s en bucle): sin las 2 notas graves que retumbaban, nivelada (en ventanas de 3 s, entre -33 y -30 LUFS) y con techo, a -31 LUFS: más que el ambiente del cuarto y menos que una ráfaga. En las olas no hay música hasta que exista `wave.ogg`.
  - Los 2 los hace `tools/process_recordings.py`, que ahora usa las herramientas de `cine_sounds.py`.
- Pruebas: la cinemática revisa que cada rayo suene según su largo, que suenen los 3 tipos y que se callen en el corte a negro; los sonidos revisan los quiebres que se alternan y la música de las calmas. `run_tests.gd`: **1043 pruebas OK**.

### Errores encontrados

- Ninguno nuevo. La grabación del fuego es muy baja (-61 LUFS): al subirla también sube su ruido de fondo, que queda bajo el canto.

### Pendientes Código

- [ ] **Commit de las 8 versiones de la cinemática y de los sonidos del juego**, cuando Benja lo autorice (el mensaje, abajo). Sin push, **sin `art/cinematics/vendor/`** y sin el original del mar (ya está en `.gitignore`).
- [ ] Procesar los sonidos que falten cuando Benja los mande (las goteras, la silla y la música de las olas) con `cine_sounds.py` o `process_recordings.py`.
- [ ] Si Benja quiere, la puerta del clóset también en la escena 1 (hoy, el portazo del juego).
- Siguen abiertos los demás pendientes de código de las entradas de abajo (la v6 y la v5).

### Pendientes Externos

- [x] Ver el video v7: Benja pidió las correcciones de esta sesión.
- [x] Buscar lo que faltaba: llegaron el teclado, la ceniza, el fuego y las puertas.
- [ ] **Ver el video v8** (`C:\dev\capturas\cinematicas\cinematica_final_v8.mp4`), con audífonos, sobre todo la escena 5, y revisar los supuestos (`docs/46`, "Supuestos de la versión 8").
- [ ] **Probar en el juego la Mano y la música de las calmas** (en una noche: la música suena en el silencio del comienzo y en cada calma).
- [ ] **Buscar lo que falta:** las goteras de la cueva, la silla que cae y la música de las olas (`sonidos_pendiente.md`, "Lo que falta buscar" y "Faltan").
- [ ] **Decidir sobre lo No comercial:** la música de los créditos (CC BY-NC) y el estallido de Artninja (usa un sonido CC BY-NC) sirven mientras KALKU sea gratis.
- [ ] Corregir el texto de los créditos (`CINE_CREDITS_SOUND` en `messages.csv`).
- Siguen abiertos los demás pendientes externos de las entradas de abajo (la sombra de León, `art/cinematics/vendor/`, conectarla al juego, los textos y los placeholders).

### El commit propuesto

Reemplaza al de la versión 7 (nada de la cinemática está commiteado todavía). Sin `art/cinematics/vendor/`:

```text
La cinemática final de KALKU, versión 8, sin conectar al juego (docs/44 y docs/46), y los sonidos nuevos de la Mano y las calmas

- Los 4 escenarios (la cabaña, la entrada de la cueva, el túnel y el
  salón del ritual) con tiles, luces propias y marcadores; absorbe docs/41.
- Los personajes de Benja exportados por capa, con sus tags nuevos
  (holdingSheet, holdingMap, unconcious, disappear) y la mochila de
  Gonzalo; las poses nuevas y los placeholders como .aseprite.
- Los brujos de Benja (sorcerer_sprite): 6, cada uno con un accesorio
  o ninguno, sin borde y con los ojos que se encienden; sin el pack
  Cult Basement.
- La animación, sin diálogo: 5 escenas y los créditos (3 min 31 s).
  La sombra de León se transforma en el Piuchén y él se deshace
  amarrado, apagándose con su sombra, justo antes de que Matías se dé
  vuelta; la levitación en 2 partes y la tormenta roja que sale de
  detrás de él cuando Matías sale de la roca; León levita con su cara
  asustada desde que empieza Levitate.
- Las linternas alumbran hacia donde mira quien las lleva, sin temblar;
  sin objetos de relleno pegados a los personajes; nadie se desliza.
- Los créditos con la cabeza asustada de Matías a ×4, la sangre que cae
  y la música que eligió Benja.
- El reproductor: el cuadro de 180×180 a ×3 (centrado sin diálogo), el
  diálogo con la cabeza de quien habla (como Undertale) por si vuelve y
  saltar manteniendo 1 s.
- El sonido: las grabaciones de Freesound de Benja (audio/source/freesound,
  sin el original del mar de 170 MB), procesadas con
  tools/cinematics/cine_sounds.py (la lluvia, el mar, el viento sin
  cortes, las alas, el monitor, el canto, 8 crujidos, el cuello de León,
  la ceniza, el teclado, la puerta y sus bisagras, las velas, el fuego,
  la tormenta, el estallido y la música de los créditos), sus licencias y
  sus autores en los créditos; lo que falta, provisional de Claude.
- Cada rayo de la tormenta suena según su largo (CineStormSound).
- Los textos en los 2 idiomas.
- Pruebas (test_cinematic_player), capturas y el video.
- Los sprites corregidos de Benja y sus cabezas que hablan.
- En el juego: la Mano suena con 2 quiebres de hueso que se alternan
  (hand_snap), en lugar del crujido sintetizado, y la música de las
  calmas es el zumbido de Matio888, baja, ecualizada y pareja
  (audio/music/calm.ogg), con tools/process_recordings.py.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

---

## Sesión — 10 de diciembre de 2026 (tarde) — El sonido de la cinemática final (versión 7)

Con Benja (Opus 5.5). Benja dejó en `audio/` 24 grabaciones de Freesound para la cinemática, varias opciones por cosa, y pidió que Claude eligiera, recortara, ecualizara y nivelara, y le dejara un video. Claude no puede escuchar: eligió con lo que mide (sonoridad, picos, golpes y espectrogramas) y con el guion. El detalle, en `docs/46`, "Versión 7", y en `sonidos_pendiente.md`. **Sigue sin commit y sin conectar al juego.**

### Realizado

- **Los originales, ordenados:** en `audio/source/freesound/` (Godot no los ve). Las licencias, leídas en Freesound, en `audio/source/creditos.md`; el del mar (170 MB) quedó en `.gitignore`.
- **`tools/cinematics/cine_sounds.py`:** saca de cada grabación lo que usa la cinemática (21 sonidos y el viento) y lo escribe en `audio/cinematics/`. `make_sounds.py cine` ya no hace los reemplazados; se borraron `cine_creak` y `cine_drone`.
- **Con las grabaciones:**
  - la lluvia, sin el retumbo de la grabación;
  - el mar, que revienta en los segundos 3, 11 y 19, con la espuma;
  - 3 alas distintas: la sombra, el techo y la caída;
  - el golpe al monitor con el vidrio que se rompe, y las chispas que se cortan cuando muere la pantalla;
  - 8 crujidos de la levitación (4 tranquilos y 4 violentos, con carne), en un orden que no repite seguido;
  - la tormenta (electricidad y arcos de Tesla) y el estallido (la subida de Artninja con el rayo de foad);
  - el canto de los brujos (el coro de szegvari), su versión más grave y la lejana;
  - **la música de los créditos que elegiste** (humanfobia), en lugar del zumbido y el canto lejano.
- **Los créditos nombran a los autores de Freesound** (`CINE_CREDITS_SOUND`, borrador en los 2 idiomas).
- **El video v7:** `C:\dev\capturas\cinematicas\cinematica_final_v7.mp4` (3:32). Cada escena queda a menos de 1,5 dB de la v6, salvo el salón (el canto más presente) y los créditos (con la música).
- Pruebas: `test_cinematic_player.gd` revisa que los sonidos de fondo vayan en bucle y los golpes no, y que el corte a negro quede en silencio. `run_tests.gd`: **1040 pruebas OK**.

### Errores encontrados

- **El viento de la cinemática se cortaba casi 1 s cada 12,6 s** (desde la v1): tu archivo sube desde el silencio y se apaga, y la cinemática lo repetía tal cual. Ahora usa un bucle sin corte del mismo viento (`cine_wind.wav`); el juego no cambia.
- **El eco de los crujidos nuevos seguía después del corte a negro:** ahora se corta con el estallido.

### Pendientes Código

- [ ] **Commit de las 7 versiones de la cinemática**, cuando Benja lo autorice (el mensaje, abajo). Sin push, **sin `art/cinematics/vendor/`** y sin el original del mar (ya está en `.gitignore`).
- [ ] Procesar los sonidos que falten cuando Benja los mande (`sonidos_pendiente.md`, "Lo que falta buscar") con `cine_sounds.py`.
- [ ] Si se usan sonidos de la cinemática en el juego (ver Pendientes Externos), hacerlo con `cine_sounds.py` o `process_recordings.py`.
- Siguen abiertos los demás pendientes de código de las entradas de abajo (la v6 y la v5), salvo el de `cine_creak.wav`, que se borró.

### Pendientes Externos

- [x] Buscar los sonidos de la cinemática (`sonidos_pendiente.md`, "Para buscar online"): llegaron 24 y se usaron 19.
- [x] Ver el video v6: Benja pasó a esta sesión del sonido.
- [ ] **Ver el video v7** (`C:\dev\capturas\cinematicas\cinematica_final_v7.mp4`), sobre todo con audífonos, y revisar los supuestos (`docs/46`, "Supuestos de la versión 7").
- [ ] **Buscar lo que falta** (`sonidos_pendiente.md`, "Lo que falta buscar"): León que se deshace, la vela (apagarse y encenderse), el fuego, las goteras, las puertas, la silla, el teclado y el PC.
- [ ] **Decidir sobre lo No comercial:** la música de los créditos (CC BY-NC) y el estallido de Artninja (usa un sonido CC BY-NC) sirven mientras KALKU sea gratis.
- [ ] Decidir si algún sonido de la cinemática entra al juego (Claude propone usos en el chat).
- [ ] Corregir el texto nuevo de los créditos (`CINE_CREDITS_SOUND` en `messages.csv`).
- Siguen abiertos los demás pendientes externos de las entradas de abajo (la sombra de León, `art/cinematics/vendor/`, conectarla al juego, los textos y los placeholders).

### El commit propuesto

Reemplaza al de la entrada de la versión 5 (nada de la cinemática está commiteado todavía). Sin `art/cinematics/vendor/`:

```text
La cinemática final de KALKU, versión 7, sin conectar al juego (docs/44 y docs/46)

- Los 4 escenarios (la cabaña, la entrada de la cueva, el túnel y el
  salón del ritual) con tiles, luces propias y marcadores; absorbe docs/41.
- Los personajes de Benja exportados por capa, con sus tags nuevos
  (holdingSheet, holdingMap, unconcious, disappear) y la mochila de
  Gonzalo; las poses nuevas y los placeholders como .aseprite.
- Los brujos de Benja (sorcerer_sprite): 6, cada uno con un accesorio
  o ninguno, sin borde y con los ojos que se encienden; sin el pack
  Cult Basement.
- La animación, sin diálogo: 5 escenas y los créditos (3 min 31 s).
  La sombra de León se transforma en el Piuchén y él se deshace
  amarrado, apagándose con su sombra, justo antes de que Matías se dé
  vuelta; la levitación en 2 partes y la tormenta roja que sale de
  detrás de él cuando Matías sale de la roca; León levita con su cara
  asustada desde que empieza Levitate.
- Las linternas alumbran hacia donde mira quien las lleva, sin temblar;
  sin objetos de relleno pegados a los personajes; nadie se desliza.
- Los créditos con la cabeza asustada de Matías a ×4, la sangre que cae
  y la música que eligió Benja.
- El reproductor: el cuadro de 180×180 a ×3 (centrado sin diálogo), el
  diálogo con la cabeza de quien habla (como Undertale) por si vuelve y
  saltar manteniendo 1 s.
- El sonido: las grabaciones de Freesound de Benja (audio/source/freesound,
  sin el original del mar de 170 MB), procesadas con
  tools/cinematics/cine_sounds.py (la lluvia, el mar, el viento sin
  cortes, las alas, el monitor, el canto, 8 crujidos, la tormenta, el
  estallido y la música de los créditos), sus licencias y sus autores en
  los créditos; lo que falta, provisional de Claude.
- Los textos en los 2 idiomas.
- Pruebas (test_cinematic_player), capturas y el video.
- Los sprites corregidos de Benja y sus cabezas que hablan.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

---

## Sesión — 10 de diciembre de 2026 (madrugada) — La cinemática final, versión 6

Con Benja (Opus 5.5), siguiendo la versión 5. Benja pidió 2 correcciones. El detalle, en `docs/46`, "Versión 6". **Sigue sin commit y sin conectar al juego.**

### Realizado

- **León levita con su cara asustada desde que empieza Levitate**, después de los tirones quietos con la cara tranquila (ver Errores).
- **Los brujos, sin el borde de luz:** van con la luz de la escena, como los demás personajes. Se borraron `shaders/cine_silhouette.tres` y el modo de silueta de `cine_light.gdshader`.
- **El video v6:** `C:\dev\capturas\cinematicas\cinematica_final_v6.mp4` (3:32), revisado cuadro a cuadro.
- Pruebas: `test_cinematic_player.gd` revisa la cara asustada de León en Levitate (tranquila antes, asustada justo desde que empieza) y que los brujos no llevan un material propio. `run_tests.gd`: **1038 pruebas OK**.

### Errores encontrados

- **León levitaba sin su cara asustada desde la v4.** `export_characters.py` buscaba las capas con `--list-layers`, que no nombra las ocultas, y la capa Scared de León está oculta en su archivo. El script creyó que Benja la había quitado (así quedó escrito en la v4, por error), borró `leon_face`, y la cara asustada de la levitación final no tenía qué mostrar. Ahora busca las capas con un script de Lua y exporta las capas aparte aunque estén ocultas (`--all-layers`).

### Pendientes Código

- [ ] **Commit de las 6 versiones de la cinemática**, cuando Benja lo autorice (el mensaje, en la entrada de abajo, ya dice "versión 6"). Sin push y **sin `art/cinematics/vendor/`**.
- [ ] **Borrar `art/cinematics/vendor/`** (los cultistas del pack, que ya no se usan) cuando Benja lo autorice.
- Siguen abiertos los demás pendientes de código de la entrada de abajo (la versión 5).

### Pendientes Externos

- [x] Ver el video v5: Benja pidió las 2 correcciones de esta sesión.
- [ ] **Ver el video v6** (`C:\dev\capturas\cinematicas\cinematica_final_v6.mp4`) y seguir iterando.
- [ ] Decidir si se borra `art/cinematics/vendor/` y si se hace el commit.
- Siguen abiertos los demás pendientes externos de la entrada de abajo (la sombra de León, los sonidos, conectarla, los textos y los placeholders).

---

## Sesión — 10 de diciembre de 2026 (madrugada) — La cinemática final, versión 5

Con Benja (Opus 5.5), siguiendo la versión 4. Benja pidió 3 correcciones: el orden de la desaparición de León, las medidas de su sombra para animarla él y sus brujos en vez de los cultistas del pack. El detalle, en `docs/46`, "Versión 5". **Sigue sin commit y sin conectar al juego.**

### Realizado

- **León desaparece justo antes de que Matías se dé vuelta, sin soltarse de las cuerdas.** Los 3 avisos del chat suenan mientras Matías lee. Después, la sombra de León crece y abre las alas, y León se deshace amarrado en su silla mientras él y su sombra se apagan (0,9 s). Las cuerdas caen al suelo, y 0,3 s después Matías se da vuelta.
  - `TiedDisappear`, en `leon_poses_sprite`: el disappear de Benja pasado cuadro a cuadro a la pose sentada (`dissolving()` en `art_poses.py`).
  - Las cuerdas van aparte, en `leon_ropes_sprite`.
  - Un tag que se ve una vez se marca con `repeats` en el `.aseprite`, y Aseprite Wizard lo importa sin repetir.
  - La escena 3 dura 38,1 s (2,9 s menos).
- **Las medidas de la sombra de León para Benja,** en `docs/46` ("La sombra de León, para que la dibujes") y en `arte_pendiente.md`: el lienzo, de hasta 88×64; el punto de apoyo; la viga que la tapa; sus 3 tags y sus tiempos, y el color.
- **Los brujos de Benja:** 6 alrededor del círculo, cada uno con la capa neutral sola o con un solo accesorio (2 neutrales, cuernos, sombrero, calavera y máscara).
  - `export_characters.py` exporta las 5 combinaciones y los ojos aparte, que brillan cuando miran a Matías.
  - Los brujos llevan el borde de luz del fuego (`cine_silhouette.tres`, sin oscurecerlos), porque sin él los accesorios no se leían.
  - Los créditos ya no dicen "Arte adicional" (se borraron `CINE_CREDITS_ART_TITLE` y `CINE_CREDITS_ART`).
- **El video v5:** `C:\dev\capturas\cinematicas\cinematica_final_v5.mp4` (3:32), revisado cuadro a cuadro y con el audio medido.
- Pruebas: `test_cinematic_player.gd` revisa la desaparición nueva (amarrado, con la sombra, las cuerdas que caen, el giro casi al instante y los avisos antes de la sombra) y los brujos de Benja (las combinaciones y las repeticiones permitidas, y los ojos). `run_tests.gd`: **1037 pruebas OK**.

### Errores encontrados

- Ninguno nuevo. Al rehacer las poses de León, el cuadro tendido (Lying) habría cambiado, porque `art_poses.py` tenía fijo el número del cuadro unconcious (34) y en el archivo de Benja hoy es el 44. Ahora lo busca por su tag (`tag_frames()`), igual que la hoja de Agustín. Tampoco se perdió la cara de León amarrado con la cabeza levantada, porque su `leon_face.png` se había borrado en la v4: quedó copiada en `art/cinematics/characters/source/leon_tiedup_face.png`.

### Pendientes Código

- [ ] **Commit de las 5 versiones de la cinemática**, cuando Benja lo autorice (mensaje y archivos, abajo). Sin push y **sin `art/cinematics/vendor/`**.
- [ ] **Borrar `art/cinematics/vendor/`** (los cultistas del pack, que ya no se usan) cuando Benja lo autorice: a la sesión no le dieron permiso.
- [ ] **Conectar la cinemática al final de la noche 5**, si Benja lo decide (`docs/46`, "Cómo se conecta al juego").
- [ ] Lo que no se alcanzó en la v1 (`docs/46`, supuestos 2, 8 y 16): el encendedor de Gonzalo (`\*`), la cabeza de León que sube y pulir la cabaña de día. Desde la v5, los brujos miran con su tag eyes.
- [ ] Cuando llegue la sombra de Benja, revisar sus tiempos contra la escena 3 (Grow de hasta 1,8 s y Wings de hasta 1,4 s; si no, moverlos).
- [ ] Procesar los sonidos que mande Benja (`sonidos_pendiente.md`, "Para buscar online") con `tools/process_recordings.py`.
- [ ] `audio/cinematics/cine_creak.wav` no se usa (los tirones usan el crujido de la Mano): usarlo o borrarlo cuando lleguen los crujidos de Benja.
- [ ] Si el diálogo no vuelve, borrar los `CINE_FINAL_*` de `messages.csv` (hoy se conservan).
- [ ] Si la mochila y el bidón de relleno no vuelven, borrar `backpack_sprite` y `jerrycan_sprite` (y su generación en `tools/cinematics/art_cabin.py`), como la hoja y el celular de mano de la v3.
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [x] Ver el video v4: Benja pidió las 3 correcciones de esta sesión.
- [x] Los brujos: Benja dibujó `sorcerer_sprite`, que reemplaza a los cultistas del pack.
- [ ] **Ver el video v5** (`C:\dev\capturas\cinematicas\cinematica_final_v5.mp4`), revisar los supuestos nuevos (`docs/46`, "Supuestos de la versión 5", sobre todo el desvanecimiento sentado y que los brujos sean 6) y seguir iterando.
- [ ] **Animar la sombra de León** (`leon_shadow_sprite.aseprite`; las medidas, en `docs/46`).
- [ ] Decidir si se borra `art/cinematics/vendor/` y si se hace el commit.
- [ ] **Buscar los sonidos y la música** de la lista de `sonidos_pendiente.md` ("Para buscar online") y pasármelos.
- [ ] Decidir si la cinemática se conecta al juego y dónde.
- [ ] Corregir los textos que le quedan a la cinemática (los créditos y el aviso de saltar: `CINE_CREDITS_*` y `CINE_SKIP` en `messages.csv`), sobre todo su inglés.
- [ ] Reemplazar los placeholders que quiera dibujar (`arte_pendiente.md` §5).
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

### El commit propuesto

Reemplaza al de la entrada de abajo (nada de la cinemática está commiteado todavía). Sin `art/cinematics/vendor/`. Desde la versión 6, con su título y sus líneas de la v6:

```text
La cinemática final de KALKU, versión 6, sin conectar al juego (docs/44 y docs/46)

- Los 4 escenarios (la cabaña, la entrada de la cueva, el túnel y el
  salón del ritual) con tiles, luces propias y marcadores; absorbe docs/41.
- Los personajes de Benja exportados por capa, con sus tags nuevos
  (holdingSheet, holdingMap, unconcious, disappear) y la mochila de
  Gonzalo; las poses nuevas y los placeholders como .aseprite.
- Los brujos de Benja (sorcerer_sprite): 6, cada uno con un accesorio
  o ninguno, sin borde y con los ojos que se encienden; sin el pack
  Cult Basement.
- La animación, sin diálogo: 5 escenas y los créditos (3 min 31 s).
  La sombra de León se transforma en el Piuchén y él se deshace
  amarrado, apagándose con su sombra, justo antes de que Matías se dé
  vuelta; la levitación en 2 partes y la tormenta roja que sale de
  detrás de él cuando Matías sale de la roca; León levita con su cara
  asustada desde que empieza Levitate.
- Las linternas alumbran hacia donde mira quien las lleva, sin temblar;
  sin objetos de relleno pegados a los personajes; nadie se desliza.
- Los créditos con la cabeza asustada de Matías a ×4 y la sangre que cae.
- El reproductor: el cuadro de 180×180 a ×3 (centrado sin diálogo), el
  diálogo con la cabeza de quien habla (como Undertale) por si vuelve y
  saltar manteniendo 1 s.
- Los textos en los 2 idiomas, 19 sonidos provisionales sin la onda
  bajo los 20 Hz y la voz de Matías; el desglose de los sonidos para buscar.
- Pruebas (test_cinematic_player), capturas y el video.
- Los sprites corregidos de Benja y sus cabezas que hablan.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

---

## Sesión — 9 de diciembre de 2026 (noche) — La cinemática final, versión 4

Con Benja (Opus 5.5), siguiendo la versión 3 ("me gusta más"). Benja pidió 4 correcciones y agregó a León la animación disappear. El detalle, en `docs/46`, "Versión 4". **Sigue sin commit y sin conectar al juego.**

### Realizado

- **La linterna alumbra hacia donde mira quien la lleva** y gira de golpe con él, sin temblar ni barrer: `CineLight.held` lee `CineCharacter.facing_degrees()` y `hand_position()` (con `pose_facing` y `pose_hand` para las poses de Matías con el celular). Se quitaron todas las pistas de dirección y de temblor. Vale para Matías (cabaña y túnel) y para Gonzalo y Agustín (entrada de la cueva).
- **Sin objetos de Claude pegados a los personajes:** fuera las 3 mochilas de relleno (una de ellas junto al escritorio, que nunca se escondía) y el bidón. La mochila de Gonzalo es solo la capa de Benja, que se ve de espaldas al salir.
- **Matías ya no se desliza a la izquierda antes de sentarse** (ver Errores).
- **León se desvanece en la cabaña:** levanta la cabeza, las cuerdas caen, se para de espaldas frente a su sombra, que crece, y se deshace con su animación disappear mientras se apaga (0,9 s); la sombra abre las alas. Matías se da vuelta después, a la silla vacía.
- **Los sprites nuevos de Benja, exportados:** León sin la capa Scared (el exportador salta las capas que faltan y borra `leon_face`), y la cabeza de los créditos con la capa Scared que Matías volvió a tener.
- **El video v4:** `C:\dev\capturas\cinematicas\cinematica_final_v4.mp4` (3:35).
- Pruebas: `test_cinematic_player.gd` revisa que nadie se desliza, que las linternas siguen la mirada sin pistas propias, que ningún personaje lleva objetos pegados y la desaparición de León. `run_tests.gd`: **1036 pruebas OK**.

### Errores encontrados

- **El deslizamiento de Matías** (desde la v1): `jump()` le pide a Godot el valor justo antes del salto, y mientras se armaba la escena la animación medía 1 s, así que Godot devolvía el valor del primer segundo. Ahora se arma con 600 s (`BUILD_LENGTH`) y se corta al final. Los demás saltos daban bien por casualidad.
- **Una segunda mochila de relleno junto al escritorio de Matías** se veía en las escenas 1 y 3 (desde la v2): no tenía pista que la escondiera.

### Pendientes Código

- [ ] **Commit de las 4 versiones de la cinemática**, cuando Benja lo autorice (mensaje y archivos, abajo). Sin push.
- [ ] **Conectar la cinemática al final de la noche 5**, si Benja lo decide (`docs/46`, "Cómo se conecta al juego").
- [ ] Lo que no se alcanzó en la v1 (`docs/46`, supuestos 2, 3, 8 y 16): el encendedor de Gonzalo (`\*`), la cabeza de León que sube, los brujos que giran la cabeza y pulir la cabaña de día.
- [ ] Procesar los sonidos que mande Benja (`sonidos_pendiente.md`, "Para buscar online") con `tools/process_recordings.py`.
- [ ] `audio/cinematics/cine_creak.wav` no se usa (los tirones usan el crujido de la Mano): usarlo o borrarlo cuando lleguen los crujidos de Benja.
- [ ] Si el diálogo no vuelve, borrar los `CINE_FINAL_*` de `messages.csv` (hoy se conservan).
- [ ] Si la mochila y el bidón de relleno no vuelven, borrar `backpack_sprite` y `jerrycan_sprite` (y su generación en `tools/cinematics/art_cabin.py`), como la hoja y el celular de mano de la v3.
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [x] Ver el video v3: Benja pidió las 4 correcciones de esta sesión.
- [x] La capa Scared de Matías: Benja la volvió a poner, y los créditos la usan.
- [ ] **Ver el video v4** (`C:\dev\capturas\cinematicas\cinematica_final_v4.mp4`) y los supuestos nuevos (`docs/46`, "Supuestos de la versión 4"; sobre todo cómo se para León antes de desaparecer), y seguir iterando.
- [ ] **Buscar los sonidos y la música** de la lista de `sonidos_pendiente.md` ("Para buscar online") y pasármelos (sin diálogo, la voz de Matías ya no se usa).
- [ ] Decidir si la cinemática se conecta al juego y dónde.
- [ ] Corregir los textos que le quedan a la cinemática (los créditos y el aviso de saltar: `CINE_CREDITS_*` y `CINE_SKIP` en `messages.csv`), sobre todo su inglés.
- [ ] Reemplazar los placeholders que quiera dibujar (`arte_pendiente.md` §5).
- [ ] **Los 4 cultistas del pack quedan en el repositorio:** sirve mientras sea privado; si se hace público, hay que sacarlos de git.
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

### El commit propuesto

Reemplaza al de la entrada de abajo (nada de la cinemática está commiteado todavía):

```text
La cinemática final de KALKU, versión 4, sin conectar al juego (docs/44 y docs/46)

- Los 4 escenarios (la cabaña, la entrada de la cueva, el túnel y el
  salón del ritual) con tiles, luces propias y marcadores; absorbe docs/41.
- Los personajes de Benja exportados por capa, con sus tags nuevos
  (holdingSheet, holdingMap, unconcious, disappear) y la mochila de
  Gonzalo; las poses nuevas y los placeholders como .aseprite.
- La animación, sin diálogo: 5 escenas y los créditos (3 min 34 s),
  con León que se deshace en la cabaña, la levitación en 2 partes y la
  tormenta roja que sale de detrás de él cuando Matías sale de la roca.
- Las linternas alumbran hacia donde mira quien las lleva, sin temblar;
  sin objetos de relleno pegados a los personajes; nadie se desliza.
- Los créditos con la cabeza asustada de Matías a ×4 y la sangre que cae.
- El reproductor: el cuadro de 180×180 a ×3 (centrado sin diálogo), el
  diálogo con la cabeza de quien habla (como Undertale) por si vuelve y
  saltar manteniendo 1 s.
- Los textos en los 2 idiomas, 19 sonidos provisionales sin la onda
  bajo los 20 Hz y la voz de Matías; el desglose de los sonidos para buscar.
- Pruebas (test_cinematic_player), capturas y el video.
- Los sprites corregidos de Benja y sus cabezas que hablan.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

Archivos: los mismos de la entrada de abajo. Con `git add -A` entra todo, porque no hay nada más sin commit.

---

## Sesión — 9 de diciembre de 2026 (tarde) — La cinemática final, versión 3

Con Benja (Opus 5.5), siguiendo la versión 2 ("me gusta más ahora"). Benja pidió 5 correcciones y eligió que los rayos empiecen cuando Matías sale de la roca. El detalle, en `docs/46`, "Versión 3". **Sigue sin commit y sin conectar al juego.**

### Realizado

- **Sin diálogo** (Benja: los personajes actúan y lo demás queda a la interpretación): se quitaron las 24 líneas y se rehicieron las pausas de las 5 escenas. Los mensajes de la escena 3 se oyen (3 avisos del chat) y Matías busca con la linterna en el túnel en vez de susurrar. Los textos `CINE_FINAL_*` siguen en `messages.csv`, sin usarse. Sin diálogo, el reproductor centra el cuadro.
- **Los créditos con la cara asustada de Matías**, de una copia de su capa Scared del commit `6144ddd` (su archivo de hoy ya no la tiene), y la sangre de `CineBlood` siguiendo las líneas de esa cara.
- **Los rayos empiezan cuando Matías sale de la roca**: León sube tranquilo y sin rayos mientras Matías mira escondido. Las velas del túnel alumbran apenas su boca, para que Matías se vea.
- **Los rayos salen de detrás de León:** `CineStorm` no dibuja sobre su silueta (`CineCharacter.silhouette()`), tampoco el fogonazo.
- **Sin el mapa ni el celular que brillaba en la espalda de Agustín** en la entrada de la cueva.
- **El video v3:** `C:\dev\capturas\cinematicas\cinematica_final_v3.mp4` (3:33).
- Pruebas: `test_cinematic_player.gd` revisa que no haya diálogo y el cuadro centrado, que los rayos no tapen a León y que cada escena calle lo anterior. `run_tests.gd`: **1032 pruebas OK**.

### Errores encontrados

- **Cada escena seguía con los sonidos de la anterior** (desde la v1): el mar de la costa sonaba en la cabaña de noche y las gotas del túnel en el salón y en los créditos. `begin()` ponía 2 llamadas en el segundo 0 de la misma pista y Godot guarda una sola. Ahora `hush()` también borra la línea, y `call_at()` avisa y no guarda la escena si 2 llamadas se pisan. La escena 2 empieza su lluvia (antes seguía la de la escena 1 por el mismo error).
- **5 sonidos de la cinemática tenían una onda bajo los 20 Hz** que llenaba casi toda la onda (el mar y el fuego, más del 99 %): ruido café sin filtrar, que `master()` no ve porque mide la sonoridad K. `make_sounds.py` los pasa por `cine_master()` (un pasa altos de 25 Hz que no rompe los bucles).
- **El fogonazo del estallido dejaba un rectángulo oscuro** a la izquierda de León: −1 marcaba "ningún tramo", y ahí las coordenadas son negativas.
- **Matías casi no se veía al salir de la roca**, justo cuando empiezan los rayos: lo alumbra la luz de las velas del túnel.

### Pendientes Código

- [ ] **Commit de las 3 versiones de la cinemática**, cuando Benja lo autorice (mensaje y archivos, abajo). Sin push.
- [ ] **Conectar la cinemática al final de la noche 5**, si Benja lo decide (`docs/46`, "Cómo se conecta al juego").
- [ ] Lo que no se alcanzó en la v1 (`docs/46`, supuestos 2, 3, 8 y 16): el encendedor de Gonzalo (`\*`), la cabeza de León que sube, los brujos que giran la cabeza y pulir la cabaña de día.
- [ ] Procesar los sonidos que mande Benja (`sonidos_pendiente.md`, "Para buscar online") con `tools/process_recordings.py`.
- [ ] `audio/cinematics/cine_creak.wav` no se usa (los tirones usan el crujido de la Mano): usarlo o borrarlo cuando lleguen los crujidos de Benja.
- [ ] Si el diálogo no vuelve, borrar los `CINE_FINAL_*` de `messages.csv` (hoy se conservan).
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [x] Ver el video v2: Benja pidió las 5 correcciones de esta sesión.
- [ ] **Ver el video v3** (`C:\dev\capturas\cinematicas\cinematica_final_v3.mp4`) y los supuestos nuevos (`docs/46`, "Supuestos de la versión 3"), y seguir iterando.
- [ ] **La capa Scared de Matías ya no está en `matias_sprite.aseprite`:** si la borró a propósito, la cara de los créditos sale de la copia del commit `6144ddd`; si quiere otra, basta con volver a poner una capa Scared.
- [ ] **Buscar los sonidos y la música** de la lista de `sonidos_pendiente.md` ("Para buscar online") y pasármelos (sin diálogo, la voz de Matías ya no se usa).
- [ ] Decidir si la cinemática se conecta al juego y dónde.
- [ ] Corregir los textos que le quedan a la cinemática (los créditos y el aviso de saltar: `CINE_CREDITS_*` y `CINE_SKIP` en `messages.csv`), sobre todo su inglés.
- [ ] Reemplazar los placeholders que quiera dibujar (`arte_pendiente.md` §5).
- [ ] **Los 4 cultistas del pack quedan en el repositorio:** sirve mientras sea privado; si se hace público, hay que sacarlos de git.
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

### El commit propuesto

Reemplaza al de la entrada de abajo (nada de la cinemática está commiteado todavía):

```text
La cinemática final de KALKU, versión 3, sin conectar al juego (docs/44 y docs/46)

- Los 4 escenarios (la cabaña, la entrada de la cueva, el túnel y el
  salón del ritual) con tiles, luces propias y marcadores; absorbe docs/41.
- Los personajes de Benja exportados por capa, con sus tags nuevos
  (holdingSheet, holdingMap, unconcious) y la mochila de Gonzalo; las
  poses nuevas y 36 placeholders como .aseprite.
- La animación, sin diálogo: 5 escenas y los créditos (3 min 32 s),
  con la levitación de León en 2 partes y la tormenta roja que sale de
  detrás de él cuando Matías sale de la roca.
- Los créditos con la cabeza asustada de Matías a ×4 y la sangre que cae.
- El reproductor: el cuadro de 180×180 a ×3 (centrado sin diálogo), el
  diálogo con la cabeza de quien habla (como Undertale) por si vuelve y
  saltar manteniendo 1 s.
- Los textos en los 2 idiomas, 19 sonidos provisionales sin la onda
  bajo los 20 Hz y la voz de Matías; el desglose de los sonidos para buscar.
- Pruebas (test_cinematic_player), capturas y el video.
- Los sprites corregidos de Benja y sus cabezas que hablan.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

Archivos: los de la entrada de abajo, más los sprites de Benja (`art/sprites/agustin_sprite.aseprite`, `gonzalo_sprite.aseprite`, `leon_sprite.aseprite` y `matias_sprite.aseprite`, cambiados, y los nuevos `agustin_talk_sprite.aseprite`, `gonzalo_talk_sprite.aseprite` y `matias_talk_sprite.aseprite`), y `tools/make_sounds.py`. Con `git add -A` entra todo, porque no hay nada más sin commit.

---

## Sesión — 9 de diciembre de 2026 (tarde) — La cinemática final, versión 2

Con Benja (Opus 5.5), siguiendo la sesión de la noche. Benja vio la primera versión y pidió 9 correcciones; respondió 4 preguntas (León tendido con su tag unconcious, girado; disappear todavía no se usa; la mochila es de Gonzalo desde que salen; la cabeza de los créditos a ×4). El detalle, en `docs/46`, "Versión 2". **Sigue sin commit y sin conectar al juego.**

### Realizado

- **Los sprites corregidos de Benja y sus tags nuevos:** `export_characters.py` exporta además la mochila de Gonzalo como capa aparte (`gear`), las cabezas que hablan (`*_talk_frames.tres`), la cabeza de Matías para los créditos (`matias_head`) y el primer cuadro de Levitate (`LevitateStart`). En la escena 1, la hoja y el mapa son holdingSheet y holdingMap, y Gonzalo recoge la mochila (azul, como la suya) junto al bidón. León tendido es su unconcious girado.
- **La levitación en 2 partes:** quieto en el primer cuadro de Levitate y con la cara tranquila hasta el grito; después, la animación entera con la cara asustada, y el estallido con su último cuadro (las alas abiertas).
- **La tormenta roja** (`scripts/cinematics/cine_storm.gd`): rayos de tormenta efímeros, en zigzag y con ramas, que salen de León en todas direcciones, de pocos y cortos a muchos y largos, y la descarga final hasta los bordes con un fogonazo. Reemplaza a los rayos de sprites (`ritual_rays` y `ritual_burst`, borrados). Sonido nuevo: `cine_crackle.wav`, que respeta el silencio después del grito.
- **Gonzalo y Agustín, inconscientes en el suelo y sin mostrar la cara** (poses Down), delante del círculo, alumbrados por la linterna que se les cayó.
- **Los créditos:** la cabeza de Matías a ×4 con su Levitate, y la sangre que sigue cayendo hasta el borde (`scripts/cinematics/cine_blood.gd`). Dicen "Benjamín Saldías" y Claude ya no aparece. Se borraron `matias_face` y `face_blood`.
- **El diálogo al estilo Undertale:** un recuadro con la cabeza de quien habla, que mueve la boca mientras se escribe la línea. Lo que llega por el celular o el PC empieza con "\* " (sin "(por el celular)"; se borró `CINE_TAG_PHONE`).
- **El desglose de sonidos y música para buscar online,** en `sonidos_pendiente.md`, con prioridad, momento, duración y términos de búsqueda.
- **El video v2:** `C:\dev\capturas\cinematicas\cinematica_final_v2.mp4` (4:34). La hoja de contacto de los placeholders se rehízo.
- Pruebas: `test_cinematic_player.gd` revisa la cabeza que habla y el asterisco. `run_tests.gd`: **1029 pruebas OK**.

### Errores encontrados

- **La cabeza empezaba con la boca cerrada** porque se mostraba antes de marcar que la línea se estaba escribiendo; se ordenó.
- **Gonzalo tendido con la mochila se leía como un bloque negro** (su pelo y la mochila son negros): se le quitó en la pose y quedó tirada a su lado.
- **Agustín quedaba tapado por el brujo de la derecha:** los 2 pasaron delante del círculo.
- **El recorte de la cabeza de los créditos cortaba las 2 últimas filas de la cara;** ahora llega al mentón.
- **El estallido sonaba más bajo que el canto:** el chisporroteo se masterizó 6 dB más fuerte y el estallido sube a +3 dB (−14,5 dB de promedio, picos en −1 dB).
- `capture_cinematic.gd` lee una carpeta con "C:" como si fuera un momento: hay que pasarla sin la letra de unidad o dejar la de siempre.

### Pendientes Código

- [ ] **Commit de las 2 sesiones de la cinemática**, cuando Benja lo autorice (mensaje y archivos, abajo). Sin push.
- [ ] **Conectar la cinemática al final de la noche 5**, si Benja lo decide (`docs/46`, "Cómo se conecta al juego").
- [ ] Lo que no se alcanzó en la v1 (`docs/46`, supuestos 2, 3, 8 y 16): el encendedor de Gonzalo (`\*`), la cabeza de León que sube, los brujos que giran la cabeza y pulir la cabaña de día.
- [ ] Procesar los sonidos que mande Benja (`sonidos_pendiente.md`, "Para buscar online") con `tools/process_recordings.py`.
- [ ] `audio/cinematics/cine_creak.wav` no se usa (los tirones usan el crujido de la Mano): usarlo o borrarlo cuando lleguen los crujidos de Benja.
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [x] Ver el video v1: Benja pidió las 9 correcciones de esta sesión.
- [ ] **Ver el video v2** (`C:\dev\capturas\cinematicas\cinematica_final_v2.mp4`) y los supuestos nuevos (`docs/46`, "Supuestos de la versión 2"), y seguir iterando.
- [ ] **Buscar los sonidos y la música** de la lista de `sonidos_pendiente.md` ("Para buscar online") y pasármelos.
- [ ] Decidir si la cinemática se conecta al juego y dónde.
- [ ] Corregir los textos nuevos (`CINE_*` en `messages.csv`), sobre todo su inglés.
- [ ] Reemplazar los placeholders que quiera dibujar (`arte_pendiente.md` §5).
- [ ] **Los 4 cultistas del pack quedan en el repositorio:** sirve mientras sea privado; si se hace público, hay que sacarlos de git.
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

### El commit propuesto

Reemplaza al de la entrada de abajo (nada de la cinemática está commiteado todavía):

```text
La cinemática final de KALKU, versión 2, sin conectar al juego (docs/44 y docs/46)

- Los 4 escenarios (la cabaña, la entrada de la cueva, el túnel y el
  salón del ritual) con tiles, luces propias y marcadores; absorbe docs/41.
- Los personajes de Benja exportados por capa, con sus tags nuevos
  (holdingSheet, holdingMap, unconcious) y la mochila de Gonzalo; sus
  cabezas que hablan; las poses nuevas y 36 placeholders como .aseprite.
- La animación: 5 escenas y los créditos (4 min 32 s), con la
  levitación de León en 2 partes y la tormenta roja que sale de él.
- Los créditos con la cabeza de Matías a ×4 y la sangre que cae.
- El reproductor: el cuadro de 180×180 a ×3, el diálogo con la cabeza
  de quien habla (como Undertale), el asterisco de lo que llega por el
  celular o el PC y saltar manteniendo 1 s.
- Los textos en los 2 idiomas, 19 sonidos provisionales y la voz de
  Matías; el desglose de los sonidos para buscar.
- Pruebas (test_cinematic_player), capturas y el video.
- Los sprites corregidos de Benja y sus cabezas que hablan.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

Archivos: los de la entrada de abajo, más los sprites de Benja (`art/sprites/agustin_sprite.aseprite`, `gonzalo_sprite.aseprite`, `leon_sprite.aseprite` y `matias_sprite.aseprite`, cambiados, y los nuevos `agustin_talk_sprite.aseprite`, `gonzalo_talk_sprite.aseprite` y `matias_talk_sprite.aseprite`). Con `git add -A` entra todo, porque no hay nada más sin commit.

---

## Sesión — 9 de diciembre de 2026 — La cinemática final (docs/44)

Sesión aparte de S22, de noche y sin Benja (Opus 5.5 · xhigh, con el prompt de `docs/44`). Armó la cinemática final completa a partir del guion aprobado (`docs/45`; se comparó con el documento compartido y no difieren). Absorbió `docs/41`. Decidió sola todo lo abierto: lo anotó en `docs/46`, "Supuestos para revisar". **No commiteó ni conectó la cinemática al juego.**

### Realizado

- **Los 4 escenarios** (`scenes/cinematics/cabin.tscn`, `cave_entrance.tscn`, `cave_tunnel.tscn` y `ritual_hall.tscn`): suelo y muros en `TileMapLayer` con 2 atlas de tiles, los objetos en posiciones enteras, ordenados por Y, sus luces y un `Marker2D` en cada punto donde alguien entra, se para o sale. La silueta de los créditos es `credits_face.tscn`.
- **La luz de las cinemáticas** (`shaders/cine_light.gdshader`, a partir de la del título): hasta 16 luces por sprite (`CineLight`, que se mueven, tiemblan y se prenden desde la animación), 6 escalones con trama de Bayer, sombras de los personajes en la pared, siluetas con borde de luz y lo que brilla solo (`cine_glow`). "Reducir destellos" baja las chispas, los rayos y el estallido (`cine_flash`).
- **Los personajes de Benja**, exportados por capa con el CLI de Aseprite (`tools/cinematics/export_characters.py`): el cuerpo y la cara asustada aparte, sin la capa Wings de Matías. Las poses que no tenían (sentado, de rodillas, amarrado, tendido, con el celular, con la cámara) salen de sus mismos píxeles (`tools/cinematics/art_poses.py`). `CineCharacter` los junta en un nodo.
- **40 placeholders como `.aseprite` de verdad**, con capas, cuadros y tags (`tools/make_cinematic_art.py` y `build_aseprite.lua`), importados con Aseprite Wizard: el Piuchén y sus ojos, el escritorio, el PC, la ventana con lluvia, la vela, el altar y su fuego, las velas del túnel, la grieta, el mar, la niebla, las rocas, los 7 rayos, el estallido, la cara de los créditos con la sangre, y más (la lista, en `arte_pendiente.md` §5). La hoja de contacto: `C:\dev\capturas\cinematicas\placeholders.png`.
- **Los brujos** son 4 cultistas del pack Cult Basement, copiados tal cual a `art/cinematics/vendor/cult_basement/` con su licencia (`art/cinematics/creditos.md`).
- **La animación** (`scenes/cinematics/final_cinematic.tscn`): un `AnimationPlayer` con `scene_1` (74,9 s), `scene_2` (35,7 s), `scene_3` (48,0 s), `scene_4` (37,0 s), `scene_5` (25,3 s) y `credits` (47,0 s): **4 min 28 s**. La levitación de León va a ráfagas, como la Mano, con 7 rayos que suben cada vez más rápido hasta el estallido y el corte. La armó una vez `tools/cinematics/build_final_cinematic.gd`; ahora el `.tscn` es la fuente de verdad.
- **El reproductor** (`scenes/cinematics/cinematic_player.tscn`): el cuadro de 180×180 a ×3, el texto debajo escrito con la voz de quien habla (lo del PC en un recuadro del color del amigo, lo del celular en gris con "(por el celular)"), los créditos que suben al lado, saltar manteniendo Esc o el clic 1 s y la señal `finished`. La cinemática se lanza sola con F6.
- **41 textos** en `data/text/messages.csv` (`CINE_FINAL_*`, `CINE_TAG_PHONE`, `CINE_SKIP` y `CINE_CREDITS_*`), en español y en inglés.
- **18 sonidos provisionales** en `audio/cinematics/` (`make_sounds.py cine`: la lluvia, el mar, el tecleo, el PC, las alas, el golpe al PC, las chispas, la silla, la vela, las gotas, los 3 cantos, el fuego, el estallido, el zumbido y más) y **la voz de Matías** (`voice_matias.wav`, `data/cinematics/matias.tres`). Se reusan el flash del celular, el portazo de los sustos, el crujido de la Mano y el viento de Benja.
- **Pruebas:** `test/test_cinematic_player.gd` (se reproduce entera y avisa una vez al terminar, se salta manteniendo 1 s, cada línea lleva el nombre de quien habla y todas las claves están en los 2 idiomas). `run_tests.gd`: **1029 pruebas OK**.
- **El video:** `C:\dev\capturas\cinematicas\cinematica_final.mp4` (1280×720, 30 cuadros por segundo, con sonido, 4:29), grabado en 3 partes con el Movie Maker (`test/record_cinematic.gd`) y juntado con ffmpeg. Capturas a ×3 de 32 momentos en la misma carpeta (`test/capture_cinematic.gd`).
- **Documentos:** `docs/46` (cómo queda armada, los 23 supuestos, cómo se conecta y el resultado), `art/cinematics/creditos.md`, `arte_pendiente.md` §5, `sonidos_pendiente.md`, `docs/04` (AS), `docs/00_log.md` y `CLAUDE.md` (la tabla y "Entorno técnico").

**Los 5 supuestos que más conviene revisar** (el resto, en `docs/46`):

1. **Los créditos son un borrador:** "Benja" en diseño, arte y diálogos (¿con el nombre completo?), "Claude (Anthropic)" en programación, el pack, las grabaciones con autor confirmado, las tipografías, Godot, Aseprite y "A quienes probaron el juego".
2. **La cabaña de día se ve muy roja:** la luz gris de la lluvia sobre la madera de Claude. Se cambia con la luz ambiente de `scene_1` o dibujando los tiles.
3. **Los brujos "giran la cabeza" con 2 brillos en la capucha**, porque los cultistas del pack son un solo dibujo de frente.
4. **La levitación:** 17 tirones de 3 px (cada 0,7 s y al final cada 0,5 s) con el crujido de la Mano, los rayos en 3 tandas, el grito en el tirón 14 y el corte a negro 0,29 s después del estallido.
5. **Matías tiene voz** en la cinemática (un murmullo grave, como los amigos); en el juego no la tiene.

### Errores encontrados

- **Los personajes agregados dentro de los escenarios instanciados no se guardaban** en la escena (el `AnimationPlayer` no encontraba sus pistas). Se corrigió marcando cada escenario como hijo editable (`set_editable_instance`).
- **Lanzada sola, la cinemática se caía al envolverse en el reproductor:** `get_tree()` ya era nulo después de sacarse del árbol. Se guarda el árbol antes.
- **Las pistas de métodos se llamaban un cuadro tarde** (diferidas, por defecto): el texto y los sonidos iban corridos y las pruebas no los veían. Van en modo inmediato.
- **Los rayos se deslizaban entre los tirones** porque su primera clave era continua; ahora es discreta.
- **Las escenas se veían demasiado oscuras** o no se leían: se subieron la luz del día, la luna de la entrada y el radio de las velas, se aclaró la niebla, se oscureció la sombra para que se vea la de León en el muro y las linternas iluminan a quien las lleva.
- Una columna de tiles de más en el túnel; se quitó.
- El borrado de los `.md5` para reimportar buscaba un nombre equivocado (llevan el hash de la ruta): ahora sale de la línea `path=` de cada `.import`.

### Pendientes Código

- [ ] **Commit de esta sesión**, cuando Benja lo revise (mensaje y archivos, abajo). Sin push.
- [ ] **Conectar la cinemática al final de la noche 5**, si Benja lo decide (la recomendación y las 6 líneas, en `docs/46`, "Cómo se conecta al juego"), con una prueba que gane la noche 5 y espere el reproductor.
- [ ] Lo que no se alcanzó (`docs/46`, supuestos 2, 3, 8 y 16): el encendedor de Gonzalo (`\*`), la cabeza de León que sube, los brujos que giran la cabeza y pulir la cabaña de día.
- [ ] `audio/cinematics/cine_creak.wav` no se usa (los tirones usan el crujido de la Mano): usarlo o borrarlo.
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [ ] **Ver el video** (`C:\dev\capturas\cinematicas\cinematica_final.mp4`) y **revisar los supuestos** (`docs/04`, AS; `docs/46`).
- [ ] Decidir si la cinemática se conecta al juego y dónde (la recomendación: después de la pantalla de victoria de la noche 5, en cualquier dificultad, siempre saltable).
- [ ] Corregir los créditos y los textos nuevos (`CINE_*` en `messages.csv`), sobre todo su inglés.
- [ ] Reemplazar los placeholders que quiera dibujar (un archivo con el mismo nombre y los mismos tags; la lista, en `arte_pendiente.md` §5) y los sonidos provisionales (`sonidos_pendiente.md`).
- [ ] **Los 4 cultistas del pack quedan en el repositorio:** sirve mientras sea privado; si se hace público, hay que sacarlos de git (la licencia no deja redistribuirlos como assets sueltos).
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

### El commit propuesto

Mensaje:

```text
La cinemática final de KALKU, sin conectar al juego (docs/44)

- Los 4 escenarios (la cabaña, la entrada de la cueva, el túnel y el
  salón del ritual) con tiles, luces propias (cine_light.gdshader) y
  marcadores; absorbe docs/41.
- Los personajes de Benja exportados por capa, con sus poses nuevas, y
  40 placeholders como .aseprite con capas y tags; los brujos son 4
  cultistas del pack Cult Basement.
- La animación: 5 escenas y los créditos (4 min 28 s), con la
  levitación de León a ráfagas, los rayos y el estallido.
- El reproductor: el cuadro de 180×180 a ×3, el texto con la voz de
  quien habla y saltar manteniendo 1 s.
- 41 textos en los 2 idiomas, 18 sonidos provisionales y la voz de
  Matías.
- Pruebas (test_cinematic_player), capturas y grabación del video.
- Documentos: docs/44, docs/45, docs/46, arte_pendiente, sonidos_pendiente,
  docs/04 (AS), CLAUDE.md, el registro y el resumen.

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

Archivos (todo lo que está sin commit en el árbol es de esta sesión, más los cambios de documentos que dejó la sesión que escribió `docs/44`: sus filas en `CLAUDE.md`, el aviso de `docs/41` y el párrafo de `docs/00_log.md`):

- **Nuevos:** `art/cinematics/` (`characters/`, `sprites/`, `tiles/`, `vendor/cult_basement/` y `creditos.md`), `audio/cinematics/`, `data/cinematics/matias.tres`, `docs/44_prompt_animacion_cinematica.md`, `docs/45_guion_cinematica_final.md`, `docs/46_plan_cinematica_final.md`, `scenes/cinematics/`, `scripts/cinematics/`, `shaders/cine_light.gdshader` (y su `.uid`), `shaders/cine_lit.tres`, `shaders/cine_air.tres`, `shaders/cine_silhouette.tres`, `test/capture_cinematic.gd`, `test/record_cinematic.gd` y `test/test_cinematic_player.gd` (con sus `.uid`), `tools/cinematics/` y `tools/make_cinematic_art.py`.
- **Cambiados:** `CLAUDE.md`, `resumen.md`, `docs/00_log.md`, `docs/04_instrucciones_godot.md`, `docs/41_prompt_escenarios_cinematicas.md`, `arte_pendiente.md`, `sonidos_pendiente.md`, `data/text/messages.csv`, `tools/make_sounds.py` y `art/sprites/matias_sprite.aseprite.import` (excluye la capa Wings, como pedía el prompt).

Con `git add -A` entra todo eso, porque no hay nada más sin commit.

## Sesión 22 (novena parte) — 9 de diciembre de 2026 — Menos texto en pantalla

Benja pidió revisar los textos explicativos del juego y reportar los que se pueden quitar para reducir el ruido visual. Claude los revisó (`ui.csv`, `notebook.csv`, `phone.csv`, el código que los usa y las capturas) y propuso quitar, acortar o dejar a elección. Benja aprobó lo que se quitaba, dictó los textos nuevos de la derrota y del aviso de videos, y pidió resumir el lore del cuaderno para que la página no se scrollee: Claude propuso resúmenes medidos, Benja los corrigió y eligió las pestañas sin artículo para que quepa el Imbunche. También pidió borrar los textos que no se ven.

### Realizado

- **La derrota dice solo la causa:** "Gonzalo murió.", "Perdiste la conexión con tus amigos: CONNECTION llegó a 0.", "Perdiste la cordura: SANITY llegó a 0." y "Tus amigos ya no confían en ti: TRUST llegó a 0." (la cuota, como antes). Ya no explica la consulta: se borraron `END_ENTITY`, `END_SITUATION`, `END_RULE`, `END_CORRECT`, `END_CHOSEN_*` y `END_LETHAL` (`scripts/core/ending_text.gd`).
- **La victoria:** sin la línea Tiempo (queda la hora en el título), sin "Nota A" bajo el medallón y sin la línea de una noche sin páginas nuevas (`END_STAT_TIME`, `END_GRADE` y `END_NO_NEW_PAGES`, borrados). "Desbloqueaste el modo Difícil." va sin "elígelo en «Nueva partida»".
- **El chat:** ya no avisa el video recibido ni la señal perdida o recuperada (`CHAT_VIDEO_RECEIVED`, `CHAT_SIGNAL_LOST` y `CHAT_SIGNAL_BACK`, borrados). El aviso de videos dice "Ya no alcanzan los videos (1 de 3): crear contenido adicional con" y la calavera del cuaderno (`{skull}` en el CSV; `ChatMessageView.RISK_ICON_MARK`). "Descarga lenta 40 % · 12" va sin "Señal débil:".
- **Se quitaron** "Ayudando a León" del cuaderno (`NOTEBOOK_FOR_FRIEND`), el título "Audio Sync" del mixer (`MIXER_TITLE`), la ayuda de la linterna al pasar el mouse (`PHONE_FLASH`) y los paréntesis de "Cámara fija" y "Temporizadores ×1,5".
- **Error corregido:** el último botón de las tarjetas del tutorial decía "Empezar la noche 1", pero lleva a la lista de dificultades; ahora dice "Volver al menú".
- **El inglés** de cada texto cambiado, con el mismo sentido.
- **El cuaderno sin scroll:** el lore de las 7 criaturas, resumido con los textos de Benja (de 6 a 9 líneas pasan a 2 a 5), y su inglés. **Las pestañas van sin artículo** ("Tue Tué", "Calchona", "Cuero"…; en inglés, como el nombre): cada criatura tiene su texto de pestaña (`EntityData.tab_key`, `ENTITY_*_TAB` en `notebook.csv`), y el título de la página sigue con el nombre completo. Con eso, las 7 páginas se ven enteras con la letra al 125 % en los 2 idiomas (el Imbunche, la más larga, con 6 px de sobra en español y 28 en inglés; antes le faltaban 185).
- **Medición del cuaderno:** `test/measure_notebook_pages.gd` dice cuánto le sobra o falta a cada página para verse sin scroll, con la letra al 125 % y en los 2 idiomas; mide un lore de prueba desde un JSON sin tocar los CSV y, con ventana, guarda una captura de cada página. Capturas: `C:\dev\capturas\s22d\`.
- **Se borraron los textos que no se veían:** las descripciones de las dificultades (`DIFFICULTY_*_INFO` y `DifficultyData.description_key`) y los del final del tutorial (`END_TUTORIAL_TITLE` y `END_TUTORIAL`; el tutorial termina con sus tarjetas).
- **Pruebas:** las de la pantalla final, los textos del final, el chat, el cuaderno, el mixer, el celular y las tarjetas, ajustadas. Pruebas nuevas: la pestaña usa el nombre corto y la barra de scroll tiene su espacio reservado. En total, 1025 pruebas OK. La prueba al azar, después del arreglo: 400 noches sin fallas (62 ganadas). La prueba al azar: 400 noches sin fallas (62 ganadas). El video de la Mano del tutorial no mostraba la ayuda de la linterna, así que no hay que volver a grabarlo.
- **Documentos:** el diseño v2 (§5, §10.4, §12 y §18 y el registro), `CLAUDE.md` (la decisión), `docs/04` (AR) y `docs/00_log.md`.

### Errores encontrados

- Faltaba cargar `PixelText` en `chat_message_view.gd` al dibujar la calavera; las pruebas lo mostraron y se corrigió.
- **Las pestañas sin artículo colgaban el juego** en una noche de la prueba al azar (la semilla 157, noche 5 de Extremo): la página del Imbunche quedaba justo en el límite, y la barra de scroll aparecía y desaparecía sin fin (al aparecer, angostaba el texto y lo alargaba), hasta llenar la cola de mensajes de Godot. Se corrigió reservando siempre el espacio de la barra (`vertical_scroll_mode` en "Reserve": solo se ve si hace falta) y, para que el Imbunche siga cabiendo, bajando el espacio entre el título de la página y el texto (de 4 a 0 px) y entre las pestañas y la página (de 4 a 2 px). Una prueba nueva cuida el espacio reservado.

### Pendientes Código

- [x] **Commit de esta parte** (Benja lo pidió al terminar), sin push.
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [ ] **Probar los textos que se quitaron y se acortaron, y el cuaderno sin scroll** (`docs/04`, AR).
- [ ] Revisar el inglés del lore resumido (`ENTITY_*_LORE` en `notebook.csv`) y decidir si las pestañas en inglés también van sin "The" (hoy, "The Hide", "The Widow" y "The Basilisk"; caben igual).
- [ ] Corregir los textos nuevos: `END_SANITY`, `END_TRUST`, `END_CONNECTION`, `CHAT_VIDEOS_SHORT`, `END_UNLOCKED` y `TUTORIAL_CARDS_START` (`ui.csv`), sobre todo su inglés.
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

## Sesión 22 (octava parte) — 7 de diciembre de 2026 — La Colección

Benja pidió una sección "Colección" en el menú, con el medallón que se sacó en cada noche de cada dificultad, y que el juego guarde la nota de cada noche. Contestó 3 preguntas: se guarda **la mejor nota**, los medallones van **a ×2** y una noche sin medallón muestra **la silueta oscura** (la dificultad bloqueada sale igual, con su candado).

### Realizado

- **Las notas se guardan:** al ganar una noche de la 1 a la 5 (fuera del tutorial), su nota queda en el progreso (`user://progress.cfg`, sección `grades`), solo si es mejor que la que había. El progreso no se borra al terminar una partida. `mark_finished()` ahora lee el archivo antes de escribir, para no borrar las notas.
- **La Colección en el menú:** el botón **Colección** va entre Nueva partida y Opciones. Abre una tabla con las 3 dificultades y las 5 noches, con el medallón de Benja a ×2 o la silueta. Mientras está abierta, el logo y los botones se esconden; Volver, `Esc` o el clic derecho la cierran (`scenes/ui/collection_view.tscn`).
- **Textos nuevos** (en `ui.csv`, para que Benja los corrija): `MENU_COLLECTION` ("Colección" / "Collection") y `MENU_COLLECTION_NIGHT` ("Noche {night}" / "Night {night}").
- **El recorte del medallón** pasó a `scripts/ui/medal_art.gd`, que usan la victoria y la Colección.
- **Pruebas:** la mejor nota y que convive con lo terminado (`test_game_progress.gd`), ganar guarda la nota y perder o el tutorial no (`test_game_state.gd`), y la Colección en el menú (`test_main_menu.gd`). En total, 1028 pruebas OK. Capturas: `test/capture_collection.gd`.
- **Documentos:** el diseño v2 (§5 y el registro), `CLAUDE.md` (la decisión, la regla 10 y el entorno técnico), `docs/04` (AQ) y `docs/00_log.md`.

### Errores encontrados

- Ninguno.

### Pendientes Código

- [ ] **Commit de esta parte** (preguntarle a Benja), sin push.
- [ ] Si el nombre "Difícil" sobre la luna de la ventana molesta, correr la tabla o ponerle un fondo (`docs/04`, AQ).
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [ ] **Probar la Colección** (`docs/04`, AQ).
- [ ] Corregir los textos nuevos `MENU_COLLECTION` y `MENU_COLLECTION_NIGHT` (`ui.csv`).
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

---

## Sesión 22 (séptima parte) — 3 de diciembre de 2026 — Las dificultades, reguladas

Benja sintió que Difícil y Extremo estaban algo elevados. Pidió regularlos para que el aumento de un modo al siguiente tenga sentido y sea claro, y propuso quitar la segunda ronda de Audio Sync de la noche 5 y dar más tiempo para responder en Difícil y Extremo.

Claude midió cuántos segundos por consulta aguanta cada noche con el modelo de equilibrio. Encontró que Extremo no tenía curva (12 a 13 s en las 5 noches, su noche 1 más dura que Difícil 5) y que Difícil 5 dejaba 14 s, sin nada resaltado.

Benja contestó 3 preguntas:

- Audio Sync de 2 rondas en las 5 noches de Extremo y en las noches 4 y 5 de Difícil;
- Normal no cambia, salvo su noche 5, que pasa a 1 ronda;
- Extremo baja a 9, 10, 11, 12 y 12 consultas.

Claude escribió el plan (`docs/43`, Plan 9.14) y Benja lo aprobó entero.

### Realizado

- **La regla de las dificultades:** Difícil y Extremo siguen la curva de Normal con una diferencia fija en cada noche.

  | | Tiempo para responder | Base de Audio Sync | Interferencias |
  | --- | --- | --- | --- |
  | Difícil | Normal − 5 s: 85, 75, 65, 60 y 55 (antes, 80 a 45) | Normal + 5 golpes por minuto | Normal + 1 |
  | Extremo | Normal − 15 s: 75, 65, 55, 50 y 45 (antes, 45 a 38) | Normal + 10 | Normal + 2 |

- **Audio Sync de 2 rondas** solo en Extremo y en Difícil 4 y 5. Normal 5 pasa a 1 ronda.
- **Extremo con 9 a 12 consultas**; sus noches terminan a más tardar a las 06:46 (antes, a las 07:38), y la batería de las noches 4 y 5 baja de 99-100 % a 93-95 %.
- **La señal de la noche 1** de Difícil y de Extremo baja como en sus otras noches (4,5 a 9 s por punto).
- **Lo que aguanta cada noche** (segundos por consulta, 20 semillas):
  - Normal: 30, 30, 28, 20 y 18;
  - Difícil: 25, 23, 20, 18 y 17 (antes, 24 a 14);
  - Extremo: 21, 19, 17, 15 y 14 (antes, 13 a 12).

  En cada noche, Normal perdona más que Difícil y Difícil más que Extremo, y cada modo aprieta noche a noche. Difícil 5 sigue siendo la referencia, con la holgura de antes (1,26).
- **Pruebas:**
  - `test_la_regla_de_las_dificultades` revisa la regla;
  - `test_lo_que_aguanta_cada_modo` revisa el piso de cada modo (18, 17 y 14 s por consulta);
  - `BalanceModel.survives()` y `tolerance()` son la base de esas mediciones;
  - `test/dump_tolerance.gd` mide la tabla;
  - los valores nuevos, en `test_balance.gd`.

  En total, 1023 pruebas OK.
- **Prueba al azar:** 400 noches sin fallas (62 ganadas), más 150 de Difícil y 150 de Extremo, también sin fallas.
- **Documentos:**
  - `docs/43` (el plan y su resultado);
  - `CLAUDE.md`;
  - el diseño v2 (§5, §14 y el registro);
  - `docs/02` §6;
  - `docs/04` (AP);
  - `docs/00_log.md`.

### Errores encontrados

- Ninguno. Al escribir `CLAUDE.md`, OneDrive hizo responder "no such file" a Edit, pero el cambio quedó escrito (está anotado en `CLAUDE.md`).

### Pendientes Código

- [ ] **Commit de esta parte** (preguntarle a Benja; sin sus `.aseprite` nuevos ni `docs/41`), sin push.
- [ ] Ajustar los descuentos (5 y 15 s) o el piso de cada modo con lo que digan Benja y los testers. Si los testers siguen perdiendo en la ola final de Difícil, el siguiente paso es dejar Difícil con el mismo tiempo que Normal.
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [ ] **Probar las dificultades reguladas** (`docs/04`, AP): Normal 5, Difícil 1, 4 y 5, y Extremo 1 y 5.
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

---

## Sesión 22 (sexta parte) — 3 de diciembre de 2026 — El tutorial en 3 rondas y la señal más justa

Benja trajo el feedback de las pruebas con personas. **Sobre el tutorial,** pidió:

- 3 rondas pauteadas de ayudar a León y a Agustín a molestar a Gonzalo, con 3 filas distintas del cuaderno (la primera, la última y la segunda);
- que, si el jugador se equivoca, León explique por qué no es la fila que creyó, sin llenar el chat;
- "primera" / "first" en rojo.

**Sobre el juego,** pidió:

- que la señal baje más lento, sin cambiar las interferencias;
- que volver a preguntar cueste 2 s;
- que la estática empiece tapando palabras que no importan, como aviso, y tape cualquier cosa si la señal sigue bajando.

Claude hizo un plan (`docs/42`, Plan 9.13) y Benja contestó 4 preguntas:

- la ronda 2 va en el chat de Agustín;
- la calavera va al final de la ronda 3;
- se ve un solo intento fallido por ronda;
- la señal baja a 2/3 de su velocidad.

Benja aprobó el plan y se ejecutó en la misma sesión.

### Realizado

- **El tutorial en 3 rondas** (`data/nights/night_0.tres`, `TutorialChat`, `RequestManager`):
  - **Ronda 1 (León):** Gonzalo está enojado y con hambre, así que vale la primera fila. Es como antes hasta la página.
  - **Ronda 2 (Agustín, en su chat):** León te manda con él, y su entrada se desbloquea y parpadea. Gonzalo está de buen humor y recién comido: vale «En cualquier otro caso».
  - **Ronda 3 (León):** Agustín te manda de vuelta. Gonzalo tiene hambre: vale la segunda fila. Después se pide **la calavera** (el desodorante) y llega el video.
  - **Las rondas 2 y 3 llegan con Gonzalo identificado:** el amigo cuenta qué le hicieron y pide abrir la página. En el cuaderno de Agustín no hay ninguna abierta, y con el pedido nuevo de León vuelve al índice. Si ya está abierta, no la pide. Después pide que le pregunten qué ve y qué oye, y que escuche el audio. Cada paso parpadea.
  - **Las correcciones:** cada acción equivocada tiene su propia corrección, según la fila donde es la ✓. Por ejemplo: "Sí tiene hambre, pero también está enojado, y esa fila va más arriba: vale la primera que se cumpla". Las 3 rondas tienen sus correcciones, y también el paso de la calavera.
  - **Un intento a la vista:** cada error nuevo de la ronda borra la respuesta y la corrección anteriores (`ChatMessage.slot`).
  - Las rondas son datos de la noche 0, editables en el Inspector (grupo «Ronda» de cada solicitud). El validador revisa que no falte ninguna corrección.
- **"primera" / "first" en rojo** (`^así^` en los textos del tutorial), en la regla y en la corrección que la repite.
- **La señal baja a 2/3 de su velocidad** en las 15 noches: cada `signal_decay_interval` se multiplicó por 1,5 (de 3 a 6 s por punto, a 4,5 a 9 s). Las interferencias siguen quitando 40.
- **Volver a preguntar cuesta 2 s** (`BalanceData.reask_cost`). El botón con el ícono de estática dice "−2 s", y el aviso de la pestaña muestra lo que costó. Con 5 s o menos sigue sin poderse.
- **La estática empieza con un aviso:** de 50 a 70 de señal solo tapa el 20 % de las palabras de relleno de las consultas. Nunca tapa:
  - lo amarillo, lo azul ni el audio;
  - el lugar;
  - la respuesta "nada";
  - la historia ni las decisiones.

  Así no obliga a volver a preguntar. Bajo 50 tapa como antes. Las barritas van en ámbar de 50 a 70 y en rojo bajo 50 (antes, bajo 30).
- **Textos nuevos** en `ui.csv`, con su inglés: las líneas de las rondas y las correcciones (la lista, en `docs/42` §1.3). `TUTORIAL_LEON_STATIC_EXPLAIN` también cambió: ahora explica el aviso y los 2 s.
- **El audio de una ronda ya terminada no late ni cuenta.**
- **Pruebas:** 1021 OK. Hay pruebas nuevas en `test_tutorial_chat`, `test_chat_message`, `test_chat_message_view`, `test_request_manager`, `test_tutorial_desk`, `test_chat_static`, `test_friend_request`, `test_chat_panel`, `test_validator_catalog`, `test_catalog` y `test_translations`, y el catálogo de prueba tiene las 3 rondas.
- **Prueba al azar:** 400 noches sin fallas (65 ganadas) y 200 tutoriales sin fallas, en español y en inglés. Con el jugador ideal, el tutorial dura unos 190 s.
- **Capturas:** `C:\dev\capturas\s22c\` (`s22c_es_*` y `s22c_en_*`, de `test/capture_s22c.gd`).
- **Documentos:**
  - `docs/42` (el plan y su resultado);
  - `CLAUDE.md` (la decisión, lo técnico y el aviso de la prueba al azar);
  - el diseño v2 (§5, §8.2, §8.4 y §10.1);
  - `docs/02` (§3.2, §4 y §6);
  - `docs/04` (AO);
  - `docs/00_log.md`.

### Errores encontrados

- **Un error de tipo en `test/random_player.gd` dejaba la prueba al azar colgada,** sin fallar ni avisar. Anotado en `CLAUDE.md`.
- La reimportación creó los `.import` de 2 sprites nuevos de Benja (`gonzalo_sprite` y `matias_sprite`), como lo haría el editor.

### Pendientes Código

- [x] **Commit de esta parte** (lo autorizó Benja, sin sus `.aseprite` nuevos ni `docs/41`), sin push.
- [ ] Ajustar las rondas, el 20 % del aviso o la velocidad de la señal con lo que digan Benja y los testers.
- [ ] Si Benja corrige los textos de las rondas, revisar que cada corrección siga diciendo la verdad: que hable de la fila donde esa acción es la ✓.
- Siguen abiertos los pendientes de código de las partes anteriores de S22 y de F6.

### Pendientes Externos

- [ ] **Probar el tutorial en 3 rondas y la señal nueva** (`docs/04`, AO), o ver antes las capturas de `C:\dev\capturas\s22c\`.
- [ ] **Corregir los textos nuevos** de `ui.csv` (`docs/42` §1.3) y el nuevo `TUTORIAL_LEON_STATIC_EXPLAIN`.
- Siguen abiertos los pendientes externos de las partes anteriores de S22 y de F6.

---

## Sesión 22 (quinta parte) — 30 de noviembre de 2026 — La portada con el logo y la flecha en el centro

Benja pidió una portada más simple, que se vea bien en la pestaña del navegador (solo su logo sobre negro), y que en Audio Sync la flecha calce con el centro del cuadrito en cada pulso: en el borde izquierdo se sentía atrasada y confundía.

### Realizado

- **La portada con el logo** (`C:\dev\capturas\titulo_final\`): `portada_logo.png` (630×500, el logo de `kalku_title_logo_sprite` a ×4, centrado por su parte visible, sobre `#000000`), `portada_logo_x4.png` (2520×2000) y `portada_logo_lista.png` (315×250). Hecha con Aseprite y Pillow, fuera del proyecto.
- **La flecha llega al centro de cada cuadrito en su pulso** (`scripts/ui/mixer_view.gd`): `marker_x()` suma medio cuadrito y `_marker_offset()` cuenta desde el centro de la primera luz. El triángulo pasó a filas de ancho par (10, 8, 6, 4 y 2), como las luces de 10 px, para que su punta quede justo en el centro, en píxeles enteros. **El destello sigue al sonido:** un cuadrito destella desde su pulso (la punta en su centro) hasta el pulso siguiente (la punta en el centro del otro), y sale del mismo píxel que la flecha (`playhead()`). Ya no hay un tramo sin destello entre 2 cuadritos.
- **El video nuevo** (`test/record_s22_sync.gd`, sin cambios): `C:\dev\capturas\s22b\sync_flecha.mp4` y `sync_flecha_lento.mp4`, la fila sin la base a 60, 90 y 145 golpes por minuto.
- Pruebas: la del fantasma y `test_el_destello_va_con_la_flecha` esperan la punta en el centro. **1007 pruebas OK.**
- Documentos: `CLAUDE.md` (la decisión del 29-nov y lo técnico), el diseño v2 (§5) y `docs/04` (AL).

### Errores encontrados

- Ninguno.

### Pendientes Código

- [ ] **Commit de esta parte** (preguntarle a Benja; hay cambios de F6 sin commit en el mismo árbol).
- Siguen abiertos los pendientes de código de la cuarta parte de S22.

### Pendientes Externos

- [ ] **Ver `C:\dev\capturas\s22b\sync_flecha_lento.mp4`** y probar el ritmo en el juego (`docs/04`, AL).
- [ ] **Elegir la portada de itch.io** (la del logo o la A) y subirla.
- Siguen abiertos los pendientes externos de la cuarta parte de S22.

---

## Sesión F6 — 30 de noviembre de 2026 — El juego en inglés

Benja pidió traducir todo lo que hace falta para jugar (la interfaz, el guion, el chat y el cuaderno), con los chilenismos reemplazados por su equivalente natural en inglés y sin líneas nuevas, una opción de idioma en Opciones y, la primera vez que se abre el juego, un menú negro con "Language" en ámbar y la lista de idiomas con sus banderas (EE. UU. para el inglés y Chile para el español). También, una copia en inglés del documento compartido del guion. Es la sesión F6 de `docs/35`, hecha antes de tiempo y en Opus 5.5. Contestó 5 preguntas: los nombres de las criaturas, el canal (pidió 4 nombres nuevos y eligió **Dead Air**), el idioma solo en el menú principal y "Español" en su propio nombre.

### Realizado

- **Los 802 textos en inglés** (columna `en` de `data/text/ui.csv`, `phone.csv`, `notebook.csv` y `messages.csv`): la interfaz, el tutorial, el cuaderno con el lore, las reglas y las acciones de las 7 criaturas, las consultas con sus variantes, señuelos, observaciones y reacciones, y la historia de las 5 noches. La columna `es` no cambió. Tue Tué, Calchona, Trauco e Imbunche conservan su nombre; El Cuero, La Viuda y El Basilisco son the Hide, the Widow y the Basilisk; los brujos, the warlocks. El glosario, en `docs/40_glosario_ingles.md`.
- **Las traducciones registradas:** Godot genera `*.en.translation` y los 8 están en `project.godot`.
- **La elección de idioma de la primera vez** (`scenes/menu/language_select.tscn`, `scripts/ui/language_select.gd`, la escena principal nueva): negra, "Language" en ámbar a 33 px y English y Español uno bajo otro con su bandera, con el mouse o el teclado. Al elegir, se guarda y se abre el menú; las veces siguientes abre el menú directo.
- **El idioma en las Opciones del menú principal** (`OptionsPanel`, fila `Language` con un botón por idioma): cambia al tiro y el menú y el panel vuelven a escribir sus textos (`NOTIFICATION_TRANSLATION_CHANGED`), con la dificultad marcada como estaba. En la pausa no aparece. Se guarda en `user://settings.cfg` (`GameSettings.language`, `LANGUAGES` y `apply_language()`); sin elegir, español.
- **Las banderas** (`art/ui/flag_us.png` y `flag_cl.png`, 41×28, pixel art de Claude con contorno negro; `make_ui_art.py flags`).
- **Los videos del tutorial en inglés** (`video/tutorial/en/`, `VIDEO_LANG=en tools/make_tutorial_videos.sh`): la Mano mostraba "Videos: 0 de 3". Cada tarjeta elige el suyo (`TutorialCardData.localized_videos` y `video_for()`).
- **Lo que no cabía, acortado** (capturas a 1280×720 en `C:\dev\capturas\f6\`): los botones de preguntar ("WHAT DO YOU SEE?" se montaba sobre su costo: ahora SIGHTS? y SOUNDS?), el título de las reglas del cuaderno y 3 acciones que ocupaban 2 líneas en el chat.
- **La noche 5, a la medida:** en inglés las líneas tienen más palabras y la noche 5 de Extremo pedía 100,7 % de batería (99,9 % en español). 16 líneas de la noche 5 se acortaron a las palabras del español, con el mismo sentido: ahora pide 99,9 %, igual.
- **El guion en inglés** en un documento compartido nuevo, "Spook Dial — Scripts of the 5 nights (English)" (<https://claude.ai/artifact/1YPC9gHCT6swLF35xyB5Hw>): las mismas secciones y tablas que el español, con cada línea igual a la del juego (revisado con un script), más el glosario.
- **Pruebas:** `test_translations.gd` reescrita (cada texto con inglés, los mismos {valores}, `*frases*`, `~azul~`, BBCode, líneas y viñetas que el español, y el validador en los 2 idiomas), `test_language_select.gd` nueva, y pruebas nuevas en `test_game_settings`, `test_options_panel`, `test_main_menu`, `test_tutorial_cards`, `test_project_settings` y `test_balance` (las 15 noches también en inglés, `BalanceModel.text_locale`). La prueba al azar acepta `lang=en`, `capture_plan95.gd` acepta el idioma y `test/capture_f6.gd` captura las pantallas.
- **1007 pruebas OK** (994 de antes, con 2 reescritas, y 13 nuevas) y **1200 noches al azar sin fallas**: 400 en español (`tools/play_random.sh 400 12 1`, 56 ganadas) y 800 en inglés (`lang=en`, 59 y 55 ganadas, antes y después de los últimos ajustes). Sin commits todavía: se le pregunta a Benja (regla 11).
- **Los 2 arreglos de Benja al guion en inglés:** la línea de León en el susto de la noche 1 pasó de "A fart lol" a "I farted hehe" (`STORY_N1_SCARE_2`), y la de Agustín, a "Nope. Bye. I'm getting the hell out of here" (`STORY_N1_SCARE_6`).
- Documentos: `docs/40` (nuevo), `CLAUDE.md` (la decisión, el documento y lo técnico), el diseño v2 (§1, §5, §19 y los cambios), `docs/04` (AN), `docs/05` (el punto 11) y `docs/00_log.md` (F6 hecha).

### Errores encontrados

- **Godot no genera el `.translation` de una columna vacía:** el `messages.en.translation` que había era del 3-nov. Con la columna llena, se generan los 4.
- **Las líneas de la historia duran según su idioma** (por sus palabras): una traducción más larga alarga la noche. Por eso la prueba de equilibrio corre también en inglés.
- Mi primer script de capturas dejaba el juego en pausa después de capturar la pausa, y la pantalla de la noche perdida no aparecía (su fundido no corría). Era del script, no del juego.

### Pendientes Código

- [ ] **Commit de esta sesión** (preguntarle a Benja).
- [ ] Si Benja corrige el guion en el documento compartido en inglés, copiar sus cambios a `messages.csv` (columna `en`), reimportar y volver a correr `test_balance.gd` (la noche 5 de Extremo está justo en 99,9 %).
- [ ] Si un texto en español cambia, cambiar también su inglés (`test_translations.gd` avisa si falta, pero no si quedó desactualizado).
- [ ] Si cambia el arte que se ve en los videos del tutorial, grabarlos en los 2 idiomas.
- Siguen abiertos los pendientes de código de S22 (cuarta parte y anteriores).

### Pendientes Externos

- [ ] **Probar el inglés y la elección de idioma** (`docs/04`, AN).
- [ ] **Revisar el inglés** (`docs/40`, "Lo que revisa Benja"): el guion en su documento compartido y los textos de los CSV.
- [ ] Si quieres, redibujar las banderas (`art/ui/flag_us.png` y `flag_cl.png`, 41×28).
- Siguen abiertos los pendientes externos de S22 (cuarta parte y anteriores).

---

## Sesión 22 (cuarta parte) — 30 de noviembre de 2026 — El arte del título: la portada de itch.io y el menú

Benja quería una portada para itch.io que no fuera solo el título sobre negro. Eligió la idea de Claude: el cuarto a oscuras, Matías de espaldas frente al PC y la criatura en la ventana, que también fuera la pantalla de título. Pidió que fuera bien oscura, con pocos colores y solo 2 luces (la pantalla, azul y potente, y la ventana, tenue y blanca azulina), siluetas casi negras, el foco en el título, una máscara de oscuridad gradual y realista, el viento de las cortinas y un color cohesivo. Después hizo la silueta de Matías en su silla alta y el logo, y pidió exportar a la mayor resolución práctica, el GIF y el menú con el arte nuevo, conservando la cinta VHS y todos sus sonidos.

### Realizado

- **La luz** (`shaders/title_light.gdshader`): cada sprite se ilumina según dónde está en el cuarto. La pantalla y la ventana son luces de área que bajan con el cuadrado de la distancia, cada sprite recibe una parte de cada una (la pared y las cortinas poca; el escritorio toda la de la pantalla), un resplandor en el aire aclara de a poco la oscuridad alrededor de la pantalla, el exterior lo ilumina la luna, la criatura es negra con sus ojos rojos, la pantalla brilla pareja y la silueta de Matías es casi negra con un borde de luz donde la toca la pantalla. Todo se reduce a una paleta de 8 azules por luz (`art/ui/title_palette.png`, editable en Aseprite) con una trama de Bayer en los píxeles del arte.
- **La escena** (`scenes/menu/title_art.tscn`, `scripts/ui/title_art.gd`): los sprites del cuarto en su lugar del juego, la silueta de Benja frente a la pantalla, la criatura en la ventana con su sombra en el escritorio y el viento de siempre. Las luces se ajustan en el Inspector y se ven en el editor.
- **La silueta de Matías:** primero una provisional de Claude (con audífonos), reemplazada por la de Benja (`art/sprites/mati_title_sprite.aseprite`, 572×390). Tenía 12 huequitos que se veían como chispas; Benja los arregló.
- **La portada A** (la elegida): centrada en el PC, con la ventana corrida 60 px para que entren la criatura y el título, y sin los diales. **Exportada** (`tools/export_title_art.sh`) a `C:\dev\capturas\titulo_final\`: los PNG ×4 (la pantalla de 5120×2880 y las portadas de 2520×2000, sin suavizar, comprobados píxel a píxel) y los **GIF ×2** de la pantalla (2560×1440) y de la portada A (1260×1000): un loop sin cortes de 7,7 s con una ráfaga de 3 vueltas, solo con los colores de la paleta.
- **El menú** (`scenes/menu/main_menu.tscn`, `scripts/ui/main_menu.gd`): el arte del título de fondo, con la cinta VHS encima y todos sus sonidos, la respiración y el viento iguales que antes (el viento es el del arte: mismo sonido, volumen, canal y ráfagas). Sin la capa que oscurecía ni el marco. El logo de Benja (`kalku_title_logo_sprite`, 140×40) a ×3 arriba, y los botones flotando en ámbar entre el logo y el PC (`scenes/ui/title_menu_theme.tres`): Continuar, Nueva partida, Opciones y Salir (Benja eligió dejarlo). Continuar dice solo "Continuar", y "Noche N · Dificultad" aparece a su derecha con el mouse encima o con el foco. La confirmación y la lista de dificultades también flotan.
- **La cinta VHS, más suave** (Benja: era invasiva): en el material del menú (`main_menu.tscn`), el grano baja de 0,1 a 0,05, las líneas de 0,12 a 0,06, los colores corridos y el temblor de 0,6 a 0,3, la franja de tracking de 0,5 a 0,25, el parpadeo de 0,04 a 0,02 y la viñeta de 0,3 a 0,2; los glitches cortos llegan cada 10 a 20 s (antes 4 a 10) y los largos cada 40 a 70 s (antes 18 a 35), y descomponen la imagen al 60 % (`glitch_strength`, nuevo en `MenuVhs`). Los sonidos no cambian. Capturas: `C:\dev\capturas\menu_titulo_v2\`.
- **Textos:** `MENU_CONTINUE` pasa a "Continuar" y se agrega `MENU_CONTINUE_INFO` ("Noche {night}") en `ui.csv`.
- Pruebas: `test_main_menu.gd` actualizado (la noche guardada al pasar el mouse y con el foco, el viento del arte, el logo a ×3, la columna sin marco y la cinta VHS entre el arte y el logo). **994 pruebas OK** y 4 partidas enteras por el menú sin fallas (`play_flow.gd`).
- Documentos: `CLAUDE.md` (la decisión, la regla 10 con el logo a ×3 y lo técnico), el diseño v2 (§5 y los cambios), `arte_pendiente.md`, `docs/04` (AM) y `docs/00_log.md`.

### Errores encontrados

- **Godot no reimporta solo un PNG cambiado** al correr un script: siguió usando la silueta vieja hasta correr `--import`.
- **Un hueco transparente dentro de una silueta se ve como una chispa** con el borde de luz.
- Los GIF agrandados no caben en memoria si ffmpeg calcula la paleta en la misma pasada: se hace en 2.

### Pendientes Código

- [ ] **Commit de esta parte** (preguntarle a Benja).
- [ ] Iterar el menú con lo que diga Benja (el lugar del logo y de los botones, el color al pasar el mouse, el candado de la dificultad bloqueada, que casi no se ve sobre el arte).
- [ ] Si Benja quiere, volver a exportar las portadas y los GIF con su logo en vez del título en Departure Mono.
- [ ] **S22 sigue** con las próximas notas que dé Benja.
- Siguen abiertos los demás pendientes de código de la segunda parte de S22.

### Pendientes Externos

- [ ] **Probar el menú nuevo** (`docs/04`, AM).
- [ ] **Subir la portada A y su GIF a itch.io** (`C:\dev\capturas\titulo_final\`).
- [ ] **Corregir el texto nuevo** de `ui.csv`: `MENU_CONTINUE_INFO` ("Noche {night}").
- Siguen abiertos los demás pendientes externos de la segunda parte de S22.

---

## Sesión 22 (tercera parte) — 30 de noviembre de 2026 — La flecha, el destello y el sonido, juntos

Benja, al revisar el ritmo: la flechita de arriba y el destello de cada cuadrito no parecían sincronizados (el destello iba siguiendo a la flecha). Pidió que ambos sigan el audio, que el cuadrito se ilumine cuando la flecha está en su borde izquierdo y que cambie al siguiente cuando la flecha pasa el borde derecho del anterior, y un video de ambos sobre una pista sin la base.

### Realizado

- **Sí estaban desfasados:** la flecha llegaba al **centro** del cuadrito en el golpe, pero el cuadrito destellaba **en el golpe**, con la flecha ya a la mitad, y seguía así hasta que la flecha iba por la mitad del siguiente. El destello llegaba 5 de los 14 píxeles tarde: entre 75 y 120 ms, según el tempo.
- **Ahora salen del mismo píxel** (`scripts/ui/mixer_view.gd`): la punta de la flecha llega al **borde izquierdo** de cada cuadrito en su golpe, y un cuadrito destella mientras la punta está encima, desde su borde izquierdo hasta su borde derecho (`playhead()`). En los 4 píxeles entre 2 cuadritos no destella ninguno: así se cumplen las 2 condiciones de Benja a la vez, porque el borde derecho de uno y el izquierdo del siguiente están separados.
- **El sonido, en el golpe:** los sonidos del ritmo (la base, los aplausos y los bips de la cuenta) se lanzan antes, tanto como la latencia de la salida de audio (`AudioSyncRound.sounds_due()` y `AudioServer.get_output_latency()`, hasta 0,1 s; en el PC de Benja, 10 ms con WASAPI), y lo que se ve no cambia. El golpe de Matías suena al apretar, como antes.
- **El video** (`test/record_s22_sync.gd`): `C:\dev\capturas\s22\sync_flecha.mp4` y `sync_flecha_lento.mp4` (a la mitad de la velocidad), la fila ampliada ×4 con los VU-metros, a 60, 90 y 145 golpes por minuto, donde solo suenan los aplausos del amigo y los golpes de Matías, que golpea justo a tiempo. **Medido en el video:** en los 1676 cuadros, el cuadrito que destella es el que tiene la punta encima; cada destello empieza con la punta en su borde izquierdo, y cada aplauso y golpe suena en ese mismo cuadro o el siguiente (a menos de 17 ms, que es lo que dura un cuadro del Movie Maker).
- Pruebas: `test_el_destello_va_con_la_flecha` y `test_los_sonidos_se_adelantan_por_la_latencia` (en `test_mixer_view.gd`), `test_los_sonidos_salen_antes` (en `test_audio_sync_round.gd`), y la del fantasma espera la flecha en el borde izquierdo. **994 pruebas OK y 400 noches al azar sin fallas.**
- Documentos: `CLAUDE.md`, el diseño v2 (§10.6), `docs/04` (AL) y `docs/00_log.md`.

### Errores encontrados

- **El destello iba detrás de la flecha** (arriba).
- Al terminar la ronda con el último golpe, la flecha y el destello se van en ese mismo instante (la ronda ya terminó); en el video se nota en el último golpe de cada ronda.

### Pendientes Código

- [ ] **Commit de esta parte** (preguntarle a Benja).
- [ ] Ajustar el fantasma y el marcador con lo que digan Benja y los testers (el color, el tamaño, cuánto antes entra).
- [ ] Ajustar la cuenta regresiva con lo que digan Benja y los testers (el tamaño, el bip, cuánto dura).
- [ ] **S22 sigue** con las próximas notas que dé Benja.
- Siguen abiertos los demás pendientes de código de la segunda parte de S22.

### Pendientes Externos

- [ ] **Ver `sync_flecha.mp4`** y probar el fantasma y el video de la Mano (`docs/04`, AL).
- Siguen abiertos los demás pendientes externos de la segunda parte de S22.

---

## Sesión 22 (segunda parte) — 29 de noviembre de 2026 — El fantasma de Audio Sync y el video de la Mano

Dos notas más de las pruebas con personas. **(1)** En el video de la tarjeta de la Mano (el final del tutorial) la Mano no aparecía. **(2)** El ritmo del mixer era difícil para quien no conoce el género: Benja pidió que, en el turno del jugador, la corrida del amigo quede como fantasma sobre los 8 cuadritos, para no tener que memorizar el ritmo y poder reaccionar siguiendo el marcador de la posición. Benja pidió hacer ambas cosas y un commit (que incluye la primera parte de S22, que no tenía commit), para subir la versión corregida.

### Realizado

- **El video de la Mano** (`test/record_tutorial_clips.gd`): desde S21r, la noche 3 espera la llamada grupal congelada, así que en el clip la Mano nunca avanzaba y se quedaba fuera de la pantalla (x 1280), y las entradas del PC parpadeaban con la alarma de la llamada (se veía en el clip de la ventana). Ahora los clips quitan la historia (`requests.story = null` y `call_opened()`). La Mano parte con las garras ya sobre la pared iluminada (a la derecha la pared es negra, como ella), llega al dial de Connection en unos 4 s, lo agarra y lo baja 1,5 s, y recién entonces sube el celular y el cursor aprieta FLASH (antes el flash llegaba casi al mismo tiempo que ella). **Se regrabaron los 4 videos** (`video/tutorial/`, con `tools/make_tutorial_videos.sh`) y se revisaron cuadro a cuadro: la Mano se ve avanzar, agarrar y desaparecer con el flash, y en la ventana el reloj corre y las entradas no parpadean.
- **El fantasma del ritmo** (`scripts/ui/mixer_view.gd`): al empezar el turno de Matías, las luces del amigo pasan a un azul apagado (`GHOST_LIGHT`) en lugar de apagarse; las acertadas se ponen verdes encima y, al terminar, lo que faltó se pone rojo, como antes.
- **El marcador de la posición:** un triangulito claro (9 px de ancho, con borde oscuro) sobre la fila, que la recorre de forma continua en la parte del amigo y en la de Matías, y llega al centro de cada luz justo en su corchea (cuando aplaude el amigo o cuando hay que golpear). Entra una corchea antes de cada parte, desde la izquierda, y no se ve en la cuenta, durante la cuenta regresiva ni al terminar. La lógica es `AudioSyncRound.marker()` (pura) y el dibujo, `MixerView.marker_x()` y `_draw_marker()`, en píxeles enteros. La luz de la corchea actual sigue aclarándose, como antes. Vale en todos los modos y en el tutorial.
- Pruebas: `test_el_marcador` (en `test_audio_sync_round.gd`) y `test_el_ritmo_queda_como_fantasma_y_el_marcador_lo_recorre` (en `test_mixer_view.gd`), y la del primer golpe adelantado espera el fantasma en vez de las luces apagadas. **991 pruebas OK y 400 noches al azar sin fallas.**
- Capturas: `C:\dev\capturas\s22\9_amigo_marcador.png`, `10_fantasma.png` y `11_en_la_luz.png` (`test/capture_s22.gd`), y `audio_sync.mp4` regrabado con el fantasma.
- Documentos: `CLAUDE.md` (la decisión y lo técnico, también lo de los clips), el diseño v2 (§10.6 y la lista de cambios), `docs/02` (§6), `docs/04` (AK actualizado y AL nuevo) y `docs/00_log.md`.

### Errores encontrados

- **Los clips del tutorial se grababan con la noche congelada** (arriba). El de los medidores y el del celular no se notaban porque cambian el estado a mano.

### Pendientes Código

- [x] **Commit de S22** (lo pidió Benja): la primera parte y esta, juntas.
- [ ] Ajustar el fantasma y el marcador con lo que digan Benja y los testers (el color, el tamaño, cuánto antes entra).
- [ ] Ajustar la cuenta regresiva con lo que digan Benja y los testers (el tamaño, el bip, cuánto dura).
- [ ] **S22 sigue** con las próximas notas que dé Benja.
- [ ] **Integrar los sonidos de pueblos originarios** cuando estén (de S21aa): si no son `.wav`, cambiar las rutas en `end_screen.tscn`, y ajustar las duraciones en `test_sounds.gd`. Si `end_dawn` dura mucho más de 9 s, que no tape el botón de la noche siguiente.
- [ ] **Lo que queda con "Spook Dial"** (se le pregunta a Benja antes): `project.godot` (`config/name`), `export_presets.cfg` (`application/product_name` y `SpookDial.exe`) y los documentos.
- [ ] Iterar el tráiler con lo que diga Benja.
- [ ] **S21v** (Opus 5.5 · high), de S21u.
- Siguen abiertos los demás pendientes de código de S21x, S21u y S21m.

### Pendientes Externos

- [ ] **Probar el fantasma de Audio Sync y el video de la Mano** (`docs/04`, AL).
- [ ] **Probar la cuenta regresiva de Audio Sync** (`docs/04`, AK), o ver primero `C:\dev\capturas\s22\audio_sync.mp4`.
- [ ] **Subir la versión corregida** (Benja).
- [ ] **Corregir el texto nuevo** de `ui.csv`: `MIXER_GO` ("Ya").
- [ ] Si quieres otro sonido para la cuenta, buscarlo (`sonidos_pendiente.md`, "Audio Sync e interferencias") y dejarlo con el mismo nombre (`sync_count.wav` y `sync_go.wav`).
- [ ] **Probar la pantalla de victoria** (`docs/04`, AJ), de S21aa.
- [ ] **Buscar los 5 sonidos de pueblos originarios** (`sonidos_pendiente.md`, "La pantalla de victoria") y corregir los textos de la victoria (de S21aa).
- [ ] **Ver el tráiler**, subirlo a YouTube, guardar el certificado de Pixabay y cambiar el nombre en itch.io (de S21y y S21z).
- Siguen abiertos los pendientes externos de S21x, S21u y S21m.

---

## Sesión 22 — 28 de noviembre de 2026 — Audio Sync con cuenta regresiva (feedback de los testers)

Primera parte de S22, las correcciones tras las pruebas con personas. Muchos testers dijeron que en el ritmo del mixer "se siente muy encima el momento en que uno debe hacer el ritmo". Benja pidió que la cuenta del metrónomo antes del ritmo del amigo sea de 2 golpes en vez de 4; que entre el ritmo del amigo y el turno del jugador haya 2 golpes más, partidos en 4, con "3", "2", "1" y "YA" grandes, blancos y centrados en el mixer, que crezcan al entrar y tengan un sonido característico; y que durante esa espera no se borren las luces del ritmo. Además, un bug visual que vieron los testers: la luz del primer golpe a veces no se encendía, quizás porque golpeaban un poco antes. Sin commits: se le pregunta a Benja (regla 11).

### Realizado

- **La ronda tiene 4 partes** (`scripts/core/audio_sync_round.gd`): la cuenta, de 2 golpes (4 corcheas); el amigo; **la cuenta regresiva**, de 2 golpes (4 corcheas, una por número), y Matías. Sigue durando 24 corcheas (antes 8 + 8 + 8; ahora 4 + 8 + 4 + 8), así que el modelo de equilibrio da lo mismo. La base suena más fuerte al empezar el amigo y al empezar Matías (antes, cada 8 corcheas desde la cuenta, que con la cuenta nueva ya no calzaba). Los golpes durante la cuenta regresiva no cuentan, salvo en los 0,15 s antes del turno de Matías, como antes.
- **La cuenta regresiva en el mixer** (`scripts/ui/mixer_view.gd`): «3», «2», «1» y «YA» en el centro del mixer, encima de todo, blancos y a 110 px (80 de alto), con un borde oscuro de un píxel de la letra y una sombra. Cada número entra a 44 px, crece hasta 132 y vuelve a 110 en poco más de media corchea, **a saltos de 11 px**, para que la letra pixelada se vea nítida en cada paso (a 1080p queda a 165 px, también nítida). El «YA» sigue creciendo durante la primera corchea de Matías y se va. Mientras dura la cuenta, **las luces del ritmo del amigo siguen encendidas** y abajo dice "¡REPITE EL RITMO!"; al empezar Matías se apagan, como antes.
- **Los sonidos, provisionales de Claude** (`tools/make_sounds.py`): `sync_count`, un bip seco de 880 Hz, casi cuadrado y con los agudos limados (0,13 s, para que quepa en la corchea más corta, de 0,17 s), y `sync_go`, el mismo bip una octava más alto, más largo y con un brillo encima (0,34 s). Son tonales y más agudos que el bombo, el platillo y el aplauso, así que se distinguen sobre la base. Van por "Efectos" a −3 dB (nodos `Count` y `Go` de `mixer_view.tscn`). Medidos en el video grabado: caen cada corchea, a 90 y a 145 golpes por minuto.
- **La luz del primer golpe:** el primer golpe se acepta hasta 0,15 s antes de su corchea, pero al llegar esa corchea el mixer apagaba todas las luces (para que el ritmo se recuerde), y con ellas la verde recién encendida. También pasaba con golpes a tiempo: la entrada se procesa antes que el avance del cuadro, así que un golpe en el mismo cuadro llegaba "antes". Ahora, al apagar las luces se vuelven a encender las de los golpes ya acertados.
- **Texto nuevo:** `MIXER_GO` ("Ya", que el mixer muestra en mayúsculas) en `ui.csv`.
- **Para revisar:** las capturas de `C:\dev\capturas\s22\` (`1_amigo.png` a `8_primer_golpe.png`, de `test/capture_s22.gd`, que lleva la ronda a mano a cada momento) y **`audio_sync.mp4`, con sonido** (`test/record_s22.gd`): una ronda a 90 golpes por minuto y otra a 145, con el primer golpe un poco antes.
- Pruebas: 3 nuevas en `test_audio_sync_round.gd` (la cuenta regresiva, cuánto lleva cada número y sin cuenta al fallar) y 3 actualizadas a las partes nuevas; 4 nuevas en `test_mixer_view.gd` (la cuenta con sus sonidos y las luces encendidas, el tamaño a saltos de 11 px, y el primer golpe adelantado y el del mismo cuadro, que antes fallaban) y el texto nuevo; `test_sounds.gd` con los 2 sonidos. `test/balance_model.gd` saca sus corcheas de la ronda. **989 pruebas OK y 400 noches al azar sin fallas.**
- Documentos: `CLAUDE.md` (la decisión, lo técnico y el aviso sobre importar), el diseño v2 (§10.6 y la lista de cambios), `docs/02` (§6), `docs/04` (AK), `sonidos_pendiente.md` (los 2 sonidos y cómo cambiar el volumen de los del mixer) y `docs/00_log.md`.

### Errores encontrados

- **La luz del primer golpe se borraba** (el bug de los testers; arriba).
- **Importar con el Godot de Linux rompe los `.aseprite`:** no puede correr el Aseprite de Windows, así que reimportó `medallion_sprite` (más nuevo que su importado) y lo dejó con `valid=false`. Se restauró su `.import` con git, se borró su `.md5` y se reimportó con el Godot de Windows: quedó como antes. Anotado en `CLAUDE.md` ("Godot de Linux para las pruebas").
- El primer tamaño de la cuenta (88 px) se veía chico en el mixer: quedó en 110.

### Pendientes Código

- [ ] **Commit de S22** (preguntarle a Benja): solo lo de esta sesión.
- [ ] Ajustar la cuenta regresiva con lo que digan Benja y los testers (el tamaño, el bip, cuánto dura).
- [ ] **S22 sigue** con las demás notas de las pruebas con personas, si hay.
- [x] Los cambios de S21y y S21z, la reescritura de los textos del tutorial y el commit del tráiler (entraron en el commit "v0.3.2" de Benja).
- [ ] **Integrar los sonidos de pueblos originarios** cuando estén (de S21aa): si no son `.wav`, cambiar las rutas en `end_screen.tscn`, y ajustar las duraciones en `test_sounds.gd`. Si `end_dawn` dura mucho más de 9 s, que no tape el botón de la noche siguiente.
- [ ] **Lo que queda con "Spook Dial"** (se le pregunta a Benja antes): `project.godot` (`config/name`), `export_presets.cfg` (`application/product_name` y `SpookDial.exe`) y los documentos.
- [ ] Iterar el tráiler con lo que diga Benja.
- [ ] **S21v** (Opus 5.5 · high), de S21u.
- Siguen abiertos los demás pendientes de código de S21x, S21u y S21m.

### Pendientes Externos

- [ ] **Probar la cuenta regresiva de Audio Sync** (`docs/04`, AK), o ver primero `C:\dev\capturas\s22\audio_sync.mp4`.
- [ ] **Corregir el texto nuevo** de `ui.csv`: `MIXER_GO` ("Ya").
- [ ] Si quieres otro sonido para la cuenta, buscarlo (`sonidos_pendiente.md`, "Audio Sync e interferencias") y dejarlo con el mismo nombre (`sync_count.wav` y `sync_go.wav`).
- [ ] **Probar la pantalla de victoria** (`docs/04`, AJ), de S21aa.
- [ ] **Buscar los 5 sonidos de pueblos originarios** (`sonidos_pendiente.md`, "La pantalla de victoria") y corregir los textos de la victoria (de S21aa).
- [ ] **Ver el tráiler**, subirlo a YouTube, guardar el certificado de Pixabay y cambiar el nombre en itch.io (de S21y y S21z).
- Siguen abiertos los pendientes externos de S21x, S21u y S21m.

---

## Sesión 21aa — 28 de noviembre de 2026 — La pantalla de victoria

Sesión de pulido estético pedida por Benja: la pantalla de victoria se sentía blanda. Pidió que, como en Cuphead, se mostraran a la izquierda y en orden los indicadores del rendimiento ("Tiempo: MM:SS", "Vidas: X/9", "Contenido: N/M") y después, a la derecha, un medallón con la nota, de estética de medallones mapuche (cobre, plata y quizás oro), con placeholders hasta que él dibuje los sprites; que diera sensación de victoria y alivio sin romper la estética, y que tuviera efectos de sonido, provisionales hasta que él consiga sonidos de pueblos originarios. Respondió 4 preguntas (eligió las recomendadas): **Tiempo** es lo que duró la noche y va además una línea de **Espera** (lo que de verdad da la nota); **S oro, A plata, B cobre y C cobre gastado con pátina**; **sin marco, sobre un amanecer**; y **rombos** con los puntos de la nota. Aprobó el diseño antes de programarlo. Sin commits: se le pregunta a Benja (regla 11).

### Realizado

- **La secuencia de la victoria** (`scripts/ui/end_screen.gd`, `scenes/ui/end_screen.tscn`), al ganar una noche de la 1 a la 5, en unos 7 s: el cuarto se calla en 1,5 s mientras se oscurece; sin marco, el fondo se aclara de abajo hacia arriba como un amanecer apagado, en bandas con trama de píxeles; arriba, "NOCHE 1" en ámbar y "Llegaste a las …"; a la izquierda, una por una y con un golpe de kultrún, **TIEMPO**, **ESPERA**, **VIDAS** y **CONTENIDO**, con puntos guía, el valor que sube contando con tics y, en Espera y Vidas, 3 rombos que se llenan en el metal de la nota; medio segundo de silencio; a la derecha, **el medallón sale de la oscuridad** (en 5 escalones de luz), cae 10 px, aparece un resplandor con trama detrás, la pantalla tiembla 2 px, lo cruza un brillo y aparece "Nota A" en su metal; al final, la trutruka del alivio, lo que viene ("Para la noche 2, el cuaderno suma: …", o la victoria y lo desbloqueado) y los botones. **Un clic o una tecla la salta.** Con "Reducir destellos", sin el brillo. La derrota y el final del tutorial siguen con el marco de antes.
- **Lo que se muestra** (`scripts/core/night_results.gd`, nuevo, lógica pura): la duración (los segundos de la noche, sin pausas ni la espera de la llamada), la espera redondeada contra la meta, las vidas que quedan contra las del comienzo (`health + health_lost`: 9, o 7 en Extremo, porque su herida inicial no cuenta para la nota), los videos contra la cuota (pueden pasar de la cuota con la calavera) y los puntos y la letra de `NightGrade`. `EndingText.outlook()` es el resumen sin la línea de los videos, que ya es una línea de la pantalla; `grade_detail()` se quitó.
- **Cada línea** es `scenes/ui/end_stat_row.tscn` (`scripts/ui/end_stat_row.gd`) y sus puntos guía, `scripts/ui/leader_dots.gd`. El marco (`framed_box.gd`) se puede apagar (`framed`).
- **Los medallones de Benja** (`art/sprites/medallion_sprite.aseprite`, que dibujó durante la sesión y pidió integrar): 4 cuadros de 36×36 con sus tags (`C`, `B`, `A` y `S`), que Aseprite Wizard importa como `SpriteFrames` (`EndScreen.medal_frames`). Como son pocos píxeles, Benja pidió verlos lo más grande posible: **a ×7** (252×252, entero para que cada píxel quede parejo; `MEDAL_SCALE`), con la zona del medallón agrandada a 260×300 y el resplandor centrado. Dos arreglos al cargarlos, sin tocar su archivo: cada cuadro se copia a una textura suelta (el recorte de la hoja hacía que el brillo se calculara sobre los 144 px de la hoja) y **el negro de su capa de fondo que toca el borde se vuelve transparente** (las esquinas se veían como un cuadrado negro; el negro de adentro, como las patas de choike, se queda). El color de cada metal (los rombos, "Nota …" y el resplandor) se sacó de su paleta. Los medallones provisionales de Claude y su receta en `make_ui_art.py` se quitaron; el script sigue generando los rombos (`end_pip_full.png` y `end_pip_empty.png`).
- **Dos shaders:** `shaders/dither_glow.gdshader` (degradado vertical o radial en pocas bandas con trama de Bayer de 4×4, en píxeles del arte: el amanecer y el resplandor) y `shaders/medal_shine.gdshader` (la luz que sube en escalones y el brillo en diagonal, que no pinta el contorno negro).
- **Los sonidos provisionales** (`tools/make_sounds.py`): `end_stat` (kultrún), `end_tick` (una semilla en una calabaza), `end_pip` (chapitas de plata), `end_medal` (kultrún y una lluvia de chapitas) y `end_dawn` (una trutruka lejana que sube una quinta sobre un zumbido grave), todos por el canal "Efectos". Medidos en un video del juego: el cuarto se calla en medio segundo, el golpe del medallón es lo más fuerte (−13 dB) tras un silencio total y la trutruka queda debajo (−22 dB).
- **El cuarto se calla al ganar** (`Desk.hush_room()`): la música (`MusicPlayer.silenced`), el viento (como en Audio Sync) y un fundido del ambiente, la criatura y una alucinación. Al perder, sigue sonando.
- **Textos nuevos** en `ui.csv`: `END_NIGHT_LABEL`, `END_STAT_TIME`, `END_STAT_WAIT`, `END_STAT_WAIT_VALUE`, `END_STAT_LIVES` y `END_STAT_CONTENT`. Se quitaron `END_WAIT` y `END_LIVES`.
- **Para revisar:** capturas en `C:\dev\capturas\s21aa\` a 1280×720 y 1920×1080 (las 4 notas, la noche 5 y la derrota; `test/capture_s21aa.gd`) y **`victoria_a.mp4`, con sonido** (`test/record_s21aa.gd`).
- Pruebas: `test_night_results.gd` (5, nueva), 4 nuevas en `test_end_screen.gd` (la secuencia en orden, el clic que la salta, el medallón y el metal de cada nota, sin secuencia al perder ni en el tutorial) y 2 actualizadas, 1 en `test_desk_scene.gd` (el cuarto se calla al ganar y no al perder), 1 en `test_music_player.gd`, `test_ending_text.gd` (`outlook()` y los textos) y `test_sounds.gd` (los 5 sonidos). **Todas las pruebas OK, 400 noches al azar sin fallas y 8 partidas completas por el menú sin fallas.**
- Documentos: `CLAUDE.md` (la decisión y lo técnico), el diseño v2 (§5 y la lista de decisiones), `docs/04` (AJ), `arte_pendiente.md` (los medallones y los rombos), `sonidos_pendiente.md` (los 5 sonidos y qué buscar) y `docs/00_log.md`.

### Errores encontrados

- **El resplandor no se veía:** con 320 px y alfa 0,3 quedaba casi negro en la primera captura; ahora mide 440 px con alfa 0,45 (`glow_alpha`).
- **La letra del medallón no se leía** a 44 px (trazo de 2 px, clara sobre el centro claro): ahora va a 66 px y grabada en oscuro.
- **El sonido del alivio iba por "Ambiente"**, y la convención (que revisa `test_game_settings.gd`) es que solo el ambiente del cuarto vaya por ahí: pasó a "Efectos".
- El script de captura se colgó al asignar un arreglo sin tipo a `unlocks_on_win` (solo en la captura).

### Pendientes Código

- [x] **Commit de S21aa** (pedido por Benja al integrar sus medallones): solo lo de esta sesión.
- [ ] **Siguen sin commit, por no ser de S21aa:** los cambios de S21y y S21z y la reescritura de los textos del tutorial que hizo Benja (`ui.csv`, `chat_message.gd`, `message_builder.gd`, `tutorial_chat.gd`, `request_manager.gd`, `chat_message_view.gd` y sus pruebas). Preguntarle a Benja.
- [x] Integrar los medallones de Benja (hecho en esta misma sesión, a ×7).
- [ ] **Integrar los sonidos de pueblos originarios** cuando estén: si no son `.wav`, cambiar las rutas en `end_screen.tscn`, y ajustar las duraciones en `test_sounds.gd`. Si `end_dawn` dura mucho más de 9 s, que no tape el botón de la noche siguiente.
- [ ] **Lo que queda con "Spook Dial"** (se le pregunta a Benja antes): `project.godot` (`config/name`), `export_presets.cfg` y los documentos.
- [ ] **Commit del tráiler** (preguntarle a Benja): `test/record_trailer.gd`, `tools/trailer/`, `docs/39_plan_trailer.md` y la música de `audio/music/` (o moverla fuera del proyecto).
- [ ] Iterar el tráiler con lo que diga Benja.
- [ ] **S21v** (Opus 5.5 · high), de S21u.
- Siguen abiertos los demás pendientes de código de S21x, S21u y S21m.

### Pendientes Externos

- [ ] **Probar la pantalla de victoria** (`docs/04`, AJ), o ver primero `C:\dev\capturas\s21aa\victoria_a.mp4`.
- [x] Dibujar los 4 medallones (los integró Claude en esta sesión). Opcional: dejar transparentes las esquinas de la capa negra de fondo (el juego ya las quita).
- [ ] **Buscar los 5 sonidos de pueblos originarios** (`sonidos_pendiente.md`, "La pantalla de victoria"), con una licencia que permita publicar el juego, y anotar de dónde salen en `audio/source/creditos.md`.
- [ ] **Corregir los textos nuevos** de `ui.csv`: `END_NIGHT_LABEL` ("NOCHE {night}"), `END_STAT_TIME` ("TIEMPO"), `END_STAT_WAIT` ("ESPERA"), `END_STAT_WAIT_VALUE` ("{seconds} s / {goal} s"), `END_STAT_LIVES` ("VIDAS") y `END_STAT_CONTENT` ("CONTENIDO"). Ojo: "Llegaste a las 05:53" (la hora del juego) y "TIEMPO 06:52" (lo que duró la noche) se parecen; si confunde, "DURACIÓN" o "6 min 52 s" lo distinguen.
- [ ] **Ver el tráiler**, subirlo a YouTube, guardar el certificado de Pixabay y cambiar el nombre en itch.io (de S21y y S21z).
- [ ] Ver el menú con "KALKU" y la ventana con su nombre (de S21z).
- Siguen abiertos los pendientes externos de S21x, S21u y S21m.

---

## Sesión 21z — 27 de noviembre de 2026 — KALKU en el menú y en la ventana

Sesión corta fuera de la secuencia, pedida por Benja: poner el nombre nuevo (decisión del 27-nov) en el menú y en la ventana. Sin commit: se le pregunta a Benja (regla 11).

### Realizado

- **El título del menú dice "KALKU"** (`scenes/menu/main_menu.tscn`, el `Label` `Center/Box/Title`): es texto, no un arte de Benja, así que conserva la letra, el ámbar y el tamaño de 66. Revisado en capturas (`test/capture_s21x.gd`) a 1280×720 y 1920×1080: calza centrado en el marco, sobre la cinta VHS y el cuarto con zoom.
- **La ventana se llama "KALKU"**: lo pone `scripts/ui/main_menu.gd` al abrir el menú (`get_window().title`). **No se cambió `application/config/name`** porque de ese nombre sale la carpeta `user://`: cambiarlo dejaría atrás el guardado, el progreso y las opciones de quien ya jugó.
- 971 pruebas OK.

### Errores encontrados

- Ninguno.

### Pendientes Código

- [ ] **Lo que queda con "Spook Dial"** (se le pregunta a Benja antes): `project.godot` (`config/name`; se puede cambiar sin perder el guardado si se activa `use_custom_user_dir` con la carpeta vieja), `export_presets.cfg` (`application/product_name="Spook Dial"` y el archivo `SpookDial.exe`) y los documentos. Ningún texto de `data/text/*.csv` lo dice.
- [ ] **Commit del tráiler** (preguntarle a Benja): `test/record_trailer.gd`, `tools/trailer/`, `docs/39_plan_trailer.md` y la música de `audio/music/` (o moverla fuera del proyecto: no la usa el juego y se iría en la exportación).
- [ ] Iterar el tráiler con lo que diga Benja (tiempos, textos, música): se cambia `tools/trailer/edl.py` y se vuelve a correr `render_trailer.py`.
- [ ] **S21v** (Opus 5.5 · high), de S21u.
- Siguen abiertos los demás pendientes de código de S21x, S21u y S21m.

### Pendientes Externos

- [ ] **Ver el tráiler** y decir qué cambiar.
- [ ] **Subirlo a YouTube** como no listado, con el título "KALKU – entrega 5" y la descripción de `youtube_descripcion.txt`.
- [ ] **Guardar el certificado de licencia de Pixabay** de las 2 pistas (por si YouTube reclama) y confirmar de dónde son (`audio/source/creditos.md`).
- [ ] **El nombre en itch.io:** cambiar el título (y, si quieres, la dirección, que hoy es `spook-dial`) y la pantalla de título. Si cambia la dirección, actualizar el enlace de la descripción antes de subir el video.
- [ ] Ver el menú con "KALKU" y la ventana con su nombre (abrir el juego desde Godot).
- Siguen abiertos los pendientes externos de S21x, S21u y S21m.

---

## Sesión 21y — 27 de noviembre de 2026 — El tráiler de KALKU (entrega 5)

La entrega 5 pide un video de cerca de 1 minuto con gameplay, en YouTube, con el título "Nombre Juego – entrega 5" y el enlace al juego. Benja pidió un tráiler al estilo de los de survival horror (como el de FNAF): muchos cortes, zooms a lo que se hace, tarjetas negras con texto y sonidos que transmitan el suspenso y el ritmo rápido. Primero se planificó en el chat (aprobado, `docs/39_plan_trailer.md`). Benja eligió **la música** (un coro y un soundscape de Pixabay que dejó en `audio/music/`), **el final** (pedidos de ayuda cada vez más rápidos y solo el título, en vez de una frase) y **el nombre nuevo del juego: KALKU** (en mapudungun, el brujo que trabaja con fuerzas malignas), entre opciones que propuso Claude (Wekufe quedó fuera: ya hay un juego de rol de terror chileno con ese nombre en itch.io). Sin commits: se le pregunta a Benja (regla 11).

### Realizado

- **El tráiler: `C:\dev\trailer\kalku_entrega_5.mp4`**, 60,5 s a 2560×1440 y 30 cuadros por segundo (305 MB), con el audio a −14 LUFS según `sound_lib` (−15 según ffmpeg; YouTube normaliza a −14) y los picos bajo −1 dB. Revisado cuadro a cuadro (uno cada 0,67 s). Cuatro actos: la premisa (el vlog, la llamada grupal, el cuarto), cómo se juega sobre un latido a 100 por minuto (PREGUNTA, IDENTIFICA, RESPONDE, el daño, Audio Sync y la descarga), el cuarto (la criatura en la ventana, la Mano y el flash, Snapgram y los medidores) y el clímax ("¡Mati, ayuda!!" de los 3, cada vez más rápido, hasta "MATI, MANDA AYUDA POR FAVOR!!"), 1 s de silencio y **KALKU** sobre el menú como cinta VHS.
- **Las tomas son el juego real, guionado** (`test/record_trailer.gd`, 13 tomas): cada una arma su situación con una semilla fija y la juega con un cursor visible. Como la ventana no puede pasar del tamaño de la pantalla (la 1 es de 1536×960), el juego se dibuja en un `SubViewport` fuera de pantalla a **3840×2160** (×3 exacto) y cada cuadro se guarda como PNG; el audio sale del Movie Maker. Cada toma deja `marks.json` con el cuadro y el lugar de lo importante, para que la edición sepa dónde hacer zoom. `tools/trailer/record_takes.sh` las graba en `C:\dev\trailer\takes\` (unos 5 GB, fuera de OneDrive).
- **La edición es un guion en texto** (`tools/trailer/edl.py`): cada tramo, su toma, su cámara (quieta con acercamiento, de una vista a otra, zoom de golpe o por tramos), su temblor, sus glitches y su texto. `tools/trailer/render_trailer.py` lo monta (`--preview` a 720p; `--frames` saca cuadros sueltos para revisar) y `tools/trailer/trailer_audio.py` sintetiza el latido, los golpes, el riser, los barridos y los clics, y reordena el coro por sus respiraciones (2,5, 16,25 a 18 y 32,5 a 34,25 s) para que su crecida más fuerte caiga en el clímax.
- **El texto para YouTube**, en `C:\dev\trailer\youtube_descripcion.txt` (título, descripción, enlace a itch.io y crédito de la música).
- **Las pistas de Kevin MacLeod** que se compararon ("Hush" y "Decisions", CC BY 4.0) quedaron en `C:\dev\trailer\musica_referencia\`; no se usan.
- Documentos: `docs/39_plan_trailer.md`, `audio/source/creditos.md` (la música del tráiler), `CLAUDE.md` (el nombre y lo técnico) y `docs/00_log.md`.

### Errores encontrados

- **`--resolution` no agranda lo que graba el Movie Maker**, y la ventana no puede pasar del tamaño de la pantalla: por eso el `SubViewport`.
- **Una respuesta incorrecta hiere con cierta probabilidad**, así que la primera toma del error salió sin daño; la toma fuerza el daño (solo en la grabación).
- **El render se colgó dos veces** sin memoria: los cuadros listos se acumulaban esperando al codificador. Ahora va por tandas y con 8 procesos.

### Pendientes Código

- [ ] **Commit del tráiler** (preguntarle a Benja): `test/record_trailer.gd`, `tools/trailer/`, `docs/39_plan_trailer.md` y la música de `audio/music/` (o moverla fuera del proyecto: no la usa el juego y se iría en la exportación).
- [ ] **Cambiar el nombre del juego a KALKU** cuando Benja lo pida: el título del menú, `project.godot` (`config/name`), los nombres de la exportación y los documentos.
- [ ] Iterar el tráiler con lo que diga Benja (tiempos, textos, música): se cambia `tools/trailer/edl.py` y se vuelve a correr `render_trailer.py`.
- [ ] **S21v** (Opus 5.5 · high), de S21u.
- Siguen abiertos los demás pendientes de código de S21x, S21u y S21m.

### Pendientes Externos

- [ ] **Ver el tráiler** y decir qué cambiar.
- [ ] **Subirlo a YouTube** como no listado, con el título "KALKU – entrega 5" y la descripción de `youtube_descripcion.txt`.
- [ ] **Guardar el certificado de licencia de Pixabay** de las 2 pistas (por si YouTube reclama) y confirmar de dónde son (`audio/source/creditos.md`).
- [ ] **El nombre en itch.io:** cambiar el título (y, si quieres, la dirección, que hoy es `spook-dial`) y la pantalla de título. Si cambia la dirección, actualizar el enlace de la descripción antes de subir el video.
- Siguen abiertos los pendientes externos de S21x, S21u y S21m.

---

## Sesión 21x — 27 de noviembre de 2026 — El menú como cinta VHS y los sonidos de Benja

Benja quiere un menú más atractivo: más zoom, enfocado en la ventana y las cortinas que mueve el viento, con estática de cámara retro o de VHS (con una captura de Five Nights at Freddy's de referencia, pero más suave), y los sonidos que dejó en `audio/sfx/`: un trozo breve y al azar del sonido de VHS que se corte de golpe al arreglarse el glitch, el sonido de glitch al azar y espaciado, y la respiración fantasma y el breath stinger, que se acerquen y se alejen sin cortarse. Para el juego: el golpe en la puerta y el stinger en las alucinaciones, y la respiración de zombie, más grave y con menos agudos, para la criatura de la ventana. Durante la sesión respondió: los pasos del pasillo (un archivo que apareció mientras se trabajaba) no se usan por ahora; el stinger va como alucinación, y el golpe en la puerta se suma a la lista (los golpes en la ventana se quedan). Sin commits: se le pregunta a Benja (regla 11).

### Realizado

- **El encuadre del menú:** el cuarto con **zoom ×2 exacto** (`Room` en −400, −144): arriba la barra de las cortinas, la ventana con la luna y las cortinas a la izquierda, y los botones sobre la pared, sin tapar la tela. "La parte superior del escritorio" se entendió como la parte de arriba de la escena; con ×2 no cabe además la mesa. El Dim bajó de 0,55 a 0,3, porque tapaba las cortinas.
- **La cinta VHS** (`shaders/vhs.gdshader`, en el nodo `Vhs`, un `ColorRect` entre el cuarto y los botones que lee la pantalla): grano estirado a lo ancho que cambia 24 veces por segundo, líneas, el rojo y el azul un poco corridos, un temblor leve de las líneas, una franja de tracking que baja, viñeta y un parpadeo leve. Con `glitch`, franjas corridas, un salto, más estática y los colores separados. Cada efecto es un parámetro del Inspector. Revisado en capturas (`C:\dev\capturas\s21x\menu_*.png`).
- **Lo que pasa en el menú** (`MenuHaunt`, lógica pura, y `MenuVhs`): un **glitch corto** cada 4 a 10 s (0,08 a 0,26 s) con un trozo al azar del sonido de VHS, solo de donde suena algo (0 a 0,3 s y 1 a 1,27 s), que **se corta de golpe al arreglarse**; un **glitch largo** cada 18 a 35 s con una de las 6 ráfagas del sonido de glitch (medidas en el archivo, separadas por silencios), con la imagen a tirones; y **una presencia** cada 15 a 30 s: uno de los 6 respiros de la respiración fantasma con su eco (2 de cada 3) o el stinger, que sube suave (2,5 s; el stinger, 1,2 s, porque su golpe está al principio), baja suave hasta 0 al final de su tramo y **cruza de un lado al otro** (un `AudioStreamPlayer2D`; medido en la grabación: entra por un lado y sale por el otro). Los glitches no se juntan. Con "Reducir destellos" el glitch se ve a 35 %.
- **Los volúmenes, medidos** con una grabación del menú (Movie Maker, con las esperas acortadas): el glitch largo quedaba en −22 LUFS y bajó 2 dB (−16 dB en el nodo; el archivo es muy fuerte); las respiraciones, entre −24 y −30, y el trozo de VHS en unos −28, cerca del viento (−29). Muestra: `C:\dev\capturas\s21x\menu_sonidos_muestra.mp3` (pasa todo mucho más seguido que en el juego).
- **La respiración de la criatura** (`creature_breathing_monster.ogg`, con `tools/process_recordings.py`, nuevo): los primeros 50 s de la grabación de zombie (después se aleja y baja 10 dB), **6 semitonos más grave y un 15 % más lenta** (con el formante también más grave, que la hace sonar a un cuerpo más grande), sin el retumbo bajo 40 Hz, con los graves +4 dB y los agudos −9 dB sobre 1800 Hz, un compresor suave y su final empalmado con su comienzo; en bucle y a la sonoridad de la de antes. En el espectrograma, la raspa de zombie (1,1 y 2,5 kHz) bajó a unos 800 Hz. Cada visita empieza en un punto al azar (con su propio azar, para no cambiar las partidas de una semilla). Los golpes en el vidrio no cambiaron. Para elegir: `respiracion_zombie_original.mp3`, `respiracion_monstruo.mp3` (la que quedó), `_menos_grave` y `_mas_grave` en la misma carpeta.
- **Las alucinaciones:** se suman `hallucination_door_knock.wav` (a −20 LUFS, como los golpes en la ventana) y `hallucination_breath_stinger.wav` (sus 6 s útiles, a −22). Como el stinger dura 6 s, una alucinación **se apaga en 0,3 s** si empieza un audio o una ronda de Audio Sync.
- **Los pasos de La Viuda y del Trauco** (pedido de Benja, después del primer cierre): `viuda_heels_slow` es la grabación del pasillo de 25 a 30 s (5 s) y `viuda_heels_fast`, el mismo tramo al doble de rápido sin cambiar la altura (2,5 s); `trauco_ground_muddy`, los primeros 3 s de los pasos en agua. Se igualan a la sonoridad de los pasos sintetizados y sus picos se limitan a 9 dB sobre ella: el celular normaliza cada audio a su pico, y sin el límite el barro quedaba 5 dB más bajo que la tierra seca (y la Viuda lenta, 7 dB más baja que la rápida). Ahora los 4 quedan a menos de 0,5 dB entre sí. `test_sounds.gd` acepta las duraciones nuevas. Para escucharlos: `C:\dev\capturas\s21x\pista_*.mp3`.
- Pruebas: `test_menu_haunt.gd` (9, nueva), 5 en `test_main_menu.gd` (el zoom, la cinta que tapa solo el cuarto, el glitch que suena y se corta, "Reducir destellos" y la respiración que se acerca y se aleja), 2 en `test_screamer_manager.gd` (la alucinación que se apaga y la respiración del monstruo, y la lista de 8 alucinaciones) y 1 en `test_sounds.gd` (las grabaciones procesadas y las del menú). **969 pruebas OK, 400 noches al azar sin fallas y 8 partidas completas por el menú sin fallas.**
- Documentos: `CLAUDE.md` (la decisión y lo técnico), el diseño v2 (§5, §10.2, §11 y §17), `docs/04` (AI), `sonidos_pendiente.md`, `audio/source/creditos.md` y `docs/00_log.md`.

### Errores encontrados

- Con el Dim en 0,55, la viñeta y la estática, las cortinas casi no se veían: se vio en la primera captura.
- Con la misma subida de 2,5 s, el stinger casi no se habría oído (su golpe está en el primer medio segundo): cada respiración tiene ahora su propia subida.
- Igualar la sonoridad de los pasos grabados no bastaba: el filtro del celular normaliza al pico, así que un golpe suelto bajaba todo el audio. Se limitan los picos.
- Las dos formas de medir la sonoridad no coinciden (`sound_lib` y el `ebur128` de ffmpeg difieren hasta 6 dB en estos archivos); se usó la de `sound_lib`, la misma de todos los sonidos del juego.

### Pendientes Código

- [x] Commits (autorizados, sin push): `334daf9`, la continuación de S21w; `26d5952`, S21x con las 8 grabaciones de Benja, y el de los pasos de La Viuda y del Trauco.
- [ ] Si Benja elige otra respiración para la criatura: cambiar `MONSTER_SEMITONES`, `MONSTER_TEMPO` y `MONSTER_HIGH_CUT_DB` en `tools/process_recordings.py`, regenerar, revisar `loop=true` en su `.import` y reimportar.
- [ ] **S21v** (Opus 5.5 · high), de S21u.
- Siguen abiertos los demás pendientes de código de S21u y S21m.

### Pendientes Externos

- [ ] **Probar el menú, la respiración y las alucinaciones** (`docs/04`, AI), y ajustar en el Inspector el encuadre, la estática, las esperas o los volúmenes si hace falta.
- [ ] **Escuchar las respiraciones** (`C:\dev\capturas\s21x\`) y decir si la criatura queda así, más grave o menos grave.
- [ ] **Escuchar los pasos nuevos de La Viuda y del Trauco** (`C:\dev\capturas\s21x\pista_*.mp3`, o en el juego).
- [ ] **Confirmar de dónde son los 8 sonidos nuevos** y su licencia (`audio/source/creditos.md`; por el nombre parecen de Pixabay).
- [ ] **Probar el arte animado, la hora y el viento** (`docs/04`, AH).
- [ ] Opcional, en el arte: los cuadros 1 y 17 de `Wind` no son iguales a `Open` en la cortina derecha (`arte_pendiente.md`).
- Siguen abiertos los pendientes externos de S21u y S21m.

---

## Sesión 21w (continuación) — 27 de noviembre de 2026 — El viento apagado con las cortinas cerradas y el viento en el menú

Benja contestó las preguntas de S21w: con las cortinas cerradas, el viento se oye apagado pero sigue mientras dura la ráfaga; que no se oiga durante Audio Sync, como estaba; el viento también en el menú, empezando con una ráfaga; el sonido es de Pixabay, gratis, y autorizó los commits. También pidió que Claude deje de comentar en qué versión queda algo o si es para la v1: eso lo decide él, y si Claude quiere comentarlo, que pregunte.

### Realizado

- **Commits** (autorizados, sin push): `92a09bf`, S21u (sus 5 archivos de código, y el resumen y el registro solo con lo de S21u), y `28690cd`, S21w.
- **El viento es de afuera:** las ráfagas ya no dependen de las cortinas (`WindGusts.advance()` ya no recibe `allowed`). Con las cortinas cerradas, las cortinas y la luz quedan quietas, y el sonido se apaga en 0,3 s con un pasa bajos: el canal nuevo `Wind` (en `default_bus_layout.tres`, manda a Ambience, así que lo regula el volumen "Ambiente") lleva un `AudioEffectLowPassFilter`, y `Wind` mueve su corte entre 20500 Hz y `muffled_cutoff_hz`. Al abrirlas a mitad de una ráfaga, se mueven de nuevo y se oye claro.
- **El corte, medido con el audio del juego:** se grabó el juego con `--write-movie` (3 s con las cortinas abiertas y 3 s cerradas, solo con el viento) y se comparó con ffmpeg. En 400 Hz casi no se notaba, porque el viento es un aullido entre 350 y 500 Hz; quedó en **200 Hz**, sin bajar el volumen aparte: el aullido baja unos 8 dB y el rumor grave queda igual. `muffled_cutoff_hz` y `muffled_db` se ajustan en el Inspector (nodo `Wind`). Muestras para escuchar: `C:\dev\capturas\s21w\viento_abierto.mp3`, `viento_cerrado.mp3` y `viento_abierto_y_cerrado.mp3`.
- **El viento en el menú:** su propio nodo `Wind`, con la primera ráfaga al abrirse (`WindGusts.start_now()`); revisado en capturas (las cortinas en los cuadros 1, 6 y 10 a los 0,1, 0,6 y 1,1 s).
- **La regla 6 de `CLAUDE.md`** (alcance) cambió con el pedido de Benja.
- Pruebas: en `test_wind.gd`, el viento apagado con las cortinas cerradas y las ráfagas que llegan con ellas cerradas; en `test_wind_gusts.gd`, la primera ráfaga enseguida; en `test_main_menu.gd`, el menú que empieza con viento; en `test_game_settings.gd`, el canal `Wind` con su filtro. **952 pruebas OK, 400 noches al azar sin fallas y 8 partidas completas por el menú sin fallas.**
- Documentos: `CLAUDE.md`, el diseño v2, `docs/04` (AH), `sonidos_pendiente.md`, `audio/source/creditos.md` (Pixabay) y `docs/00_log.md`.

### Errores encontrados

- Con el corte en 400 Hz, el filtro funcionaba, pero casi no se oía la diferencia: se vio en el espectrograma de la grabación del juego.

### Pendientes Código

- [x] Commits de S21u y S21w.
- [ ] **Commit de esta continuación** (preguntarle a Benja).
- [ ] **S21v** (Opus 5.5 · high), de S21u.
- Siguen abiertos los demás pendientes de código de S21u y S21m.

### Pendientes Externos

- [ ] **Probar el arte animado, la hora y el viento** (`docs/04`, AH, ahora con el viento apagado y el menú), y ajustar `wind_gap`, `wind_loops`, el volumen o qué tan apagado suena si hace falta.
- [ ] Opcional, en el arte: los cuadros 1 y 17 de `Wind` no son iguales a `Open` en la cortina derecha (`arte_pendiente.md`).
- Siguen abiertos los pendientes externos de S21u y S21m.

---

## Sesión 21w — 26 de noviembre de 2026 — El arte animado de Benja: la hora del celular con sus dígitos y el viento

Benja está animando sus sprites. Preguntó cómo hacer los dígitos de la hora del celular para que respeten la perspectiva, y después los entregó (`digits_sprite`) junto con el celular, las cortinas, el escritorio, el micrófono y el mixer animados. Pidió revisar los tags de todos sus `.aseprite`, ráfagas de viento espaciadas en las cortinas y el escritorio, con un sonido que dejó en `audio/sfx/`, y revisar que todo se viera bien. Eligió quitar la barrita de batería del celular del escritorio. La sesión empezó en Sonnet 5.5 y siguió en Opus 5.5. Sin commits: se le pregunta a Benja (regla 11). Los cambios de S21u, todavía sin commit, siguen en el árbol de trabajo junto a estos.

### Realizado

- **Revisión de los 19 `.aseprite`** (contra la versión en git): cambiaron 6. Las cortinas suman `Wind` (17 cuadros, 1,73 s) a `Open` y `Closed`; el escritorio pasa a `Idle` (antes `NoEnemy`), `Enemy`, `IdleWind` y `EnemyWind` (4 cuadros cada uno); el celular (17 cuadros, 7,6 s: la burbuja y el perrito, con los dos puntos dibujados), el micrófono (4) y el mixer (8) tienen una animación sin tags. `digits_sprite` es nuevo: 10 cuadros de 11×12, con el dígito como nombre del tag.
- **La hora del celular** (`PhoneClock`, `scripts/desk/phone_clock.gd`): 4 sprites de los dígitos de Benja dentro del celular, en x 29, 40, 55 y 66, y 5. La primera posición dejaba el punto de arriba pegado a las horas (los dos puntos estaban 1 px más a la izquierda de lo que se midió a mano); con estas quedan 2 px entre los dos puntos y cualquier dígito, a cada lado, y el último dígito no toca el borde. **Las capturas del juego calzan al píxel** con el arte compuesto a mano, en 6 horas y 6 cuadros de la animación (la burbuja sube, toca la hora y revienta detrás de los dígitos). Se quitaron el parche azul, el texto con fuente y la barrita de batería (decisión de Benja).
- **El celular, el micrófono y el mixer se animan solos** (`autoplay`), y el escritorio y el menú usan `Idle`.
- **Las ráfagas de viento** (`WindGusts`, lógica pura, y el nodo `Wind`): cada 10 a 20 s de calma (`wind_gap`), una ráfaga de 2 a 4 vueltas (`wind_loops`, en `balance.tres`, grupo Viento) mueve las cortinas abiertas con `Wind`, y el escritorio con `IdleWind` o `EnemyWind`, con sus 4 cuadros repartidos parejo en cada vuelta de las cortinas. La ráfaga termina en una vuelta entera, con las cortinas en su lugar. El sonido de Benja suena en loop en el canal Ambiente, a −13 dB (unos −29 LUFS): empieza en un punto al azar del archivo, sube en 1 s y se apaga en los últimos 1,5 s. `Wind` es el único que elige la animación de las cortinas y del escritorio; `ScreamerManager` le dice si las cortinas están cerradas y si hay sombra.
- **Propuesta de Claude, por confirmar:** con las cortinas cerradas no sopla (si se cierran en medio de una ráfaga, se corta y el sonido se apaga en 0,4 s), y el viento no se oye durante Audio Sync ni mientras suena un audio (las cortinas se siguen moviendo).
- **Los tiempos de Aseprite, exactos:** el importador redondeaba los cuadros por segundo y las animaciones iban de 2 a 5 % más rápido (el viento de las cortinas duraba 1,66 s en vez de 1,73). Se apagó `animation/round_fps` en los 5 sprites animados.
- **Los 4 videos de las tarjetas del tutorial, regrabados** con el arte nuevo (`tools/make_tutorial_videos.sh`).
- **Pruebas:** `test_wind_gusts.gd` (7) y `test_wind.gd` (7), nuevas; en `test_art_imports.gd`, los tags nuevos, los dígitos y los tiempos de las animaciones; en `test_desk_scene.gd`, las posiciones de los dígitos, la hora con ellos, sin barrita y las animaciones; en `test_screamer_manager.gd`, la sombra sin depender del viento (`_desk_look()`), y en `test_game_settings.gd`, el viento en el canal Ambiente. **951 pruebas OK y 400 noches al azar sin fallas** (56 ganadas), con el Godot de Linux.
- **Captura:** `test/capture_s21w.gd` (el celular a 6 horas y una ráfaga), en `C:\dev\capturas\s21w\`.
- Documentos: `arte_pendiente.md`, `art/positions.md`, `sonidos_pendiente.md`, `audio/source/creditos.md`, `docs/03` (las capas ocultas sí se importan), `docs/04` (sección **AH**), el diseño v2 (§6 y §17), `CLAUDE.md` y `docs/00_log.md`.

### Errores encontrados

- **`docs/03` decía que Godot ignora las capas ocultas**, pero los sprites se importan con todas las capas (`only_visible_layers=false`). Hoy ningún archivo tiene capas de referencia; se corrigió el documento.
- Los dígitos en su primera posición dejaban el punto de arriba pegado a las horas, por medir a mano los dos puntos. Se vio en las capturas y se corrigió.
- Al cambiar los tags del escritorio, el juego buscaba `NoEnemy` (Godot avisaba al abrir la escena).

### Pendientes Código

- [ ] **Commit de S21w** (preguntarle a Benja), junto con el de S21u.
- [ ] Si Benja lo confirma: lo que propuso Claude del viento (cortinas cerradas, Audio Sync y audios).
- [ ] Si Benja lo pide: el viento también en el menú (hoy sus cortinas y su escritorio están quietos).
- [ ] **S21v** (Opus 5.5 · high), de S21u.
- Siguen abiertos los demás pendientes de código de S21u y S21m.

### Pendientes Externos

- [ ] **Probar el arte animado, la hora y el viento** (`docs/04`, AH), y ajustar `wind_gap`, `wind_loops` y el volumen si hace falta.
- [ ] **Confirmar de dónde es el sonido del viento** y su licencia (`audio/source/creditos.md`; por el nombre parece de Pixabay).
- [ ] Opcional, en el arte: los cuadros 1 y 17 de `Wind` no son iguales a `Open` en la cortina derecha (1 o 2 px), así que ese borde salta un poco al empezar y al terminar una ráfaga (`arte_pendiente.md`).
- Siguen abiertos los pendientes externos de S21u y S21m.

---

## Sesión 21u — 25 de noviembre de 2026 — La historia de después de la ola ya no se escribe mientras se descarga un video

Benja vio que lo que cuentan los amigos al terminar una ola se seguía escribiendo mientras descargaba un video, como si la ola no hubiera terminado. También contó que a su tester la historia se le pasaba rápido mientras sincronizaba. Pidió corregir solo lo primero y, para lo segundo, su opinión y un prompt (más abajo, en Pendientes Código). Se hizo sobre el commit de S21m.

### Realizado

- **La causa:** la historia de después de la ola revisaba solo antes de su primera línea que no hubiera nada abierto. El video de la calma llega de 5 a 15 s después de terminar la ola (`calm_event_delay`), cuando la historia ya empezó, y separados sus líneas seguían escribiéndose durante la descarga. Además, un video que la ola ya soltó pero cuyo amigo no puede enviar (aturdido o sin señal) no contaba como abierto.
- **`StoryRunner.advance()`:** en los momentos de después de una ola (`is_after_wave()`), cada paso espera a que Matías pueda leer, no solo el primero. Si llega un video, lo que sigue se escribe cuando termina la descarga y pasan los 3 s de `call_delay`, también con los amigos separados.
- **`VideoSchedule.due_count()`:** los envíos que ya tocaban y no llegan porque su amigo está aturdido o sin señal cuentan como abiertos, tanto para terminar la ola (`RequestManager._open_count()`) como para la llamada (`_nothing_to_play()`). No cuentan los de un amigo inconsciente, porque lo despierta la historia (en la noche 2, Agustín despierta al terminar la ola 1).
- **2 pruebas nuevas** en `test_request_manager.gd`. La de la descarga falla sin la corrección.
- **`test_balance`:** "jugando bien, la final casi no espera" pasó de 10 a 15 s. Con la historia detenida durante la descarga, Difícil 3 llega a 10,7 s en 1 de 20 semillas y Extremo 1 a 9 s; el límite del juego sigue en 45 s.
- 934 pruebas OK y 400 noches al azar sin fallas (con el Godot de Linux).

### Errores encontrados

- Mientras esta sesión trabajaba, S21m hizo su commit en otra sesión y un `git stash pop` falló. Los cambios se recuperaron completos del stash.

### Pendientes Código

- [ ] **Commit de S21u** (preguntarle a Benja).
- [ ] **S21v** (Opus 5.5 · high): planificar e integrar que la historia se pueda seguir mientras se hace otra cosa (la historia que espera durante Audio Sync, el cuadro de la llamada y la entrada "Todos"). El prompt quedó en el chat de esta sesión.
- Los demás pendientes de la Sesión 21m siguen abiertos.

### Pendientes Externos

- Probar en la noche 1 de Normal que, si llega un video al terminar una ola, la historia espera a que termine la descarga.
- Los de la Sesión 21m siguen abiertos.

---

## Sesión 21m — 25 de noviembre de 2026 — La historia de la noche 2 (Plan 9.12), y las otras noches contra el guion oficial

Benja pasó el guion exportado del documento compartido (su primer borrador oficial, que manda tal como está) y pidió revisar las noches 1, 3, 4 y 5 contra él e implementar la noche 2. Claude comparó las 4 noches con un script, mostró el plan en el chat (guardado como `docs/38`) y Benja lo aprobó con 2 respuestas; una tercera pregunta salió al medir Extremo 2. **932 pruebas OK** (17 nuevas), y 500 noches al azar sin fallas: 400 de todas (`tools/play_random.sh 400 12 1`, 56 ganadas) y 100 de la noche 2 sola (21 ganadas; cruzaron al amigo inconsciente, la espera de la sincronización, a Gonzalo encontrado y 66 decisiones de León). Sin commits todavía: se le pregunta a Benja (regla 11).

### Realizado

- **Las noches 1, 3, 4 y 5 contra el guion:** la estructura es igual en las 4 (momentos, orden, quién habla, decisiones, opciones, efectos y marcas). Cambió un texto, que se copió tal cual: `STORY_N1_AGUSTIN_NO_ANSWER` (Agustín solo, sin respuesta) ya no termina con "Mati, si me muero te voy a penar".
- **La noche 2 en el juego**, igual en los 3 modos: `data/story/night_2.tres`, enlazada desde las 3 `night_2.tres`, y 51 textos `STORY_N2_*` en `messages.csv`, tal como están en el guion. Los generó un script de una vez (en el scratchpad).
- **Lo nuevo en el código** (`docs/38` §3):
  - **inconsciente** (`StoryStepData.Kind.KNOCK_OUT` y `WAKE`): `StoryRunner.unconscious`, copiado a `FriendState.unconscious`; sin consultas, accidentes ni decisiones, y los videos se atrasan. Si su momento se corta, despierta igual, y al terminar la historia despiertan todos;
  - **el corte de señal** (`SIGNAL_CUT`): la señal a 0, el aviso de siempre y, a pedido de Benja, el respiro de un amigo herido (10 s);
  - **esperar la sincronización** (`AWAIT_SIGNAL`, con su marca): no retiene la ola, y si llega la calma antes, su momento se corta y León dice que el celular de Gonzalo no conecta;
  - **un momento durante la última ola común** (`StoryBeatData.Moment.DURING_LAST_WAVE`, al final del enum, con `rank()` para el orden);
  - **separados, una línea espera a que su amigo no tenga una consulta ni una decisión abiertas;**
  - **al empezar una ola, la historia va antes que las consultas** (`RequestManager._follow_director()`).
- **La pantalla:** la entrada del PC dice "Inconsciente" y el chat, "AGUSTÍN ESTÁ INCONSCIENTE" sin "• REC" (textos nuevos `ENTRY_UNCONSCIOUS` y `CHAT_UNCONSCIOUS` en `ui.csv`, borradores para Benja).
- **El validador:** los pasos nuevos nombran a un amigo del catálogo, quien queda inconsciente despierta más adelante y los momentos van en el orden de `rank()`.
- **El modelo de equilibrio:** el inconsciente no recibe consultas; el corte suma una tarea de sincronizar, el respiro y la baja de Trust; la historia va primero al empezar una ola.
- **Lo medido** (`docs/38` §8): la noche 2 termina a las 05:06 en Normal y Difícil (antes 04:32) y a las 06:13 en Extremo (antes 05:36), con más holgura. Las demás noches quedaron idénticas y **las calmas no cambiaron**.
- Pruebas nuevas: 8 en `test_story_runner.gd`, 5 en `test_request_manager.gd`, la noche 2 y el texto de la noche 1 en `test_catalog.gd`, los pasos nuevos en `test_validator_catalog.gd`, el chat inconsciente en `test_chat_panel.gd` y la entrada en `test_chat_entry.gd`. `random_player.gd` cuenta los cuadros con un amigo inconsciente, esperando una sincronización y con Gonzalo encontrado.
- Documentos: `docs/38` (el plan, las respuestas y el resultado), `docs/21` (§2, §5 y §7: la noche 2 ya no está pospuesta), el diseño v2 (§15), `docs/05` (10ter), `CLAUDE.md` (la decisión del 25-11-2026, `docs/38` en la tabla y "La noche 2 en el código"), `docs/04` (sección **AG**) y `docs/00_log.md`.

### Errores encontrados

- **Extremo 2 no se ganaba jugando bien:** al empezar la ola 2 llegaban juntas la decisión, la sincronización (12,8 s) y 2 consultas, y la segunda vencía por 2 a 6 s. Benja eligió el respiro de 10 s (la otra opción era subir Extremo 2 de 42 a 50 s).
- **El corte y la espera en el mismo paso:** la espera veía todavía con señal al amigo recién cortado y pasaba de largo. No afectaba a la noche 2 (la decisión va entre los dos), pero se corrigió en `StoryRunner.advance()`. Lo encontró una prueba nueva.
- La primera corrida de las pruebas falló en los textos de la noche 2 hasta reimportar los CSV (`--import` con el Godot de Linux, con el editor de Windows cerrado).

### Pendientes Código

- [x] **S21m** (esta sesión).
- [ ] **Commit de S21m** (preguntarle a Benja).
- [ ] **S22** (Opus 5.5 · high): las correcciones tras las pruebas con personas.
- [ ] Si Benja lo pide: devolver las calmas de Normal 2 (80 a 100 s → 75 a 95 s) y Difícil 2 ahora que la noche 2 tiene historia (`docs/38` §8).
- [ ] Menor, de antes: "Videos: 0 de 2" queda pegado al borde de arriba de la pantalla del PC.
- [ ] Si Benja lo pide: las tarjetas del tutorial, la pantalla final y los menús siguen en Departure Mono.
- [ ] **La noche 3 no tiene segunda pregunta:** Benja decide después de probar.
- [ ] Si Benja corrige el guion en el documento compartido, copiar sus cambios a `messages.csv`.
- [ ] La batería de Extremo 4 y 5 en el modelo (99 y 100 %).
- [ ] Para F7: `RequestManager._call_ready()` y `_idle_seconds` (de F3); `StoryRunner.advance()` ya recibe 6 argumentos (conviene un objeto con lo que mira de los amigos).
- [ ] Menor: un accidente programado que llega en la calma (hoy ninguna noche tiene accidentes).
- Siguen abiertos los pendientes de código de F2, F1, 21q, 21p y 21o.

### Pendientes Externos

- [ ] **Probar la noche 2** (`docs/04`, AG).
- [ ] **Probar el primer borrador oficial** (`docs/04`, AE): las 5 pruebas, sin hacer.
- [ ] **Probar la letra nueva, el tamaño del texto y el tutorial aparte** (`docs/04`, AF).
- [ ] Corregir los textos nuevos de `ui.csv`: `OPTIONS_TEXT_SIZE`, `ENTRY_UNCONSCIOUS` ("Inconsciente") y `CHAT_UNCONSCIOUS` ("{friend} está inconsciente").
- [ ] Decidir si la noche 3 lleva una segunda pregunta.
- [ ] Corregir los textos nuevos de S21r (`docs/36`, "Tu lista", punto 8).
- [ ] Probar la corrección de la ola en la noche 1 (`docs/04`, AC), de F3.
- [ ] Escribir el guion de la cinemática final (prioridad 2).
- [ ] De F2: si la casa abandonada sale desde la noche 1 y lo demás de "Tu lista" (`docs/36`).
- Siguen abiertos los pendientes externos de F2, F1, 21q, 21p y 21o.

---

## Sesión 21t — 25 de noviembre de 2026 — Godot repuesto, la letra que se lee en cualquier pantalla y el tutorial como modo aparte

Benja pidió que lo guiara por la sección AE de `docs/04`: reponer Godot de Windows y probar el primer borrador oficial del guion. Godot quedó repuesto y la prueba empezó, pero en la noche 1 Benja mostró que la letra del chat y del cuaderno se leía mal en su laptop y pidió investigar cómo lo resuelven otros juegos. Vio en vivo las capturas comparativas y eligió **B + D**: los párrafos en una fuente vectorial, con una opción de tamaño. Después pidió borrar textos de ayuda innecesarios y que **el tutorial sea un modo aparte**, el primero de la lista de dificultades. **Las 5 pruebas de AE siguen sin hacer.** 915 pruebas OK, 400 noches al azar y 8 partidas completas con el menú, sin fallas. 3 commits autorizados, sin push; quedan sin commit el modo tutorial y los documentos (se le pregunta a Benja).

### Realizado

- **Godot 4.7.2 de Windows, repuesto:** Benja descargó el zip oficial de godotengine.org y copió los 2 `.exe` a su carpeta. Claude verificó que son idénticos a los del zip (SHA-256) y que responden `4.7.2.stable.official`. El Project Manager abre Spook Dial y el proyecto carga sin líneas rojas.
- **Commit de S21r y S21s** (`74e466d`), antes de abrir el editor, para separar lo que el editor reescribiera.
- **El diagnóstico de la letra:** Departure Mono está dibujada en una grilla de 11 px, y `PixelText` la ajustaba a múltiplos de 11 px reales. Por eso saltaba de 11 a 22 px entre 1600×900 y 1920×1080, en 1440×900 y 1600×900 se **achicaba** a 11 px, y en 1366×768 y 1536×864 quedaba con trazos disparejos. Una fuente pixel solo es nítida en tamaños discretos: para un tamaño continuo hacen falta bordes suaves o una fuente vectorial. Referencias: las guías de accesibilidad de Xbox (26 px a 1080p en consola; 14 de mínimo y 18 recomendados en pantallas de mano), Celeste (texto en alta resolución sobre el pixel art) y Pentiment (la opción de letra fácil de leer).
- **Capturas comparativas** en una copia del proyecto en el scratchpad, con el Godot de Linux: el estado de hoy, A (Departure Mono suavizada) y B (con JetBrains Mono, IBM Plex Mono o Share Tech Mono), al 100 y 125 %. Benja eligió **JetBrains Mono**, con los nombres en Departure Mono.
- **La letra nueva** (`74393b1`):
  - `fonts/jetbrains_mono/` (con su `OFL.txt`) y `fonts/body_font.tres`, con Departure Mono de respaldo para ▲, ► y ▒, en los párrafos de los temas del chat y del cuaderno;
  - los nombres, en `[font=…]` dentro del mensaje (`ChatMessageView.SPEAKER_FONT`);
  - Departure Mono importada con suavizado;
  - `PixelText` sin el ajuste a múltiplos de 11 y con la opción **"Tamaño del texto"** (de 100 a 145 %, 125 % por defecto), en `GameSettings` (`text_scale` y `apply_text()`) y en las opciones;
  - las barras, el celular, el mixer y las entradas y la hora del PC no crecen con la opción (`metadata/fixed_text_size` y el tamaño fijo en el código);
  - se borraron, a pedido de Benja, la línea "── ▲ LEÓN PIDE AYUDA ──", las 2 líneas de ayuda de abajo del mixer ("Elige un canal" y "Espacio/clic…"; los avisos de la ronda se quedan) y, en la demostración de Gonzalo, la explicación del título de las respuestas;
  - `test/capture_text_size.gd` saca las capturas de revisión. Se revisaron en 1366×768, 1600×900 y 1920×1080, al 100, 125, 135, 145 y 150 %.
- **Lo que el editor reescribió** (`f6e03bc`): al presionar F6, el editor guardó 19 recursos con sus `uid`, los `unique_id` y su propio orden, sin cambiar el contenido. Night Number volvió a 3.
- **El tutorial como modo aparte** (pedido de Benja, con 3 respuestas: no toca la partida guardada, se quita "Saltar tutorial" y viene marcado hasta terminarlo):
  - `GameState.start_tutorial()`, `tutorial_mode`, `tutorial_done()` (en el progreso, con el id `tutorial`), `continue_night()` y `menu_opens_choice`;
  - el menú con "Tutorial" primero en la lista, que empieza sin pedir confirmación;
  - Normal empieza en la noche 1 (`normal.tres`), y una partida vieja guardada en el tutorial sigue en la 1;
  - se quitaron "Saltar tutorial", la señal `tutorial_skipped` y `MENU_CONTINUE_TUTORIAL`;
  - texto nuevo: `MENU_TUTORIAL`;
  - al final, a pedido de Benja, **la lista de dificultades ya no lleva descripciones**: solo el aviso de qué falta para desbloquear una (`DIFFICULTY_*_INFO` siguen en `ui.csv`, sin usarse).
- Pruebas: `test_pixel_text.gd` reescrita (el tamaño continuo, la opción y su guardado); nuevas las de JetBrains Mono, el tutorial aparte en `GameState` y en el menú, y la pausa sin "Saltar tutorial"; actualizadas las del nombre en el chat, la emergencia sin línea aparte y el mixer. `random_player.gd` deja `tutorial_mode` como estaba al terminar una partida.
- Documentos: el diseño v2 (§2, §5, §7, el cuaderno, el vlog y §19), `CLAUDE.md` (la decisión del 25-11-2026 y "Entorno técnico"), `docs/04` (el estado de AE y la sección **AF**) y `docs/00_log.md`.

### Errores encontrados

- **La letra se leía mal en una laptop** (la captura de Benja en la noche 1): era el ajuste a múltiplos de 11 px. Se corrigió con la letra nueva.
- **Con 150 % no cabía todo:** las etiquetas de las barras se montaban sobre las barras, la barra superior del celular y las ayudas del mixer se desbordaban, el "80" de las entradas tocaba su borde y la cuarta respuesta del chat quedaba cortada. Se corrigió con las piezas de medidas fijas que no crecen y con el tope en 145 %.
- **Las capturas no cambiaban el tamaño de la ventana** con `window_set_size()` (WSLg, sobre todo con 3 procesos a la vez). Se resolvió con `--resolution` en la línea de comandos.
- Una prueba comparaba 1,45 guardado en un `Vector2` (1,4500000477): el rango pasó a 2 constantes decimales.
- Una captura del mixer mostró la L de "GONZALO" casi borrada. No era un error: el mixer todavía se deslizaba al abrirse. Quieto, se ve bien.
- **Claude corrió `--import` con el editor de Benja abierto** (lo había vuelto a abrir al terminar la sesión; el comando revisaba si había un Godot abierto, pero no se detenía al encontrarlo). Solo reimportó `ui.csv`. Si el editor muestra algo raro, cerrarlo y volver a abrirlo.
- F6 guarda la escena: Night Number quedó en 1 en `desk.tscn` (corregido) y `docs/04` decía que no se guardaba (corregido en AE).

### Pendientes Código

- [x] **S21t** (esta sesión).
- [ ] **Commit del tutorial como modo aparte y de los documentos de esta sesión** (preguntarle a Benja).
- [ ] **S21m** (Opus 5.5 · xhigh): la noche 2 de la historia.
- [ ] Menor, de antes: "Videos: 0 de 2" queda pegado al borde de arriba de la pantalla del PC. Se ve en las capturas de 1366×768 y 1920×1080.
- [ ] Si Benja lo pide: las tarjetas del tutorial, la pantalla final y los menús siguen en Departure Mono. Solo el chat y el cuaderno pasaron a JetBrains Mono.
- [ ] **La noche 3 no tiene segunda pregunta:** Benja decide después de probar.
- [ ] Si Benja corrige el guion en el documento compartido, copiar sus cambios a `messages.csv`.
- [ ] La batería de Extremo 4 y 5 en el modelo (99 y 100 %).
- [ ] Para F7: `RequestManager._call_ready()` y `_idle_seconds` (de F3).
- [ ] Menor: un accidente programado que llega en la calma (hoy ninguna noche tiene accidentes).
- Siguen abiertos los pendientes de código de F2, F1, 21q, 21p y 21o.

### Pendientes Externos

- [x] Reponer el ejecutable de Godot de Windows (`docs/04`, AE).
- [ ] **Probar el primer borrador oficial** (`docs/04`, AE): las 5 pruebas, sin hacer.
- [ ] **Probar la letra nueva, el tamaño del texto y el tutorial aparte** (`docs/04`, AF).
- [ ] Corregir el texto nuevo de `ui.csv`: `OPTIONS_TEXT_SIZE` ("Tamaño del texto").
- [ ] Decidir si la noche 3 lleva una segunda pregunta.
- [ ] Corregir los textos nuevos de S21r (`docs/36`, "Tu lista", punto 8).
- [ ] Probar la corrección de la ola en la noche 1 (`docs/04`, AC), de F3.
- [ ] Escribir el guion de la cinemática final (prioridad 2).
- [ ] De F2: si la casa abandonada sale desde la noche 1 y lo demás de "Tu lista" (`docs/36`).
- Siguen abiertos los pendientes externos de F2, F1, 21q, 21p y 21o.

---

## Sesión 21s — 24 y 25 de noviembre de 2026 — Las decisiones que no son de sentido común, y el primer borrador oficial del guion

Benja pidió revisar las preguntas de ayuda de la historia, que se respondían con sentido común. Claude propuso un set nuevo en el chat (sin tocar nada), Benja lo corrigió en 4 rondas y Claude escribió el guion en el documento compartido, donde Benja lo terminó de corregir. Con el primer borrador oficial listo (25-nov), Benja pidió pasarlo al juego. Contestó 3 preguntas: la noche 2 queda para S21m, el mensaje único se envía solo a los 5 s y se quitan los accidentes comunes. El ejecutable principal de Godot de Windows desapareció de su carpeta, y Benja autorizó usar el Godot 4.7.2 oficial para Linux. **910 pruebas OK** (907 de antes, 3 nuevas y las del guion reescritas) y 800 noches al azar sin fallas (400 de todas y 100 de cada una de las noches 1, 3, 4 y 5). Sin commits todavía: se le pregunta a Benja (regla 11).

### Realizado

- **El criterio de las decisiones** (Benja, 24-nov): la respuesta sale de lo que contó antes otro amigo en su chat, el mismo amigo o el lore de una noche anterior, y la de sentido común es el señuelo. Una pregunta forzada se quita: la de primeros auxilios de la noche 2 pasó a ser diálogo, y la de la cuerda de la noche 3, el enlesamiento de León (folclore chilote: los brujos desorientan en el camino), sin decisión. Quedó en el documento compartido ("Cómo funciona la historia") y en el diseño v2 (§15).
- **El folclore del kalkutún**, investigado en el *Diccionario de la brujería en Chiloé* de Manuel Romo (Memoria Chilena) y en Wikipedia: el pelo arrancado de raíz (*laucar*), la lagartija con la aguja en los ojos, el nombre de pila para dormir a alguien, la lámpara de aceite humano, los *manda'o*, el *velichiche* y el *poetón*, el brujo que lleva volando a alguien una cuadra. Con eso se escribieron el sótano de la noche 4 y el canto de la noche 5; la llama en la mano es invención de Benja.
- **El guion de las noches 1, 3, 4 y 5 en el juego**, tal como está en el documento compartido (versión 3881): `data/story/night_1.tres`, `night_3.tres`, `night_4.tres` y `night_5.tres`, y 228 textos `STORY_N*` en `messages.csv`. Los generó un script de una vez (en el scratchpad, sin entrar al proyecto) desde una especificación del guion.
- **El botón corto que se amplía:** `StoryOptionData.said_key` (y `said()`), lo que Matías escribe al elegir la opción; el botón sigue siendo `label_key`. El validador revisa sus textos.
- **El mensaje único de Matías:** `StoryDecisionData.single` y `seconds` (5 s). Llega como una decisión de una opción, sin pregunta ni alarma, no cuenta en la nota ni en la espera, y si no se presiona, Matías lo envía solo al acabarse el tiempo. Lo usa la noche 3 (a León) y la 5 (los 2 avisos de Gonzalo y la respuesta sobre el sótano). El modelo de equilibrio lo cuenta como 1 s de atención.
- **La noche 4:** la mentira de León tiene un solo "No bajen" (Benja).
- **Sin accidentes comunes** en las 15 noches (`incident_count = 0`). Sin ellos, Normal 2 y Difícil 1 terminaban antes de las 04:30: sus calmas pasan a 80 a 100 s y 50 a 70 s. Extremo 5, con la historia más larga, pedía 103 % de batería: su calma pasa a 24 a 34 s (holgura 1,20; la referencia, Difícil 5, es 1,04).
- 3 pruebas nuevas en `test_request_manager.gd` (el texto ampliado, el mensaje único que no pide ayuda y el que se envía solo); las de las historias en `test_catalog.gd` y las de los accidentes y las calmas en `test_balance.gd`, reescritas.
- `tools/play_random.sh` acepta otro ejecutable con `GODOT=`.
- Documentos: el documento compartido (las propuestas, las 4 rondas y el guion), el diseño v2 (§8.9 y §15), `CLAUDE.md` (decisión del 25-11-2026 y el Godot de Linux), `docs/21`, `docs/04` (sección AE) y `docs/00_log.md`.
- Skills: `anthropic-skills:docs` para leer y escribir el documento compartido.

### Errores encontrados

- **Falta el ejecutable principal de Godot de Windows** (`Godot_v4.7.2-stable_win64.exe`): en su carpeta del Escritorio solo quedó el de consola, y la carpeta cambió el 24-nov a las 12:33. Las pruebas corrieron con el Godot 4.7.2 oficial para Linux (`~/tools/godot-4.7.2-linux/`). Benja tiene que reponerlo para abrir el editor (`docs/04`, AE).
- Al reescribir la prueba de la noche 5, el reemplazo cortó la función vieja en su primer `return true` y dejó un resto que no compilaba; se borró.
- Al escribir el guion en el documento, 2 búsquedas no encontraron su texto (una por buscar dentro de la celda equivocada) y se rehicieron; nada quedó a medias.

### Pendientes Código

- [x] **S21s** (esta sesión).
- [ ] **S21m** (Opus 5.5 · xhigh): la noche 2 de la historia, con su guion del documento compartido (ya es parte del primer borrador oficial): Agustín inconsciente sin consultas, Gonzalo sin señal desde la ola 2 y sus líneas tapadas hasta sincronizarlo, y la decisión de dónde está Gonzalo.
- [ ] **La noche 3 no tiene segunda pregunta** (la de la cuerda se quitó): Benja decide después de probar si se agrega una.
- [ ] **Si Benja corrige el guion en el documento compartido**, copiar sus cambios a `messages.csv` (y a los `.tres` si cambia el orden o los efectos), y volver a correr las pruebas y la prueba al azar.
- [ ] La batería de Extremo 4 queda al 99 % y la de Extremo 5 al 100 % en el modelo: mirarlas si algo alarga esas noches.
- [ ] **Para F7** (de F3): `RequestManager._call_ready()` también dice si la historia de después de una ola se puede leer (conviene otro nombre), y `_idle_seconds` se cuenta con los amigos separados.
- [ ] Menor, de antes: un accidente que la ola programó pero que todavía no empezó puede llegar en la calma. Hoy ninguna noche tiene accidentes.
- Siguen abiertos los pendientes de código de F2 (el pelo del Trauco si Benja lo cambia, las ideas para F8), de F1 (el daño que no mata en un solo lugar, `holding_download` en la llamada), de 21q, 21p y 21o.

### Pendientes Externos

- [ ] **Reponer el ejecutable de Godot de Windows** (`docs/04`, AE, "Antes de empezar").
- [ ] **Probar el primer borrador oficial** (`docs/04`, AE): el botón que se amplía, el mensaje único, las noches sin accidentes y las noches 3 a 5 nuevas.
- [ ] Decidir si la noche 3 lleva una segunda pregunta.
- [ ] Probar las noches 3 a 5 (`docs/04`, AD): ahora va dentro de AE.
- [ ] Corregir los textos nuevos de S21r (`docs/36`, "Tu lista", punto 8).
- [ ] Probar la corrección de la ola en la noche 1 (`docs/04`, AC), de F3.
- [ ] Escribir el guion de la cinemática final (prioridad 2).
- [ ] De F2: si la casa abandonada sale desde la noche 1 (el gallinero del Tue Tué) y lo demás de "Tu lista" (`docs/36`).
- Siguen abiertos los pendientes externos de F2, F1, 21q, 21p y 21o.

---

## Sesión 21r — 17 de noviembre de 2026 — La historia de las noches 3 a 5 (Plan 9.11)

Benja pidió escribir y ejecutar el plan de las noches 3 a 5 (`docs/21` §6 y §7) el mismo día de F3, sin agregar la noche 2. El documento compartido estaba en la versión 1019, sin nada marcado en "Por confirmar": se implementaron los borradores de F3 tal cual, y lo que faltaba confirmar, con la propuesta de Claude. El plan, **`docs/37`** (Plan 9.11), se escribió y se ejecutó en la sesión. **907 pruebas OK** (886 de antes y 21 nuevas) y 700 noches al azar sin fallas (400 de todas y 100 de cada una de las noches 3 a 5). Sin commits todavía: se le pregunta a Benja (regla 11).

### Realizado

- **Las noches 3, 4 y 5 tienen su historia en los 3 modos** (`data/story/night_3.tres` a `night_5.tres`, con 125 textos `STORY_N3_*` a `STORY_N5_*` en `messages.csv`): el hoyo y la cuerda, la mentira de León con su interferencia, y la cueva hasta "Ellos te quieren a ti, Matías". Las 5 decisiones tienen los efectos del guion.
- **La interferencia breve de la noche 4:** un paso nuevo de la historia (`StoryStepData.Kind.INTERFERENCE`) que dura 3 s. Las 3 entradas del PC titilan, suena la estática y el chat se cubre de ruido (`shaders/static_noise.gdshader`, quieto con "Reducir destellos"), sin cambiar la señal ni Trust. Las 4 líneas que se dijeron durante ella aparecen de golpe en la llamada, sin escribirse ni sonar (`instant`).
- **El último mensaje de la noche 5 abre el chat de León** (`opens_chat`), para que se lea antes de la pantalla final.
- **La cueva:** ninguna consulta dice la cueva ni el acantilado antes de la noche 5, y en la noche 5 (`NightData.in_cave`) todas dicen una de sus 4 partes (`EntityData.cave_place_keys`), cada una de 2 criaturas. Hay 3 señuelos nuevos de cueva más "Gotea agua", y "El pasto está mojado" ya no sale en la cueva. El validador revisa los lugares de la cueva y los señuelos de cada noche.
- **La acción letal del Imbunche:** "Entrar a grabar hasta el fondo" en sus 4 filas (`RuleData.lethal_action_id`, `RuleEvaluator.Outcome.LETHAL`). Mata al amigo y se pierde la noche, también cuando el amigo decide solo. En el cuaderno lleva una lápida roja (`art/ui/mark_lethal.png`), con la leyenda "letal: mata a tu amigo", y la pantalla final agrega que esa acción siempre mata. Las calaveras del Imbunche son las del borrador de `docs/21` §7. Se sigue acertando a ciegas el 50 %, y la calavera, el 50 %.
- **Los textos del Imbunche sin la cueva** ("¿Hay luces adentro?" y "Entrar a grabar hasta el fondo") y los nombres de las noches 4 y 5 en el resumen entre noches ("Casa abandonada" y "La cueva de los brujos").
- **Extremo 3 pasa de 40 a 41 s para responder** (ver "Errores encontrados").
- `test/analyze_entities.gd` cuenta la acción letal y usa los lugares de cada noche; `test/capture_s21r.gd` captura la lápida, la estática y la llamada de golpe (revisadas a ojo).
- Documentos: `docs/37`, `docs/21` (§6 y §7, implementado), `docs/36` ("Tu lista", punto 8), `docs/04` (sección AD), `docs/05` (10ter), el diseño v2, `CLAUDE.md` y `docs/00_log.md`.
- Skills: `superpowers:writing-plans` (adaptado: el plan va en `docs/`, en español) y `anthropic-skills:docs` para leer el documento compartido.

### Errores encontrados

- **En Extremo 3, la ola final quedaba justa por menos de 1 s** en 4 de 20 semillas del modelo de equilibrio. El modelo elige la buena opción más cara de cada decisión, y la de la cuerda ("Que suba el Gonza y saque al Agus") baja Trust 10, lo que acorta un 4 % los temporizadores. Se subió el tiempo para responder de Extremo 3 a 41 s, en vez de cambiar los castigos del guion, que Benja todavía revisa.
- **9 pruebas del escritorio suelto** (la noche 3 por defecto) se congelaban porque esa noche ahora espera a que se abra la llamada: abren la llamada al empezar, como ya hacía una prueba con la noche 1.
- Un error de una prueba nueva (la lápida en una fila donde esa acción era la calavera), corregido antes de implementar.
- El primer reemplazo del bloque de la siguiente sesión en `docs/00_log.md` cortó en el `---` de una tabla; se arregló.

### Pendientes Código

- [x] **S21r** (esta sesión).
- [ ] **S21m** (Opus 5.5 · xhigh, antes del 25): la noche 2 de la historia, si Benja aprueba su guion. Si no, la noche 2 queda sin historia y sigue S22.
- [ ] **Si Benja corrige los guiones en el documento compartido**, copiar sus cambios a `messages.csv` (y a los `.tres` si cambian los castigos o el orden), y volver a correr `test_balance` y la prueba al azar.
- [ ] La batería de Extremo 4 y 5 queda al 98 % en el modelo (antes 95 %): mirarla si algo alarga esas noches.
- [ ] **Para F7** (de F3): `RequestManager._call_ready()` también dice si la historia de después de una ola se puede leer (conviene otro nombre), y `_idle_seconds` se cuenta con los amigos separados.
- [ ] Menor, de antes: un accidente que la ola programó pero que todavía no empezó (porque no había un amigo libre) puede llegar en la calma; no es nuevo y no traba la noche.
- Siguen abiertos los pendientes de código de F2 (el pelo del Trauco si Benja lo cambia, las ideas para F8), de F1 (el daño que no mata en un solo lugar, `holding_download` en la llamada), de 21q, 21p y 21o.

### Pendientes Externos

- [ ] **Probar las noches 3 a 5** (`docs/04`, AD): la mentira de la noche 4 con la interferencia, la lápida del Imbunche y la cueva de la noche 5.
- [ ] **Corregir los textos de las noches 3 a 5** en `messages.csv` (o en el documento compartido, y pedir que se copien), y lo que queda "Por confirmar" (los castigos, los 3 s de la interferencia, los lugares de la cueva y la lápida): todo se cambia en los datos.
- [ ] **Corregir los textos nuevos de S21r** (`docs/36`, "Tu lista", punto 8).
- [ ] Probar la corrección de la ola en la noche 1 (`docs/04`, AC), de F3.
- [ ] Aprobar el guion de la noche 2 (S21m), si quieres que entre antes del 25.
- [ ] Escribir el guion de la cinemática final (prioridad 2).
- [ ] De F2: si la casa abandonada sale desde la noche 1 (el gallinero del Tue Tué) y lo demás de "Tu lista" (`docs/36`).
- Siguen abiertos los pendientes externos de F2, F1, 21q, 21p y 21o.

---

## Sesión F3 — 17 de noviembre de 2026 — La historia de las noches 3 a 5 (y la ola que terminaba antes de tiempo)

Tercera sesión de Fable 5.2 del audit (`docs/34` y `docs/35`), hecha en Opus 5.5. Benja autorizó los commits directo en `main` (sin push) y pidió commitear aparte su cambio de `CLAUDE.md` (las ventanas de Godot en la pantalla 1). Antes de seguir con F3 pidió corregir un error que vio al probar la noche 1. **886 pruebas OK** (881 de antes y 5 nuevas), y 600 noches al azar sin fallas.

### Realizado

- **La ola que terminaba antes de tiempo (pedido de Benja).** Mientras Benja descargaba un video o respondía algo, la ola ya se daba por terminada y la historia de la calma le llenaba los chats. **Causa:** el director terminaba la ola apenas no quedaban *consultas* abiertas, sin mirar los accidentes, las decisiones ni los videos por descargar; en la noche 1 de Normal, la calma empezaba en el mismo instante en que llegaba el video de la ola 1. Además, con los amigos separados, las líneas de la historia no esperaban nada (la llamada sí esperaba los 3 s de `call_delay`, desde el 15-nov). **Corrección:** `PacingDirector.advance(now, active, open)` termina la ola solo cuando no queda nada abierto y nunca en el paso que suelta un video; los momentos que empiezan al terminar una ola (después de una ola, antes de la final y al cerrar) esperan a que Matías pueda leer (nada que jugar y `call_delay` s), también separados. El modelo de equilibrio juega igual. 5 pruebas nuevas (2 del director, 1 de la historia y 2 del escritorio), las 886 en verde, 400 noches al azar y 200 de la noche 1 sin fallas. Commit `11d2637`.
- **Los "Por decidir" de `docs/21` §6, cerrados con Benja** en 8 preguntas (10 decisiones, en `docs/21` §1): en la noche 3 caen Gonzalo y Agustín a un hoyo, y León no; salen con 2 decisiones, una por calma. En la noche 4 León miente y es canon: 3 respuestas "No bajen", una interferencia breve que congela el chat y la llamada con "El Mati dice que bajemos" (idea de Benja); el sótano es solo historia, y ahí está el lore de los brujos de Chiloé, que mandan a las criaturas (idea de Benja). La noche 5 es toda en la cueva, con sus propios lugares. El Imbunche se queda en la noche 4, y su acción letal entra (también para el amigo que decide solo). El final: salen los 3, con León lúcido por un rato, y "Ellos te quieren a ti, Matías" da paso a la cinemática final, que Benja describió.
- **Los guiones completos de las noches 3 a 5 y su versión mínima**, en el documento compartido "Spook Dial — Guiones de las 5 noches", con el arco, las semillas de León, los 4 lugares de la cueva y sus señuelos, la cinemática final y 5 puntos nuevos en "Por confirmar". La sección "Cómo funciona" explica la espera después de cada ola. Duración medida con la fórmula del juego: el silencio inicial pide de 39 a 46 s, las 2 primeras calmas caben en los 3 modos, y la calma antes de la final pide de 53 a 58 s (en Extremo se alarga, como en la noche 1).
- **`docs/21`** al día: §1 con las decisiones, §2 con la espera después de una ola, §6 con el resumen de los borradores y §7 con todo lo que necesita la sesión que los implemente (S21r): los momentos, la interferencia, los lugares por noche, la acción letal con un borrador de las reglas del Imbunche (las mismas acciones correctas de F2; solo cambian las calaveras) y los textos del Imbunche sin la cueva.
- El diseño v2 (§8.6, §8.7, §14 y §15), `CLAUDE.md` (las decisiones del 17-nov y el fin de la ola en "Entorno técnico"), `docs/05` (10ter), `docs/04` (sección AC, para probar la corrección) y `docs/00_log.md`.
- Skills: `superpowers:systematic-debugging`, `superpowers:test-driven-development` y `superpowers:brainstorming`.

### Errores encontrados

- **La ola terminaba con algo abierto** (arriba): era un error de diseño del director desde el Plan 7, que solo contaba las consultas. Con los videos dentro de la ola (Plan 9.4) y la historia separada (Plan 9.7) empezó a notarse.
- **Tres pruebas describían el comportamiento viejo o un modelo que no imitaba al juego,** y se corrigieron: la calma de la ola planeada empezaba "con el video"; el modelo de equilibrio empezaba la noche sin los 3 s de espera que el juego ya da, y no contaba los 3 s que la llamada esperaba antes de despedirse (la cota de `test_la_noche_termina_cuando_se_acaba` suma ahora `call_delay`).
- OneDrive respondió "no such file" a 4 ediciones del diseño; todas habían quedado escritas (se verificó con `grep`).

### Pendientes Código

- [x] **F3** (esta sesión).
- [ ] **S21r** (Opus 5.5 · xhigh, 19 a 24 de noviembre): implementar las noches 3 a 5 con los guiones corregidos, la interferencia de la noche 4, los lugares por noche (la cueva fuera de las noches 1 a 4 y sus 4 lugares en la noche 5), la acción letal del Imbunche y sus textos sin la cueva (`docs/21` §7). Si Benja aprobó la noche 2, también (absorbe a S21m). Si no alcanza antes del 25, la versión mínima.
- [ ] **Para F7:** `RequestManager._call_ready()` ahora también dice si la historia de después de una ola se puede leer (conviene otro nombre), y `_idle_seconds` se cuenta con los amigos separados.
- [ ] Menor, de antes: un accidente que la ola programó pero que todavía no empezó (porque no había un amigo libre) puede llegar en la calma; no es nuevo y no traba la noche.
- Siguen abiertos los pendientes de código de F2 (el pelo del Trauco si Benja lo cambia, las ideas para F8), de F1 (el daño que no mata en un solo lugar, `holding_download` en la llamada), de 21q, 21p y 21o.

### Pendientes Externos

- [ ] **Corregir los guiones de las noches 3 a 5** en el documento compartido y contestar sus "Por confirmar" (los castigos de las decisiones, los 3 s de la interferencia, los lugares de la cueva y el símbolo de la acción letal).
- [ ] **Probar la corrección de la ola** en la noche 1 (`docs/04`, AC).
- [ ] Escribir el guion de la cinemática final (prioridad 2; la idea está en el documento compartido).
- [ ] De F2: con la noche 5 en la cueva, ya no sale la cueva antes de la noche 5; **sigue abierto si la casa abandonada sale desde la noche 1** (el gallinero del Tue Tué) y lo demás de "Tu lista" (`docs/36`).
- [ ] Aprobar el guion de la noche 2 (S21m), si quieres que entre con S21r.
- Siguen abiertos los pendientes externos de F2, F1, 21q, 21p y 21o.

---

## Sesión F2 — 16 de noviembre de 2026 — Las 7 criaturas como puzzles

Segunda sesión de Fable 5.2 del audit (`docs/34` y `docs/35`), hecha en Opus 5.5 con Fable 5.2 como asesor. Benja autorizó los commits directo en `main` (sin push) y tenía el editor de Godot cerrado. **881 pruebas OK** (876 de antes y 5 nuevas) y la prueba al azar (400 noches) sin fallas. El informe completo, con lo medido, el folclore con fuentes y la lista de textos para corregir, está en **`docs/36_revision_criaturas.md`**.

### Realizado

- **El script que mide las criaturas** (`test/analyze_entities.gd`): cuenta exacto, sin azar, cuánto sale cada fila, cuánto se acierta a ciegas (la acción y la calavera), qué filas se tapan, si el audio decide, cuántas preguntas hacen falta (con la mejor estrategia, para el jugador de Normal y para el experto), cuántas veces el primer mensaje o un señuelo delatan a la criatura por modo y noche, y qué textos pueden contradecirse o confundirse. Se vuelve a correr cuando Benja corrija.
- **Las 7 se distinguen preguntando y ninguna tiene filas ambiguas** (las filas que se tapan son la trampa de orden, y el cuaderno dice que vale la primera).
- **El Basilisco y el Imbunche** se acertaban a ciegas el 63 % de las veces y su calavera, el 88 %: eran los más fáciles, siendo los del final. **Reglas nuevas:** 38 % y 50 % a ciegas, 63 % y 75 % la calavera, y ahora piden "¿Qué ves?" primero (en las otras 5, el audio de la fila 1 resuelve la mitad de las consultas).
- **Los señuelos ya no delatan a la criatura** (antes, hasta el 57 % de las consultas): 6 señuelos salen ahora en lugares de 2 criaturas o más (`data/catalog.tres`).
- **Los lugares se comparten** (elección de Benja): cada uno es de 2 criaturas (`place_keys` de las 7). Desde la noche 3 de Difícil y Extremo, el primer mensaje ya casi nunca delata a la criatura.
- **Tres respuestas que se contradecían**, corregidas (el Tue Tué "se oye un grito" con "no se oye ningún grito", el Cuero "flota" con "está en la orilla", la Viuda "solo me mira" con el velo), y 2 confusiones con señuelos.
- **Reacciones propias (A6):** `EntityData` tiene 3 claves opcionales (acierto, calavera y error), `MessageBuilder.reaction()` las usa si la criatura las trae y el validador las revisa; con daño sigue el grito de siempre. 21 borradores en `messages.csv` (`REACTION_<CRIATURA>_*`).
- **Folclore revisado con fuentes** (Wikipedia, Plath en la U. de Chile, Memoria Chilena): 5 fieles, la Viuda sin fuente chilena verificada y el pelo largo del Trauco sin fuente. La sal del Tue Tué queda igual (Benja).
- 5 pruebas nuevas: la reacción propia y la del amigo herido (`test_message_builder`), y en `test_catalog`, que cada criatura tiene sus reacciones, que **ninguna se acierta a ciegas más de la mitad de las veces** y que **ningún señuelo delata a la criatura**.
- Captura del cuaderno con las 2 páginas cambiadas (`test/capture_f2.gd`, en `C:\dev\capturas\f2_*.png`): la tabla cabe y se lee.
- Skills: `disciplines:level-design` y `godot:godot-resources`.

### Errores encontrados

- **Tres contradicciones en una misma respuesta** y **los señuelos que delataban el lugar** (arriba). La de los señuelos contradecía la decisión del 26-oct.
- **Tropiezo de Claude:** la reacción de acierto del Tue Tué le daba las gracias a Matías, y choca cuando el amigo decide solo ("No respondiste, Mati"); lo vio el asesor y se corrigió ("Uf, zafé.").
- **Tropiezo de Claude:** el primer modelo del "experto" suponía que siempre pregunta "¿Qué oyes?" primero; con las reglas nuevas del Basilisco y del Imbunche eso ya no es lo mejor, y la columna se corrigió para tomar la mejor estrategia.
- `out=` del script de análisis no escribe en rutas de Linux (Godot es de Windows): conviene redirigir la salida con `>`.

### Pendientes Código

- [x] **F2** (esta sesión).
- [ ] Si Benja cambia el pelo largo del Trauco por algo fiel que comparta con la Calchona (`docs/36` §7): 2 `.tres` y unos 5 textos.
- [ ] **Ideas para F8** (`docs/36` §7): "¿Qué oyes?" resuelve la mitad de las consultas en 5 criaturas, la calavera se adivina en la Calchona y el Cuero, y el experto se salta las características reconociendo el audio.
- Siguen abiertos todos los pendientes de las sesiones F1, 21q, 21p y 21o, incluida **S21m** (la historia de la noche 2). Después de cada cambio de contenido, `tools/play_random.sh 400 12 1`, las pruebas y ahora también `test/analyze_entities.gd`.

### Pendientes Externos

- [ ] **Corregir los textos de F2 antes del 25** (`docs/36`, "Tu lista"): las 21 reacciones, los 16 textos cambiados (sobre todo las reglas nuevas del Basilisco y del Imbunche) y, si quieres, la voz de las características.
- [ ] **Decidir el pelo largo del Trauco** (`docs/36` §7).
- [ ] **Decidir la calavera del Basilisco** en "en cualquier otro caso" ("Quemar el huevo" cuando no hay huevo) y **si los lugares que se adelantan** (la casa abandonada desde la noche 1, la cueva desde la 2) se quedan (`docs/36`, "Tu lista").
- [ ] Commitear tu cambio en `CLAUDE.md` (las ventanas de Godot en la pantalla 1): quedó sin commitear, separado de los de F2.
- Siguen abiertos todos los pendientes externos de las sesiones F1, 21q, 21p y 21o.

---

## Sesión F1 — 16 de noviembre de 2026 — Caza de errores: la noche que no termina y los estados cruzados

Primera sesión de Fable 5.2 del audit (`docs/34` y `docs/35`), hecha en Sonnet 5.5 (el asesor, Fable 5.2, no llegó a responder). Benja autorizó los commits directo en `main` (sin push) y tenía el editor de Godot cerrado. **876 pruebas OK** (872 de antes y 4 nuevas), en 3 commits más uno con los `.uid`.

### Realizado

- **La prueba al azar: un jugador que juega noches enteras en el escritorio de verdad** (`test/random_player.gd`). Carga `desk.tscn`, deja correr los cuadros y toca lo que tocaría una persona: las entradas del PC, las preguntas, las frases, los audios y las respuestas del chat, el cuaderno, el mixer (con sus rondas), el celular, el flash, las cortinas, la descarga de videos, la pausa y Esc, y el menú. Tiene 5 estilos: **ideal** (responde bien y a tiempo), **torpe** (se equivoca y se descuida), **caótico** (toca de todo, a veces varias cosas por cuadro y con tirones de segundos), **ausente** (casi no hace nada) y **saboteador** (juega como el ideal mientras el azar le aturde, hiere o deja sin señal a los amigos que están en medio de algo). Cubre las noches 0 a 5 de las 3 dificultades, con opciones al azar (menos destellos, cámara fija, temporizadores ×1,5, subtítulos).
- **Lo que comprueba:** que la noche termina (tope de 15 minutos de juego), que no hay errores de script (un `Logger`, `test/error_tap.gd`, los atribuye a la semilla), que los medidores quedan en su rango, que la pausa congela la noche, que un amigo no muere sin una consulta que lo explique (la regla 9: ni la historia ni un accidente matan), que ganar exige la cuota, que no queda nada vivo al quitar el escritorio y que la noche no se atasca (200 s sin que cambie nada de lo que la mueve) ni se congela (el tiempo no avanza sin pausa ni llamada por abrir).
- **Cómo se corre:** `tools/play_random.sh [noches] [procesos] [semilla inicial] [opciones]` reparte las noches en varios procesos (400 noches en unos 100 s con 12) y junta lo que falla. Cada semilla elige una noche, una dificultad y un estilo, y **repite siempre la misma partida** (el motor corre con `--fixed-fps 20`: cada cuadro dura lo mismo). Para ver una que falló: `-s res://test/play_random.gd -- from=<semilla> count=1` con las mismas opciones. `coverage=1` suma cuántas veces pasó cada cosa que interesa (accidentes, decisiones, videos perdidos, amigos aturdidos o sin señal...).
- **Partidas enteras:** `test/play_flow.gd` juega con el `GameState` y el menú de verdad (nueva partida, continuar, reintentar, siguiente, volver al menú desde la pausa o la pantalla final), con guardados aparte (`user://f1_save.cfg`), y comprueba que nada de la noche anterior sigue puesto.
- **En `run_tests.gd`:** `test_random_play.gd` corre 6 noches de la noche 1 con el saboteador (con la historia, en las 3 dificultades) y el tutorial, en otro proceso (unos 20 s).
- **La prueba mide lo que dice medir.** Quité a propósito la corrección del error 1 y el saboteador lo encontró en 2 de 360 noches (la noche 1 de Extremo). Con un director que nunca empieza la calma, 23 de 24 noches salieron como "atasco" o "no terminó".
- **Dos errores encontrados, cada uno con su prueba y su corrección** (abajo).
- Skills: `superpowers:systematic-debugging`, `godot:godot-gdscript-headless-testing` y `code-review` (high; sus 9 hallazgos se corrigieron, salvo uno que se dejó, abajo).

### Errores encontrados

- **1. Un accidente podía matar a un amigo (`NightState.injure`, commit `87243e3`).** Si una decisión de la historia le quitaba 1 de vida a un amigo mientras tenía un accidente abierto (la decisión de Agustín y León de la noche 1 tiene daño sobre 2 candidatos), la mala respuesta o el tiempo agotado del accidente lo dejaba en 0: se perdía la noche con "murió un amigo" sin ninguna consulta que lo explicara, contra la decisión del 7-nov (los accidentes nunca matan) y la regla 9. Es muy raro (una ventana de 15 s, y un amigo con 2 de vida). Lo encontré leyendo el código y lo comprobé con una prueba roja (`test_un_accidente_nunca_mata_aunque_la_historia_hiera_al_amigo`). Ahora un accidente no baja de 1 de vida: solo aturde. **Queda un detalle a propósito:** en ese caso el chat igual dice "recibió daño: 1/3" y las olas se atrasan 10 s, aunque no se perdió vida (el aturdimiento sí pasó).
- **2. Las alarmas seguían pitando en la pantalla final (`desk.gd`, commit `9d9c9da`).** Al perder con una consulta abierta, la entrada seguía en alerta y pitaba cada medio segundo bajo la pantalla de derrota hasta que se reintentaba. Ahora las alarmas callan cuando la noche termina (`test_las_alarmas_callan_al_terminar_la_noche`).
- **Lo que no apareció.** En más de 6.000 noches jugadas (la mayoría con una versión anterior de la prueba, y 1.500 más con la final), **ninguna noche dejó de terminar** por un atasco del director, de la historia, de los videos o de la llamada, y no hubo ningún error de script ni medidor fuera de rango. Las fallas que dio la prueba en el camino eran de la prueba misma (en el tutorial, el jugador caótico tocaba el ritmo del mixer con demasiado error; en las partidas enteras, una semilla que no cambiaba y una acción hecha después de volver al menú), y se corrigieron ahí.
- **Una noche sí "se atasca" si Matías no hace lo que el juego le pide, y por diseño:** si un amigo se queda sin señal y nunca se sincroniza, su video o su decisión pendiente esperan para siempre, y la noche termina por Trust (baja 1 punto cada 4 s por amigo sin señal: unos 400 s). Es lo que pasó con los jugadores torpes y ausentes; no es un error, pero es lo que más se parece a "se quedó mirando un escritorio quieto".

### Lo que conviene mirar en las pruebas con personas

- **El primer minuto es lo más quieto de la noche:** un jugador que lo hace todo bien ve 59 s sin que cambie nada en casi todas las noches (la calma inicial), y el resto de los silencios es de 31 a 44 s en la noche 1 (por la historia) y de 59 a 75 s entre olas (Normal 2 llega a 75 s, Difícil 2 a 65 s). Ninguno pasa de 110 s.
- **La duración de una noche jugada bien:** la mediana es de unos 4 min (3:55 a 4:35) en Normal y Difícil y de 4:45 a 5:30 en Extremo; el rango va de 2:36 a 5:50. No son los 7 minutos que dice `CLAUDE.md`: la noche termina cuando se completa.
- **Que noten "SIN SEÑAL":** quien no sincroniza pierde por Trust sin entender por qué tarda en terminar; mirar si el botón de las barritas parpadeando y la entrada gris bastan.
- **Al inicio de la noche con historia**, la noche espera a que se abra la llamada: mirar si las 3 entradas parpadeando se entienden (el jugador al azar abre una en medio segundo; una persona, no).
- El jugador ideal de la prueba **no maneja Sanity bien** (a veces pierde en la noche 5 de Normal o en Extremo 3 por Sanity): no es una señal de equilibrio (eso lo mide `test_balance`).

### Pendientes Código

- [x] **F1** (esta sesión). Comprobar a mano, con la ventana, una noche de verdad: hecho (captura abajo).
- [ ] **F2** (Fable 5.2 · high, antes del 21 de noviembre) y las demás sesiones de `docs/34` §4. Después de cada cambio de contenido o de reglas (S21m, F2, F3, S22), correr `tools/play_random.sh 400 12 1` y las pruebas.
- [ ] **Para F7:** el daño que no puede matar está repartido: `RequestManager._story_damage_target` evita matar al elegir a quién herir, y `NightState.injure` ahora lo evita con el accidente. Conviene un solo lugar (herir sin matar) cuando se ordene `RequestManager`.
- [ ] Menor: `ChatPanel._update_status` no actualiza `holding_download` en la llamada grupal; hoy no importa (no hay videos por descargar en la llamada), pero el valor podría quedar viejo.
- Siguen abiertos todos los pendientes de las sesiones 21q, 21p y 21o, incluida **S21m** (la historia de la noche 2).

### Pendientes Externos

- [x] Commitear los cambios de S21p: ya estaban en `main` (v0.3.0).
- [ ] Probar la noche 1 en las 3 dificultades mirando lo de arriba (`docs/04`, X y AB) y pasarle a Claude lo que cueste entender.
- Siguen abiertos todos los pendientes externos de las sesiones 21q, 21p y 21o (aprobar el guion de la noche 2, los textos del Plan 9.9, etc.).

---

## Sesión 21q — 16 de noviembre de 2026 — Audit para Fable 5.2 y los prompts de sus sesiones

Benja pidió un audit de dónde puede mejorar el juego o le falta desarrollo, para dárselo a Fable 5.2 en sesiones separadas que usen las skills disponibles. Sesión de diseño, sin código, en Opus 5.5.

### Realizado

- **`docs/34_audit_fable.md`:** 14 hallazgos por área, con su evidencia, su impacto y si agregan alcance. Lo principal: la noche termina solo cuando todo se resolvió y nada prueba los estados cruzados (una noche podría no terminar nunca); las 7 criaturas nunca se midieron como puzzles; faltan los guiones de las noches 3 a 5; no hay créditos (la OFL los pide), ni pantalla completa, ni guardados seguros, y la web no se ha probado; hay 0 de 546 textos en inglés; `RequestManager` y `ChatPanel` hacen demasiado; las secciones B a D de `docs/22` siguen sin discutir, y `CLAUDE.md` pesa 55 KB con 93 decisiones, muchas reemplazadas.
- **`docs/35_prompts_fable.md`:** lo común a todas las sesiones (lo aprobado, lo que se pregunta, terminar el trabajo y el cierre) y 9 prompts: F0 (`CLAUDE.md` más liviano, opcional), **F1 (la caza de errores, con una prueba que juega al azar)**, **F2 (las criaturas como puzzles)**, F3 (la historia de las noches 3 a 5), F4 (sensación y legibilidad: el Plan 10), F5 (la versión publicable), F6 (el inglés), F7 (ordenar el código, después de la entrega) y F8 (diseñar la versión siguiente, después de la entrega). Cada uno dice su esfuerzo, sus skills y cuándo está terminado.
- `docs/00_log.md`: F1 es la siguiente (S21m sigue esperando el guion), con F2 en paralelo y las demás en el calendario. `CLAUDE.md`: los 2 documentos nuevos en la tabla.

### Errores encontrados

- Ninguno en el código: el audit no lo cambió. Lo de la noche que no termina es una sospecha que F1 tiene que confirmar o descartar.

### Pendientes Código

- [ ] **F1** (Fable 5.2 · xhigh, del 17 al 21 de noviembre) y **F2** (Fable 5.2 · high, antes del 21). Las demás, según `docs/34` §4.
- Siguen abiertos todos los pendientes de las sesiones 21p y 21o, incluida **S21m**.

### Pendientes Externos

- [ ] **Commitear los cambios de S21p** (19 archivos, más los 2 sonidos nuevos) y los tuyos de la versión web antes de abrir F1, o pedírselo a Claude.
- [ ] Elegir qué sesiones de Fable haces. El mínimo recomendado es F1 y F2. Dime si los testers juegan en itch.io: si es así, F5a va antes del 22.
- Siguen abiertos todos los pendientes externos de las sesiones 21p y 21o.

---

## Sesión 21p — 15 de noviembre de 2026 — Ajustes tras probar la noche 1: la espera, la llamada que se robaba el chat y los sonidos de respuesta

Benja probó el juego tras el Plan 9.9 y trajo 3 pedidos, sin plan aparte (cambios chicos), en Sonnet 5.5 · high con el editor de Godot cerrado. 872 pruebas OK.

### Realizado

- **La espera de la intro.** La historia se lee a 5 palabras por segundo y espera 0,5 s después (antes 3,5 y 1 s; `READING_WORDS_PER_SECOND` y `LINE_PAUSE` en `story_runner.gd`). Una línea de 10 palabras pasa de 4,4 s a 3,5 s. Acortar la historia dejó a **Difícil 1** en 04:28, bajo la regla de las 04:30; su calma pasó a 45 a 65 s (`data/nights/hard/night_1.tres`; 04:33). Normal 1 (04:34) y Extremo 1 (05:42) siguen bien.
- **El bug de la llamada grupal.** Causa raíz: `RequestManager.call_active()` era verdadero apenas no había nada que jugar, sin mirar si la ola seguía ni si había algo nuevo en la llamada; en la ola final, al resolver una consulta quedaba un hueco sin nada que jugar y el chat saltaba a la llamada, sin tiempo para leer la reacción del amigo. Ahora la llamada **solo entra** si los 3 siguen juntos, no hay nada que jugar, la ola terminó (el director no está en WAVE ni FINALE), llegó una línea nueva y pasaron `call_delay` (3 s, `balance.tres`) desde lo último que jugó Matías. Una vez a la vista sigue mientras no haya nada que jugar y no empiece una ola. Las líneas de la llamada esperan lo mismo (antes esperaban solo que no hubiera nada que jugar). Lo que contesta el amigo a una decisión se ve enseguida. La noche empieza con la llamada a la vista, como antes. Sin línea nueva, Matías se queda en el chat del amigo, que dice "REC".
- **Los sonidos de respuesta.** `request_correct.wav` (chime de 2 notas, 0,5 s, RMS −26 dB) al completar bien una consulta o un accidente (señal nueva `incident_solved`), y `photo_shutter.wav` (obturador de cámara, 0,4 s, RMS −22 dB) al elegir la calavera. Si el amigo decide solo, no suena nada. Los genera `tools/make_sounds.py`; están en `sonidos_pendiente.md`.
- 7 pruebas nuevas en `test_request_manager.gd` (la llamada no vuelve con la ola en curso, ni sin línea nueva, ni antes de `call_delay`; las respuestas de una decisión se ven enseguida; el accidente avisa) y las de `test_story_runner`, `test_sounds`, `test_desk_scene` y `test_balance` puestas al día. Pasos de prueba para Benja: `docs/04`, AB.

### Errores encontrados

- Mi primera versión de la llamada dejaba una "línea nueva" pendiente desde el comienzo de la noche, y la llamada volvía sola tras la primera ola: la prueba nueva lo mostró y se arregló marcando la línea como vista cuando la llamada ya está a la vista.
- Con las líneas más cortas, Difícil 1 terminaba a las 04:28 (la prueba de las 04:30 falló).

### Pendientes Código

- [ ] **Según lo que diga Benja** (`docs/04`, AB): si la lectura de la intro ya no deja espera, si los 3 s de `call_delay` bastan para leer la reacción del amigo, y el volumen de los 2 sonidos nuevos.
- [ ] Menor: si se prefiere que la llamada **no** se corte al empezar una ola con la llamada a la vista (hoy se cierra, y la ola trae su primera consulta enseguida), habría que quitar `_wave_over()` de `call_active()`.
- Siguen abiertos todos los pendientes de la sesión 21o (más abajo), incluida **S21m** (la historia de la noche 2).

### Pendientes Externos

- [ ] Probar `docs/04`, AB (unos 10 minutos), y seguir con AA, X y las demás.
- [ ] Corregir los textos nuevos del Plan 9.9 (`END_GRADE`, `END_WAIT` y `END_LIVES` en `data/text/ui.csv`).
- [ ] Aprobar el guion de la noche 2 (`docs/21`) para que corra S21m.

---

## Sesión 21o — 15 de noviembre de 2026 — Plan 9.9 ejecutado: la noche que termina cuando se acaba, y la nota

Se ejecutó el Plan 9.9 (`docs/33`) en esta sesión, con `superpowers:executing-plans` en Sonnet 5.5 · high y el editor de Godot cerrado. Benja autorizó todos los commits directo en `main` al empezar (y, al cerrar, que `docs/04` entrara con su sección Z). **De 851 a 866 pruebas OK**, en 8 commits. Nunca se hizo push.

### Realizado

- **Tarea 1, las olas en cadena** (`7a9450e`): el director ya no planea olas a una hora. `request_due(now)` no recibe el tiempo de la consulta, y no existen `finale_at`, `planned` ni `finale_time()`. Cada ola, también la final, llega cuando pasa su calma (o lo que cuente la historia, si es más) desde que se resolvió la anterior, y ninguna se salta.
- **Tarea 2, la lectura** (`63187c1`): cada línea de la historia dura lo que tarda en escribirse (60 letras por segundo), sus palabras entre 3,5 y 1 s, y nunca menos de 2 s.
- **Tarea 3, la espera y las vidas** (`3bdb5cc`): `FriendState.health_lost`, `VideoSchedule.is_settled()` y, en `NightState`, `waiting`, `waited`, `asked`, `wait_goal`, `average_wait()` y `lives_lost()`.
- **Tarea 4, la noche que termina al completarse** (`adb09d6`): `RequestManager.night_complete()` (la ola final resuelta, nada abierto, videos asentados e historia contada) y, `end_pause` (3 s) después, `NightState.finished`, que gana con la cuota o pierde sin ella. Cuenta los pedidos de ayuda y trae la meta de espera de cada dificultad (`DifficultyData.wait_goal`).
- **Tarea 5, el modelo y la calibración** (`e00dc98`): `test/balance_model.gd` corre cada noche hasta que se completa; `test/dump_night_lengths.gd` mide las 15. Calmas elegidas con el modelo (20 semillas): **Extremo 30 a 40 s** (antes 20 a 30), **Normal 2 75 a 95 s**, **Normal 3 45 a 65 s**, **Difícil 2 65 a 85 s**, y **Difícil 5 con 9 consultas y 45 a 65 s**. Las tablas de antes y después están en `docs/33`, "Resultado".
- **Tarea 6, sin hora de término** (`f099039`): se quitaron `overtime_minutes`, `NightData.length()`, `NightState.length` y `finale_margin`, y "Temporizadores ×1,5" ya no corta una consulta. El reloj sigue a 70 s por hora después de las 06:00.
- **Tarea 7, la nota** (`d201f0d`): `NightGrade` (la espera por pedido contra la meta y las vidas perdidas, de 0 a 3 puntos cada una; S con 5 o 6, A con 4, B con 2 o 3 y C con 0 o 1), la letra grande en la pantalla final y, al final del resumen, la espera y las vidas. Solo al ganar una noche de la 1 a la 5, y no se guarda. Capturas a 1280×720 y 1920×1080 revisadas (`test/capture_plan99.gd`): la letra cabe, el resumen entra entero y los botones se ven. Jugando bien se saca S en las 15 noches.
- **Tarea 8, los documentos:** `docs/33` ("Resultado"), `docs/02` (§2 y §6), `docs/04` (la sección AA), `CLAUDE.md`, el diseño v2, el log y esta entrada.

### Errores encontrados

- **Tres pruebas fallaron sin estar previstas** (detalle en `docs/33`, "Resultado"): `test_jugando_bien_nada_vence` (Difícil 5, semillas 15 y 20, de la Tarea 1 a la 4: el modelo todavía corría hasta los 420 s), `test_una_noche_con_historia_termina_a_las_06_30` (comprobaba el final por reloj, se borró en la Tarea 4) y `test_al_ganar_el_resumen_dice_las_paginas_nuevas` (ganaba por reloj; ahora completa la noche de verdad).
- **Difícil 5 con 9 consultas tenía holgura 0,92**, y la garantía es 1 o más: el plan esperaba entre 1 y 1,5. Con calma de 45 a 65 s queda en 1,04. Es un cambio a la noche que Benja había probado, y hay que decírselo.
- **Dos tropiezos de Claude al editar con scripts**, atrapados antes de commitear: buscar `\treturn true` también encuentra el `return true` anticipado de 2 tabulaciones, y una función quedó partida en `test_balance.gd` y otra a medias en `test_catalog.gd`. Se arreglaron anclando el patrón al inicio de línea.
- **Un comentario desactualizado** de `StoryRunner` (decía que la final podía llegar encima de la ola 2) se corrigió.

### Pendientes Código

- [x] ~~**S21o: ejecutar el Plan 9.9**~~ (`docs/33`): las olas en cadena, la historia más lenta de leer, la noche que termina al completarse, las calmas calibradas, Difícil 5 con 9 consultas y la nota S, A, B o C.
- [ ] **Según lo que diga Benja de la nota y del final** (`docs/04`, AA): si la nota se siente justa, la meta de espera de cada modo (`wait_goal` en `data/difficulty/*.tres`, hoy 15, 20 y 15 s), cuánto pide cada letra (grupo «Nota» de `data/balance.tres`) y los textos `END_GRADE`, `END_WAIT` y `END_LIVES`. Si más adelante se quiere guardar la mejor nota de cada noche (Benja eligió que por ahora no), va en `user://progress.cfg`.
- [ ] **Según lo que diga Benja de las calmas nuevas** (`docs/33`, "Resultado"): Normal 2 (75 a 95 s), Normal 3 (45 a 65 s), Difícil 2 (65 a 85 s) y Difícil 5 (45 a 65 s). Si la de Normal 2 se hace larga, o la dejas más corta y cambias `test_ninguna_noche_termina_antes_de_las_04_30` para esa noche, o le sumas una ola.
- [ ] Menor: Extremo 4 y 5 terminan, jugando bien, hacia las 06:37 y 06:40 con 95 % de batería: son las noches más largas del juego. Si en las pruebas se sienten eternas, hay que acortarles la calma y bajarles otra cosa a cambio (la holgura de la noche 5 es 1,19).
- [ ] **Según lo que diga Benja de Extremo** (`docs/04`, W): si la noche 5 se siente imposible, aflojarla primero (más tiempo o 13 consultas, en `data/nights/extreme/night_5.tres`), y después la calma (hoy 30 a 40 s desde el Plan 9.9; se baja de 5 en 5 mientras la holgura siga en 1 o más). Si el amigo herido se siente injusto, `wounded_friends` en 0 (`data/difficulty/extreme.tres`).
- [ ] **El modelo con sincronizaciones como tareas** (probado en S21k) decía que Difícil 4 y 5 no se ganan, y Benja las ganó: se reemplazó por la holgura. Si en las pruebas con personas Difícil 4 y 5 resultan imposibles, revisarlo con ese dato.
- [x] ~~**S21j: el tutorial**~~ (Plan 9.5, `docs/29`).
- [x] ~~Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León llegan después de las respuestas~~ (S21j: todo se habilita cuando León terminó).
- [x] ~~**Planificar el lore** (`docs/19_prompt_lore.md`, S21b)~~ (S21b: `docs/21`).
- [x] ~~**S21l: la historia, el sistema y la noche 1**~~ (Plan 9.7, `docs/31`). La final espera a la reunión a lo más 45 s (decisión de Benja), y los valores de la decisión de León siguen de partida (10 s, Trust −10 y −20).
- [x] ~~Lo que dijo Benja de la historia de la noche 1 en su primera prueba~~ (Plan 9.8, `docs/32`: vlog o emergencia).
- [ ] **Según lo que diga Benja de la segunda prueba de la noche 1** (`docs/04`, X): si ya se distingue el vlog de la emergencia; las alarmas (`ALARM_RMS` y las recetas en `make_sounds.py`, `ALARM_PERIOD` en `chat_entry.gd`); la velocidad del vlog (desde el Plan 9.9, `READING_WORDS_PER_SECOND` y `LINE_PAUSE` en `story_runner.gd`); los castigos de las decisiones (`data/story/night_1.tres`).
- [ ] **Cuando lleguen las pistas de Benja:** probar la música en el juego (`docs/04`, Y) y anotar sus créditos.
- [x] ~~**Cuando las noches 2 a 5 tengan historia:** ponerles `overtime_minutes` en 30~~ (Plan 9.9: ya no hace falta. Toda noche termina cuando se acaba, también la historia).
- [ ] **S21m: la noche 2 de la historia,** cuando Benja apruebe su guion (`docs/21` §5): un amigo inconsciente (sin consultas ni accidentes), una decisión que daña a otro amigo y cortar la señal a propósito. Si no alcanza antes del 20 de noviembre, la noche 2 queda con el mínimo (la intro y el cierre del vlog) y sigue S22. Va después de S21o.
- [ ] **Las noches 3 a 5 de la historia,** después de probar las noches 1 y 2 (`docs/21` §6), incluida la opción letal del Imbunche.
- [x] ~~Al implementar la llamada grupal: su ícono en pixel art va a `arte_pendiente.md`~~ (S21l: `art/ui/chat_call.png`).
- [ ] Si al probar se memoriza la decisión de León: barajar sus opciones (hoy van en el orden del guion, porque la historia se repite igual).
- [ ] Menor: una línea de la llamada que espera a que se vea (por un video por descargar) puede atrasar la ola siguiente hasta 45 s. Jugando bien no pasa (la prueba de humo del Plan 9.8 no vio ninguna espera); si se nota, que esas líneas no esperen.
- [ ] Menor: Departure Mono no tiene "⚠" ni "●": si se necesitan, hay que dibujarlos (o usar "▲" y "•", como en el Plan 9.8).
- [ ] **Según lo que diga Benja de la noche 0** (`docs/04`, V): los textos de León y Gonzalo, el tiempo de la demostración (`demo_seconds` en `data/nights/night_0.tres`) y si algo parpadea antes de tiempo.
- [x] ~~**Según lo que diga Benja de la alarma**~~ (Plan 9.8: una por amigo, con su ritmo y más fuerte).
- [ ] Si las tarjetas se sienten vacías a la derecha del texto: agrandar la letra a 22 y ensanchar la columna, revisando que quepa a 1080p.
- [ ] **Según lo que diga Benja de la noche 1 de Normal** (`docs/04`, U), en `data/nights/normal/night_1.tres`:
  - si sobra la calma antes de la ola final, adelantarla: hoy llega lo más tarde posible (03:04), y con respuestas rápidas la calma dura cerca de un minuto; → lo resuelve el Plan 9.9: la final llega tras su calma, en cadena.
  - si después de la última consulta sobra mucho tiempo hasta las 06:00, dejar la final con 2 consultas seguidas y el video al final (llegaría a las 03:55); → lo resuelve el Plan 9.9: la noche termina cuando se acaba.
  - dejar la ola 2 en 1 consulta, si se siente mucho.
- [ ] **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo (en vez de 14), deja de poder ganarse. Si en las pruebas con personas nadie la gana, darle más tiempo para responder o una ola final de 2 (`data/nights/hard/night_5.tres`). Desde el Plan 9.9 tiene 9 consultas (antes se saltaba una ola que no cabía) y 45 a 65 s de calma: con 9 y la calma de siempre su holgura era 0,92, y ahora es 1,04 (`docs/33`, "Resultado").
- [ ] **S22:** los valores de Normal (`docs/02` §6) son de partida, como los de Difícil. `test_balance` revisa los 2 modos.
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular, el botón del flash o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q, R y V), también el crujido, el flash, las tripas y la alarma.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore: decidir si el canal de los amigos (Acá Penan) aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce. No se habló en S21b.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal, las hojas y el botón del flash.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida (`C:\dev\plan99`, el prototipo de S21n, ya se borró).

### Pendientes Externos

- [x] ~~**Abrir S21o**~~ (15-nov).
- [ ] **Probar la noche que termina cuando se acaba y la nota** (`docs/04`, AA, unos 25 minutos). Lo más importante: si ahora alcanzas a leer el inicio de la noche 1, si ya no queda tiempo muerto al final, si la nota se siente justa y si la calma larga de Normal 2 se hace pesada. Corrige también `END_GRADE`, `END_WAIT` y `END_LIVES` (`ui.csv`, borradores de Claude).
- [ ] **Tus cambios de la versión web** (`scripts/ui/main_menu.gd`, `export_presets.cfg` y `docs/presentacion_testeo_1.pptx`) siguen sin commitear; la sección Z de `docs/04` entró en el commit de los documentos de S21o, con tu permiso.
- [ ] **Probar Extremo** (`docs/04`, W, unos 30 minutos o más). Hay que desbloquearlo con `progress.cfg` (está explicado ahí). Dime hasta qué noche llegas, si la noche 1 se siente como el paso siguiente después de Difícil y si el amigo herido se siente justo.
- [ ] **Corregir los textos nuevos de Extremo** antes del 25 de noviembre, en `ui.csv`: `DIFFICULTY_EXTREME`, `DIFFICULTY_EXTREME_INFO` y `CHAT_WOUNDED_START`.
- [ ] **Probar la noche 0 nueva y los pedidos del 12 de noviembre** (`docs/04`, V, unos 20 minutos). Lo más importante: que en cada paso sepas qué apretar y que la demostración de Gonzalo se entienda sola. Dime si la alarma molesta y si con el feed más lento alcanzas a ver las fotos.
- [ ] **Corregir los textos nuevos del Plan 9.5** antes del 25 de noviembre:
  - León (`TUTORIAL_LEON_COST`, `_BLUE`, `_ASK_SOUND`, `_LISTEN`, `_HEARD`, `_GONZALO`, `_NO_ANSWER`, `_STATIC` y `_STATIC_EXPLAIN`) y Gonzalo (`TUTORIAL_GONZALO_HELP`, `_ALONE`, `_HURT` y `_WATCH`), en `ui.csv`;
  - las tarjetas (`TUTORIAL_CARD_*_TEXT`, en viñetas), en `ui.csv`;
  - `PHONE_FLASH_BUTTON`, en `phone.csv`.
- [ ] **Escuchar las tripas y la alarma** (`audio/clues/tutorial_stomach_yes.wav` y `audio/sfx/alarm_*.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** redibujar el botón del flash (`art/ui/phone_flash_button.png`, en `arte_pendiente.md`).
- [x] ~~**Abrir S21b**~~ (12-nov).
- [x] ~~**Abrir S21l**~~ (12-nov).
- [x] ~~**Probar la historia de la noche 1**~~ (12-nov: las 6 observaciones del Plan 9.8).
- [ ] **Volver a probar la noche 1** (`docs/04`, X, unos 25 minutos). Lo más importante: dime si ahora se distingue cuándo un amigo graba y cuándo pide ayuda, si las alarmas suenan a alarma sin cansar, y si alcanzas a leer el vlog. (14-nov: un tester la jugó; sobró 1:20 al final y el inicio se sentía rápido, lo que resuelve el Plan 9.9. Falta lo demás: si se distingue el vlog de la emergencia y las alarmas.)
- [ ] **Conseguir las 2 pistas de música** (`sonidos_pendiente.md`, "Faltan": una eerie para las calmas y una tensa para las olas) y dejarlas en `audio/music/` (`docs/04`, Y).
- [ ] **Escuchar los sonidos nuevos del Plan 9.8:** las 3 alarmas, el "pop" y el golpe de la ola (`audio/sfx/alarm_*.wav`, `chat_notify.wav` y `wave_stinger.wav`; `sonidos_pendiente.md`).
- [ ] **Corregir los textos nuevos de S21l** antes del 25 de noviembre:
  - los borradores de Claude en `messages.csv`: lo que contesta León a las opciones malas (`STORY_N1_LEON_STABLE_REPLY` y `STORY_N1_LEON_SHOUT_REPLY`) y lo que le responde Matías a Agustín (`STORY_N1_AGUSTIN_HIDE`, `_RUN`, `STORY_N1_DUO_HIDE` y `_RUN`);
  - en `ui.csv`: `CHAT_CALL_TITLE` y `CHAT_CALL_SYNC`; y los del Plan 9.8: `CHAT_VLOG_REC`, `CHAT_HELP_DIVIDER`, `CHAT_UNREAD_DIVIDER`, `END_WON_TITLE` y `END_QUOTA` (los 2 últimos ahora llevan `{time}`).
- [ ] **Si quieres:** redibujar el ícono de la llamada (`art/ui/chat_call.png`, 11×11 y en blanco; `arte_pendiente.md`).
- [ ] **Abrir S21m** (`Lee docs/21_lore_por_noche.md y escribe y ejecuta el plan de la noche 2 de la historia.`) cuando apruebes el guion de la noche 2, antes del 20 de noviembre.
- [ ] **Revisar el guion de la noche 2** en el documento compartido (https://claude.ai/artifact/6FbUx39GCLyCPsjrJA7Aqo) y confirmar lo que asusta a Agustín (algo en el agua en vez de la neblina helada). Después, escribir las noches 3 a 5.
- [ ] **Probar Normal y Difícil** (`docs/04`, U, unos 20 minutos). Lo más importante: la noche 1 de Normal. Dime si se siente tranquila para aprender, si la calma antes de la ola final se hace larga y si sobra tiempo al final.
- [ ] **Corregir los textos nuevos del Plan 9.4** antes del 25 de noviembre, en `ui.csv`:
  - los modos: `DIFFICULTY_NORMAL`, `DIFFICULTY_HARD`, `DIFFICULTY_NORMAL_INFO` y `DIFFICULTY_HARD_INFO`;
  - el menú: `MENU_DIFFICULTY_TITLE`, `MENU_LOCKED`, `MENU_START` y `MENU_BACK`;
  - el aviso al terminar Normal: `END_UNLOCKED`.
- [ ] **Si quieres:** redibujar el candado (`art/ui/menu_lock.png`, en `arte_pendiente.md`).
- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [x] ~~**Revisar `docs/26` §4**: el orden de la conversación de León~~ (S21j: aprobado con el diseño).
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande y el cuaderno. La noche 0 cambió: pruébala con la sección V.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`), **del Plan 9.3** (`docs/27`) y **del Plan 9.5** (`docs/29`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, si se entiende la demostración de Gonzalo, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería, los accidentes y la alarma.

---

## Sesión 21n — 14 y 15 de noviembre de 2026 — Plan 9.9 escrito: la noche que termina cuando se acaba, y la nota

Un tester jugó la noche 1 con la historia. Le sobró mucho tiempo: la ola final y el cierre del vlog terminaron hacia las 05:10, y quedó 1:20 de nada hasta las 06:30. Además, los diálogos del inicio se le hicieron rápidos. Benja propuso que la noche termine con la última ola y su diálogo, con eventos en cadena (cada uno, un tiempo después de que termina el anterior), y una nota al estilo de Cuphead por el tiempo y las vidas. Con `superpowers:brainstorming`, Claude diagnosticó la causa, midió las noches con el modelo de "jugar bien" e hizo 2 rondas de preguntas. Benja aprobó el diseño, y Claude escribió el Plan 9.9 (`docs/33`) con `superpowers:writing-plans`, sin ejecutarlo: lo ejecuta S21o en Sonnet.

### Realizado

- **El diagnóstico:** la ola final llegaba "lo más tarde posible", calculada para que todo terminara antes del final aunque cada consulta usara su tiempo completo (90 s en la noche 1 de Normal). Llegaba a las 03:38, y quien juega bien terminaba hacia las 04:49. Medido con el modelo, el tiempo muerto al final era de 50 a 118 s en Normal, de 29 a 49 s en Difícil y de 20 a 35 s en Extremo.
- **Decisiones de Benja:**
  - **la noche termina cuando se acaba:** cuando la ola final se resolvió, no queda nada abierto ni videos por recibir, la historia terminó y pasaron 3 s; con la cuota se gana y, sin ella, se pierde;
  - **las olas van en cadena** (también la final), y ninguna se salta;
  - **el reloj sigue igual** (70 s por hora) y marca cuándo terminaron; alguien lento puede pasar de las 06:00;
  - **la historia se lee más lento:** lo que tarda en escribirse, 3,5 palabras por segundo y 1 s (el inicio de la noche 1 pasa de 48 a unos 66 s);
  - **la nota (S, A, B, C)**, solo al ganar y sin guardarse, por **lo que esperaron los amigos**: la espera promedio por pedido de ayuda contra la meta de cada modo (15, 20 y 15 s). Se eligió en vez de la hora en que terminó la noche, porque no cambia con los diálogos ni con la suerte de las calmas. También cuentan las vidas perdidas esa noche. S con 5 o 6 puntos, A con 4, B con 2 o 3 y C con 0 o 1 (Benja eligió la S más alcanzable);
  - **las calmas se alargan solo donde falta:** en Extremo, por la holgura, y en las noches que terminarían antes de las 04:30 jugando bien;
  - **Difícil 5 baja a 9 consultas**, como la noche que Benja probó.
- **Mediciones** (con un prototipo del director en cadena y la lectura nueva):
  - quien juega bien termina entre las 03:45 y las 05:25 en Normal, entre las 04:00 y las 06:35 en Difícil y entre las 05:05 y las 06:00 en Extremo, donde la holgura cae a 0,85;
  - alguien más lento (20 s por consulta en Normal) termina entre las 04:25 y las 06:05;
  - en Difícil 5 se saltaba una ola: llegaban de 9 a 11 consultas;
  - el modelo espera de 10 a 18 s por pedido en Normal, de 16 a 20 en Difícil y de 13 a 15 en Extremo.
- **El Plan 9.9** (`docs/33`), en 8 tareas con su código y sus pruebas:
  1. las olas en cadena;
  2. la lectura;
  3. la espera, las vidas y los videos asentados;
  4. la noche que termina al completarse;
  5. el modelo hasta que la noche se completa y la calibración (con `test/dump_night_lengths.gd`);
  6. sin hora de término;
  7. la nota en la pantalla final, con capturas;
  8. los documentos.

  Se esperan 866 pruebas.
- **Documentos:** `docs/33` (nuevo), `CLAUDE.md` (la decisión y el documento), el diseño v2 (§5 y §15), `docs/00_log.md` (S21n, y S21o como siguiente) y esta entrada.

### Errores encontrados

- **El tiempo muerto al final de cada noche:** la final se programaba para el peor caso. Con el Plan 9.8 (las 06:30) se notó más en la noche 1.
- **Difícil 5 se saltaba una ola:** Benja probó una noche de 9 a 11 consultas, no de 11. Por eso baja a 9.
- **Una copia que no hacía falta:** Claude armó un prototipo en `C:\dev\plan99` (fuera del proyecto) para medir. Benja aclaró que se trabaja en la carpeta de OneDrive, y el plan se escribió ahí, sin programarlo antes. La copia se borró al cerrar, con el permiso de Benja. El código del plan no se corrió: las pruebas de cada tarea lo verifican al ejecutarlo, y las cuentas de pruebas están sumadas a mano.

### Pendientes Código

- [ ] **S21o: ejecutar el Plan 9.9** (`docs/33`) en Sonnet 5.5 · high: las olas en cadena, la historia más lenta de leer, la noche que termina al completarse, las calmas calibradas (Extremo, y Normal y Difícil donde terminen antes de las 04:30), Difícil 5 con 9 consultas y la nota S, A, B o C.
- [ ] **Según lo que diga Benja de Extremo** (`docs/04`, W): si la noche 5 se siente imposible, aflojarla primero (más tiempo o 13 consultas, en `data/nights/extreme/night_5.tres`), y después la calma (25 a 35 s). Si el amigo herido se siente injusto, `wounded_friends` en 0 (`data/difficulty/extreme.tres`).
- [ ] **El modelo con sincronizaciones como tareas** (probado en S21k) decía que Difícil 4 y 5 no se ganan, y Benja las ganó: se reemplazó por la holgura. Si en las pruebas con personas Difícil 4 y 5 resultan imposibles, revisarlo con ese dato.
- [x] ~~**S21j: el tutorial**~~ (Plan 9.5, `docs/29`).
- [x] ~~Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León llegan después de las respuestas~~ (S21j: todo se habilita cuando León terminó).
- [x] ~~**Planificar el lore** (`docs/19_prompt_lore.md`, S21b)~~ (S21b: `docs/21`).
- [x] ~~**S21l: la historia, el sistema y la noche 1**~~ (Plan 9.7, `docs/31`). La final espera a la reunión a lo más 45 s (decisión de Benja), y los valores de la decisión de León siguen de partida (10 s, Trust −10 y −20).
- [x] ~~Lo que dijo Benja de la historia de la noche 1 en su primera prueba~~ (Plan 9.8, `docs/32`: vlog o emergencia).
- [ ] **Según lo que diga Benja de la segunda prueba de la noche 1** (`docs/04`, X): si ya se distingue el vlog de la emergencia; las alarmas (`ALARM_RMS` y las recetas en `make_sounds.py`, `ALARM_PERIOD` en `chat_entry.gd`); la velocidad del vlog (desde el Plan 9.9, `READING_WORDS_PER_SECOND` y `LINE_PAUSE` en `story_runner.gd`); los castigos de las decisiones (`data/story/night_1.tres`).
- [ ] **Cuando lleguen las pistas de Benja:** probar la música en el juego (`docs/04`, Y) y anotar sus créditos.
- [x] ~~**Cuando las noches 2 a 5 tengan historia:** ponerles `overtime_minutes` en 30~~ (Plan 9.9: ya no hace falta. Toda noche termina cuando se acaba, también la historia).
- [ ] **S21m: la noche 2 de la historia,** cuando Benja apruebe su guion (`docs/21` §5): un amigo inconsciente (sin consultas ni accidentes), una decisión que daña a otro amigo y cortar la señal a propósito. Si no alcanza antes del 20 de noviembre, la noche 2 queda con el mínimo (la intro y el cierre del vlog) y sigue S22. Va después de S21o.
- [ ] **Las noches 3 a 5 de la historia,** después de probar las noches 1 y 2 (`docs/21` §6), incluida la opción letal del Imbunche.
- [x] ~~Al implementar la llamada grupal: su ícono en pixel art va a `arte_pendiente.md`~~ (S21l: `art/ui/chat_call.png`).
- [ ] Si al probar se memoriza la decisión de León: barajar sus opciones (hoy van en el orden del guion, porque la historia se repite igual).
- [ ] Menor: una línea de la llamada que espera a que se vea (por un video por descargar) puede atrasar la ola siguiente hasta 45 s. Jugando bien no pasa (la prueba de humo del Plan 9.8 no vio ninguna espera); si se nota, que esas líneas no esperen.
- [ ] Menor: Departure Mono no tiene "⚠" ni "●": si se necesitan, hay que dibujarlos (o usar "▲" y "•", como en el Plan 9.8).
- [ ] **Según lo que diga Benja de la noche 0** (`docs/04`, V): los textos de León y Gonzalo, el tiempo de la demostración (`demo_seconds` en `data/nights/night_0.tres`) y si algo parpadea antes de tiempo.
- [x] ~~**Según lo que diga Benja de la alarma**~~ (Plan 9.8: una por amigo, con su ritmo y más fuerte).
- [ ] Si las tarjetas se sienten vacías a la derecha del texto: agrandar la letra a 22 y ensanchar la columna, revisando que quepa a 1080p.
- [ ] **Según lo que diga Benja de la noche 1 de Normal** (`docs/04`, U), en `data/nights/normal/night_1.tres`:
  - si sobra la calma antes de la ola final, adelantarla: hoy llega lo más tarde posible (03:04), y con respuestas rápidas la calma dura cerca de un minuto; → lo resuelve el Plan 9.9: la final llega tras su calma, en cadena.
  - si después de la última consulta sobra mucho tiempo hasta las 06:00, dejar la final con 2 consultas seguidas y el video al final (llegaría a las 03:55); → lo resuelve el Plan 9.9: la noche termina cuando se acaba.
  - dejar la ola 2 en 1 consulta, si se siente mucho.
- [ ] **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo (en vez de 14), deja de poder ganarse. Si en las pruebas con personas nadie la gana, darle más tiempo para responder o una ola final de 2 (`data/nights/hard/night_5.tres`). Desde el Plan 9.9 tiene 9 consultas (antes se saltaba una ola que no cabía), y la nota cuenta su propia holgura en `docs/33`.
- [ ] **S22:** los valores de Normal (`docs/02` §6) son de partida, como los de Difícil. `test_balance` revisa los 2 modos.
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular, el botón del flash o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q, R y V), también el crujido, el flash, las tripas y la alarma.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore: decidir si el canal de los amigos (Acá Penan) aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce. No se habló en S21b.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal, las hojas y el botón del flash.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida (`C:\dev\plan99`, el prototipo de S21n, ya se borró).

### Pendientes Externos

- [ ] **Abrir S21o** en Sonnet 5.5 · high, con el editor cerrado: `Lee CLAUDE.md y docs/00_log.md, y ejecuta el Plan 9.9 (docs/33_plan_tiempo_y_nota.md) con superpowers:executing-plans.` Antes, si puedes, commitea o deja a un lado tus cambios de la versión web (la sección Z de `docs/04`, `scripts/ui/main_menu.gd` y `export_presets.cfg`).
- [ ] **Después de S21o:** probar la noche que termina cuando se acaba y la nota (`docs/04`, AA, la escribe S21o) y corregir `END_GRADE`, `END_WAIT` y `END_LIVES` (`ui.csv`).
- [ ] **Probar Extremo** (`docs/04`, W, unos 30 minutos o más). Hay que desbloquearlo con `progress.cfg` (está explicado ahí). Dime hasta qué noche llegas, si la noche 1 se siente como el paso siguiente después de Difícil y si el amigo herido se siente justo.
- [ ] **Corregir los textos nuevos de Extremo** antes del 25 de noviembre, en `ui.csv`: `DIFFICULTY_EXTREME`, `DIFFICULTY_EXTREME_INFO` y `CHAT_WOUNDED_START`.
- [ ] **Probar la noche 0 nueva y los pedidos del 12 de noviembre** (`docs/04`, V, unos 20 minutos). Lo más importante: que en cada paso sepas qué apretar y que la demostración de Gonzalo se entienda sola. Dime si la alarma molesta y si con el feed más lento alcanzas a ver las fotos.
- [ ] **Corregir los textos nuevos del Plan 9.5** antes del 25 de noviembre:
  - León (`TUTORIAL_LEON_COST`, `_BLUE`, `_ASK_SOUND`, `_LISTEN`, `_HEARD`, `_GONZALO`, `_NO_ANSWER`, `_STATIC` y `_STATIC_EXPLAIN`) y Gonzalo (`TUTORIAL_GONZALO_HELP`, `_ALONE`, `_HURT` y `_WATCH`), en `ui.csv`;
  - las tarjetas (`TUTORIAL_CARD_*_TEXT`, en viñetas), en `ui.csv`;
  - `PHONE_FLASH_BUTTON`, en `phone.csv`.
- [ ] **Escuchar las tripas y la alarma** (`audio/clues/tutorial_stomach_yes.wav` y `audio/sfx/alarm_*.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** redibujar el botón del flash (`art/ui/phone_flash_button.png`, en `arte_pendiente.md`).
- [x] ~~**Abrir S21b**~~ (12-nov).
- [x] ~~**Abrir S21l**~~ (12-nov).
- [x] ~~**Probar la historia de la noche 1**~~ (12-nov: las 6 observaciones del Plan 9.8).
- [ ] **Volver a probar la noche 1** (`docs/04`, X, unos 25 minutos). Lo más importante: dime si ahora se distingue cuándo un amigo graba y cuándo pide ayuda, si las alarmas suenan a alarma sin cansar, y si alcanzas a leer el vlog. (14-nov: un tester la jugó; sobró 1:20 al final y el inicio se sentía rápido, lo que resuelve el Plan 9.9. Falta lo demás: si se distingue el vlog de la emergencia y las alarmas.)
- [ ] **Conseguir las 2 pistas de música** (`sonidos_pendiente.md`, "Faltan": una eerie para las calmas y una tensa para las olas) y dejarlas en `audio/music/` (`docs/04`, Y).
- [ ] **Escuchar los sonidos nuevos del Plan 9.8:** las 3 alarmas, el "pop" y el golpe de la ola (`audio/sfx/alarm_*.wav`, `chat_notify.wav` y `wave_stinger.wav`; `sonidos_pendiente.md`).
- [ ] **Corregir los textos nuevos de S21l** antes del 25 de noviembre:
  - los borradores de Claude en `messages.csv`: lo que contesta León a las opciones malas (`STORY_N1_LEON_STABLE_REPLY` y `STORY_N1_LEON_SHOUT_REPLY`) y lo que le responde Matías a Agustín (`STORY_N1_AGUSTIN_HIDE`, `_RUN`, `STORY_N1_DUO_HIDE` y `_RUN`);
  - en `ui.csv`: `CHAT_CALL_TITLE` y `CHAT_CALL_SYNC`; y los del Plan 9.8: `CHAT_VLOG_REC`, `CHAT_HELP_DIVIDER`, `CHAT_UNREAD_DIVIDER`, `END_WON_TITLE` y `END_QUOTA` (los 2 últimos ahora llevan `{time}`).
- [ ] **Si quieres:** redibujar el ícono de la llamada (`art/ui/chat_call.png`, 11×11 y en blanco; `arte_pendiente.md`).
- [ ] **Abrir S21m** (`Lee docs/21_lore_por_noche.md y escribe y ejecuta el plan de la noche 2 de la historia.`) cuando apruebes el guion de la noche 2, antes del 20 de noviembre.
- [ ] **Revisar el guion de la noche 2** en el documento compartido (https://claude.ai/artifact/6FbUx39GCLyCPsjrJA7Aqo) y confirmar lo que asusta a Agustín (algo en el agua en vez de la neblina helada). Después, escribir las noches 3 a 5.
- [ ] **Probar Normal y Difícil** (`docs/04`, U, unos 20 minutos). Lo más importante: la noche 1 de Normal. Dime si se siente tranquila para aprender, si la calma antes de la ola final se hace larga y si sobra tiempo al final.
- [ ] **Corregir los textos nuevos del Plan 9.4** antes del 25 de noviembre, en `ui.csv`:
  - los modos: `DIFFICULTY_NORMAL`, `DIFFICULTY_HARD`, `DIFFICULTY_NORMAL_INFO` y `DIFFICULTY_HARD_INFO`;
  - el menú: `MENU_DIFFICULTY_TITLE`, `MENU_LOCKED`, `MENU_START` y `MENU_BACK`;
  - el aviso al terminar Normal: `END_UNLOCKED`.
- [ ] **Si quieres:** redibujar el candado (`art/ui/menu_lock.png`, en `arte_pendiente.md`).
- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [x] ~~**Revisar `docs/26` §4**: el orden de la conversación de León~~ (S21j: aprobado con el diseño).
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande y el cuaderno. La noche 0 cambió: pruébala con la sección V.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`), **del Plan 9.3** (`docs/27`) y **del Plan 9.5** (`docs/29`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, si se entiende la demostración de Gonzalo, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería, los accidentes y la alarma.

---

## Sesión 21l (continuación) — 12 de noviembre de 2026 — Plan 9.8: vlog o emergencia

Benja probó la noche 1 con su historia y trajo 6 observaciones. La principal: **no se distinguía cuándo un amigo graba el vlog y cuándo pide ayuda.** Las otras: el aviso de un chat que no es de alarma, una alarma que no sonaba a alarma (y sonaba coordinada), un separador de no leídos, que la noche espere a que se abra la llamada, y que el vlog pasaba muy rápido. Con `superpowers:brainstorming`, Claude propuso opciones en 3 rondas de preguntas; Benja eligió y propuso que la noche con historia termine a las 06:30 para no regalar tiempo. El Plan 9.8 (`docs/32`) se escribió y se ejecutó en la misma sesión, en `main` y sin push.

### Realizado

- **Decisiones de Benja:**
  - **modo vlog con REC**: sin nada que jugar, el chat oculta las preguntas y las respuestas y dice "• REC · LEÓN ESTÁ GRABANDO"; **la emergencia marcada** en rojo, con una línea "▲ LEÓN PIDE AYUDA";
  - **la música la consigue Benja** (una pista de calma y una tensa para las olas); **un golpe de sonido** al empezar cada ola;
  - **una alarma distinta por amigo** (un doble bip, un zumbido y un trino), con la luz a 2 parpadeos por segundo y su propio ritmo;
  - **el aviso suave**: un "pop" y un "•" en la entrada;
  - **el vlog al doble de lento**, sin regalar tiempo: la noche con historia termina a las 06:30, la historia va en el horario y la final deja 5 s (solo en las noches con historia, decidido al ejecutar), equilibrada para quedar como antes.
- **Plan 9.8**, en 8 commits, **de 821 a 851 pruebas OK**:
  1. **El horario:** `NightData.overtime_minutes` y `length()`; la noche 1 de los 3 modos dura hasta las 06:30, y la pantalla final dice la hora.
  2. **La historia en el horario:** cada línea dura lo que se tarda en leerla (15 letras por segundo); el director recibe lo que dura cada momento (`story_needs`) y le deja su tiempo.
  3. **La noche espera la llamada:** congelada hasta abrirla, con las entradas que llaman.
  4. **El modo vlog y la emergencia marcada** en el chat.
  5. **Las alarmas, el "pop" y el golpe de la ola** (3 sonidos nuevos y 3 rehechos en `make_sounds.py`).
  6. **La línea "NUEVOS"** y **la música** (`MusicPlayer`, lista para las pistas de Benja).
  7. **El equilibrio:** la noche 1 de cada modo quedó con la holgura, la batería y Trust de antes (Normal 6,17 de 6,19; Difícil 4,97 de 4,90; Extremo 1,95 de 1,91), con Sanity igual en total y la señal un poco más rápida. Una prueba lo fija.
  8. **Revisión:** capturas a 1280×720 y 1080p (`C:\dev\capturas\plan98_*.png`) y una prueba de humo: las 6 noches se ganan a las 06:30, con la historia entera y sin que ninguna ola espere.
- **Documentos:** `docs/32` (nuevo, con su resultado), `CLAUDE.md`, el diseño v2 (encabezado, §6 y §15), `docs/02`, `docs/04` (la sección X y la Y, nueva), `docs/21`, `sonidos_pendiente.md` y `docs/00_log.md`.

### Errores encontrados

- **Departure Mono no tiene "⚠" ni "●":** se usan "▲" y "•".
- **La sonoridad en LUFS no sirve para sonidos de menos de 0,4 s:** las 3 alarmas quedaban muy distintas. Se nivelan por RMS (`short_master`).
- **La final con 5 s en todas las noches** ponía Difícil 5 un pelo más difícil (una ola que antes se saltaba cabía). Benja eligió dejar los 5 s solo en las noches con historia.
- **El punto de la llamada sin leer quedaba para siempre** en las 3 entradas después de separarse. Ahora cuenta solo mientras la llamada se puede ver.
- La medición de la espera de las olas en la primera prueba de humo contaba también el cierre del vlog (después de la final); medida bien, ninguna ola esperó.

### Pendientes Código

- [ ] **Según lo que diga Benja de Extremo** (`docs/04`, W): si la noche 5 se siente imposible, aflojarla primero (más tiempo o 13 consultas, en `data/nights/extreme/night_5.tres`), y después la calma (25 a 35 s). Si el amigo herido se siente injusto, `wounded_friends` en 0 (`data/difficulty/extreme.tres`).
- [ ] **El modelo con sincronizaciones como tareas** (probado en S21k) decía que Difícil 4 y 5 no se ganan, y Benja las ganó: se reemplazó por la holgura. Si en las pruebas con personas Difícil 4 y 5 resultan imposibles, revisarlo con ese dato.
- [x] ~~**S21j: el tutorial**~~ (Plan 9.5, `docs/29`).
- [x] ~~Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León llegan después de las respuestas~~ (S21j: todo se habilita cuando León terminó).
- [x] ~~**Planificar el lore** (`docs/19_prompt_lore.md`, S21b)~~ (S21b: `docs/21`).
- [x] ~~**S21l: la historia, el sistema y la noche 1**~~ (Plan 9.7, `docs/31`). La final espera a la reunión a lo más 45 s (decisión de Benja), y los valores de la decisión de León siguen de partida (10 s, Trust −10 y −20).
- [x] ~~Lo que dijo Benja de la historia de la noche 1 en su primera prueba~~ (Plan 9.8, `docs/32`: vlog o emergencia).
- [ ] **Según lo que diga Benja de la segunda prueba de la noche 1** (`docs/04`, X): si ya se distingue el vlog de la emergencia; las alarmas (`ALARM_RMS` y las recetas en `make_sounds.py`, `ALARM_PERIOD` en `chat_entry.gd`); la velocidad del vlog (`READING_CHARS_PER_SECOND` en `story_runner.gd`); los castigos de las decisiones (`data/story/night_1.tres`).
- [ ] **Cuando lleguen las pistas de Benja:** probar la música en el juego (`docs/04`, Y) y anotar sus créditos.
- [ ] **Cuando las noches 2 a 5 tengan historia:** ponerles `overtime_minutes` en 30 (termina a las 06:30; lo revisa `test_catalog.gd`) y equilibrarlas como la noche 1 (Sanity igual en total y la señal un poco más rápida), comparando con su holgura de antes (`test_la_historia_no_regala_tiempo`).
- [ ] **S21m: la noche 2 de la historia,** cuando Benja apruebe su guion (`docs/21` §5): un amigo inconsciente (sin consultas ni accidentes), una decisión que daña a otro amigo y cortar la señal a propósito. Si no alcanza antes del 20 de noviembre, la noche 2 queda con el mínimo (la intro y el cierre del vlog) y sigue S22.
- [ ] **Las noches 3 a 5 de la historia,** después de probar las noches 1 y 2 (`docs/21` §6), incluida la opción letal del Imbunche.
- [x] ~~Al implementar la llamada grupal: su ícono en pixel art va a `arte_pendiente.md`~~ (S21l: `art/ui/chat_call.png`).
- [ ] Si al probar se memoriza la decisión de León: barajar sus opciones (hoy van en el orden del guion, porque la historia se repite igual).
- [ ] Menor: una línea de la llamada que espera a que se vea (por un video por descargar) puede atrasar la ola siguiente hasta 45 s. Jugando bien no pasa (la prueba de humo del Plan 9.8 no vio ninguna espera); si se nota, que esas líneas no esperen.
- [ ] Menor: Departure Mono no tiene "⚠" ni "●": si se necesitan, hay que dibujarlos (o usar "▲" y "•", como en el Plan 9.8).
- [ ] **Según lo que diga Benja de la noche 0** (`docs/04`, V): los textos de León y Gonzalo, el tiempo de la demostración (`demo_seconds` en `data/nights/night_0.tres`) y si algo parpadea antes de tiempo.
- [x] ~~**Según lo que diga Benja de la alarma**~~ (Plan 9.8: una por amigo, con su ritmo y más fuerte).
- [ ] Si las tarjetas se sienten vacías a la derecha del texto: agrandar la letra a 22 y ensanchar la columna, revisando que quepa a 1080p.
- [ ] **Según lo que diga Benja de la noche 1 de Normal** (`docs/04`, U), en `data/nights/normal/night_1.tres`:
  - si sobra la calma antes de la ola final, adelantarla: hoy llega lo más tarde posible (03:04), y con respuestas rápidas la calma dura cerca de un minuto;
  - si después de la última consulta sobra mucho tiempo hasta las 06:00, dejar la final con 2 consultas seguidas y el video al final (llegaría a las 03:55);
  - dejar la ola 2 en 1 consulta, si se siente mucho.
- [ ] **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo (en vez de 14), deja de poder ganarse. Si en las pruebas con personas nadie la gana, darle más tiempo para responder o una ola final de 2 (`data/nights/hard/night_5.tres`).
- [ ] **S22:** los valores de Normal (`docs/02` §6) son de partida, como los de Difícil. `test_balance` revisa los 2 modos.
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular, el botón del flash o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q, R y V), también el crujido, el flash, las tripas y la alarma.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore: decidir si el canal de los amigos (Acá Penan) aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce. No se habló en S21b.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal, las hojas y el botón del flash.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar Extremo** (`docs/04`, W, unos 30 minutos o más). Hay que desbloquearlo con `progress.cfg` (está explicado ahí). Dime hasta qué noche llegas, si la noche 1 se siente como el paso siguiente después de Difícil y si el amigo herido se siente justo.
- [ ] **Corregir los textos nuevos de Extremo** antes del 25 de noviembre, en `ui.csv`: `DIFFICULTY_EXTREME`, `DIFFICULTY_EXTREME_INFO` y `CHAT_WOUNDED_START`.
- [ ] **Probar la noche 0 nueva y los pedidos del 12 de noviembre** (`docs/04`, V, unos 20 minutos). Lo más importante: que en cada paso sepas qué apretar y que la demostración de Gonzalo se entienda sola. Dime si la alarma molesta y si con el feed más lento alcanzas a ver las fotos.
- [ ] **Corregir los textos nuevos del Plan 9.5** antes del 25 de noviembre:
  - León (`TUTORIAL_LEON_COST`, `_BLUE`, `_ASK_SOUND`, `_LISTEN`, `_HEARD`, `_GONZALO`, `_NO_ANSWER`, `_STATIC` y `_STATIC_EXPLAIN`) y Gonzalo (`TUTORIAL_GONZALO_HELP`, `_ALONE`, `_HURT` y `_WATCH`), en `ui.csv`;
  - las tarjetas (`TUTORIAL_CARD_*_TEXT`, en viñetas), en `ui.csv`;
  - `PHONE_FLASH_BUTTON`, en `phone.csv`.
- [ ] **Escuchar las tripas y la alarma** (`audio/clues/tutorial_stomach_yes.wav` y `audio/sfx/alarm_*.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** redibujar el botón del flash (`art/ui/phone_flash_button.png`, en `arte_pendiente.md`).
- [x] ~~**Abrir S21b**~~ (12-nov).
- [x] ~~**Abrir S21l**~~ (12-nov).
- [x] ~~**Probar la historia de la noche 1**~~ (12-nov: las 6 observaciones del Plan 9.8).
- [ ] **Volver a probar la noche 1** (`docs/04`, X, unos 25 minutos). Lo más importante: dime si ahora se distingue cuándo un amigo graba y cuándo pide ayuda, si las alarmas suenan a alarma sin cansar, y si alcanzas a leer el vlog.
- [ ] **Conseguir las 2 pistas de música** (`sonidos_pendiente.md`, "Faltan": una eerie para las calmas y una tensa para las olas) y dejarlas en `audio/music/` (`docs/04`, Y).
- [ ] **Escuchar los sonidos nuevos del Plan 9.8:** las 3 alarmas, el "pop" y el golpe de la ola (`audio/sfx/alarm_*.wav`, `chat_notify.wav` y `wave_stinger.wav`; `sonidos_pendiente.md`).
- [ ] **Corregir los textos nuevos de S21l** antes del 25 de noviembre:
  - los borradores de Claude en `messages.csv`: lo que contesta León a las opciones malas (`STORY_N1_LEON_STABLE_REPLY` y `STORY_N1_LEON_SHOUT_REPLY`) y lo que le responde Matías a Agustín (`STORY_N1_AGUSTIN_HIDE`, `_RUN`, `STORY_N1_DUO_HIDE` y `_RUN`);
  - en `ui.csv`: `CHAT_CALL_TITLE` y `CHAT_CALL_SYNC`; y los del Plan 9.8: `CHAT_VLOG_REC`, `CHAT_HELP_DIVIDER`, `CHAT_UNREAD_DIVIDER`, `END_WON_TITLE` y `END_QUOTA` (los 2 últimos ahora llevan `{time}`).
- [ ] **Si quieres:** redibujar el ícono de la llamada (`art/ui/chat_call.png`, 11×11 y en blanco; `arte_pendiente.md`).
- [ ] **Abrir S21m** (`Lee docs/21_lore_por_noche.md y escribe y ejecuta el plan de la noche 2 de la historia.`) cuando apruebes el guion de la noche 2, antes del 20 de noviembre.
- [ ] **Revisar el guion de la noche 2** en el documento compartido (https://claude.ai/artifact/6FbUx39GCLyCPsjrJA7Aqo) y confirmar lo que asusta a Agustín (algo en el agua en vez de la neblina helada). Después, escribir las noches 3 a 5.
- [ ] **Probar Normal y Difícil** (`docs/04`, U, unos 20 minutos). Lo más importante: la noche 1 de Normal. Dime si se siente tranquila para aprender, si la calma antes de la ola final se hace larga y si sobra tiempo al final.
- [ ] **Corregir los textos nuevos del Plan 9.4** antes del 25 de noviembre, en `ui.csv`:
  - los modos: `DIFFICULTY_NORMAL`, `DIFFICULTY_HARD`, `DIFFICULTY_NORMAL_INFO` y `DIFFICULTY_HARD_INFO`;
  - el menú: `MENU_DIFFICULTY_TITLE`, `MENU_LOCKED`, `MENU_START` y `MENU_BACK`;
  - el aviso al terminar Normal: `END_UNLOCKED`.
- [ ] **Si quieres:** redibujar el candado (`art/ui/menu_lock.png`, en `arte_pendiente.md`).
- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [x] ~~**Revisar `docs/26` §4**: el orden de la conversación de León~~ (S21j: aprobado con el diseño).
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande y el cuaderno. La noche 0 cambió: pruébala con la sección V.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`), **del Plan 9.3** (`docs/27`) y **del Plan 9.5** (`docs/29`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, si se entiende la demostración de Gonzalo, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería, los accidentes y la alarma.

---

## Sesión 21l — 12 de noviembre de 2026 — Plan 9.7: la historia en el chat y la noche 1

La sesión que implementa la historia (`docs/21`), en Opus 5.5 · xhigh, con `superpowers:writing-plans` y `superpowers:executing-plans`. Claude revisó que el guion compartido coincidiera con `docs/21` (coincide), midió las calmas de la noche 1 en los 3 modos y le hizo 4 preguntas a Benja, que eligió las recomendadas. El Plan 9.7 (`docs/31`) se escribió y se ejecutó en la misma sesión, en `main` y sin push.

### Realizado

- **Decisiones de Benja:**
  - si la reunión de la noche 1 no termina a tiempo, **la ola final la espera, a lo más 45 s**; si la final llega encima de la ola 2, las decisiones se saltan y se reúnen solos;
  - **la historia no baja Trust de 1:** nunca hace perder, como nunca mata;
  - autorizó todos los commits de la sesión, y el editor quedó cerrado.
- **Plan 9.7**, en 8 commits (más uno con los documentos de S21b), **de 763 a 821 pruebas OK**:
  1. **La historia como datos:** `StoryData` y sus momentos, pasos, decisiones y opciones, en `NightData.story`, con su validación y sus claves de texto.
  2. **El director** cuenta sus olas y sus calmas, sabe cuál es la última ola común y **espera a la historia** (`story_hold_limit`, 45 s).
  3. **`StoryRunner`:** los 7 momentos de una noche (al empezar, antes y después de la primera y la última ola común, antes de la final y al cerrar); un momento cuya ola ya empezó se salta o se corta, pero los amigos se separan o se reúnen igual; las líneas de la llamada esperan a que se vea, y una decisión espera a que su amigo esté libre.
  4. **El manager:** las líneas van a cada chat o a la llamada, con la estática de quien habla; una decisión llega como un accidente; sus opciones bajan Trust (nunca bajo 1), quitan segundos a la próxima consulta de un amigo (nunca bajo 10 s) y hieren al que tenga más vida, sin matar. Además, **cada criatura nueva sale al menos una vez** (en todas las noches) y, con los 3 juntos, nadie dice "Me perdí" ni "Me separé de los demás".
  5. **La llamada grupal:** el chat sin pestañas, con su encabezado, las barritas de los 3 y la conversación de la llamada; las entradas del PC muestran un auricular (pixel art de Claude, `art/ui/chat_call.png`).
  6. **El guion de la noche 1** (`data/story/night_1.tres` y 59 textos `STORY_N1_*`), el mismo en Normal, Difícil y Extremo.
  7. **La prueba de equilibrio juega la historia** con el `StoryRunner` real: jugando bien, la historia llega entera en los 3 modos y ninguna ola la espera.
  8. **Revisión:** capturas a 1280×720 y 1080p (`C:\dev\capturas\plan97_*.png`) y una prueba de humo con la noche 1 entera en los 3 modos: se ganan las 6, con los 7 momentos, 22 líneas en la llamada y las 2 decisiones.
- **Lo que mide el modelo** (la noche 1, 20 semillas): jugando bien, Trust termina sobre 83 (la buena opción más cara de León cuesta 10). Con 30 s más por consulta en Normal, la final espera a lo más 28 s y la reunión se salta en unas 13 de 20 noches, sin perder consultas.
- **Documentos:** `docs/31` (nuevo, con su resultado), `CLAUDE.md` (la decisión, el documento y notas técnicas), el diseño v2 (encabezado y §15), `docs/02` (los valores de la historia y el modelo de datos), `docs/04` (la sección X, nueva), `docs/05` (el 10ter), `docs/21` (lo implementado), `arte_pendiente.md` (el ícono) y `docs/00_log.md` (S21l cerrada y **S21m, nueva y siguiente**).
- Sin sonidos nuevos: `sonidos_pendiente.md` no cambia.

### Errores encontrados

- **Un chat guionado que espera la respuesta de Matías no cortaba la llamada:** su botón quedaba oculto. Lo encontró la prueba del susto guionado, que usa la noche 1; ahora la corta.
- **Las barritas de la llamada quedaron abajo** (en la barra de identificación); `docs/21` dice "arriba". Se subieron en la revisión.
- **Un mensaje que llegaba a un chat con la llamada a la vista no quedaba sin leer,** si era del amigo elegido. Corregido.
- Las clases nuevas (`class_name`) necesitan `--import` antes de correr las pruebas: sin eso, todas las suites que usan los fixtures fallan al cargar.
- El escritorio suelto sigue avisando al cerrar que quedan objetos sin liberar (el sonido ambiente; el pendiente menor de siempre).

### Pendientes Código

- [ ] **Según lo que diga Benja de Extremo** (`docs/04`, W): si la noche 5 se siente imposible, aflojarla primero (más tiempo o 13 consultas, en `data/nights/extreme/night_5.tres`), y después la calma (25 a 35 s). Si el amigo herido se siente injusto, `wounded_friends` en 0 (`data/difficulty/extreme.tres`).
- [ ] **El modelo con sincronizaciones como tareas** (probado en S21k) decía que Difícil 4 y 5 no se ganan, y Benja las ganó: se reemplazó por la holgura. Si en las pruebas con personas Difícil 4 y 5 resultan imposibles, revisarlo con ese dato.
- [x] ~~**S21j: el tutorial**~~ (Plan 9.5, `docs/29`).
- [x] ~~Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León llegan después de las respuestas~~ (S21j: todo se habilita cuando León terminó).
- [x] ~~**Planificar el lore** (`docs/19_prompt_lore.md`, S21b)~~ (S21b: `docs/21`).
- [x] ~~**S21l: la historia, el sistema y la noche 1**~~ (Plan 9.7, `docs/31`). La final espera a la reunión a lo más 45 s (decisión de Benja), y los valores de la decisión de León siguen de partida (10 s, Trust −10 y −20).
- [ ] **Según lo que diga Benja de la historia de la noche 1** (`docs/04`, X): dejarla, cambiarla o quitarla; los castigos de las decisiones (en `data/story/night_1.tres`) y la espera de la final (`story_hold_limit`, en `data/balance.tres`).
- [ ] **S21m: la noche 2 de la historia,** cuando Benja apruebe su guion (`docs/21` §5): un amigo inconsciente (sin consultas ni accidentes), una decisión que daña a otro amigo y cortar la señal a propósito. Si no alcanza antes del 20 de noviembre, la noche 2 queda con el mínimo (la intro y el cierre del vlog) y sigue S22.
- [ ] **Las noches 3 a 5 de la historia,** después de probar las noches 1 y 2 (`docs/21` §6), incluida la opción letal del Imbunche.
- [x] ~~Al implementar la llamada grupal: su ícono en pixel art va a `arte_pendiente.md`~~ (S21l: `art/ui/chat_call.png`).
- [ ] Si al probar se memoriza la decisión de León: barajar sus opciones (hoy van en el orden del guion, porque la historia se repite igual).
- [ ] Menor: una línea de la llamada que espera a que se vea (por un video por descargar) puede atrasar la ola siguiente hasta 45 s. Jugando bien no pasa; si se nota, que esas líneas no esperen.
- [ ] **Según lo que diga Benja de la noche 0** (`docs/04`, V): los textos de León y Gonzalo, el tiempo de la demostración (`demo_seconds` en `data/nights/night_0.tres`) y si algo parpadea antes de tiempo.
- [ ] **Según lo que diga Benja de la alarma:** bajarla (`alarm()` en `make_sounds.py`), espaciarla (`ChatEntry.ALARM_SECONDS`) o que suene solo con el chat cerrado y la noche en una ola.
- [ ] Si las tarjetas se sienten vacías a la derecha del texto: agrandar la letra a 22 y ensanchar la columna, revisando que quepa a 1080p.
- [ ] **Según lo que diga Benja de la noche 1 de Normal** (`docs/04`, U), en `data/nights/normal/night_1.tres`:
  - si sobra la calma antes de la ola final, adelantarla: hoy llega lo más tarde posible (03:04), y con respuestas rápidas la calma dura cerca de un minuto;
  - si después de la última consulta sobra mucho tiempo hasta las 06:00, dejar la final con 2 consultas seguidas y el video al final (llegaría a las 03:55);
  - dejar la ola 2 en 1 consulta, si se siente mucho.
- [ ] **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo (en vez de 14), deja de poder ganarse. Si en las pruebas con personas nadie la gana, darle más tiempo para responder o una ola final de 2 (`data/nights/hard/night_5.tres`).
- [ ] **S22:** los valores de Normal (`docs/02` §6) son de partida, como los de Difícil. `test_balance` revisa los 2 modos.
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular, el botón del flash o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q, R y V), también el crujido, el flash, las tripas y la alarma.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore: decidir si el canal de los amigos (Acá Penan) aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce. No se habló en S21b.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal, las hojas y el botón del flash.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar Extremo** (`docs/04`, W, unos 30 minutos o más). Hay que desbloquearlo con `progress.cfg` (está explicado ahí). Dime hasta qué noche llegas, si la noche 1 se siente como el paso siguiente después de Difícil y si el amigo herido se siente justo.
- [ ] **Corregir los textos nuevos de Extremo** antes del 25 de noviembre, en `ui.csv`: `DIFFICULTY_EXTREME`, `DIFFICULTY_EXTREME_INFO` y `CHAT_WOUNDED_START`.
- [ ] **Probar la noche 0 nueva y los pedidos del 12 de noviembre** (`docs/04`, V, unos 20 minutos). Lo más importante: que en cada paso sepas qué apretar y que la demostración de Gonzalo se entienda sola. Dime si la alarma molesta y si con el feed más lento alcanzas a ver las fotos.
- [ ] **Corregir los textos nuevos del Plan 9.5** antes del 25 de noviembre:
  - León (`TUTORIAL_LEON_COST`, `_BLUE`, `_ASK_SOUND`, `_LISTEN`, `_HEARD`, `_GONZALO`, `_NO_ANSWER`, `_STATIC` y `_STATIC_EXPLAIN`) y Gonzalo (`TUTORIAL_GONZALO_HELP`, `_ALONE`, `_HURT` y `_WATCH`), en `ui.csv`;
  - las tarjetas (`TUTORIAL_CARD_*_TEXT`, en viñetas), en `ui.csv`;
  - `PHONE_FLASH_BUTTON`, en `phone.csv`.
- [ ] **Escuchar las tripas y la alarma** (`audio/clues/tutorial_stomach_yes.wav` y `audio/sfx/alarm_*.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** redibujar el botón del flash (`art/ui/phone_flash_button.png`, en `arte_pendiente.md`).
- [x] ~~**Abrir S21b**~~ (12-nov).
- [x] ~~**Abrir S21l**~~ (12-nov).
- [ ] **Probar la historia de la noche 1** (`docs/04`, X, unos 25 minutos). Lo más importante: dime si la historia se deja, se modifica o se quita, si se entiende la llamada grupal y si las decisiones se sienten justas.
- [ ] **Corregir los textos nuevos de S21l** antes del 25 de noviembre:
  - los borradores de Claude en `messages.csv`: lo que contesta León a las opciones malas (`STORY_N1_LEON_STABLE_REPLY` y `STORY_N1_LEON_SHOUT_REPLY`) y lo que le responde Matías a Agustín (`STORY_N1_AGUSTIN_HIDE`, `_RUN`, `STORY_N1_DUO_HIDE` y `_RUN`);
  - en `ui.csv`: `CHAT_CALL_TITLE` y `CHAT_CALL_SYNC`.
- [ ] **Si quieres:** redibujar el ícono de la llamada (`art/ui/chat_call.png`, 11×11 y en blanco; `arte_pendiente.md`).
- [ ] **Abrir S21m** (`Lee docs/21_lore_por_noche.md y escribe y ejecuta el plan de la noche 2 de la historia.`) cuando apruebes el guion de la noche 2, antes del 20 de noviembre.
- [ ] **Revisar el guion de la noche 2** en el documento compartido (https://claude.ai/artifact/6FbUx39GCLyCPsjrJA7Aqo) y confirmar lo que asusta a Agustín (algo en el agua en vez de la neblina helada). Después, escribir las noches 3 a 5.
- [ ] **Probar Normal y Difícil** (`docs/04`, U, unos 20 minutos). Lo más importante: la noche 1 de Normal. Dime si se siente tranquila para aprender, si la calma antes de la ola final se hace larga y si sobra tiempo al final.
- [ ] **Corregir los textos nuevos del Plan 9.4** antes del 25 de noviembre, en `ui.csv`:
  - los modos: `DIFFICULTY_NORMAL`, `DIFFICULTY_HARD`, `DIFFICULTY_NORMAL_INFO` y `DIFFICULTY_HARD_INFO`;
  - el menú: `MENU_DIFFICULTY_TITLE`, `MENU_LOCKED`, `MENU_START` y `MENU_BACK`;
  - el aviso al terminar Normal: `END_UNLOCKED`.
- [ ] **Si quieres:** redibujar el candado (`art/ui/menu_lock.png`, en `arte_pendiente.md`).
- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [x] ~~**Revisar `docs/26` §4**: el orden de la conversación de León~~ (S21j: aprobado con el diseño).
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande y el cuaderno. La noche 0 cambió: pruébala con la sección V.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`), **del Plan 9.3** (`docs/27`) y **del Plan 9.5** (`docs/29`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, si se entiende la demostración de Gonzalo, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería, los accidentes y la alarma.

---

## Sesión 21b — 12 de noviembre de 2026 — La historia por noche

La sesión de planificación del lore (`docs/19`), sin código, en Opus 5.5 con `superpowers:brainstorming`. Benja trajo sus ideas para las noches 1 y 2, respondió 6 preguntas y trabajó los guiones en un documento compartido de Claude Docs ("Spook Dial — Guiones de las 5 noches"). Aprobó la noche 1 y pospuso la 2 porque tiene que terminar un informe.

### Realizado

- **Decisiones de Benja** (`docs/21` §1):
  - la historia habla de las criaturas de la noche, pero **las consultas no cambian**; solo se asegura que **cada criatura nueva salga al menos una vez** (se fuerza solo cuando falta, para que sigan casi igual de probables);
  - **la llamada grupal** (idea de Benja): con los 3 juntos y sin nada que jugar, el chat es una llamada con un ícono y no se cambia de chat; si llega algo que jugar, se separa en los 3 chats;
  - al perder, la historia se repite igual; va igual en los 3 modos;
  - el canal se llama **Acá Penan**;
  - las cinemáticas quedan solo para la intro y el final;
  - **la regla 9 se enmendó:** la historia va en el chat, usa mecánicas que ya existen y nunca mata ni cambia la criatura o la acción correcta.
- **Feedback de Claude a las ideas de Benja:** la historia se puede contar con mecánicas que ya existen (separarse, sin consultas, un accidente, sin señal); no puede llegar en medio de una ola; "neblina helada" y "pájaro con cara de persona" son características y no pueden ir en la historia; la llamada grupal no puede durar en la ola final.
- **El guion de la noche 1, aprobado** (`docs/21` §4). Benja rediseñó la decisión para reunirse: León elige entre la cabaña y rescatar a Agustín (2 aciertos con distinto costo), y la decisión de Agustín depende de esa (en plural si León fue con él; los plurales los completó Claude).
- **Borrador de la noche 2** (pospuesto) y **esquema de las noches 3 a 5** con las ideas de Benja, incluida su frase del Imbunche tal cual.
- **Documentos:** `docs/21` (nuevo), `CLAUDE.md` (la regla 9, la decisión y el documento), el diseño v2 (encabezado, §3, §4 y §15), `docs/05` (el lore pasa a la v1 en el 10ter, con un mínimo si falta tiempo; los puntos 20 y 22 se absorben; las cinemáticas, solo intro y final) y `docs/00_log.md` (S21b cerrada y **S21l, nueva y siguiente**).
- Sin código, arte ni sonidos: `arte_pendiente.md` y `sonidos_pendiente.md` no cambian.

### Errores encontrados

- Ninguno de código. En el diseño: la idea de la neblina helada coincidía palabra por palabra con `TRAIT_ICY_MIST`, y la llamada grupal no podía cubrir la ola final (cada consulta depende del chat de su amigo). Las dos quedaron resueltas en `docs/21`.

### Pendientes Código

- [ ] **Según lo que diga Benja de Extremo** (`docs/04`, W): si la noche 5 se siente imposible, aflojarla primero (más tiempo o 13 consultas, en `data/nights/extreme/night_5.tres`), y después la calma (25 a 35 s). Si el amigo herido se siente injusto, `wounded_friends` en 0 (`data/difficulty/extreme.tres`).
- [ ] **El modelo con sincronizaciones como tareas** (probado en S21k) decía que Difícil 4 y 5 no se ganan, y Benja las ganó: se reemplazó por la holgura. Si en las pruebas con personas Difícil 4 y 5 resultan imposibles, revisarlo con ese dato.
- [x] ~~**S21j: el tutorial**~~ (Plan 9.5, `docs/29`).
- [x] ~~Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León llegan después de las respuestas~~ (S21j: todo se habilita cuando León terminó).
- [x] ~~**Planificar el lore** (`docs/19_prompt_lore.md`, S21b)~~ (S21b: `docs/21`).
- [ ] **S21l: la historia, el sistema y la noche 1** (Plan 9.7, `docs/31`, `docs/21` §7). **Es la siguiente**, antes del 25 de noviembre. Resolver ahí: si la ola final espera a las 2 decisiones de la noche 1 (unos 40 s; en Extremo la calma es de 20 a 30 s), y los valores de la decisión de León (10 s, Trust −10 y −20, de partida).
- [ ] **La noche 2 de la historia,** cuando Benja apruebe su guion (`docs/21` §5): un amigo inconsciente, una decisión que daña a otro amigo y cortar la señal a propósito.
- [ ] **Las noches 3 a 5 de la historia,** después de probar las noches 1 y 2 (`docs/21` §6), incluida la opción letal del Imbunche.
- [ ] Al implementar la llamada grupal: su ícono en pixel art (`art/ui/`) va a `arte_pendiente.md` para que Benja lo pueda redibujar.
- [ ] **Según lo que diga Benja de la noche 0** (`docs/04`, V): los textos de León y Gonzalo, el tiempo de la demostración (`demo_seconds` en `data/nights/night_0.tres`) y si algo parpadea antes de tiempo.
- [ ] **Según lo que diga Benja de la alarma:** bajarla (`alarm()` en `make_sounds.py`), espaciarla (`ChatEntry.ALARM_SECONDS`) o que suene solo con el chat cerrado y la noche en una ola.
- [ ] Si las tarjetas se sienten vacías a la derecha del texto: agrandar la letra a 22 y ensanchar la columna, revisando que quepa a 1080p.
- [ ] **Según lo que diga Benja de la noche 1 de Normal** (`docs/04`, U), en `data/nights/normal/night_1.tres`:
  - si sobra la calma antes de la ola final, adelantarla: hoy llega lo más tarde posible (03:04), y con respuestas rápidas la calma dura cerca de un minuto;
  - si después de la última consulta sobra mucho tiempo hasta las 06:00, dejar la final con 2 consultas seguidas y el video al final (llegaría a las 03:55);
  - dejar la ola 2 en 1 consulta, si se siente mucho.
- [ ] **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo (en vez de 14), deja de poder ganarse. Si en las pruebas con personas nadie la gana, darle más tiempo para responder o una ola final de 2 (`data/nights/hard/night_5.tres`).
- [ ] **S22:** los valores de Normal (`docs/02` §6) son de partida, como los de Difícil. `test_balance` revisa los 2 modos.
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular, el botón del flash o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q, R y V), también el crujido, el flash, las tripas y la alarma.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore: decidir si el canal de los amigos (Acá Penan) aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce. No se habló en S21b.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal, las hojas y el botón del flash.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar Extremo** (`docs/04`, W, unos 30 minutos o más). Hay que desbloquearlo con `progress.cfg` (está explicado ahí). Dime hasta qué noche llegas, si la noche 1 se siente como el paso siguiente después de Difícil y si el amigo herido se siente justo.
- [ ] **Corregir los textos nuevos de Extremo** antes del 25 de noviembre, en `ui.csv`: `DIFFICULTY_EXTREME`, `DIFFICULTY_EXTREME_INFO` y `CHAT_WOUNDED_START`.
- [ ] **Probar la noche 0 nueva y los pedidos del 12 de noviembre** (`docs/04`, V, unos 20 minutos). Lo más importante: que en cada paso sepas qué apretar y que la demostración de Gonzalo se entienda sola. Dime si la alarma molesta y si con el feed más lento alcanzas a ver las fotos.
- [ ] **Corregir los textos nuevos del Plan 9.5** antes del 25 de noviembre:
  - León (`TUTORIAL_LEON_COST`, `_BLUE`, `_ASK_SOUND`, `_LISTEN`, `_HEARD`, `_GONZALO`, `_NO_ANSWER`, `_STATIC` y `_STATIC_EXPLAIN`) y Gonzalo (`TUTORIAL_GONZALO_HELP`, `_ALONE`, `_HURT` y `_WATCH`), en `ui.csv`;
  - las tarjetas (`TUTORIAL_CARD_*_TEXT`, en viñetas), en `ui.csv`;
  - `PHONE_FLASH_BUTTON`, en `phone.csv`.
- [ ] **Escuchar las tripas y la alarma** (`audio/clues/tutorial_stomach_yes.wav` y `audio/sfx/alarm_*.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** redibujar el botón del flash (`art/ui/phone_flash_button.png`, en `arte_pendiente.md`).
- [x] ~~**Abrir S21b**~~ (12-nov).
- [ ] **Abrir S21l** (`Lee docs/21_lore_por_noche.md y escribe y ejecuta el plan de la historia (sistema y noche 1).`), antes del 25 de noviembre.
- [ ] **Revisar el guion de la noche 2** en el documento compartido (https://claude.ai/artifact/6FbUx39GCLyCPsjrJA7Aqo) y confirmar lo que asusta a Agustín (algo en el agua en vez de la neblina helada). Después, escribir las noches 3 a 5.
- [ ] **Probar Normal y Difícil** (`docs/04`, U, unos 20 minutos). Lo más importante: la noche 1 de Normal. Dime si se siente tranquila para aprender, si la calma antes de la ola final se hace larga y si sobra tiempo al final.
- [ ] **Corregir los textos nuevos del Plan 9.4** antes del 25 de noviembre, en `ui.csv`:
  - los modos: `DIFFICULTY_NORMAL`, `DIFFICULTY_HARD`, `DIFFICULTY_NORMAL_INFO` y `DIFFICULTY_HARD_INFO`;
  - el menú: `MENU_DIFFICULTY_TITLE`, `MENU_LOCKED`, `MENU_START` y `MENU_BACK`;
  - el aviso al terminar Normal: `END_UNLOCKED`.
- [ ] **Si quieres:** redibujar el candado (`art/ui/menu_lock.png`, en `arte_pendiente.md`).
- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [x] ~~**Revisar `docs/26` §4**: el orden de la conversación de León~~ (S21j: aprobado con el diseño).
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande y el cuaderno. La noche 0 cambió: pruébala con la sección V.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`), **del Plan 9.3** (`docs/27`) y **del Plan 9.5** (`docs/29`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, si se entiende la demostración de Gonzalo, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería, los accidentes y la alarma.

---

## Sesión 21k — 12 de noviembre de 2026 — Plan 9.6: Extremo

Una sesión nueva, fuera de la secuencia, pedida por Benja: una tercera dificultad, **Extremo**, "realísticamente lograble pero difícil", con sus ideas (más obstrucciones, olas más intensas, más Trust perdido por error y, quizás, un amigo al azar con 1 de vida). En Opus 5.5. Benja contestó 4 preguntas al empezar (autorizó todos los commits, Extremo se desbloquea al terminar Difícil, Trust ×1,5 y Difícil no cambia) y pidió cambios al primer diseño (menos tiempo, menos tiempo libre que Difícil y olas de 2). El Plan 9.6 (`docs/30`) se escribió y se ejecutó en la misma sesión, en `main` y sin push.

### Realizado

- **Decisiones de Benja:**
  - Extremo se desbloquea al terminar Difícil;
  - Trust por error ×1,5;
  - **Difícil no cambia:** lo probó y sus noches finales son difíciles pero no imposibles. Es la referencia para calibrar Extremo;
  - Extremo es **más exigente que Difícil** (menos tiempo libre y menos tiempo para responder en cada noche), con **olas de 2**.
- **Plan 9.6**, ejecutado en 5 commits, **de 748 a 763 pruebas OK**:
  1. **La holgura en la prueba de equilibrio:**
     - el modelo de "jugar bien" recibe los segundos por consulta de cada modo: 12 en Normal, 14 en Difícil y **11 en Extremo** (a Extremo solo llega un experto);
     - la holgura (`free_time_ratio`) revisa que el tiempo libre de la noche alcance para sincronizar a los amigos y reponer Sanity, cosas que el modelo no cuenta como tareas;
     - toda noche de los 3 modos tiene holgura de 1 o más, y Difícil 5 (1,24) es la referencia.
  2. **La calma de cada noche** (`NightData.wave_calm`): sin ella, la de `balance.tres`. Con calmas de 40 a 60 s no cabían las olas de Extremo.
  3. **Los castigos de la dificultad:**
     - `error_trust_scale` escala los castigos por error con una copia del equilibrio;
     - `wounded_friends` y `wounded_health` hieren a un amigo al azar al empezar cada noche (no en el tutorial), con un aviso en rojo en su chat;
     - al herido no le tocan accidentes.
  4. **Extremo** (`data/difficulty/extreme.tres` y `data/nights/extreme/`):
     - de 11 a 15 consultas en olas de 2, con calmas de 20 a 30 s y de 45 a 38 s para responder;
     - más interferencias, Manos, criaturas, screamers, accidentes y señuelos, sin pista y Audio Sync de 8 aplausos a 115 a 150 golpes por minuto.

     Una prueba revisa, noche a noche, que sea más duro que Difícil. La curva de la noche 5 está en `C:\dev\capturas\plan96_curva_extremo_5.png`.
  5. **Revisión** del menú con las 3 dificultades y del aviso del amigo herido, a 1280×720 y 1080p (`test/capture_plan96.gd`, en `C:\dev\capturas\plan96_*.png`). El juego abre sin errores nuevos.
- **Cómo se ve el margen de Extremo** (según el modelo):

  | Segundos por consulta | Qué noches de Extremo se ganan |
  | --- | --- |
  | 11 | las 5 |
  | 12 | las 3 primeras |
  | 14 (el ritmo de Difícil) | solo la noche 1 |
- **Documentos:**
  - `CLAUDE.md` (la decisión y notas técnicas) y el diseño v2 (encabezado, §5 y §14);
  - `docs/02` (§6: la tabla de Extremo, los castigos y la holgura) y `docs/04` (la sección W, nueva);
  - `docs/30` con su resultado y `docs/00_log.md`.
- Esta sesión no tiene arte ni sonidos nuevos: `arte_pendiente.md` y `sonidos_pendiente.md` no cambian.

### Errores encontrados

- **El modelo con las sincronizaciones como tareas era demasiado pesimista:** decía que Difícil 4 y 5 no se ganan, aunque Benja las ganó. Se cambió por la holgura, calibrada con Difícil 5.
- **Con calmas de 40 a 60 s, las 13 o 15 consultas de Extremo nunca llegaban:** el director se saltaba olas. De ahí salió la calma de cada noche.
- **La primera prueba de la calma no la medía:** con muchas olas manda la hora planeada. Ahora la ola se resuelve tarde, para que mande la calma.
- **El escritorio suelto** sigue avisando al cerrar que `ambient_room.wav` queda sin liberar (el pendiente menor de siempre).

### Pendientes Código

- [ ] **Según lo que diga Benja de Extremo** (`docs/04`, W): si la noche 5 se siente imposible, aflojarla primero (más tiempo o 13 consultas, en `data/nights/extreme/night_5.tres`), y después la calma (25 a 35 s). Si el amigo herido se siente injusto, `wounded_friends` en 0 (`data/difficulty/extreme.tres`).
- [ ] **El modelo con sincronizaciones como tareas** (probado en S21k) decía que Difícil 4 y 5 no se ganan, y Benja las ganó: se reemplazó por la holgura. Si en las pruebas con personas Difícil 4 y 5 resultan imposibles, revisarlo con ese dato.
- [x] ~~**S21j: el tutorial**~~ (Plan 9.5, `docs/29`).
- [x] ~~Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León llegan después de las respuestas~~ (S21j: todo se habilita cuando León terminó).
- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`, S21b). **Es la siguiente**, antes del 25 de noviembre.
- [ ] **Según lo que diga Benja de la noche 0** (`docs/04`, V): los textos de León y Gonzalo, el tiempo de la demostración (`demo_seconds` en `data/nights/night_0.tres`) y si algo parpadea antes de tiempo.
- [ ] **Según lo que diga Benja de la alarma:** bajarla (`alarm()` en `make_sounds.py`), espaciarla (`ChatEntry.ALARM_SECONDS`) o que suene solo con el chat cerrado y la noche en una ola.
- [ ] Si las tarjetas se sienten vacías a la derecha del texto: agrandar la letra a 22 y ensanchar la columna, revisando que quepa a 1080p.
- [ ] **Según lo que diga Benja de la noche 1 de Normal** (`docs/04`, U), en `data/nights/normal/night_1.tres`:
  - si sobra la calma antes de la ola final, adelantarla: hoy llega lo más tarde posible (03:04), y con respuestas rápidas la calma dura cerca de un minuto;
  - si después de la última consulta sobra mucho tiempo hasta las 06:00, dejar la final con 2 consultas seguidas y el video al final (llegaría a las 03:55);
  - dejar la ola 2 en 1 consulta, si se siente mucho.
- [ ] **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo (en vez de 14), deja de poder ganarse. Si en las pruebas con personas nadie la gana, darle más tiempo para responder o una ola final de 2 (`data/nights/hard/night_5.tres`).
- [ ] **S22:** los valores de Normal (`docs/02` §6) son de partida, como los de Difícil. `test_balance` revisa los 2 modos.
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular, el botón del flash o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q, R y V), también el crujido, el flash, las tripas y la alarma.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal, las hojas y el botón del flash.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar Extremo** (`docs/04`, W, unos 30 minutos o más). Hay que desbloquearlo con `progress.cfg` (está explicado ahí). Dime hasta qué noche llegas, si la noche 1 se siente como el paso siguiente después de Difícil y si el amigo herido se siente justo.
- [ ] **Corregir los textos nuevos de Extremo** antes del 25 de noviembre, en `ui.csv`: `DIFFICULTY_EXTREME`, `DIFFICULTY_EXTREME_INFO` y `CHAT_WOUNDED_START`.
- [ ] **Probar la noche 0 nueva y los pedidos del 12 de noviembre** (`docs/04`, V, unos 20 minutos). Lo más importante: que en cada paso sepas qué apretar y que la demostración de Gonzalo se entienda sola. Dime si la alarma molesta y si con el feed más lento alcanzas a ver las fotos.
- [ ] **Corregir los textos nuevos del Plan 9.5** antes del 25 de noviembre:
  - León (`TUTORIAL_LEON_COST`, `_BLUE`, `_ASK_SOUND`, `_LISTEN`, `_HEARD`, `_GONZALO`, `_NO_ANSWER`, `_STATIC` y `_STATIC_EXPLAIN`) y Gonzalo (`TUTORIAL_GONZALO_HELP`, `_ALONE`, `_HURT` y `_WATCH`), en `ui.csv`;
  - las tarjetas (`TUTORIAL_CARD_*_TEXT`, en viñetas), en `ui.csv`;
  - `PHONE_FLASH_BUTTON`, en `phone.csv`.
- [ ] **Escuchar las tripas y la alarma** (`audio/clues/tutorial_stomach_yes.wav` y `audio/sfx/alarm_*.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** redibujar el botón del flash (`art/ui/phone_flash_button.png`, en `arte_pendiente.md`).
- [ ] **Abrir S21b** (`Lee docs/19_prompt_lore.md y haz la sesión S21b.`), antes del 25 de noviembre.
- [ ] **Probar Normal y Difícil** (`docs/04`, U, unos 20 minutos). Lo más importante: la noche 1 de Normal. Dime si se siente tranquila para aprender, si la calma antes de la ola final se hace larga y si sobra tiempo al final.
- [ ] **Corregir los textos nuevos del Plan 9.4** antes del 25 de noviembre, en `ui.csv`:
  - los modos: `DIFFICULTY_NORMAL`, `DIFFICULTY_HARD`, `DIFFICULTY_NORMAL_INFO` y `DIFFICULTY_HARD_INFO`;
  - el menú: `MENU_DIFFICULTY_TITLE`, `MENU_LOCKED`, `MENU_START` y `MENU_BACK`;
  - el aviso al terminar Normal: `END_UNLOCKED`.
- [ ] **Si quieres:** redibujar el candado (`art/ui/menu_lock.png`, en `arte_pendiente.md`).
- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [x] ~~**Revisar `docs/26` §4**: el orden de la conversación de León~~ (S21j: aprobado con el diseño).
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande y el cuaderno. La noche 0 cambió: pruébala con la sección V.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`), **del Plan 9.3** (`docs/27`) y **del Plan 9.5** (`docs/29`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, si se entiende la demostración de Gonzalo, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería, los accidentes y la alarma.

---

## Sesión 21j — 12 de noviembre de 2026 — Plan 9.5: el tutorial, y 5 pedidos de Benja

La última de las 3 sesiones con el feedback del primer testeo (`docs/26` §4), en Opus 5.5 · xhigh. Benja contestó 3 preguntas al empezar: autorizó todos los commits, decidió que en el chat de la noche 0 solo funciona lo que pide León y dejó el editor cerrado. Al aprobar el diseño sumó 5 pedidos: las tarjetas con colores y viñetas, el feed más lento, las fotos perturbadoras desde Sanity 50, el ambiente que no baja y una alarma en las entradas. El Plan 9.5 (`docs/29`) se escribió y se ejecutó en la misma sesión, en `main` y sin push. La sesión se interrumpió una vez, sin pérdidas.

### Realizado

- **Decisiones de Benja:**
  - en el chat de la noche 0 solo funciona lo que pide León, y se habilita cuando terminó de escribir;
  - los 5 pedidos de arriba.
- **Plan 9.5**, ejecutado en 10 commits, **de 715 a 748 pruebas OK**:
  1. **El ambiente ya no baja** antes ni durante un screamer.
  2. **Snapgram:**
     - la rueda avanza 30 px por paso (antes 60), y Sanity sube igual;
     - **las fotos perturbadoras salen desde Sanity 50:** 1 de cada 4, y en escalones parejos hasta 4 de cada 4 con 10 o menos (`balance.tres`).
  3. **La alarma de las entradas:**
     - una entrada en alerta pita una vez por segundo, con la nota de su amigo (León si, Gonzalo re y Agustín fa: un acorde disminuido);
     - un reloj común a las 3 hace que pitan juntas, y la entrada se enciende en rojo con el pitido;
     - se callan durante Audio Sync y los audios.
  4. **La conversación nueva de León** (`TutorialChat`, una lista ordenada de líneas y órdenes). León explica:
     - lo que cuesta preguntar;
     - lo azul;
     - **un audio con las tripas de Gonzalo** (`audio/clues/tutorial_stomach_*.wav`; el hambre pasó a "¿Qué oyes?");
     - **la estática**, con una línea que llega con una de cada 3 palabras tapadas.

     Las demás líneas no llevan estática al azar.
  5. **Gonzalo muestra qué pasa si nadie contesta:**
     - 15 s reales desde que se abre su chat, sin preguntas ni respuestas;
     - al llegar a 0 decide solo y sale "Gonzalo recibió daño: 2/3", sin efecto;
     - después León explica.
  6. **Los bloqueos:**
     - al empezar solo responden la entrada de León y la pausa;
     - el cuaderno se desbloquea con el nombre, Gonzalo en su parte y el mixer al sincronizar;
     - el celular, las cortinas y Agustín, nunca.
  7. **El parpadeo de lo que hay que apretar:**
     - la pregunta, el nombre, las hojas (las 4 juntas), la barra del video, las barritas y la entrada que hay que abrir llevan un borde;
     - las frases y el audio laten;
     - en el mixer, el canal de León y "TÚ" en su turno.

     Todo se habilita cuando León terminó de escribir, y eso también arregla que sus líneas llegaran después de las respuestas.
  8. **Al sincronizar,** el mixer se cierra solo y se abre el chat de León para despedirse.
  9. **El botón del flash** tiene relieve, el rayo y "FLASH" (`art/ui/phone_flash_button.png`), y se hunde al apretarlo.
  10. **Las tarjetas** van en viñetas, con cada medidor en el color de su aguja (`{connection}`, `{sanity}` y `{trust}` en el CSV) y lo importante en ámbar. La negrita falsa de la letra casi no se notaba.
  11. **Los videos de la Mano y del celular, grabados de nuevo:** la Mano muestra el celular y un cursor que aprieta FLASH (640×512).
  12. **Revisión** de cada paso a 1280×720 y 1080p (`test/capture_plan95.gd`, en `C:\dev\capturas\plan95_*.png`). El juego abre sin errores.
  13. `run_tests.gd` acepta nombres de suites después de `--`.
- **Documentos:**
  - `CLAUDE.md` (2 decisiones nuevas, la de las fotos y notas técnicas) y el diseño v2 (encabezado, §5, §6, §10.2 y §11);
  - `docs/02` (la señal previa), `docs/04` (la sección V, nueva), `docs/26` (§4 ejecutada) y `docs/29` con su resultado;
  - `arte_pendiente.md`, `sonidos_pendiente.md` y `docs/00_log.md`.

### Errores encontrados

- **La alarma no podía ir en cada destello:** la alerta alterna 5 veces por segundo. Pita una vez por segundo.
- **Las pruebas de la noche 0 no avanzaban:** sin cuadros, los mensajes nunca terminan de escribirse y nada se habilita. Ahora avanzan los tweens a mano (`custom_step`).
- **La noche 0 de prueba perdía señal sola,** y León se quedaba sin señal antes de descargar el video. Ahora no, como la de verdad.
- **Corregidos con las capturas:**
  - "¿Rastros?" se veía habilitado y salía la barra de identificación en la demostración de Gonzalo;
  - el nombre de la entidad se apagaba después de su paso;
  - el botón del flash pisaba el borde de arriba de la pantalla;
  - el clip de la Mano no mostraba el celular, porque el recorte era solo la mitad derecha.
- **El escritorio suelto** sigue avisando al cerrar que `ambient_room.wav` y su reproducción quedan sin liberar (el pendiente menor de siempre).

### Pendientes Código

- [x] ~~**S21j: el tutorial**~~ (Plan 9.5, `docs/29`).
- [x] ~~Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León llegan después de las respuestas~~ (S21j: todo se habilita cuando León terminó).
- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`, S21b). **Es la siguiente**, antes del 25 de noviembre.
- [ ] **Según lo que diga Benja de la noche 0** (`docs/04`, V): los textos de León y Gonzalo, el tiempo de la demostración (`demo_seconds` en `data/nights/night_0.tres`) y si algo parpadea antes de tiempo.
- [ ] **Según lo que diga Benja de la alarma:** bajarla (`alarm()` en `make_sounds.py`), espaciarla (`ChatEntry.ALARM_SECONDS`) o que suene solo con el chat cerrado y la noche en una ola.
- [ ] Si las tarjetas se sienten vacías a la derecha del texto: agrandar la letra a 22 y ensanchar la columna, revisando que quepa a 1080p.
- [ ] **Según lo que diga Benja de la noche 1 de Normal** (`docs/04`, U), en `data/nights/normal/night_1.tres`:
  - si sobra la calma antes de la ola final, adelantarla: hoy llega lo más tarde posible (03:04), y con respuestas rápidas la calma dura cerca de un minuto;
  - si después de la última consulta sobra mucho tiempo hasta las 06:00, dejar la final con 2 consultas seguidas y el video al final (llegaría a las 03:55);
  - dejar la ola 2 en 1 consulta, si se siente mucho.
- [ ] **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo (en vez de 14), deja de poder ganarse. Si en las pruebas con personas nadie la gana, darle más tiempo para responder o una ola final de 2 (`data/nights/hard/night_5.tres`).
- [ ] **S22:** los valores de Normal (`docs/02` §6) son de partida, como los de Difícil. `test_balance` revisa los 2 modos.
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular, el botón del flash o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q, R y V), también el crujido, el flash, las tripas y la alarma.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal, las hojas y el botón del flash.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar la noche 0 nueva y los pedidos del 12 de noviembre** (`docs/04`, V, unos 20 minutos). Lo más importante: que en cada paso sepas qué apretar y que la demostración de Gonzalo se entienda sola. Dime si la alarma molesta y si con el feed más lento alcanzas a ver las fotos.
- [ ] **Corregir los textos nuevos del Plan 9.5** antes del 25 de noviembre:
  - León (`TUTORIAL_LEON_COST`, `_BLUE`, `_ASK_SOUND`, `_LISTEN`, `_HEARD`, `_GONZALO`, `_NO_ANSWER`, `_STATIC` y `_STATIC_EXPLAIN`) y Gonzalo (`TUTORIAL_GONZALO_HELP`, `_ALONE`, `_HURT` y `_WATCH`), en `ui.csv`;
  - las tarjetas (`TUTORIAL_CARD_*_TEXT`, en viñetas), en `ui.csv`;
  - `PHONE_FLASH_BUTTON`, en `phone.csv`.
- [ ] **Escuchar las tripas y la alarma** (`audio/clues/tutorial_stomach_yes.wav` y `audio/sfx/alarm_*.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** redibujar el botón del flash (`art/ui/phone_flash_button.png`, en `arte_pendiente.md`).
- [ ] **Abrir S21b** (`Lee docs/19_prompt_lore.md y haz la sesión S21b.`), antes del 25 de noviembre.
- [ ] **Probar Normal y Difícil** (`docs/04`, U, unos 20 minutos). Lo más importante: la noche 1 de Normal. Dime si se siente tranquila para aprender, si la calma antes de la ola final se hace larga y si sobra tiempo al final.
- [ ] **Corregir los textos nuevos del Plan 9.4** antes del 25 de noviembre, en `ui.csv`:
  - los modos: `DIFFICULTY_NORMAL`, `DIFFICULTY_HARD`, `DIFFICULTY_NORMAL_INFO` y `DIFFICULTY_HARD_INFO`;
  - el menú: `MENU_DIFFICULTY_TITLE`, `MENU_LOCKED`, `MENU_START` y `MENU_BACK`;
  - el aviso al terminar Normal: `END_UNLOCKED`.
- [ ] **Si quieres:** redibujar el candado (`art/ui/menu_lock.png`, en `arte_pendiente.md`).
- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [x] ~~**Revisar `docs/26` §4**: el orden de la conversación de León~~ (S21j: aprobado con el diseño).
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande y el cuaderno. La noche 0 cambió: pruébala con la sección V.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`), **del Plan 9.3** (`docs/27`) y **del Plan 9.5** (`docs/29`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, si se entiende la demostración de Gonzalo, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería, los accidentes y la alarma.

---

## Sesión 21i — 11 de noviembre de 2026 — Plan 9.4: Normal y Difícil

La segunda de las 3 sesiones con el feedback del primer testeo (`docs/26` §3), en Opus 5.5 · xhigh. Benja contestó 4 preguntas al empezar (autorizó todos los commits, el audio en Difícil, el cuaderno en Difícil y el orden de la ola final) y aprobó el diseño. El Plan 9.4 (`docs/28`) se escribió y se ejecutó en la misma sesión, en `main` y sin push.

### Realizado

- **Decisiones de Benja:**
  - en Difícil, **el audio sigue en azul y con su clic**, porque es la forma de oírlo;
  - en Difícil, **el cuaderno no cambia**: es el manual;
  - la ola final de la noche 1 de Normal es **consulta, video y consulta**.
- **Plan 9.4**, ejecutado en 11 commits, **de 661 a 715 pruebas OK**:
  1. **Dos dificultades** (`DifficultyData`, en `data/difficulty/normal.tres` y `hard.tres`), cada una con sus 5 noches. Las noches de antes pasaron a `data/nights/hard/`, y las de Normal están en `data/nights/normal/`. El catálogo reemplaza `nights` por `difficulties`, y el validador revisa que las entidades lleguen en las mismas noches en los 2 modos.
  2. **La partida guarda su dificultad** (una partida vieja es Normal), y **el progreso** (`user://progress.cfg`) recuerda qué modos se terminaron. Normal empieza en la noche 0 y Difícil en la 1.
  3. **El plan de olas** (`WaveData` y `NightData.wave_plan`): olas armadas a mano, con sus consultas y videos alternados, su separación, su calma previa, la Mano, las interferencias y los screamers de la calma. Un video llega cuando a la consulta anterior le quedan 30 s o poco después de responderla. Sin plan, las olas automáticas no cambian.
  4. **La prueba de equilibrio corre en los 2 modos**, con 14 s por consulta en Difícil (12 en Normal). `dump_waves` recibe la dificultad.
  5. **La noche 1 de Normal, armada a mano:**
     - 45 s de silencio;
     - 1 consulta y su video;
     - una calma con un susto;
     - 2 consultas separadas, con la Mano y una interferencia;
     - otra calma;
     - la final, consulta, video y consulta, hacia las 03:04.

     Tiene 90 s para responder, cuota de 2 y ningún accidente. La curva está en `C:\dev\capturas\plan94_curva_normal_1.png`.
  6. **Las noches 2 a 5 de Normal**, con los valores de `docs/26` §3.3. Las 10 noches pasan `test_balance`.
  7. **En Difícil se identifica leyendo:** nada se destaca ni se clickea (salvo el audio), no hay barra de identificación y la página se abre desde el índice. Una prueba juega una consulta así.
  8. **El candado** (`art/ui/menu_lock.png`, pixel art de 11×11).
  9. **El menú:** "Nueva partida" pide elegir la dificultad, con Normal marcada y Difícil con candado y "Termina Normal para desbloquearla."; con una partida guardada, confirma después de elegir. "Continuar" dice la noche y el modo.
  10. **Al terminar Normal**, el resumen de la victoria avisa que se desbloqueó Difícil (solo la primera vez).
  11. **Revisión** a 1280×720 y 1080p (`test/capture_plan94.gd`, en `C:\dev\capturas\plan94_*.png`). El juego abre sin errores nuevos.
- **Documentos:**
  - `CLAUDE.md` (las decisiones implementadas y notas técnicas de las dificultades y las capturas);
  - el diseño v2 (encabezado, §5, §8.3 y §14);
  - `docs/02` (§3.1 y §6, con la tabla de Normal y el plan de olas);
  - `docs/04` (la sección U, nueva);
  - `docs/26` (§3 ejecutada), `docs/28` con su resultado, `arte_pendiente.md` y `docs/00_log.md`.
- Esta sesión no tiene sonidos nuevos: `sonidos_pendiente.md` no cambia.

### Errores encontrados

- **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo de "jugar bien", la ola final de 3 con 45 s ya no alcanza. Con 14 s pasa. Queda anotado como supuesto en `docs/28`.
- **Corregidos con las capturas:**
  - la dificultad marcada y la bloqueada se veían iguales (las dos hundidas): la marcada ahora se ve iluminada;
  - el candado se veía de 11 px junto a la letra de 22, y ahora va al doble;
  - la descripción de Difícil salía entera en ámbar, y ahora solo la línea del candado.
- **El script de capturas se colgó una vez** por un error (una lista sin tipo asignada a una con tipo), y Godot quedó abierto. Ahora corre con `timeout 150`.
- **El escritorio suelto** sigue avisando al cerrar que `ambient_room.wav` y su reproducción quedan sin liberar (el pendiente menor de siempre).

### Pendientes Código

- [x] ~~**S21i: Normal y Difícil**~~ (Plan 9.4, `docs/28`).
- [ ] **S21j: el tutorial** (`docs/26` §4, Plan 9.5 en `docs/29`). **Es la siguiente.** Solo se juega en Normal.
  - Usa el parpadeo (`Highlight`), las hojas y el botón de las barritas. León explica lo azul, el costo de preguntar y los audios. `TUTORIAL_LEON_SIGNAL_WARN` ya dice "el botón de las barritas".
- [ ] **Según lo que diga Benja de la noche 1 de Normal** (`docs/04`, U), en `data/nights/normal/night_1.tres`:
  - si sobra la calma antes de la ola final, adelantarla: hoy llega lo más tarde posible (03:04), y con respuestas rápidas la calma dura cerca de un minuto;
  - si después de la última consulta sobra mucho tiempo hasta las 06:00, dejar la final con 2 consultas seguidas y el video al final (llegaría a las 03:55);
  - dejar la ola 2 en 1 consulta, si se siente mucho.
- [ ] **Difícil está en el límite en la noche 5:** con 15 s por consulta en el modelo (en vez de 14), deja de poder ganarse. Si en las pruebas con personas nadie la gana, darle más tiempo para responder o una ola final de 2 (`data/nights/hard/night_5.tres`).
- [ ] **S22:** los valores de Normal (`docs/02` §6) son de partida, como los de Difícil. `test_balance` revisa los 2 modos.
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León pueden llegar después de las respuestas. **Se resuelve en S21j** (`docs/26` §4.3).
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`, S21b): después de S21j.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q y R), también el crujido y el flash.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0 (Audio Sync ya se enseña; S21j lo refuerza con el ícono de señal).
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram (y el rayo de la linterna), y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal y las hojas.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [x] ~~Marcar en el chat qué categorías ya se preguntaron~~ (S21h: el ✓ de cada pregunta).
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar Normal y Difícil** (`docs/04`, U, unos 20 minutos). Lo más importante: la noche 1 de Normal. Dime si se siente tranquila para aprender, si la calma antes de la ola final se hace larga y si sobra tiempo al final.
- [ ] **Corregir los textos nuevos del Plan 9.4** antes del 25 de noviembre, en `ui.csv`:
  - los modos: `DIFFICULTY_NORMAL`, `DIFFICULTY_HARD`, `DIFFICULTY_NORMAL_INFO` y `DIFFICULTY_HARD_INFO`;
  - el menú: `MENU_DIFFICULTY_TITLE`, `MENU_LOCKED`, `MENU_START` y `MENU_BACK`;
  - el aviso al terminar Normal: `END_UNLOCKED`.
- [ ] **Si quieres:** redibujar el candado (`art/ui/menu_lock.png`, en `arte_pendiente.md`).
- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [ ] **Abrir S21j** (`Lee docs/26_feedback_testeo_1.md y haz la sesión S21j.`), después S21b.
- [ ] **Revisar `docs/26` §4**: el orden de la conversación de León (S21j). Los valores de Normal (§3.3) ya están en el juego: se ajustan probando.
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande, el cuaderno y la noche 0 con León. Dime qué líneas de León cambiarías.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`) y **del Plan 9.3** (`docs/27`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.

---

## Sesión 21h — 11 de noviembre de 2026 — Plan 9.3: errores y el chat

La primera de las 3 sesiones con el feedback del primer testeo (`docs/26` §2), en Opus 5.5 · xhigh. Benja contestó 3 preguntas al empezar (autorizó todos los commits, el cuaderno con los colores del chat y el diseño) y una durante el diagnóstico de la descarga. El Plan 9.3 (`docs/27`) se escribió y se ejecutó en la misma sesión, en `main` y sin push. La sesión se detuvo una vez a pedido de Benja, sin pérdidas.

### Realizado

- **Decisión de Benja:** el cuaderno usa los mismos colores que el chat: las condiciones de la tabla en lápiz pasta azul y las características con destacador amarillo.
- **Plan 9.3**, ejecutado en 11 commits, **de 626 a 661 pruebas OK**:
  1. **Las preguntas no se repiten:** cada solicitud recuerda qué se preguntó y si la estática tapó algo que sirve (una característica, un señuelo, una observación o el audio). Solo entonces la pregunta vuelve.
  2. **"Matías piensa" dura 2 s** (`thinking_seconds` en `data/balance.tres`), y **los señuelos ya no cuestan:** se borraron `decoy_cost`, su código, el "−1 s" del chat y la mención en la broma de León.
  3. **La descarga responde al primer clic** (diagnosticado con `systematic-debugging`):
     - la causa era un clic que empieza un instante antes de que aparezca la barra: lo recibía la conversación;
     - ahora el chat sigue el botón del mouse y descarga mientras esté apretado sobre la barra.
  4. **La noche ganada se guarda:** al ganar se guarda la siguiente, y al despedirse León, la noche 1.
  5. **El parpadeo** (`Highlight`): un borde que avisa qué apretar, fijo con "Reducir destellos". Lo reusará el tutorial.
  6. **El arte del chat** (`art/ui/chat_*.png`, de `tools/make_ui_art.py`): los íconos de las preguntas (ojo, parlante, nube con niebla y huella), el ✓ y la estática, el cuaderno del nombre, la señal en barritas y las hojas de respuesta.
  7. **El chat en bloques:** la conversación, la descarga, la identificación y los bloques **PREGUNTAR** y **RESPONDER**, cada uno con un título que dice por qué no se puede usar. Las respuestas tienen su alto reservado, así que nada se mueve al abrir una página.
  8. **Las preguntas** muestran su ícono, una etiqueta corta, su costo ("−5 s") y su marca (✓ o estática). Al preguntar, la pestaña del amigo muestra el "−5 s".
  9. **Las respuestas son hojas del cuaderno,** una debajo de otra, con el número de su columna en una nota adhesiva. Las de un accidente siguen siendo botones de terminal.
  10. **El botón de sincronizar** muestra la señal del amigo en barritas y parpadea sin señal. El nombre de la entidad lleva el ícono del cuaderno.
  11. **Lo decisivo en azul:** las observaciones y el audio en el chat, y en el cuaderno las condiciones y el destacador.
  12. **Revisión** a 1280×720, 1080p y con la ventana maximizada (`test/capture_plan93.gd`, en `C:\dev\capturas\plan93_*.png`). El juego abre sin errores nuevos.
- **Documentos:**
  - `CLAUDE.md` (las decisiones implementadas y 2 notas técnicas);
  - el diseño v2 (§5, §7, §8.3, §8.4, §8.5, §8.8, §10, §12 y §19);
  - `docs/02` (§3);
  - `docs/04` (la sección T, nueva, y 2 frases de la S que habían quedado viejas);
  - `docs/26` (§2 ejecutada), `docs/27` con su resultado, `arte_pendiente.md` y `docs/00_log.md`.
- Esta sesión no tiene sonidos nuevos: `sonidos_pendiente.md` no cambia.

### Errores encontrados

- **La descarga:** no era un botón que aparece bajo el mouse quieto ni la conversación tapando la barra, como suponía `docs/26`. Era un clic que empezaba antes de que la barra se viera. Se arregló.
- **El guardado:** ganar y volver al menú hacía repetir la noche ganada. Se arregló.
- **Al simular el mouse en las pruebas,** los clics no llegaban: sin pantalla, la ventana mide 64×64 y hay que usar coordenadas locales (`push_input(evento, true)`). Quedó anotado en `CLAUDE.md`.
- **Corregidos con las capturas:**
  - la oreja de 9×9 parecía un "?", y pasó a ser un parlante;
  - el "−5 s" en rojo no se leía sobre la conversación, y ahora lleva fondo;
  - las líneas CRT rayaban las hojas, que ahora van por encima;
  - las respuestas en 2×2 no cabían a 1080p, y van en una columna.
- **Las pruebas no dejan pasar cuadros,** y el chat en un `VBoxContainer` se acomoda al final de cada cuadro. Las pruebas que miran posiciones lo acomodan a mano.
- **El escritorio suelto** sigue avisando al cerrar que `ambient_room.wav` y su reproducción quedan sin liberar (el pendiente menor de siempre).

### Pendientes Código

- [ ] **S21i y S21j: el resto del feedback del primer testeo** (`docs/26`): Normal y Difícil, y el tutorial. **S21i es la siguiente.**
  - En Difícil se apagan el amarillo, el azul, los clics y "Matías piensa" (`ChatMessageView` y el chat).
  - El tutorial usa el parpadeo (`Highlight`), las hojas y el botón de las barritas. León explica lo azul, el costo de preguntar y los audios. `TUTORIAL_LEON_SIGNAL_WARN` ya dice "el botón de las barritas".
- [ ] **Si la conversación queda baja con la ventana maximizada** (escala 1,4, letra de 16): con el video y las hojas a la vista se leen unas 6 líneas. Si Benja lo nota, achicar el alto reservado de las respuestas o la letra del nombre de la entidad.
- [ ] Menor: la ayuda del botón de las barritas ("Sincronizar") lleva el estilo de la terminal en el tema, pero no se revisó en una captura.
- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León pueden llegar después de las respuestas. **Se resuelve en S21j** (`docs/26` §4.3).
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo bajó a 2 s, y se cambia en `thinking_seconds`) y las secciones B a E.
- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`, S21b): después de S21j.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q y R), también el crujido y el flash.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0 (Audio Sync ya se enseña; S21j lo refuerza con el ícono de señal).
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar (`ambient_room.wav` y su reproducción, confirmado en S21h).
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram (y el rayo de la linterna), y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja, también los íconos del chat, la señal y las hojas.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo.
- [x] ~~Marcar en el chat qué categorías ya se preguntaron~~ (S21h: el ✓ de cada pregunta).
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar el chat nuevo, la descarga y el guardado** (`docs/04`, T, unos 15 minutos). Dime si se entiende qué hace cada botón, si el azul se distingue y si las hojas se sienten parte del cuaderno.
- [ ] **Corregir los textos nuevos del Plan 9.3** antes del 25 de noviembre, en `ui.csv`:
  - los títulos: `CHAT_ASK_TITLE`, `CHAT_ANSWER_TITLE`, `CHAT_NO_TIME` y `CHAT_NO_SIGNAL`, y los que se acortaron, `CHAT_OPEN_NOTEBOOK` y `CHAT_OFFLINE`;
  - las preguntas cortas, `QUESTION_*_SHORT`, y el costo, `CHAT_QUESTION_COST`;
  - León: `TUTORIAL_LEON_DECOY` y `TUTORIAL_LEON_SIGNAL_WARN`.
- [ ] **Si quieres:** redibujar los íconos del chat, la señal o las hojas (`arte_pendiente.md`).
- [ ] **Abrir S21i** (`Lee docs/26_feedback_testeo_1.md y haz la sesión S21i.`), después S21j y S21b.
- [ ] **Revisar `docs/26`**, sobre todo los valores propuestos para Normal (§3.3) y el orden de la conversación de León (§4.3).
- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande, el cuaderno y la noche 0 con León. Dime qué líneas de León cambiarías.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (`CHAT_DECOY_COST` ya no existe);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), **del Plan 9.1** (`docs/24`) y **del Plan 9.3** (`docs/27`), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar y que preguntar cuesta tiempo, si distinguen lo amarillo de lo azul, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.

---

## Sesión 21g — 11 de noviembre de 2026 — Feedback del primer testeo: planificación

Benja hizo la primera prueba con un tester que nunca había visto el juego (jugador ocasional de Switch, sin interrupciones) y trajo 16 observaciones. Sesión de planificación, sin código, en Opus 5.5.

### Realizado

- **Lectura del código** que tocan las observaciones: el chat, el tutorial, el director, el guardado y los datos de las noches.
- **8 decisiones de Benja**, en 2 rondas de preguntas:
  - Normal y Difícil se eligen solo al empezar; Difícil se desbloquea al terminar Normal y empieza en la noche 1;
  - Normal es una curva suave en las 5 noches;
  - Difícil no destaca nada;
  - los señuelos no cuestan en ningún modo;
  - Gonzalo, en el tutorial, es una demostración guiada;
  - la noche 1 de Normal va sin accidente;
  - estas sesiones van antes del lore.
- **`docs/26_feedback_testeo_1.md`:** las decisiones, el diseño de cada cambio y **3 sesiones** en Opus 5.5 · xhigh, cada una con su plan:
  - **S21h:** errores y el chat (Plan 9.3);
  - **S21i:** Normal y Difícil (Plan 9.4);
  - **S21j:** el tutorial (Plan 9.5).
- Lleva una tabla que ubica cada observación y propone los valores de Normal.
- **Documentos:**
  - `docs/00_log.md`: S21h es la siguiente y S21b pasa después de S21j;
  - `CLAUDE.md`: 3 decisiones nuevas y `docs/26` en la tabla.
- El diseño v2 se actualiza en cada sesión, cuando implementa la decisión.

### Errores encontrados

- **De la lectura del código:**
  - la partida solo se guarda al comienzo de cada noche, así que ganar y volver al menú hace repetir la noche (`GameState.prepare_night`);
  - el botón de descarga tiene 3 causas posibles, anotadas en `docs/26` §2.5.
- Ninguno se arregló todavía: son de S21h.

### Pendientes Código

- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León pueden llegar después de las respuestas. **Se resuelve en S21j** (`docs/26` §4.3).
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s; S21h lo baja a 2 s) y las secciones B a E.
- [ ] **S21h, S21i y S21j: el feedback del primer testeo** (`docs/26`): errores y el chat, Normal y Difícil, y el tutorial. **S21h es la siguiente.**
- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`, S21b): después de S21j.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q y R), también el crujido y el flash.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden los accidentes: enseñarlos en la noche 0 (Audio Sync ya se enseña; S21j lo refuerza con el ícono de señal).
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar.
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram (y el rayo de la linterna), y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo. (Marcar las categorías ya preguntadas entra en S21h.)
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande, el cuaderno y la noche 0 con León. Dime qué líneas de León cambiarías.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_DECOY_COST`, `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (los textos del tutorial viejo ya no existen: los reemplazó el chat de León);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Abrir S21h** (`Lee docs/26_feedback_testeo_1.md y haz la sesión S21h.`), después S21i, S21j y S21b.
- [ ] **Revisar `docs/26`**, sobre todo los valores propuestos para Normal (§3.3) y el orden de la conversación de León (§4.3).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio) y **del Plan 9.1** (`docs/24`, al inicio), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.

---

## Sesión 21f (continuación) — 11 de noviembre de 2026 — Plan 9.2: la letra nítida, el cuaderno con tabla y el tutorial con León

Después del Plan 9.1, Benja pidió 3 cambios. Se diseñaron con 4 preguntas cortas; Benja aprobó el diseño y los commits, y el Plan 9.2 (`docs/25`) se escribió y se ejecutó en la misma sesión.

### Realizado

- **Decisiones de Benja (las 4 preguntas):**
  - la acción de mayor riesgo se marca con una **calavera** en la tabla;
  - León enseña también **a preguntar y a descargar el video**;
  - **el susto guionado y su chat se quitan** de la noche 0;
  - **"Saltar tutorial" va en la pausa**.
- **Plan 9.2**, ejecutado en 6 commits, **de 613 a 625 pruebas OK**:
  1. **La letra nítida en pantalla completa.**
     - Departure Mono solo es nítida si su tamaño real es múltiplo de 11 px. A 1080p, la de 11 quedaba en 16,5 px reales, con trazos disparejos.
     - `PixelText` (autoload `PixelTextSizer`) apunta a un tamaño real: a 1080p la letra pasa a 15 (22 px reales); en una ventana maximizada, a 16; a 1280×720, 1440p y 4K queda igual.
     - Lo aplica a los temas, a los nodos con tamaño propio y al texto dibujado por código.
  2. **El cuaderno:**
     - sin las preguntas entre paréntesis ni la lista de observaciones;
     - las reglas en una tabla, **Condición | 1 | 2 | 3 | 4**, con ✓ verde, calavera roja y ✗ (íconos de 9×9 en `art/ui/`), y la leyenda de la calavera;
     - las acciones numeradas y la cuadrícula más suave.
  3. **La noche 0 en el chat con León.**
     - `TutorialChat` (lógica pura) lleva la conversación: preguntar, marcar (con el polerón rojo como señuelo), preguntar por el ambiente, abrir la página de Gonzalo, la mejor decisión y la peor (si se elige otra, "intenta de nuevo"), el video, la señal que se corta y la despedida.
     - La página de Gonzalo (`data/tutorial/gonzalo.tres`) es la única del cuaderno esa noche.
     - Se borraron `TutorialGuide`, el aviso de arriba y 22 textos viejos. El chat del susto quedó guardado en `data/scripts/scare_chat.tres`.
  4. **Las tarjetas con videos:** 4 videos reales del juego, grabados con el Movie Maker de Godot (`test/record_tutorial_clips.gd` y `tools/make_tutorial_videos.sh`, en Theora): los medidores, el celular, la ventana (vertical, para que se vea la sombra) y la Mano. Las tarjetas son datos de la noche 0 (`TutorialCardData`).
  5. **Revisión a 1080p** (`test/capture_plan92.gd`): la placa de las barras más ancha, el porcentaje del celular, "Videos" en el PC, 2 textos más cortos, y la noche 0 sin el aviso de videos que faltan.
- **Documentos:**
  - `CLAUDE.md` (4 decisiones nuevas, notas en las que cambiaron y las herramientas nuevas);
  - el diseño v2 (§5, §7, §11, §12 y §14);
  - `docs/02` (§3, §9 y §10);
  - `docs/04` (la sección S, nueva, y las L y R, corregidas);
  - `arte_pendiente.md`, el plan con su resultado y `docs/00_log.md`.

### Errores encontrados

- **La primera regla de la letra fallaba con la ventana maximizada:** a 1920×1009 la escala es 1,4, y la letra quedaba en 8 px. Se cambió la regla para que apunte al tamaño real.
- **La tabla del cuaderno no mostraba bordes:** en Godot 4.7, `[cell=6 border=…]` ignora las opciones; la sintaxis que funciona es `[cell expand=6 padding=…]`, con el borde en el tema.
- **El video de la ventana no mostraba a la criatura ni la sombra** en 640×360. Pasó a ser vertical.
- **En la noche 0, el PC avisaba que faltaban videos** antes de que León mandara el suyo. Se corrigió.
- **El juego no tiene opción de pantalla completa:** `docs/04` no puede pedir una tecla. Quedó como pendiente.
- **Un script de prueba temporal se coló en un commit** (`test/_nb_probe.gd`) y se sacó en el siguiente.

### Pendientes Código

- [ ] **Pantalla completa:** el juego no tiene opción para ponerla (F11 o en Opciones). Para el Plan 10, si Benja la quiere.
- [ ] Si Benja redibuja algo que se ve en los videos de las tarjetas (las barras, los diales, la ventana, el celular o la Mano): volver a grabarlos con `tools/make_tutorial_videos.sh`.
- [ ] Menor: si el jugador pregunta muy rápido en la noche 0, las líneas de León pueden llegar después de las respuestas. Si en la prueba se nota, esperar a que León termine de escribir antes de responder.
- [ ] Menor: el final de la noche 0 con la pantalla de "Práctica terminada" (`END_TUTORIAL*`, en `EndingText`) ya no se usa; se puede borrar.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s) y las secciones B a E.
- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`, S21b): es la sesión siguiente.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q y R), también el crujido y el flash.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden Audio Sync o los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar.
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram (y el rayo de la linterna), y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja.
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar el Plan 9.2** (`docs/04`, S, unos 15 minutos): la letra con la ventana grande, el cuaderno y la noche 0 con León. Dime qué líneas de León cambiarías.
- [ ] **Corregir los textos nuevos del Plan 9.2** antes del 25 de noviembre:
  - lo que dice León (`TUTORIAL_LEON_*`), las tarjetas (`TUTORIAL_CARD_*` y `TUTORIAL_CARDS_*`) y `PAUSE_SKIP_TUTORIAL`, en `ui.csv`;
  - lo que cuenta de Gonzalo (`TUTORIAL_TRAIT_*`, `TUTORIAL_DECOY_HOODIE` y `TUTORIAL_OBS_*`), en `messages.csv`;
  - su página (`TUTORIAL_PAGE_*`, `TUTORIAL_ACTION_*` y `TUTORIAL_RULE_*`) y `NOTEBOOK_RULES`, `NOTEBOOK_CONDITION` y `NOTEBOOK_RISK_LEGEND`, en `notebook.csv`;
  - `IDENTIFY_PROGRESS` y `MIXER_HINT` se acortaron para caber.
- [ ] **Si quieres:** un boceto de Gonzalo para su página, o redibujar las marcas de la tabla (`arte_pendiente.md`).
- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_DECOY_COST`, `CHAT_VIDEOS_SHORT` y `PC_VIDEOS_SHORT`, en `ui.csv` (los textos del tutorial viejo ya no existen: los reemplazó el chat de León);
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Abrir S21b** (planificar el lore, `docs/19`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio) y **del Plan 9.1** (`docs/24`, al inicio), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.

---

## Sesión 21f — 11 de noviembre de 2026 — Plan 9.1: ajustes de mecánicas y la Mano

Sesión de diseño corto, plan y ejecución, en Opus 5.5 · xhigh, con el prompt `docs/23`. Benja contestó las 6 preguntas, autorizó todos los commits al empezar y el plan (`docs/24`) se ejecutó completo, en `main` y sin push.

### Realizado

- **Decisiones de Benja (las 6 preguntas):**
  - la segunda forma de bajar Trust es **un video perdido (−10)**;
  - el flash se usa con un **ícono en la barra superior del celular abierto** (un rayo);
  - **la Mano va detrás del cuaderno**, y para que se note, **suena un crujido sutil** de algo que se retuerce en cada tirón (pedido de Benja, que cambia el "en silencio" del 11-nov);
  - en **Connection** baja las 3 señales parejo, y **Trust** se trata igual que los otros diales;
  - la Mano llega **desde la noche 1 (1, 1, 2, 2 y 3 veces)** y la **noche 0 la enseña** con el celular abierto;
  - Benja confirmó la tabla de valores, que trae 2 cambios: la batería pasa de **38 a 48 s**, y el tiempo para responder de las noches 4 y 5 sube a **50 y 45 s**.
- **Plan 9.1** (`docs/24_plan_ajustes_mecanicas.md`), escrito y ejecutado: 12 commits, **de 556 a 613 pruebas OK**.
  1. **El mensaje inicial:** saludo, qué le pasa al amigo (8 frases) y, a veces, el lugar (60, 55, 50, 45 y 40 %).
  2. **Las características con otras palabras:** de 2 a 3 formas más para cada una de las 18 (54 textos), y un nombre fijo en el cuaderno. El validador exige el nombre, de 2 a 4 formas con una frase entre asteriscos, y que las compartidas se digan igual.
  3. **El señuelo cuesta 1 s,** con "−1 s" en el chat mientras vibra.
  4. **Trust no se recupera,** un video perdido le quita 10 y una respuesta incorrecta, 15.
  5. **El aviso de que los videos no alcanzan,** en el chat y en rojo en el PC.
  6. **El director de olas,** reescrito:
     - silencio hasta los 60 s, olas de 2 con 4 a 8 s entre una solicitud y otra, y calmas de 40 a 60 s desde que se resuelve la ola;
     - una ola final de 3, con los 3 amigos a la vez, entre las 04:29 y las 04:59;
     - las interferencias, los accidentes y la Mano caen en las olas; los videos y los screamers, en las calmas;
     - solicitudes: 7, 7, 9, 9 y 11;
     - con "Temporizadores ×1,5", una solicitud no pasa de las 06:00.
  7. **La criatura se queda entre 15 y 40 s al azar.**
  8. **La Mano:**
     - `HandVisit` (lógica) y `HandManager` (escritorio), con el sprite de Benja importado por Claude;
     - tarda 12 s en llegar a tirones, agarrada baja el dial 6 por segundo hasta 15 y se queda;
     - la espanta el flash (10 % de batería) y no coincide con la criatura;
     - en la noche 0 llega 5 s después de abrir el celular.
  9. **Sonidos:** `hand_creak.wav` (sutil, −26 LUFS) y `phone_flash.wav`, en `tools/make_sounds.py`.
  10. **Prueba de equilibrio:** `test/balance_model.gd` corre el director real con un jugador que "juega bien". `test_balance.gd` comprueba en las 5 noches, con 20 semillas, que nada vence, que Trust termina sobre 75 y que la batería alcanza. La noche 5 pide 90 %: es la más justa, con 6,9 s de holgura en su peor semilla.
  11. **Curva de olas:** `test/dump_waves.gd` y `tools/plot_waves.py`.
- **Capturas revisadas** (`C:\dev\capturas\plan91_*.png`): la Mano a mitad de camino y sobre el dial de Sanity, el flash, un mensaje sin lugar, una característica con otras palabras y su nombre en el cuaderno, el aviso de videos y la curva de olas de las noches 3 y 5.
- **Documentos:**
  - `CLAUDE.md` y el diseño v2 (§5, §8.1 a §8.3, §10.2 a §10.4, §11, §12 y §14), con las decisiones del 11-nov y sus valores, y anotaciones en las decisiones anteriores que cambiaron;
  - `docs/02` §2, §3, §6, §9 y §10;
  - `docs/04`: la sección R, nueva, y la sección I, corregida;
  - `sonidos_pendiente.md`, `arte_pendiente.md`, `art/positions.md` (la fila de `hand_sprite`) y `docs/00_log.md`.

### Errores encontrados

- **Un video podía caer encima de la ola final.** Lo encontró la prueba de equilibrio: en la noche 5, un video de la última calma llegaba 0,3 s antes de la final y le quitaba los 10 s de su descarga. Se corrigió en el director: el video de una calma llega a más tardar 25 s antes de la ola siguiente.
- **La Mano casi no se ve a mitad de camino** (`plan91_mano_camino.png`). El lado derecho del cuarto es casi negro, igual que el brazo, así que recién se distingue en los últimos 3 o 4 s del camino. Antes, solo la delata el crujido. La prueba de equilibrio supone que se espanta antes de que agarre: hay que ver en la prueba si se alcanza.
- **Con olas de verdad, el tiempo de las noches 4 y 5 no alcanzaba** para la ola final (3 a la vez). Se subió con el visto bueno de Benja.
- **Con 38 s de batería, la noche 5 no se podía ganar** (pedía 106 %). Se subió a 48 s con el visto bueno de Benja.
- **El editor de Godot cerrado permitió importar la Mano por consola:** no hizo falta un paso en `docs/04`.
- Menor: `String.num(1.0)` da "1.0" en Godot 4.7. El "−1 s" se arma con `"%.1f"` sin el ".0" final.

### Pendientes Código

- [x] S21f: ajustes de mecánicas y la Mano (`docs/24`).
- [x] Pasar las decisiones del 11-nov al diseño v2, con sus valores.
- [x] Registrar `hand_sprite` en `art/positions.md` e importarlo con Aseprite Wizard.
- [ ] **Según lo que diga Benja de la visibilidad de la Mano:** dejarla así, que asome más cerca del dial (`HandVisit.START_X`), un borde tenue por shader o arte nuevo de Benja.
- [ ] Si en la prueba con personas la Mano agarra casi siempre: alargar `hand_approach_seconds` o hacer más fuerte el crujido (`Hands/CreakSound`).
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s) y las secciones B a E.
- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`, S21b): es la sesión siguiente.
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q y R), también el crujido y el flash.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 y del 9.1 son de partida y se ajustan ahí, y `test_balance.gd` avisa si una noche deja de poder ganarse.
- [ ] Si en las pruebas con personas no entienden Audio Sync o los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar.
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram (y el rayo de la linterna), y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja.
- [x] ~~Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes~~: desde el Plan 9.1, las interferencias caen en las olas y los videos en las calmas (decisión de Benja).
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Probar el Plan 9.1** (`docs/04`, R, unos 20 minutos) y decir **desde qué momento ves la Mano**, si guardar batería se vuelve una decisión y cómo se sienten las olas y las calmas.
- [ ] **Corregir los textos nuevos del Plan 9.1** antes del 25 de noviembre:
  - lo que le pasa al amigo (`PREDICAMENT_*`) y las variantes de las características (`TRAIT_*_2` a `_4`), en `messages.csv`;
  - los nombres de las características en el cuaderno (`TRAIT_*_LABEL`), en `notebook.csv`;
  - `CHAT_DECOY_COST`, `CHAT_VIDEOS_SHORT`, `PC_VIDEOS_SHORT`, `TUTORIAL_HAND`, `TUTORIAL_HAND_DONE` y los cambios en `TUTORIAL_DIALS`, `TUTORIAL_MARK`, `TUTORIAL_SCROLL` y `TUTORIAL_OPEN_CURTAINS`, en `ui.csv`;
  - `PHONE_FLASH`, en `phone.csv`.
- [ ] **Escuchar el crujido de la Mano y el flash** (`audio/sfx/hand_creak.wav` y `phone_flash.wav`; `sonidos_pendiente.md`).
- [ ] **Si quieres:** pelos o un borde más claros en el brazo de la Mano, para que se vea antes sobre el lado oscuro, o un cuadro de agarre y una retirada (`arte_pendiente.md`).
- [ ] **Abrir S21b** (planificar el lore, `docs/19`).
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `TUTORIAL_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio) y **del Plan 9.1** (`docs/24`, al inicio), sobre todo el modelo de "jugar bien" de la prueba de equilibrio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos). Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si reconocen las características dichas con otras palabras, si ven y oyen la Mano, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.

---

## Sesión 21e — 10 y 11 de noviembre de 2026 — Diagnóstico de las mecánicas

Sesión pedida por Benja, en Opus 5.5: un escaneo profundo de lo que hace que el juego se sienta plano y las ideas para mejorarlo. Sin código.

### Realizado

- **Diagnóstico** (`docs/22_diagnostico_mecanicas.md`). Se revisaron el código, los datos de las 6 noches y las 7 entidades, los textos y las capturas. Los hallazgos principales:
  - **el lugar delata a la entidad:** de los 13 lugares, 12 son de una sola entidad;
  - **los señuelos no cuestan nada,** así que clickear todo identifica a la entidad;
  - **el cuaderno dice qué preguntar,** y la regla trae la acción con el mismo texto del botón;
  - **en las 7 entidades, la regla 1 depende del audio,** y «¿Cómo está el ambiente?» nunca decide una acción;
  - **las olas no existen:** según la simulación del director, las solicitudes llegan cada 40 a 110 s, y en la noche 1 nunca hay 2 a la vez, aunque no se conteste;
  - **la acción de mayor riesgo nunca conviene,** porque la cuota ya está cubierta;
  - **lo que muestran las barras casi nunca hace perder;**
  - **el terror queda detrás del chat y del cuaderno.**

  Propuestas en 5 grupos: A (arreglos baratos), B (que decidir cueste pensar), C (el terror en el chat), D (cambios grandes) y E (recortes).
- **Decisiones de Benja (11-nov):**
  - el mensaje inicial dice qué le pasa al amigo y menciona el lugar solo a veces;
  - los señuelos cuestan 1 s y las características se dicen con sinónimos;
  - olas de verdad y un final fuerte;
  - la cuota **no** sube;
  - aviso cuando los videos ya no alcanzan;
  - la criatura se queda un tiempo al azar;
  - **la Mano** (idea suya): asoma en silencio por la derecha hacia un dial al azar y lo baja hasta un mínimo; se espanta con el flash del celular, que gasta batería;
  - **Trust sin recuperación,** con una segunda forma de bajar por decidir.

  Ya están en `CLAUDE.md`. El diseño v2 se actualiza en S21f, junto con los valores.
- **El sprite de la Mano**, revisado: 319×81, 3 cuadros, sin tags. En la maqueta (capa `Hand`, cuadro 2), agarra el dial de Connection.
- **Prompt de la siguiente sesión** (`docs/23_prompt_ajustes_mecanicas.md`), para Opus 5.5 · xhigh. Trae las skills que hay que usar, las decisiones y 6 preguntas, cada una con una opción recomendada. Claude recomienda que el flash cueste **10 %** de la batería, y no 5 %, y que **un video perdido baje Trust**.
- **Documentos:** `CLAUDE.md` (6 decisiones y 2 documentos nuevos) y `docs/00_log.md` (S21e cerrada, S21f siguiente y S21b después).

### Errores encontrados

- **Claude no jugó con las manos:** los tiempos de atención del diagnóstico (unos 25 s por solicitud) son estimaciones.
- **Choque de espacio con la Mano:** el cuaderno abierto tapa la mitad derecha de la pantalla, justo los diales y el lugar por donde entra la Mano. Queda como pregunta 3 de S21f.
- **Con un señuelo de 1 s, clickear todo sigue siendo barato** (como mucho 4 s en la noche 5). Lo que más obliga a identificar son los sinónimos, sobre todo para quien reconoce a la criatura desde el cuaderno. El costo se ajusta en `balance.tres`.
- **Benja cambió la maqueta** (`scene_layout.aseprite`, capa `Hand`) y agregó `hand_sprite.aseprite`. Ninguno de los dos tiene commit todavía.

### Pendientes Código

- [ ] **S21f: ajustes de mecánicas y la Mano** (`docs/23_prompt_ajustes_mecanicas.md`, Plan 9.1), antes de S21b.
- [ ] En S21f: pasar las decisiones del 11-nov al diseño v2, con sus valores (en `CLAUDE.md` ya están, sin valores).
- [ ] En S21f: registrar `hand_sprite` en `art/positions.md` e importarlo con Aseprite Wizard.
- [ ] Para otro momento (`docs/22`): A6 (reacciones por entidad), A7 ("Matías piensa" a 1 s) y las secciones B a E (reglas con condiciones, "Reglas de la casa", situaciones que cambian, el daño que se oye, el impostor, mandar a grabar, recortes).
- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`).
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q).
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 son de partida y se ajustan ahí: tiempos, señuelos, batería (38 s), cortinas, la criatura (25 s) y los accidentes.
- [ ] Si en las pruebas con personas no entienden Audio Sync o los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar.
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja.
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.

### Pendientes Externos

- [ ] **Abrir S21f** y contestar sus 6 preguntas (`docs/23`). Lo ideal es tener el editor de Godot cerrado.
- [ ] Decidir si quieres hacer `art/_layout/scene_layout.aseprite` (con la capa `Hand`) y `hand_sprite.aseprite` en un commit ahora o en S21f.
- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `TUTORIAL_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), sobre todo que la criatura no se oiga con la cortina cerrada y que un accidente nunca mate.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos) y decir cómo se sienten las noches 1 y 2, Trust y la criatura. Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`. `TUTORIAL_DIALS` ya se reescribió en el Plan 9 para hablar de las barras.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.

---

## Sesión 21d — 10 de noviembre de 2026 — Arte y sonidos pulidos

Sesión pedida por Benja, fuera de la secuencia y antes de S21b, en Opus 5.5. Se usaron las skills nuevas `disciplines:create-game-assets` y `disciplines:audio-design` (Benja instaló el plugin `disciplines` de awesome-gamedev-agent-skills; se verificó que el plugin `godot` del mismo marketplace estaba bien instalado). El arte de Benja no se tocó.

### Realizado

- **Decisiones de Benja:**
  - sonidos mixtos: síntesis más grabaciones de dominio público o CC0, con créditos;
  - **ningún sonido dice palabras**, así que el Imbunche llora como guagua en vez de decir "Matías";
  - las voces de los amigos murmuran por radio;
  - el cuaderno es universitario, con Departure Mono;
  - además del mixer, el cuaderno y la tinta, pasan a pixel art el marco del celular, las barras de arriba, las barras de señal, y el menú y las pantallas finales.
- **Sonidos (38):** `tools/make_sounds.py` y `tools/sound_lib.py` reemplazan a `make_placeholder_sounds.py`.
  - **La biblioteca** tiene ruido, filtros, resonancias, golpes por modos, fricción, burbujas, reverberación por sala, el filtro del celular y el de la radio, y sonoridad BS.1770 con limitador.
  - **Cada sonido** tiene su sonoridad objetivo, y los audios de una misma entidad comparten fondo y ganancia. El detalle está en `sonidos_pendiente.md`, reescrito.
  - **Ambiente y respiración:** el ambiente pasa de 8 a 24 s, en estéreo, y él y la respiración van en bucle desde su importación (`edit/loop_mode=2`).
- **Grabaciones:** 5, de Wikimedia Commons, en `audio/source/` (Godot las ignora), cada una con su ficha `.json` y todas en `audio/source/creditos.md`. Son el gallo, la oveja, el llanto de guagua y dos de gruñidos.
- **El Imbunche:** la observación `called_name` pasa a `baby_cry` en `data/entities/imbunche.tres`, con los textos `OBS_IMBUNCHE_BABY_CRY_*` y `RULE_IMBUNCHE_1` y una frase nueva en `ENTITY_IMBUNCHE_LORE` (borradores). Sus archivos de audio cambian de nombre.
- **Arte (`art/ui/`, 17 PNG):** lo genera `tools/make_ui_art.py` con la paleta de `mixer_sprite`, `notebook_sprite` y `phone_sprite`.
  - El cuerpo del mixer y la perilla de los faders: el código dibuja solo lo que se mueve.
  - La hoja del cuaderno y 3 pestañas como notas adhesivas, en el tema nuevo `notebook_theme.tres`, con colores de lápiz pasta en `notebook_page.gd`.
  - La mancha de tinta: 3 cuadros que salpican y chorreones que bajan (`ink_blot.gd`).
  - El marco del celular, la placa de las barras de arriba (con barras de LED en segmentos), las barras de señal (un sprite con una x sin señal) y el marco y 3 botones de los menús.
- **El menú, la pausa y el resumen** usan `scenes/ui/menu_theme.tres` y `scripts/ui/framed_box.gd`, que dibuja el marco detrás de cada columna sin mover sus nodos. El menú muestra los sprites de Benja del cuarto, oscurecidos, con la columna a la derecha.
- **Pruebas:** 556 OK (eran 555).
  - `test_placeholder_sounds.gd` pasa a llamarse `test_sounds.gd`, con las duraciones nuevas y una prueba del bucle.
  - `test_chat_entry.gd` revisa el cuadro de las barras de señal.
- **Capturas revisadas:** `C:\dev\capturas\arte_*.png` (el mixer, el cuaderno, la tinta, Snapgram, el menú, el resumen y la pausa). La importación sale sin errores en la segunda pasada.
- **Documentos:** `sonidos_pendiente.md`, `arte_pendiente.md`, `docs/04` (sección Q nueva), `CLAUDE.md`, el diseño v2 (§12, §13 y §17) y `docs/00_log.md`.
- **Commits (3, sin push, aprobados por Benja):** los sonidos y el Imbunche (con `__pycache__/` fuera de git), el arte de interfaz y los documentos.

### Errores encontrados

- **Claude no puede escuchar.** Cada sonido se revisó con su espectrograma, su sonoridad y sus picos, y se corrigió lo que se veía mal:
  - los bufidos que el viento tapaba;
  - los dos cantos del gallo, que iban pegados y se podían oír como 4;
  - el retumbo de la cueva, que tapaba los gruñidos;
  - un eco largo en los tacos;
  - el chillido de la ventana, que era muy corto.

  Falta escucharlos (`docs/04`, Q).
- **El volumen general cambia:** los sonidos de relleno iban de -5 a -27 LUFS sin criterio, y ahora siguen objetivos por tipo. Los volúmenes de los nodos no se tocaron, así que el balance hay que oírlo jugando.
- **La grabación del gallo viene algo saturada.** Se nota poco, porque suena apagado, como bajo el piso.
- **Los rasguños** (`hallucination_scratch`) conservan algo de tono, como de uñas que chirrían.
- **Commons limita las descargas** (error 429): hay que bajar las grabaciones de a pocas y con pausas.
- **La primera importación** avisa "Failed loading resource" y "Parse Error" por los archivos nuevos (igual que con las voces y las fotos). En la segunda pasada no aparece.
- **El primer intento de la mancha** se fundía en un óvalo gigante: la suma de gotas crecía sin límite. Se cambió por gotas que se apagan a 1,6 radios.
- **Departure Mono es más ancha** que la letra anterior del cuaderno. La página de La Calchona cabe, pero las más largas se deslizan más.

### Pendientes Código

- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`).
- [ ] Ajustar las recetas de `tools/make_sounds.py` según lo que diga Benja al escuchar (`docs/04`, Q).
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: los créditos de las fotos de Snapgram, si sus licencias los piden, y los de las 5 grabaciones (`audio/source/creditos.md`; no son obligatorios, pero conviene ponerlos).
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos y el arte de `art/ui/` a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 son de partida y se ajustan ahí: tiempos, señuelos, batería (38 s), cortinas, la criatura (25 s) y los accidentes.
- [ ] Si en las pruebas con personas no entienden Audio Sync o los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %). Las opciones siguen con el tema del chat, no con el de los menús.
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar.
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [x] ~~Plan 10: reemplazar los sonidos provisionales~~: hecho en esta sesión. Quedan los que **faltan** (al llegar y recibir un video, los clics, la música del menú y las pantallas finales: `sonidos_pendiente.md`) y, si hace falta, separar más canales que `Ambience` y `Effects`.
- [ ] Cuando llegue el arte de Benja: el logo, los bocetos de las 7 entidades, los diales rediseñados, los íconos de Snapgram, y las manos o el rostro de los screamers. Lo de `art/ui/` se reemplaza si Benja lo redibuja.
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.
- [x] Menor: `tools/__pycache__/` quedó en git: Benja aprobó, y ya está en `.gitignore` y fuera del repositorio.

### Pendientes Externos

- [ ] **Escuchar los sonidos nuevos y revisar el arte** (`docs/04`, Q, unos 20 minutos). Lo más importante: que los audios de cada entidad se distingan de oído.
- [ ] **Corregir los textos nuevos del Imbunche** (borradores de Claude): `OBS_IMBUNCHE_BABY_CRY_YES` y `_NO` en `messages.csv`, y `OBS_IMBUNCHE_BABY_CRY_Q`, `RULE_IMBUNCHE_1` y la frase nueva de `ENTITY_IMBUNCHE_LORE` en `notebook.csv`.
- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el logo, los bocetos de las entidades, los íconos de Snapgram o redibujar cualquier pieza de `art/ui/` (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos) y corregir `MIXER_ROUNDS` (`ui.csv`). Las voces ahora murmuran: escúchalas con la sección Q.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `TUTORIAL_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), sobre todo que la criatura no se oiga con la cortina cerrada y que un accidente nunca mate.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos) y decir cómo se sienten las noches 1 y 2, Trust y la criatura. Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`. `TUTORIAL_DIALS` ya se reescribió en el Plan 9 para hablar de las barras.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.

---

## Sesión 21c — 9 de noviembre de 2026 — Snapgram: la red social imita a una real

S21c se hizo antes que S21b (el registro lo permitía), en Opus 5.5 · high, con `superpowers:brainstorming` y `superpowers:test-driven-development`. Se diseñó con Benja y se programó en la misma sesión, sin un plan aparte.

### Realizado

- **Decisiones de Benja:** el nombre Snapgram; la forma de Instagram, sin historias; **solo fotos reales de gatitos** (mixed media), cuentas sin nombre y texto simulado con barras grises; botones solo de dibujo; y las fotos perturbadoras entran ahora, cada vez más seguido con menos Sanity. Benja cambió bastante la propuesta: Claude proponía variedad de temas, usuarios creíbles y pixel art.
- **El celular** (`scripts/ui/phone_view.gd`): barra superior, publicación de 332 px (avatar, barra de usuario, foto de 232×232, íconos y 3 barras) y navegación abajo. Sin batería se apaga toda la app, y quedan la hora y "Sin batería".
- **Los íconos** (`scripts/ui/phone_icons.gd`): 9 de 11×11, provisionales.
- **Las fotos perturbadoras** (`scripts/core/phone_feed.gd`): bajo Sanity 30, 1 de cada 6; bajo 15, 1 de cada 3. Se turnan y no restan Sanity. Una foto a la vista nunca cambia: se decide al entrar a la pantalla o al abrir el celular.
- **Los datos:** `PhonePostData` queda solo con `picture`; `ContentCatalog.phone_disturbing_posts` y 4 valores `disturbing_post_*` en `data/balance.tres`. El validador exige que cada publicación tenga foto. `phone.csv` pierde los 24 textos de publicaciones.
- **Las fotos:** Benja pasó 12 de gatitos y 4 perturbadoras (no 3) a `art/phone/source/`, que Godot ignora. `tools/crop_phone_photos.sh` las recorta a `art/phone/`. A `cat4` se le recorta desde arriba, porque al centro quedaba sin orejas.
- **Pruebas:** de 542 a 555 OK. Se quitó `test_publicacion_sin_texto`, porque ya no hay textos, y se ajustó la ayuda `_make_phone`, que usaba los campos eliminados. Las pruebas de Sanity y batería no cambiaron.
- **Capturas revisadas** (`C:\dev\capturas\snapgram_*.png`, con `test/capture_snapgram.gd`): el feed, una foto perturbadora con Sanity en 10 y sin batería. También se revisó que el juego arranca sin errores.
- **Documentos:** `CLAUDE.md`, el diseño v2 (§10.2 y §16), `arte_pendiente.md`, `docs/02`, `docs/03`, `docs/04` (nueva sección P), `docs/05` y `docs/00_log.md`.

### Errores encontrados

- **Los derechos de las fotos no están confirmados.** Las 4 perturbadoras parecen sacadas de internet (de 320 a 447 px de ancho), y `scary2` tiene abajo la marca de agua de una cámara. Los gatitos parecen de un banco de fotos, pero Claude no lo puede confirmar. No frena el desarrollo; hay que resolverlo antes de publicar.
- **El nombre Snapgram junta "Snap" e "-gram"**, que recuerdan a Snapchat e Instagram. Una búsqueda rápida no encontró una app activa con ese nombre exacto, solo Snapigram, pero no es una revisión legal. Se cambia en `phone.csv`.
- **La viñeta oscurece las fotos perturbadoras,** porque va por encima del celular. Con Sanity en 10, la figura se ve, pero apagada. Se decide jugando (`docs/04`, P).
- **Aviso de la primera importación:** "Failed loading resource" de las fotos nuevas, igual que con las voces. En la segunda pasada no aparece.
- **Lo que no se probó:** cómo se sienten las fotos jugando, cuántas veces llega a verlas el jugador antes de que se acabe la batería y cómo se ven a pantalla completa (a 1080p se escalan ×1,5).

### Pendientes Código

- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`).
- [x] **Rediseñar la red social** (`docs/20_prompt_red_social.md`): hecho en esta sesión.
- [ ] Si las fotos perturbadoras no se alcanzan a ver bajo la viñeta: dejar el celular por encima de ella, en su propia capa. Hay que cambiar `UI/PhoneView` en `desk.gd` y en los 5 archivos de pruebas y capturas que lo usan.
- [ ] Plan 10: agregar los créditos de las fotos de Snapgram, si sus licencias los piden.
- [ ] Al probar el escalado a 1080p (`docs/04`, D): mirar cómo se ven las fotos a ×1,5 con el filtro Nearest.
- [ ] Lore (S21b): decidir si el canal de los amigos aparece en Snapgram. Con cuentas sin nombre, habría que ver cómo se reconoce.
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 son de partida y se ajustan ahí: tiempos, señuelos, batería (38 s), cortinas, la criatura (25 s) y los accidentes.
- [ ] Si en las pruebas con personas no entienden Audio Sync o los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %).
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar.
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 10: reemplazar los sonidos provisionales de `audio/sfx/` y `audio/clues/` (ver `sonidos_pendiente.md`) y, si hace falta, separar más canales que `Ambience` y `Effects`.
- [ ] Cuando llegue el arte: el menú y el logo, las pantallas de victoria y derrota, el mixer, el celular, las barras de señal y de HUD, y los screamers.
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar Snapgram** (`docs/04`, P, unos 10 minutos) y decir si las fotos perturbadoras se alcanzan a ver bajo la viñeta.
- [ ] **Confirmar de dónde salió cada foto** de `art/phone/source/` y que su licencia permita usarla en un juego publicado. Si alguna no sirve, reemplázala: las perturbadoras son las que más preocupan.
- [ ] **Si cambias de idea con el nombre:** Snapgram está en `PHONE_APP_NAME` (`data/text/phone.csv`).
- [ ] **Si quieres:** dibujar el marco del celular, el logo y los íconos (`arte_pendiente.md`).
- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos), sobre todo cómo suenan las voces, y corregir `MIXER_ROUNDS` (`ui.csv`).
- [ ] **Si dibujas el mixer ampliado:** incluye las 2 luces de ronda junto a la fila de 8.
- [ ] **Escuchar los 15 audios** (`audio/clues/`) y poner los reales (`sonidos_pendiente.md`), porque hay que distinguirlos de oído. Después, los de la criatura (`scare_creature_*.wav`) y el resto de `audio/sfx/`.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `TUTORIAL_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), sobre todo que la criatura no se oiga con la cortina cerrada y que un accidente nunca mate.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos) y decir cómo se sienten las noches 1 y 2, Trust y la criatura. Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`. `TUTORIAL_DIALS` ya se reescribió en el Plan 9 para hablar de las barras.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`.** El menú principal y el logo, las pantallas de victoria y derrota, y, si quieres animarlas, las cortinas y la criatura de la ventana.
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.

---

## Sesión 21 y su continuación — 7 al 9 de noviembre de 2026 — Plan 9 ejecutado: dinamismo; correcciones de Benja y prompts del lore y la red social

S21 se adelantó al mismo 7 de noviembre (fecha objetivo: 10 a 17 de noviembre), justo después de S20, y se ejecutó inline con `superpowers:executing-plans` en Sonnet 5.5 · high, como proponía el registro. Benja autorizó los 11 commits en `main` al empezar. El plan se aplicó tal como está escrito: un script leyó los bloques de `docs/18` y los aplicó paso a paso, y en cada tarea los conteos de pruebas dieron los que el plan anticipa (461 → 521).

### Realizado

- **Tarea 1, las barras** (`scripts/ui/stat_bars.gd`): Connection, Sanity y Trust arriba, en el hueco entre el chat y el cuaderno, cada una con el color de su dial. Titilan si bajan 2 puntos o más de una vez y prenden una luz bajo 25. Los diales de la pared se quedan, y el aviso de la noche 0 baja a y = 70, bajo las barras. 469 pruebas.
- **Tarea 2, acertar es más difícil:** tiempo para responder de 80, 65, 55, 45 y 40 s; pista de 100, 75, 0, 0 y 0 %; señuelos de 1, 2, 3, 3 y 4. El Trauco comparte 2 características con La Calchona (suma `long_tangled_hair`) y El Imbunche, con El Basilisco (suma `shed_skin`). 470 pruebas.
- **Tarea 3, Audio Sync más rápido:** `audio_sync_bpm` pasa a cada noche (90, 100, 115, 130 y 145) y cada ronda va un 15 % más rápida que la anterior (`audio_sync_round_speedup`). La tolerancia no se tocó. 471 pruebas.
- **Tarea 4, los audios en el chat:** `ChatMessage.add_audio()` y un enlace "▶ Escuchar audio" que suena con un clic, la estática lo tapa entero, no empiezan screamers ni alucinaciones mientras suena, y la opción nueva "Subtítulos de los audios" (apagada por defecto). 483 pruebas.
- **Tarea 5, los audios de las 7 entidades:** cada una manda un audio en «¿Qué oyes?» y lo que se oye cambia la acción correcta (`cries`, `bleat_tone`, `whistle`, `heels`, `ground`, `crows` y `called_name`). 15 audios provisionales en `audio/clues/`, generados con `tools/make_placeholder_sounds.py`, y reglas y textos reescritos. 485 pruebas.
- **Tarea 6, la batería del celular:** un tope de 38 s de scroll por noche, sin recarga, con su barra en el celular del escritorio y "Sin batería". 489 pruebas.
- **Tarea 7, las cortinas:** se abren y se cierran con un clic, con el arte de Benja (tags `Open` y `Closed`). Cerradas, el cuarto se oscurece (`CurtainShade`) y Sanity baja de a poco. El screamer de la cortina la abre o la cierra. 495 pruebas.
- **Tarea 8, la criatura se queda:** `creature_visits` (1, 2, 2 y 3 en las noches 2 a 5) reemplaza a `has_jumpscare`. La criatura abre la cortina al llegar, se queda 25 s aunque se cierre, baja Sanity rápido con la cortina abierta y no se oye con la cortina cerrada: hay que abrirla para revisar. 500 pruebas.
- **Tarea 9, la noche 0:** el aviso enseña las cortinas con la criatura del susto guionado, y también los audios y la batería. 502 pruebas.
- **Tarea 10, los accidentes:** `IncidentData` y `FriendIncident`, repartidos por el director. Un amigo libre, con señal y con más de 1 de vida se tropieza o se corta; se responde en el chat con 3 opciones de sentido común y 15 s, sin cuaderno. Una mala respuesta o no responder le quita 1 de vida y lo aturde, sin bajar Trust, y nunca mata. 521 pruebas.
- **Tarea 11, documentos:** las decisiones de Benja del 7-nov entraron a `CLAUDE.md` y al diseño v2, y se actualizaron `docs/02`, `docs/04` (nueva sección N), `docs/06`, `docs/17`, `arte_pendiente.md` y `sonidos_pendiente.md`.
- **Capturas** (`C:\dev\capturas\plan9_*.png`), las 5 revisadas a ojo: las barras con el cuaderno abierto, "▶ Escuchar audio" en turquesa, las cortinas cerradas con el cuarto oscuro, el celular con "15%" en rojo y el accidente con "¿Qué le dices?" y sus 3 opciones.
- **Commits (11, directo en `main`, sin push):** `91b1925`, `aaa56e3`, `f500807`, `e5dfc6f`, `a967a9a`, `54e1927`, `142bc7b`, `0c360b4`, `34c2368`, `ba34ce3` y el de cierre, "Plan 9 terminado: dinamismo".
- **El pendiente de las ayudas para los diales** ya se cumplió con las barras.

**Continuación (8 y 9 de noviembre, Opus 5.5).** Benja jugó el Plan 9, le gustó ("mucho mejor") y pidió 5 cosas. Las 3 de código quedaron hechas, de 521 a 542 pruebas, y Benja autorizó el commit y el push:

- **La sombra sobre el escritorio:** Benja dibujó `desk_sprite` con los tags `Enemy` y `NoEnemy`. La criatura y el screamer de la ventana hacen sombra; con la cortina cerrada no hay, para no delatar a la criatura (la propuso Claude y Benja la confirmó).
- **Audio Sync:** la fila tiene 8 luces, las de una ronda (`MixerView.step_count()`), aunque la noche tenga 2 rondas. Claude le planteó 4 formas de indicar las rondas y Benja eligió **las luces de ronda**: junto a la fila, una por ronda, solo si hay varias y desde que se abre el mixer; azul la que está en curso, verde las pasadas, y al fallar se apagan. Se dibujan con rectángulos hasta el arte del mixer.
- **Las voces de los amigos** (`scripts/core/chat_voice.gd`, nuevo): un sonido corto cada tantas letras, como en Undertale. León, onda cuadrada media, 1 de cada 3 letras; Gonzalo, triangular grave, 1 de cada 4; Agustín, pulso agudo, 1 de cada 2. Sonidos en `audio/sfx/voice_*.wav` y ajustes en `data/friends/*.tres`, grupo Voice. Solo suena el chat que se está viendo, no suena sobre un audio y Matías no tiene voz. Con la escritura en tiempo real, en la misma frase suenan unas 26, 20 y 37 veces.
- **Nuevo `docs/19_prompt_lore.md` y `docs/20_prompt_red_social.md`:** prompts para las 2 sesiones aparte que pidió Benja.
- **Documentos:** `CLAUDE.md`, el diseño v2 (§10.6, §11 y §17), `docs/04` (nueva sección O), `docs/05` (10ter), `sonidos_pendiente.md` y `docs/00_log.md`.
- **Capturas revisadas** (`C:\dev\capturas\fb2_*.png`): la sombra con la criatura, sin ella y con la cortina cerrada, y el mixer de la noche 4 con 8 luces y "Ronda 1 de 2".

### Errores encontrados

- **Un detalle de formato del plan, en unos 15 bloques:** los bloques "reemplazar" cuyo texto está al final del archivo terminan con una línea en blanco que el archivo no tiene (casi siempre, el final de un archivo de pruebas; también `docs/04` y `chat_panel.tscn`). El aplicador los reconoce, los aplica sin esa línea y exige que estén al final del archivo; el resultado es el que el plan describe y los conteos coinciden.
- **Un mensaje de commit distinto al del plan** en la Tarea 4: Claude escribió uno propio, y se corrigió con `amend` (el commit era local) antes de seguir.
- **Aviso al cerrar el escritorio suelto** (`--quit-after`): `ambient_room.wav` sigue sonando cuando se cierra el juego y Godot avisa de 2 objetos sin liberar. No es un error de script ni viene de este plan; el menú principal arranca sin ninguna línea de error.
- **Lo que no se probó:** cómo se sienten los valores, si los 15 audios provisionales se distinguen de oído y jugar una noche de punta a punta. Las pruebas y las capturas no dicen si es más entretenido: eso solo lo dice jugarlo (`docs/04`, N).
- **Continuación, las 16 luces:** eran un error del Plan 8.1, que contaba el total de aplausos en vez de los de una ronda. Las últimas 8 luces nunca se usaban.
- **Continuación, las voces no se oyeron:** Claude revisó que suenen, cuántas veces y con qué archivo y altura, pero no puede oírlas. Si son agradables o cansan, solo lo dice Benja (`docs/04`, O).
- **Continuación, aviso de la primera importación:** al importar por primera vez, `data/friends/*.tres` avisa "Failed loading resource" de las voces, porque se leen antes de que Godot importe los `.wav`. En la segunda pasada no aparece.

### Pendientes Código

- [ ] **Planificar el lore** (`docs/19_prompt_lore.md`) y **rediseñar la red social** (`docs/20_prompt_red_social.md`).
- [ ] **S22: correcciones tras las pruebas con personas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre. Todos los valores del Plan 9 son de partida y se ajustan ahí: tiempos, señuelos, batería (38 s), cortinas, la criatura (25 s) y los accidentes.
- [ ] Si en las pruebas con personas no entienden Audio Sync o los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Si Benja dibuja la animación de las cortinas o de la criatura: va en `curtains_sprite`.
- [ ] Si las voces cansan: subir `CHARS_PER_SECOND` no ayuda; bajar la frecuencia con `voice_every`, o hacer sonar solo el comienzo de cada mensaje.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %).
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Menor: al cerrar el escritorio suelto, el sonido ambiente en bucle queda sonando y Godot avisa de 2 objetos sin liberar.
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 10: reemplazar los sonidos provisionales de `audio/sfx/` y `audio/clues/` (ver `sonidos_pendiente.md`) y, si hace falta, separar más canales que `Ambience` y `Effects`.
- [ ] Cuando llegue el arte: el menú y el logo, las pantallas de victoria y derrota, el mixer, el celular, las barras de señal y de HUD, y los screamers.
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar las correcciones** (`docs/04`, O, unos 10 minutos), sobre todo cómo suenan las voces, y corregir `MIXER_ROUNDS` (`ui.csv`).
- [ ] **Si dibujas el mixer ampliado:** incluye las 2 luces de ronda junto a la fila de 8.
- [x] **Probar el dinamismo** (`docs/04`, N): Benja lo jugó el 8-nov y anotó sus correcciones.
- [ ] **Escuchar los 15 audios** (`audio/clues/`) y poner los reales (`sonidos_pendiente.md`), porque hay que distinguirlos de oído. Después, los de la criatura (`scare_creature_*.wav`) y el resto de `audio/sfx/`.
- [ ] **Corregir las reglas de las 7 entidades** (están en `data/entities/`, en el Inspector, con sus textos en `messages.csv` y `notebook.csv`) y los textos nuevos del Plan 9: `RULE_*`, `OBS_*`, `INCIDENT_*`, `HUD_*`, `TUTORIAL_*`, `CHAT_AUDIO`, `CHAT_INCIDENT_HINT`, `OPTIONS_AUDIO_CAPTIONS` y `PHONE_NO_BATTERY`. Antes del congelamiento del contenido (25 de noviembre).
- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio), sobre todo que la criatura no se oiga con la cortina cerrada y que un accidente nunca mate.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos) y decir cómo se sienten las noches 1 y 2, Trust y la criatura. Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `MIXER_ROUND` y `MIXER_FAIL_RESTART`. `TUTORIAL_DIALS` ya se reescribió en el Plan 9 para hablar de las barras.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`.** El menú principal y el logo, las pantallas de victoria y derrota, y, si quieres animarlas, las cortinas y la criatura de la ventana.
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si la noche de práctica es muy larga o muy corta, y si entienden las barras, Audio Sync, los audios, las cortinas, la batería y los accidentes.
- [x] El commit de la cortina cerrada de Benja (`art/sprites/curtains_sprite.aseprite`) ya estaba hecho: el Plan 9 partió con git limpio.

---

## Sesión 20 — 7 de noviembre de 2026 — Notas de prueba ordenadas y Plan 9 escrito: dinamismo

Benja probó el juego y notó que no era tan entretenido ni dinámico. Pidió ordenar sus 8 notas y volverlas acciones, respondió las preguntas y decidió que todo entra antes del 25 de noviembre, salvo la historia y editar videos. Se ordenaron en Sonnet y el plan se escribió en Opus 5.5 con `superpowers:writing-plans`. Benja también dibujó las cortinas cerradas durante la sesión. El código del plan **todavía no está en el juego**: se ejecuta en S21.

### Realizado

- **Nuevo `docs/17_ideas_dinamismo.md`:** las notas ordenadas, con el diagnóstico (el juego es reactivo) y las decisiones de Benja.
- **Nuevo `docs/18_plan_dinamismo.md`:** el Plan 9 en 11 tareas con código completo, de 461 a 521 pruebas:
  - **las barras** de Connection, Sanity y Trust, arriba, en el hueco entre el chat y el cuaderno (los diales se quedan);
  - **acertar es más difícil:** menos tiempo, sin pista desde la noche 3, más señuelos y entidades que comparten 2 características;
  - **Audio Sync más rápido**, por noche y por ronda;
  - **audios en «¿Qué oyes?»:** cada entidad tiene una observación que se escucha, y lo que se oye cambia la acción correcta (15 audios provisionales en `audio/clues/`, reglas de las entidades reescritas y opción de subtítulos);
  - **la batería del celular:** un tope por noche;
  - **las cortinas**, con el arte nuevo de Benja (tags `Open` y `Closed`), y **la criatura que se queda** 25 s y hay que revisar; la cortina también se abre o se cierra sola con un screamer;
  - **la noche 0** enseña las cortinas, los audios y la batería;
  - **los accidentes:** se responden en el chat con sentido común, sin cuaderno.
- **Decisiones de Benja:** están en `docs/18` y entran a `CLAUDE.md` y al diseño v2 al ejecutar el plan (Tarea 11), junto con los supuestos que Benja no corrija.
- **`docs/05` y `docs/06`:** el nuevo Plan 9, el antiguo Plan 9 (sonido) pasa a ser el Plan 10, y editar videos y la historia van a la lista de después.
- **`docs/00_log.md`:** S20 ✅, S21 (ejecutar el Plan 9) como siguiente, y lo que era S20 a S23 pasa a S22 a S25.
- **Validación:** todo el código corrió en una copia aparte (`C:\dev\plan9`), con 521 pruebas OK. Se revisaron 5 capturas (`C:\dev\capturas\plan9_*.png`), se simularon 12 noches completas sin errores de script y el juego arranca limpio. Después, un script aplicó el plan tal como está escrito a una copia limpia (`C:\dev\plan9_check`), con la caché de importación real: los 357 bloques se aplicaron, los 21 conteos salen de esa pasada y el resultado es idéntico al código probado.

### Errores encontrados

- **En la sesión, Claude dio por hecho que el proyecto no tenía arte de la cortina cerrada.** `docs/17` decía que faltaba, pero Benja ya lo había dibujado: se notó al revisar `git status`.
- **Dos pruebas del borrador estaban mal, no el código:** una apuntaba a la costura transparente del centro de la cortina cerrada (x = 187), y otras contaban mal los 25 s de la criatura. Se corrigieron antes de escribir el plan.
- **Lo que no se probó:** cómo se sienten los valores, si los 15 audios provisionales se distinguen de oído y jugar de punta a punta. Las capturas y las pruebas no dicen si es más entretenido: eso solo lo dice jugarlo (`docs/04`, N, que llega con el plan).

### Pendientes Código

- [ ] **S21: ejecutar el Plan 9** (`docs/18`, 11 tareas).
- [ ] **S22: correcciones tras las pruebas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre.
- [ ] Si en las pruebas con personas no entienden Audio Sync o los accidentes: enseñarlos en la noche 0.
- [ ] Si la velocidad de Audio Sync se queda corta: bajar `audio_sync_tolerance` por noche.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %).
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Planes 10 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 10: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 10: reemplazar los sonidos provisionales de `audio/sfx/` (ver `sonidos_pendiente.md`) y, si hace falta, separar más canales que `Ambience` y `Effects`.
- [ ] Cuando llegue el arte: el menú y el logo, las pantallas de victoria y derrota, el mixer, el celular, las barras de señal y los screamers.
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8`, `C:\dev\plan8_check`, `C:\dev\plan9` y `C:\dev\plan9_check` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Revisar los supuestos del Plan 9** (`docs/18`, al inicio) antes de S21, sobre todo que la criatura no se oiga con la cortina cerrada, que un accidente nunca mate y las reglas nuevas de las entidades.
- [ ] **Autorizar el commit de tu cortina** (`art/sprites/curtains_sprite.aseprite`) y de los documentos de esta sesión: el Plan 9 parte con git limpio.
- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos) y decir cómo se sienten las noches 1 y 2, Trust y la criatura. Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Poner los sonidos reales** (`sonidos_pendiente.md`), empezando por la respiración y los golpes de la criatura (`scare_creature_*.wav`).
- [ ] **Corregir los textos del Plan 8.1** (en `ui.csv`): `TUTORIAL_DIALS` y `TUTORIAL_DIALS_OK`, `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir las 7 entidades** antes del congelamiento del contenido (25 de noviembre): están en `data/entities/` (Inspector) y sus textos en `messages.csv` y `notebook.csv`. Conviene hacerlo después de S21, que reescribe sus reglas.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`.** El menú principal y el logo, las pantallas de victoria y derrota, y, si quieres animarla, la criatura de la ventana.
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si la noche de práctica es muy larga o muy corta, y si entienden los diales, las barras, Audio Sync y los accidentes.

---

## Sesión 19 (continuación) — 4 de noviembre de 2026 — Plan 8.1: el feedback de la primera prueba

Benja probó el juego después del Plan 8 y dio 5 puntos de feedback (el 4.º y el 5.º llegaron después de preguntarle por el 4.º, que había llegado vacío). Se trabajó con `superpowers:brainstorming` (3 rondas de preguntas con opciones) y `superpowers:writing-plans`, y se ejecutó inline en Sonnet 5.5, con los 7 commits autorizados en `main`. El plan quedó en **`docs/16_plan_feedback_1.md`** (7 tareas, de 446 a 461 pruebas).

### Realizado

- **La criatura se asoma por la ventana en lugar del jumpscare** (era aburrido): la figura de `enemy_sprite`, con respiración pesada y golpes en el vidrio, sin tapar la pantalla ni pausar la noche. **Se arma solo cuando el chat o el mixer tapan la ventana**, y al cerrarlos ya está ahí, sin animación de entrada (así no hace falta animarla); se queda 4 s y se retira. Si la ventana ya está a la vista (el susto guionado de la noche 0), aparece enseguida. Mientras esté cerca no empiezan otros screamers ni alucinaciones. Los otros 6 screamers no cambian. Se quitó la pantalla del jumpscare, su rojo parpadeante, `jumpscare_seconds` y el grito.
- **Sonidos provisionales de la criatura** (`scare_creature_breathing.wav` y `scare_creature_knocks.wav`) y el documento nuevo **`sonidos_pendiente.md`**: todos los sonidos del juego, dónde suena cada uno, cómo tendría que sonar y cómo reemplazarlo.
- **Las noches 1 y 2 con más sucesos:** la noche 1 pasa a 5 solicitudes, 2 a la vez, 85 s, señal que baja, 1 interferencia, Audio Sync de 4 aplausos y 2 screamers ambientales; la noche 2, a 7 solicitudes, 3 interferencias y 4 screamers.
- **Audio Sync de 8 aplausos en 2 rondas de 4** (`MixerView`): cada una con su cuenta y su patrón; acertar la 1 pasa sola a la 2, y fallar la 2 vuelve a la 1 con un patrón nuevo. La señal vuelve a 100 al terminar las 2. El mixer dice "Ronda 1 de 2".
- **Trust también baja si tardas en contestar:** cada solicitud abierta más de 30 s (45 con "Temporizadores ×1,5") le quita 0,25 por segundo, y mientras haya una Trust no se recupera. Preguntar cuenta. No aplica en la noche 0 ni a un amigo sin señal.
- **Los diales se explican en la noche 0:** el primer aviso del tutorial, con un botón "Entendido".
- **Documentos:** `CLAUDE.md` (6 decisiones nuevas), diseño v2 (§10.3, §10.6, §11 y §13), `docs/02` §6, `docs/04` (secciones K y L corregidas y la nueva M), `arte_pendiente.md` y `docs/00_log.md`.
- **Capturas revisadas:** `creature.png` (la figura en la ventana, sin pantalla gris ni rojo) y `plan8_tutorial.png` (el aviso de los diales con "Entendido").

### Errores encontrados

- **La primera captura de la criatura no mostraba la figura.** El desvanecimiento del screamer de la ventana, que seguía corriendo, la escondía (comparten la figura). En el juego real el hueco de 25 s entre screamers lo evita, pero era frágil: ahora cada uno corta el desvanecimiento del otro (Paso 6 de la Tarea 5 del plan, con su prueba).
- **El plan decía que Benja había autorizado los commits** y no era cierto: se le preguntó antes de ejecutar y se corrigió el texto.
- **Se quitó un bloque sin efecto** que el plan traía en la Tarea 7 (reemplazaba una línea por sí misma).
- **Lo que no se probó:** el sonido real de la respiración y los golpes (son relleno), cómo se sienten las noches 1 y 2 y Trust (los valores son de partida), y jugar de punta a punta. Eso lo cubre `docs/04`, M.

### Pendientes Código

- [x] Feedback de la primera prueba (`docs/16`).
- [ ] **S20: correcciones tras las pruebas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre.
- [ ] Si Trust sigue sin notarse: las ayudas para los diales que Benja no eligió (letrero al pasar el mouse, aviso cuando uno baja de golpe, nombres provisionales bajo cada dial).
- [ ] Si en las pruebas con personas no entienden Audio Sync: enseñarlo en la noche 0 (ahora aparece en la noche 1, sin práctica).
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (fondo al 95 %).
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState`.
- [ ] Planes 9 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 9: reemplazar los sonidos provisionales de `audio/sfx/` (ver `sonidos_pendiente.md`) y, si hace falta, separar más canales que `Ambience` y `Effects`.
- [ ] Cuando llegue el arte: el menú y el logo, las pantallas de victoria y derrota, el mixer, el celular, las barras de señal y los screamers.
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8` y `C:\dev\plan8_check` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar el feedback** (`docs/04`, M, unos 15 minutos) y decir cómo se sienten las noches 1 y 2, Trust y la criatura. Los valores son de partida: `data/balance.tres` y `data/nights/night_N.tres`.
- [ ] **Poner los sonidos reales** (`sonidos_pendiente.md`), empezando por la respiración y los golpes de la criatura (`scare_creature_*.wav`).
- [ ] **Corregir los textos nuevos de este plan** (en `ui.csv`): `TUTORIAL_DIALS` y `TUTORIAL_DIALS_OK`, `MIXER_ROUND` y `MIXER_FAIL_RESTART`.
- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir las 7 entidades** antes del congelamiento del contenido (25 de noviembre): están en `data/entities/` (Inspector) y sus textos en `messages.csv` y `notebook.csv`.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_*`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K), **la identificación por preguntas** (G), **el mantenimiento** (J), **la noche** (I) y **el chat y el cuaderno** (G y H).
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`.** El menú principal y el logo, las pantallas de victoria y derrota, y, si quieres animarla, la criatura de la ventana.
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, si la noche de práctica es muy larga o muy corta, y si entienden los diales y Audio Sync.

---

## Sesión 19 — 4 de noviembre de 2026 — Plan 8 ejecutado: noches, menú, guardado y opciones

Benja pidió ejecutar el Plan 8 con `superpowers:executing-plans`, en Sonnet 5.5 (como proponía el registro). Se adelantó al 4 de noviembre, justo después de S18 (la fecha objetivo era el 20 al 22). Benja autorizó los 14 commits al empezar, directo en `main`. El plan tiene tabuladores en cada bloque de código, así que, en lugar de copiarlos a mano, un script (en la carpeta temporal de la sesión, no en el repositorio) leyó los bloques del plan y los aplicó paso por paso; se detenía si un bloque a reemplazar no aparecía exactamente una vez. El plan se aplicó **tal como está escrito**: ningún bloque falló y no hubo que corregir nada.

### Realizado

- **Las 14 tareas del Plan 8, con 14 commits y de 382 a 446 pruebas.** En cada "Verificar que fallan" y cada "Verificar que pasan" el conteo fue el que el plan esperaba (386, 392, 396, 401, 403, 407, 413, 416, 420, 427, 431, 439 y 446):
  - **la noche 0** (`data/nights/night_0.tres`, en `ContentCatalog.tutorial`) con 3 solicitudes fijas (`TutorialRequestData`): el tiempo espera, nadie sale herido, el video espera su descarga y el susto guionado llega cuando no queda nada pendiente;
  - **el aviso del tutorial** (`TutorialGuide` y `scenes/ui/tutorial_hint.tscn`), con "Saltar tutorial";
  - **las 7 entidades** en `data/entities/` (borrador de Claude), con sus textos en los CSV y 7 señuelos nuevos;
  - **las opciones** (`GameSettings`, con 3 canales de audio en `default_bus_layout.tres`), **reducir destellos**, **la cámara fija**, **los temporizadores ×1,5** y **el panel de opciones**;
  - **la partida guardada** (`SaveGame`), **`GameState`** (autoload), **el menú principal** (ahora la escena principal), **el resumen entre noches y la victoria final** y **el menú de pausa** con Esc.
- **Capturas revisadas** (`C:\dev\capturas\plan8_menu.png`, `plan8_tutorial.png`, `plan8_summary.png` y `plan8_pause.png`): coinciden con lo que describe el plan. Nuevo `test/capture_plan8.gd`.
- **El juego arranca** por su escena principal (el menú y `GameState`) sin errores, con `--headless`.
- **Documentos:** `docs/04` recibe la sección L (probar el juego de punta a punta) y el paso 6 de la K remite a ella; `docs/06` y `docs/02` quedan al día; `docs/00_log.md`: S19 ✅ y S20 como siguiente.

### Errores encontrados

- **Ninguno en el plan ni en el código.** Todos los bloques a reemplazar aparecieron una sola vez y los 27 conteos de pruebas coincidieron.
- **Detalle visual, menor** (`plan8_pause.png`): el fondo del panel de opciones es 95 % opaco, así que el menú de pausa se transparenta tenue detrás ("Pausa" bajo la fila "Ambiente"). Es lo que el plan especifica y la vista es provisional hasta el arte; si molesta, se sube el alfa del fondo en `scenes/ui/options_panel.tscn` a 1,0 o se oculta la caja de la pausa mientras las opciones están abiertas.
- **Lo que no se probó:** jugar de punta a punta, el sonido real de los canales y el aspecto del tutorial paso a paso. Las pruebas cubren la lógica y la escena, y las capturas, 4 momentos. Eso lo cubre la sección L de `docs/04`.

### Pendientes Código

- [x] **S19: ejecutar el Plan 8** (`docs/15`, 14 tareas).
- [x] Plan 8: la noche 0, "Reducir destellos", "Temporizadores ×1,5", las entidades en `.tres` y el Night Number de `RequestManager` (ahora lo elige `GameState`).
- [ ] **S20: correcciones tras las pruebas** (`docs/00_log.md`), con el contenido congelado el 25 de noviembre.
- [ ] Menor: el panel de opciones deja ver tenue el menú de pausa detrás (ver "Errores encontrados").
- [ ] Menor: abrir el escritorio solo (F6): "Empezar la noche N" y "Volver al menú" no hacen nada, porque los atiende `GameState` (`docs/15`, "Fuera de este plan").
- [ ] Planes 9 en adelante según `docs/00_log.md`.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 9: reemplazar los sonidos provisionales de `audio/sfx/` (con los mismos nombres) y, si hace falta, separar más canales que `Ambience` y `Effects` (se agregan a `GameSettings.BUSES` y al panel de opciones). Faltan sonidos para cuando llega un video y cuando se recibe, y los del menú y los botones.
- [ ] Cuando llegue el arte: el menú y el logo, las pantallas de victoria y derrota, el mixer, el celular, las barras de señal y los screamers (`docs/13`, `docs/14` y `docs/15`, "Fuera de este plan").
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8` y `C:\dev\plan8_check` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos): la noche 0, el menú, el guardado, la pausa y las opciones.
- [ ] **Corregir las 7 entidades** antes del congelamiento del contenido (25 de noviembre): están en `data/entities/` (Inspector) y sus textos en `messages.csv` y `notebook.csv`. Son un borrador de Claude: las 3 de `docs/09` y El Cuero, La Viuda, El Basilisco y El Imbunche, nuevas. Cada una reparte sus características en categorías distintas y comparte una con otra entidad.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_TUTORIAL*`, `END_VICTORY*`, `END_NEW_PAGES`, `END_NO_NEW_PAGES`, `END_NEXT` y `END_MENU`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K, unos 20 minutos). Su paso 6 (el susto guionado) ahora está en la noche 0 (sección L, paso 2).
- [ ] **Probar la identificación por preguntas** (`docs/04`, G, unos 10 minutos) y decir cómo se siente: tiempos, solicitudes por noche, la pista y el costo de preguntar.
- [ ] **Probar el mantenimiento** (`docs/04`, J), **la noche** (`docs/04`, I) y **el chat y el cuaderno** (`docs/04`, G y H). Si cambias un valor de `data/balance.tres` a propósito, avísale a Claude: `test_balance.gd` lo compara con `docs/02`.
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`.** El menú principal y el logo, y las pantallas de victoria y derrota (hoy son provisionales, hechas en Godot).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, y si la noche de práctica es muy larga o muy corta (se ajusta en `data/nights/night_0.tres`, sin código).

---

## Sesión 18 — 4 de noviembre de 2026 — Plan 8 escrito: noches, menú, guardado y opciones

Benja pidió escribir el Plan 8 con `superpowers:writing-plans`. Se escribió en Opus 5.5 con esfuerzo high, adelantado al 4 de noviembre (la fecha objetivo era el 19). Benja todavía no había probado la identificación por preguntas ni los screamers (`docs/04`, G y K), así que no hubo notas de prueba que meter al plan.

### Realizado

- **Nuevo `docs/15_plan_noches_menu.md`:** el Plan 8 en 14 tareas con código completo. Lleva las pruebas de 382 a 446:
  - **la noche 0** como datos (`data/nights/night_0.tres`, en `ContentCatalog.tutorial`): 3 solicitudes fijas (`TutorialRequestData`), una de cada amigo, con El Tue Tué y La Calchona, un video y, al final, el susto guionado con el chat de Gonzalo, que se mueven desde la noche 1;
  - **el tutorial en la lógica:** el tiempo para responder espera (solo las preguntas lo gastan), nadie sale herido, Trust no baja, el video espera su descarga y la noche no termina sola. `RequestManager` da las solicitudes fijas de a una y el susto espera lo pendiente;
  - **el aviso del tutorial** (`TutorialGuide`, lógica pura, y `scenes/ui/tutorial_hint.tscn`): dice qué hacer según lo que se ve, con el botón "Saltar tutorial". El tutorial termina al cerrar el celular;
  - **las 7 entidades** en `data/entities/`, con sus textos en los CSV y 7 señuelos nuevos: El Tue Tué y La Calchona (noche 1), El Cuero y La Viuda (2), El Trauco (3, el de `docs/09`), El Basilisco y El Imbunche (4);
  - **las opciones** (`GameSettings`, `user://settings.cfg`), con 3 canales de audio (`default_bus_layout.tres`: `Master`, `Ambience` y `Effects`), reducir destellos, la cámara fija y los temporizadores ×1,5; **la partida guardada** (`SaveGame`, `user://save.cfg`), al comienzo de cada noche;
  - **la pantalla final como resumen entre noches** (videos y páginas nuevas del cuaderno), el final del tutorial y la victoria final, con "Empezar la noche N", "Reintentar" y "Volver al menú";
  - **`GameState`** (autoload): el juego de punta a punta; **el menú principal**, que pasa a ser la escena principal; **el panel de opciones** y **el menú de pausa** con Esc;
  - la sección L de `docs/04` (probar el juego de punta a punta), que se aplica al ejecutar el plan.
- **Decisiones de Benja** (en `CLAUDE.md` y el diseño v2 §5, §11, §13, §14 y §19):
  - **la noche 0 es guiada y no se pierde:** unos 3 o 4 minutos, con un aviso que dice qué hacer en cada paso, el tiempo que espera y nadie herido;
  - **enseña también a descargar un video**, y **se puede saltar** con un botón;
  - **las 7 entidades son un borrador de Claude**, que Benja corrige antes del 25 de noviembre;
  - **"Temporizadores ×1,5" alarga solo el tiempo para responder;**
  - **menú de pausa con Esc**, sin paneles abiertos.
- **Validación:** todo el código se ejecutó en una copia aparte (`C:\dev\plan8`), con 446 pruebas OK, sin errores al correr, y cuatro capturas revisadas: `C:\dev\capturas\plan8_menu.png` (el menú con "Continuar: noche 2"), `plan8_tutorial.png` (el chat de León con el aviso que pide preguntar), `plan8_summary.png` (el resumen de la noche 1, con El Cuero y La Viuda) y `plan8_pause.png` (las opciones sobre la pausa). Después, un script aplicó el plan **tal como está escrito** a una copia limpia del último commit: los 27 conteos de pruebas coinciden, incluidas las fallas esperadas, los 208 bloques a reemplazar aparecen una sola vez, y el código resultante es idéntico al probado. Se validó dos veces: la primera encontró que dos borrados (la línea `END_PLAY_AGAIN` de `ui.csv` y el guion de `night_1.tres`) dejaban una línea en blanco de más, y se corrigió el plan.
- `docs/00_log.md`: S18 ✅ y S19 (ejecutar el Plan 8) como siguiente.

### Errores encontrados

- **En el código de prueba, antes de escribir el plan** (corregidos en la copia, no llegan al plan): una prueba comparaba una opacidad `float32` con `==`; una función devolvía un arreglo literal dentro de un `x if c else y`, que GDScript no tipa (se cambió por dos `return`); y dos pruebas inferían el tipo de un valor sin tipo (`var desk := game.prepare_night(…)`).
- **El arte de la alerta de las entradas parpadea 5 veces por segundo** (2 cuadros a 10 fps): "Reducir destellos" la deja fija en el cuadro de la alerta.

### Pendientes Código

- [x] **S18: escribir el Plan 8** (`docs/15`).
- [ ] **S19: ejecutar el Plan 8** (`docs/15`, 14 tareas).
- [ ] Planes 9 en adelante según `docs/00_log.md`.
- [ ] Plan 8 (al ejecutarlo): la noche 0, "Reducir destellos", "Temporizadores ×1,5", las entidades en `.tres` y el Night Number de `RequestManager` (ahora lo elige `GameState`) quedan resueltos; se marcan al cerrar S19.
- [ ] Registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 9: reemplazar los sonidos provisionales de `audio/sfx/` (con los mismos nombres) y, si hace falta, separar más canales que `Ambience` y `Effects`. Faltan sonidos para cuando llega un video y cuando se recibe, y los del menú.
- [ ] Cuando llegue el arte: el menú y el logo, las pantallas de victoria y derrota, el mixer, el celular, las barras de señal y los screamers (`docs/13`, `docs/14` y `docs/15`, "Fuera de este plan").
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si al probar se siente seco o lento: una demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron.
- [ ] Borrar `~/godot-games/spook-dial` y las copias `C:\dev\plan8` y `C:\dev\plan8_check` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **S19: autorizar los commits del Plan 8** y, después, **probar el juego de punta a punta** (`docs/04`, L, unos 25 minutos).
- [ ] **Corregir las 7 entidades** antes del congelamiento del contenido (25 de noviembre): después de S19 están en `data/entities/` (Inspector) y sus textos en `messages.csv` y `notebook.csv`. Son un borrador de Claude: las 3 de `docs/09` y El Cuero, La Viuda, El Basilisco y El Imbunche, nuevas. Cada una reparte sus características en categorías distintas y comparte una con otra entidad.
- [ ] **Corregir los textos nuevos del Plan 8** (en `ui.csv`): el aviso del tutorial (`TUTORIAL_*`), el menú (`MENU_*`), la pausa (`PAUSE_*`), las opciones (`OPTIONS_*`) y el resumen y la victoria (`END_TUTORIAL*`, `END_VICTORY*`, `END_NEW_PAGES`, `END_NO_NEW_PAGES`, `END_NEXT` y `END_MENU`); y los 7 señuelos nuevos (`DECOY_*`, en `messages.csv`).
- [ ] **Probar los screamers y el director** (`docs/04`, K, unos 20 minutos). El paso 6 (el susto guionado) pasa a la noche 0 al ejecutar el Plan 8.
- [ ] **Probar la identificación por preguntas** (`docs/04`, G, unos 10 minutos) y decir cómo se siente: tiempos, solicitudes por noche, la pista y el costo de preguntar.
- [ ] **Probar el mantenimiento** (`docs/04`, J), **la noche** (`docs/04`, I) y **el chat y el cuaderno** (`docs/04`, G y H). Si cambias un valor de `data/balance.tres` a propósito, avísale a Claude: `test_balance.gd` lo compara con `docs/02`.
- [ ] **Corregir los textos que escribió Claude en los planes anteriores** (la lista completa está en la Sesión 17).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara, y **probar el escalado a pantalla completa** (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`.** Para el Plan 8: el menú principal y el logo, y las pantallas de victoria y derrota (hoy son provisionales, hechas en Godot).
- [ ] Al probar con personas (semana 5): fijarse si notan que hay que preguntar, y si la noche de práctica es muy larga o muy corta (se ajusta en `data/nights/night_0.tres`, sin código).

---

## Sesión 17 y su continuación — 3 de noviembre de 2026 — Plan 7 ejecutado: screamers y director; la entidad se identifica preguntando

Ejecutado inline con `superpowers:executing-plans`, en Sonnet 5.5 con esfuerzo high, como proponía el registro. Se adelantó al 3 de noviembre, justo después de S16 (la fecha objetivo era del 17 al 19 de noviembre). Al empezar, Benja autorizó los 14 commits del plan, directo en `main`; no se hizo push.

### Realizado

- **Las 14 tareas de `docs/14`, con 373 pruebas OK y 0 fallidas** (`~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/run_tests.gd`), sin ningún `ERROR` ni aviso de recursos en uso al terminar. Coincidieron todos los conteos del plan, incluidas las fallas esperadas antes de cada implementación (326 → 328, 336, 340, 346, 350, 352, 354, 359, 359, 362, 363, 371 y 373).
  - **El director de ritmo (`PacingDirector`):** las solicitudes llegan en olas (2, 3, 3, 4 y 4 por noche) con un respiro de 25 s, se aprietan hacia las 06:00, un amigo herido las atrasa 10 s y nunca empieza una que no alcanza a terminar antes de las 06:00. `RequestManager` le pregunta en cada paso.
  - **Los screamers:** la cortina, la figura en la ventana, el celular, las luces, el cuaderno que se cierra de golpe, la mancha de tinta y el jumpscare (uno por noche desde la noche 2). Se anuncian con 1 s de señal previa (las luces parpadean y baja el sonido ambiente), solo se eligen si su objeto está a la vista, nunca empiezan en los últimos 5 s de una decisión ni durante Audio Sync, y cada uno resta Sanity (8, o 15 el jumpscare). El jumpscare tapa la pantalla 1,5 s y pausa la noche.
  - **Las alucinaciones:** con Sanity bajo 50, suenan golpes, pasos, susurros, rasguños, la estática y el celular a un lado de la pantalla, más seguidos y más fuertes mientras más baja. No restan Sanity y no suenan durante Audio Sync.
  - **El susto guionado:** a los 60 s de la noche 1, sin solicitudes, llega el jumpscare. Después, Gonzalo escribe "Todo bien hermano??…", su entrada parpadea, Matías responde con un botón y Gonzalo lo manda a usar el celular, cuyo borde parpadea hasta que lo abre. El chat es un dato de la noche (`NightData.scripted_chat`): se puede mover a la noche 0 en el Inspector.
  - **Datos y sonido:** los valores del director, de los screamers y de las alucinaciones están en `data/balance.tres`; las olas, los screamers de cada noche y el guion, en `data/nights/night_N.tres`. Hay 12 sonidos provisionales nuevos en `audio/sfx/` (los 7 del Plan 6 salen idénticos) y el ambiente del cuarto suena siempre. La figura de la ventana empieza escondida.
  - **Interfaz:** el cuaderno se cierra de golpe o se mancha de tinta (`InkBlot`), el chat tiene el botón de la respuesta guionada (`ScriptReply`), el contorno de un objeto puede parpadear (`ClickableSprite.blinking`) y el ejecutor de pruebas espera 0,2 s antes de salir.
  - Todos los commits están en `main` (de `75b4e13` a `3b4884a`, uno por tarea), más el de cierre.
- **Capturas revisadas a ojo** (`test/capture_screamers.gd`, en `C:\dev\capturas\`: `window.png`, `ink.png`, `jumpscare.png`, `script.png` y `script_phone.png`). Las cinco coinciden con lo que describe el plan: la figura con ojos rojos tapando la luna, la mancha de tinta sobre la página de El Trauco, el jumpscare (silueta a ×2 sobre gris teñido de rojo), el chat de Gonzalo con el botón de Matías y el celular con su contorno amarillo. Contra las capturas de la sesión 16: `jumpscare.png` y `script.png` salen idénticas píxel a píxel y `window.png` difiere en 3 píxeles; en `ink.png` y `script_phone.png` cambia la posición del escenario, porque la cámara sigue al mouse (la zona del cuaderno de `ink.png` difiere en un 0,3 %), y la hora del celular marca 00:58 en lugar de 00:57.
- **`docs/04`:** se agregó la sección **K** (probar los screamers y el director) y su fila en el índice. `docs/06` (Plan 7 ejecutado), `docs/02` (modelo de datos) y `docs/00_log.md` (S17 ✅, S18 siguiente) quedaron al día.

### Errores encontrados

- **Ninguno en el plan:** todos los bloques a reemplazar aparecieron una sola vez y no hubo que corregir código.
- **Dos diferencias de forma con el plan, sin efecto en el comportamiento:** en `scripts/desk/clickable_sprite.gd` se dejó una línea en blanco entre la propiedad `hovered` y el comentario de `blinking` (el plan las deja pegadas), y en `NightManager.advance()` el `return` de `if delta <= 0.0:` se escribió dentro del mismo reemplazo en lugar de conservar el original.
- **Avisos que no son errores:** al verificar que las pruebas nuevas fallan antes de implementar (Tareas 12 y 13), Godot avisó `2 resources still in use at exit`: es de las pruebas que abortan con el escritorio a medio liberar. Con el código implementado, las corridas terminan limpias.

### Pendientes Código

- [x] **S16: escribir el Plan 7 (screamers y director).**
- [x] **S17: ejecutar el Plan 7** (`docs/14`, 14 tareas).
- [ ] **S18: escribir el Plan 8** (`docs/00_log.md`): la noche 0 (tutorial, decisión de Benja): qué enseña y cuánto dura, las 5 noches como datos, las 7 entidades, el menú, el guardado, el resumen entre noches y las opciones. El susto guionado y su chat se mueven de la noche 1 a la 0 en el Inspector (grupo **Guion**), sin código.
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager` (hoy en 3).
- [ ] Planes 8 y 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos (también el de `phone.csv`).
- [ ] Plan 8: "Reducir destellos" debe apagar el parpadeo de las entradas y de los LED del mixer, y suavizar la señal previa, el apagón de las luces y los parpadeos rojos del jumpscare (Plan 7); decidir con Benja si "Temporizadores ×1,5" alarga también los plazos de los videos (el margen de justicia de los screamers no cambia).
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 9: reemplazar los sonidos provisionales de `audio/sfx/` (con los mismos nombres, también los del Plan 7) y ponerlos en sus buses (hoy todos van a Master). Faltan sonidos para cuando llega un video y cuando se recibe (`docs/13`, "Fuera de este plan").
- [ ] Cuando llegue el arte: reemplazar el dibujo provisional del mixer y del celular, las barras de señal de las entradas y, desde el Plan 7, los screamers (el jumpscare de `Overlay/Jumpscare`, `ink_blot.gd`), la cortina (animación `scare` en lugar del `skew`) y las luces (`Darkness`) (`docs/13` y `docs/14`, "Fuera de este plan").
- [ ] Si en las pruebas con personas los videos y las interferencias se juntan con las olas de solicitudes: el director no los mueve hoy, y habría que ajustarlo (`docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte (correr el temporizador unos píxeles, o el ícono en el arte).
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si Benja quiere ajustarlos en el Inspector: pasar `QUESTION_COST` y `THINKING_TIME` a `BalanceData`.
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar los screamers y el director** (`docs/04`, K, unos 20 minutos). Para ver las alucinaciones sin esperar, hay que subir **Hallucination Start** a 100 y bajar **Hallucination Slowest** a 10 en `data/balance.tres`, y dejar 50 y 40 al terminar (si no, `test_balance.gd` falla).
- [ ] **Revisar las propuestas del susto guionado** (en `data/nights/night_1.tres`, grupo **Guion**): que sea un jumpscare, a los 60 s, y que el chat lo escriba Gonzalo.
- [ ] **Para el Plan 8 (S18): qué enseña la noche 0 y cuánto dura**, además de las 7 entidades.
- [ ] **Probar el mantenimiento** (`docs/04`, J, unos 20 minutos): la señal, Audio Sync, los videos y el celular.
- [ ] **Probar la noche** (`docs/04`, I, unos 15 minutos). Si cambias un valor de `data/balance.tres` a propósito, avísale a Claude: `test_balance.gd` lo compara con `docs/02`.
- [ ] **Probar el chat y el cuaderno con el estilo nuevo** (`docs/04`, G y H, unos 20 minutos). En la noche 3, si el mensaje inicial no trae lo que decide la regla, pregunta: así está diseñada.
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] **Corregir los textos que escribió Claude:**
  - `messages.csv`: el lugar, las características, las observaciones, los señuelos, las respuestas "nada", la decisión del amigo, las reacciones y las 2 reacciones de un amigo herido;
  - `notebook.csv`: el folclore, las acciones, las preguntas y las reglas de El Trauco;
  - `ui.csv`: el aviso de daño (`CHAT_DAMAGE`), `PC_VIDEOS`, `ENTRY_STUNNED` y los textos de la pantalla final (`END_*`). Conserva los marcadores entre llaves, como `{friend}`;
  - del Plan 6: en `messages.csv`, el aviso del video (`FRIEND_VIDEO_SENT`); en `ui.csv`, los avisos de videos y señal (`CHAT_VIDEO_*`, `CHAT_SIGNAL_*` y `CHAT_OFFLINE`), el botón «Sincronizar» (`CHAT_SYNC`), las entradas (`ENTRY_VIDEO` y `ENTRY_OFFLINE`), la descarga (`DOWNLOAD_*`), el mixer (`MIXER_*`) y `END_CHOSEN_OFFLINE`; y todo `phone.csv`: las 12 publicaciones y el nombre de la red social, "copuchas";
  - el chat guionado del Plan 7 (`SCRIPT_SCARE_*`, en `messages.csv`) son tus textos, copiados tal cual: ajústalos si quieres.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`.** Benja avisa cuando una pieza esté lista y se integra en una sesión aparte. Lo más urgente:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres` los recibe;
  - para el chat, ahora es opcional: el estilo de terminal ya está hecho en Godot, y el arte de burbujas, botones y pestañas puede reemplazarlo;
  - **para el Plan 5, que hoy usa piezas provisionales:** el celular sin la hora y una tira de dígitos LCD "0123456789:", los diales rediseñados (manómetro con ícono y LED) y las pantallas de victoria y derrota. Opcional: las marcas de vida de las entradas;
  - **para el Plan 6, que hoy los dibuja provisionales en Godot:** el mixer visto desde arriba (440×430, o 220×215 a ×2), el celular ampliado (260×520, o 130×260 a ×2) y las barras de señal de las entradas (`docs/06` §3 y `docs/03` §6);
  - **para el Plan 7, que hoy usa la figura de la ventana y dibujos de Godot:** los screamers (manos o un rostro que tapan la pantalla, 1 o 2 jumpscares y la mancha de tinta), la animación `scare` de las cortinas y las luces (`pcLightOver`, `pcLightUnder` y `pcDesklight`) como archivos aparte (`arte_pendiente.md` §3).
- [ ] Al probar con personas (semana 5): fijarse si notan que en la noche 3 hay que preguntar. Si no, una ayuda posible es marcar en el cuaderno qué observaciones ya contó el amigo (iría a la lista de `docs/05`).

### Continuación: la entidad se identifica preguntando (cambio de Benja)

Al terminar el Plan 7, Benja pidió un cambio de mecánica: la identificación era demasiado breve y obligaba a exponer toda la información de entrada. Quería que el amigo empezara con algo simple ("Mati, ayuda!!", "¿Estás ahí?"), quizá con una pista opcional, y que el jugador tuviera que hacer las preguntas correctas hasta dar con la entidad, con más tiempo y con las preguntas y los mensajes bien manejados (a cargo de Claude). Claude lo juzgó realizable en la misma sesión (Sonnet 5.5, esfuerzo xhigh) y lo hizo sin un plan aparte, con pruebas primero. **Quedó sin commit: Claude pregunta a Benja antes** (la autorización de los 14 commits del Plan 7 no cubre este cambio).

#### Realizado

- **El mensaje inicial es corto:** un saludo al azar (6 en `data/catalog.tres`, `greeting_keys`, con sus textos `FIRST_CALL_*` en `messages.csv`), el lugar y, con la probabilidad de la noche, una **pista**: una de las 2 características, clickeable. Antes traía las 2 características camufladas y hasta todas las observaciones.
- **Todo lo demás se pregunta:** las características, los señuelos y las observaciones salen solo al preguntar su categoría. La respuesta repite lo de esa categoría (también la pista); repetir la pregunta tira la estática de nuevo, así que sigue sirviendo para recuperar una frase tapada. No cambió la regla de los 5 s ni el resto de la estática.
- **Datos nuevos:**
  - `NightData.first_hint_chance` (probabilidad de pista) y `decoys_per_request` (antes `decoys_in_first_message`); se quitó `first_message_observations`;
  - `BalanceData.question_cost` (5 s, grupo **Identificación**): lo que cuesta una pregunta, ahora ajustable en el Inspector;
  - `ContentCatalog.greeting_keys`; el validador avisa si no hay saludos o si falta un texto.
- **Equilibrio (valores iniciales, sin probar):** el jugador atiende un chat a la vez, así que lo que importa es cuánta atención pide cada solicitud. Antes pedía unos 10 a 15 s; ahora unos 25 a 40 s. Para mantener más o menos la carga de cada noche:

  | | N1 | N2 | N3 | N4 | N5 |
  | --- | --- | --- | --- | --- | --- |
  | Tiempo para responder (antes) | 90 (45) | 80 (40) | 75 (35) | 70 (32) | 65 (30) |
  | Solicitudes por noche (antes) | 4 (6) | 6 (9) | 7 (12) | 8 (15) | 10 (18) |
  | Probabilidad de pista inicial | 100 % | 75 % | 50 % | 35 % | 20 % |

  Las solicitudes simultáneas, las olas, los señuelos, los videos y los screamers no cambiaron.
- **Pruebas: de 373 a 382 OK, 0 fallidas.** Se escribieron antes que el código (hubo 148 fallas esperadas al cambiar el catálogo de pruebas). Nuevas: la pista opcional, el saludo del catálogo, el costo de preguntar, el mensaje inicial con y sin pista, el validador de saludos, los valores reales de cada noche y una de punta a punta (`test_la_entidad_se_identifica_preguntando`). `test_text_csv.gd` vigila que cada fila de los CSV tenga 3 columnas.
- **Capturas:** `test/capture_chat.gd` se adaptó al flujo nuevo. La captura `C:\dev\capturas\chat_preguntas.png` muestra el saludo, el lugar y la pista en el mensaje inicial, y después las respuestas a "¿Qué ves?" y "¿Cómo está el ambiente?" con sus frases clickeables.
- **Documentos al día:** `docs/02` (§1, §2, §3, §6, §9, §10), `spook_dial_design.md` (§8.1, §8.3 y §8.4), `CLAUDE.md` (decisión nueva del 03-11-2026 y dos filas del 26-10 ajustadas), `docs/04` (sección G y cómo ajustarlo) y `docs/00_log.md`.

#### Errores encontrados

- **Una coma sin comillas cortaba un saludo:** `¡Mati, ayuda!!` salía como `¡Mati`. Se vio al imprimir una solicitud con los textos reales (las pruebas con claves falsas no lo notaban). Se corrigió con comillas y se agregó `test_text_csv.gd`, que revisa todos los CSV; los demás estaban bien.
- **Una prueba comparaba frases clickeables con claves sin asteriscos**, que el `TranslationServer` real no vuelve clickeables. Se cambió a comparar el texto.
- **El equilibrio es una estimación.** Cambiar la carga de cada solicitud mueve todos los números de la noche; no se pudo jugar. Hay que probarlo (ver Pendientes).

#### Pendientes Código (nuevos)

- [ ] **Plan 8 (S18): la noche 0 (tutorial) tiene que enseñar a preguntar** (qué categoría pregunta cada cosa, que cuesta tiempo y que la estática se recupera repitiendo). Con el tutorial, la noche 1 puede suponer que ya se sabe.
- [ ] Si al probar se siente seco o lento: una pequeña demora de "escribiendo…" en las respuestas del amigo, y marcar en el chat qué categorías ya se preguntaron (hoy cada botón siempre se ve igual).
- [ ] Con las 7 entidades (Plan 8): revisar que el contenido haga importar las preguntas (ver Pendientes Externos) y, si conviene, que el validador avise cuando una entidad tenga todas sus características en una sola categoría.

#### Pendientes Externos (nuevos)

- [ ] **Probar la identificación por preguntas** (`docs/04`, G, unos 10 minutos) y decir cómo se siente: tiempos, cantidad de solicitudes por noche, qué tan seguido llega la pista y el costo de preguntar (todo se ajusta en el Inspector; `docs/04`, G, "Para ajustar").
- [ ] **Corregir los 6 saludos** (`FIRST_CALL_*` en `messages.csv`): son borradores de Claude, en primera persona y cortos.
- [ ] **Al diseñar las 7 entidades:** reparte las características en categorías distintas (Vista, Sonido, Ambiente, Rastro) y procura que lo que decide las reglas (las observaciones) esté en otra categoría que las características. Así la pregunta correcta cambia según el caso, y preguntarlo todo cuesta caro.

---

## Sesión 16 — 2 de noviembre de 2026 — Plan 7 escrito: screamers y director

Benja pidió escribir el Plan 7 con `superpowers:writing-plans`. Se escribió en Opus 5.5 con esfuerzo high, justo después de S15 (la fecha objetivo era el 16 de noviembre). Benja todavía no había probado el mantenimiento (`docs/04`, J), así que no hubo notas de prueba que meter al plan.

### Realizado

- **Nuevo `docs/14_plan_screamers_director.md`:** el Plan 7 en 14 tareas con código completo. Lleva las pruebas de 326 a 373:
  - lógica pura en `scripts/core/`: el director de ritmo (`PacingDirector`: cuándo llega cada solicitud y cada screamer), qué screamer toca y si es justo (`Screamer`), las alucinaciones (`HallucinationClock`) y el chat guionado (`ChatScript`). `NightState` baja Sanity de golpe y `NightManager` pausa la noche durante el jumpscare;
  - datos: los valores del director, de los screamers y de las alucinaciones en `BalanceData`; las olas, los screamers de cada noche y el guion en `NightData`; los tipos de screamer (`ScareKind`) y el chat guionado (`ChatScriptData` y `ChatLineData`). La noche 1 recibe el susto guionado y el chat de Gonzalo, con tus textos tal cual;
  - `ScreamerManager`, un nodo nuevo del escritorio: la señal previa (las luces parpadean y baja el sonido ambiente), los 7 screamers (la cortina, la figura en la ventana, el celular, las luces, el golpe del cuaderno, la mancha de tinta y el jumpscare), las alucinaciones a un lado de la pantalla y el chat que sigue al susto guionado;
  - la interfaz: el cuaderno que se cierra de golpe o se mancha de tinta, el botón de la respuesta de Matías en el chat, la entrada que avisa mientras el amigo espera esa respuesta, el contorno del celular que parpadea, el sonido ambiente del cuarto, la oscuridad de las luces, la pantalla del jumpscare y la figura de la ventana escondida;
  - 12 sonidos provisionales nuevos, que genera `tools/make_placeholder_sounds.py`: el ambiente, uno por screamer y cuatro alucinaciones (los 7 del Plan 6 salen idénticos);
  - la sección K de `docs/04` (probar los screamers y el director), que se aplica al ejecutar el plan.
- **Decisiones de Benja** (en `CLAUDE.md`, el diseño v2 §5, §10.2, §11 y §14, `docs/02` §2 y §6, `docs/05` y `docs/06`):
  - **olas con respiro:** las solicitudes llegan en grupos y, después de cada uno, hay unos 25 s sin solicitudes nuevas; se aprietan hacia las 06:00, y un amigo herido atrasa las que faltan;
  - **los screamers llegan en cualquier momento**, solo con las reglas de justicia;
  - **alucinaciones del cuarto y del juego:** golpes, pasos, susurros y rasguños, y también la estática y el celular; no restan Sanity y no suenan durante Audio Sync;
  - **la figura de la ventana, escondida:** aparece al asustar y, a ×2, es el jumpscare provisional;
  - **noche 0 (tutorial):** una noche nueva antes de la 1, que se diseña en el Plan 8. El susto guionado y su chat son datos de una noche: mientras no exista la noche 0, van en la 1;
  - **el chat guionado tras el susto:** Benja escribió los tres mensajes; Matías responde con un botón, y después el borde del celular parpadea hasta que lo abre. Más adelante quiere una progresión guionada entre los amigos: quedó en `docs/05` (#20, después de la v1), y los chats guionados ya son datos.
- **Propuestas de Claude, que Benja puede cambiar en el Inspector** (`data/nights/night_1.tres`, grupo **Guion**): el susto guionado es el jumpscare (por "te escuché gritar"), llega a los 60 s y el chat lo escribe Gonzalo. También los valores nuevos de `docs/02` §6: olas de 2, 3, 3, 4 y 4 solicitudes; 0, 3, 4, 5 y 6 screamers por noche; al menos 25 s entre dos screamers y ninguno en los primeros 30 s; ningún screamer durante una ronda de Audio Sync; alucinaciones con Sanity bajo 50.
- **El plan se verificó en Godot 4.7.2:**
  - todo su código se ejecutó en una copia aparte, con 373 pruebas OK, sin errores al correr, y cinco capturas revisadas: `C:\dev\capturas\plan7_window.png` (la figura en la ventana), `plan7_ink.png` (la mancha de tinta en la página de El Trauco), `plan7_jumpscare.png`, `plan7_script.png` (el chat de Gonzalo con el botón de Matías) y `plan7_script_phone.png` (el celular con su contorno encendido);
  - después, un script aplicó el plan **tal como está escrito** a una copia limpia: los 27 conteos de pruebas coinciden, incluidas las fallas esperadas, todos los bloques a reemplazar aparecen una sola vez, y el código resultante es idéntico al probado, también los 19 sonidos. Se validó dos veces, la segunda con el plan final;
  - las copias ya se borraron.
- El código del plan lo armó un script que toma los cambios de cada tarea de los commits de la copia de trabajo, así que sus tabuladores son los del código probado.
- `docs/06`: el Plan 7 queda escrito, y el Plan 8 incluye la noche 0. `arte_pendiente.md` §3: qué usa hoy cada screamer. `docs/00_log.md`: S16 ✅ y S17 ▶.

### Errores encontrados

- **Al revisar las capturas** (antes de armar el plan): la mancha de tinta tapaba solo el centro de la página y las reglas seguían legibles, la silueta del jumpscare casi no se veía sobre negro, y la captura del chat salía antes de que el mensaje terminara de escribirse. Se corrigieron: tres manchas, una sobre otra; un destello gris detrás de la silueta; y 1,5 s de espera en la captura.
- **A veces, al terminar las pruebas, Godot avisaba `2 resources still in use at exit`:** los sonidos que las pruebas dejan sonando (el ambiente y los screamers) se liberan en el hilo de audio, y el ejecutor salía antes. Ahora espera 0,2 s antes de salir (Tarea 12): 6 corridas seguidas salieron limpias.
- **Errores de Claude, sin efecto en el plan:** al escribir el código en la copia de trabajo, una prueba del chat guionado sumaba tiempos que no dan exacto en coma flotante (2,4 + 0,1), quedó un contador viejo en `RequestManager`, y un `if` en línea no servía para un arreglo con tipo. Una prueba nueva pasaba antes de implementar su código; se cambió para que falle primero. Todo se corrigió antes de armar el plan.

### Pendientes Código

- [x] **S16: escribir el Plan 7 (screamers y director).**
- [ ] **S17: ejecutar el Plan 7** (`docs/14`, 14 tareas), con Sonnet 5.5 en esfuerzo high y Godot cerrado (`docs/00_log.md`).
- [ ] Plan 8 (S18): la noche 0 (tutorial, decisión de Benja): qué enseña y cuánto dura. El susto guionado y su chat se mueven de la noche 1 a la 0 en el Inspector (grupo **Guion**), sin código.
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 8 y 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos (desde el Plan 6, también el de `phone.csv`).
- [ ] Plan 8: "Reducir destellos" debe apagar el parpadeo de las entradas y de los LED del mixer, y suavizar la señal previa, el apagón de las luces y los parpadeos rojos del jumpscare (Plan 7); decidir con Benja si "Temporizadores ×1,5" alarga también los plazos de los videos.
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 9: reemplazar los sonidos provisionales de `audio/sfx/` (con los mismos nombres, también los del Plan 7) y ponerlos en sus buses (hoy todos van a Master). Faltan sonidos para cuando llega un video y cuando se recibe (`docs/13`, "Fuera de este plan").
- [ ] Cuando llegue el arte: reemplazar el dibujo provisional del mixer y del celular, las barras de señal de las entradas y, desde el Plan 7, los screamers, la cortina y las luces (`docs/13` y `docs/14`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte (correr el temporizador unos píxeles, o el ícono en el arte).
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si Benja quiere ajustarlos en el Inspector: pasar `QUESTION_COST` y `THINKING_TIME` a `BalanceData` (`FIRST_REQUEST_DELAY` pasa con el Plan 7).
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Después de S17: probar los screamers y el director** (`docs/04`, K, unos 20 minutos).
- [ ] **Revisar las propuestas del susto guionado** (después de S17, en `data/nights/night_1.tres`, grupo **Guion**): que sea un jumpscare, a los 60 s, y que el chat lo escriba Gonzalo.
- [ ] **Para el Plan 8 (S18): qué enseña la noche 0 y cuánto dura**, además de las 7 entidades.
- [ ] **Probar el mantenimiento** (`docs/04`, J, unos 20 minutos): la señal, Audio Sync, los videos y el celular.
- [ ] **Probar la noche** (`docs/04`, I, unos 15 minutos). Si cambias un valor de `data/balance.tres` a propósito, avísale a Claude: `test_balance.gd` lo compara con `docs/02`.
- [ ] **Probar el chat y el cuaderno con el estilo nuevo** (`docs/04`, G y H, unos 20 minutos). En la noche 3, si el mensaje inicial no trae lo que decide la regla, pregunta: así está diseñada.
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] **Corregir los textos que escribió Claude:**
  - `messages.csv`: el lugar, las características, las observaciones, los señuelos, las respuestas "nada", la decisión del amigo, las reacciones y las 2 reacciones de un amigo herido;
  - `notebook.csv`: el folclore, las acciones, las preguntas y las reglas de El Trauco;
  - `ui.csv`: el aviso de daño (`CHAT_DAMAGE`), `PC_VIDEOS`, `ENTRY_STUNNED` y los textos de la pantalla final (`END_*`). Conserva los marcadores entre llaves, como `{friend}`;
  - del Plan 6: en `messages.csv`, el aviso del video (`FRIEND_VIDEO_SENT`); en `ui.csv`, los avisos de videos y señal (`CHAT_VIDEO_*`, `CHAT_SIGNAL_*` y `CHAT_OFFLINE`), el botón «Sincronizar» (`CHAT_SYNC`), las entradas (`ENTRY_VIDEO` y `ENTRY_OFFLINE`), la descarga (`DOWNLOAD_*`), el mixer (`MIXER_*`) y `END_CHOSEN_OFFLINE`; y todo `phone.csv`: las 12 publicaciones y el nombre de la red social, "copuchas";
  - el chat guionado del Plan 7 (`SCRIPT_SCARE_*`, en `messages.csv`) son tus textos, copiados tal cual: ajústalos si quieres.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`.** Benja avisa cuando una pieza esté lista y se integra en una sesión aparte. Lo más urgente:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres` los recibe;
  - para el chat, ahora es opcional: el estilo de terminal ya está hecho en Godot, y el arte de burbujas, botones y pestañas puede reemplazarlo;
  - **para el Plan 5, que hoy usa piezas provisionales:** el celular sin la hora y una tira de dígitos LCD "0123456789:", los diales rediseñados (manómetro con ícono y LED) y las pantallas de victoria y derrota. Opcional: las marcas de vida de las entradas;
  - **para el Plan 6, que hoy los dibuja provisionales en Godot:** el mixer visto desde arriba (440×430, o 220×215 a ×2), el celular ampliado (260×520, o 130×260 a ×2) y las barras de señal de las entradas (`docs/06` §3 y `docs/03` §6);
  - **para el Plan 7, que hoy usa la figura de la ventana y dibujos de Godot:** los screamers (manos o un rostro que tapan la pantalla, 1 o 2 jumpscares y la mancha de tinta), la animación `scare` de las cortinas y las luces (`pcLightOver`, `pcLightUnder` y `pcDesklight`) como archivos aparte (`arte_pendiente.md` §3).
- [ ] Al probar con personas (semana 5): fijarse si notan que en la noche 3 hay que preguntar. Si no, una ayuda posible es marcar en el cuaderno qué observaciones ya contó el amigo (iría a la lista de `docs/05`).

---

## Sesión 15 — 2 de noviembre de 2026 — Plan 6 ejecutado: mantenimiento

Ejecutado inline con `superpowers:executing-plans`, en Opus 5.5 (el registro proponía Sonnet 5.5 · high). Se adelantó al 2 de noviembre, justo después de S14 (la fecha objetivo era del 13 al 15 de noviembre). Al empezar, Benja autorizó todos los commits del plan en `main` y el push al terminar.

### Realizado

- **Las 17 tareas de `docs/13`, con 326 pruebas OK y 0 fallidas** (`~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/run_tests.gd`), sin errores al correr. Coincidieron todos los conteos del plan, incluidas las fallas esperadas (251 → 252, 255, 259, 264, 269, 276, 283, 289, 294, 302, 303, 312, 314, 319, 323 y 326).
  - El código se copió de los bloques del plan con un script, para conservar sus tabuladores. Antes de tocar el proyecto, el mismo script aplicó el plan completo a una copia limpia del último commit, y cada texto a reemplazar aparecía una sola vez. El código final es idéntico al de esa copia, salvo una línea en blanco (ver "Errores encontrados"), y los 7 sonidos generados también son idénticos.
  - **La señal:** cada amigo pierde señal a su propio ritmo, y las interferencias le quitan 40 de golpe. Se anuncian 3 s antes: su entrada titila y suena estática. El dial de Connection es el promedio de las tres señales.
  - **Un amigo sin señal:** su mensaje llega tapado entero y no lee las preguntas ni las respuestas. Si se le acaba el tiempo, elige al azar una de las 3 acciones que no son la correcta, y esa decisión no baja Trust. Mientras haya amigos sin señal, Trust baja 1 punto cada 4 s por cada uno. La pantalla final dice si el amigo decidió sin señal.
  - **Avisos en el chat:** el amigo avisa que mandó un video, y el juego avisa, centrado, si el video se recibió (en verde) o se perdió (en rojo), y si el amigo se quedó sin señal (en rojo) o volvió a conectarse (en verde).
  - **Las entradas del PC:** 5 barras de señal, el parpadeo de una interferencia, "Sin señal" en gris y "Video 15" mientras un video espera su descarga.
  - **Los videos se descargan en el chat,** manteniendo presionada su barra, que aparece sobre la de identificación: 15 s para empezar, 20 s para terminar y 10 s de descarga (15 s con la señal bajo 50; sin señal no avanza).
  - **Audio Sync en el mixer** (`scenes/ui/mixer_view.tscn`, provisional): la vista desde arriba, con los dos VU-metros azules, las luces del ritmo y un fader por amigo. Una base marca el tiempo, el amigo aplaude un ritmo de 4 u 8 aplausos y Matías lo repite con la barra espaciadora o con clics. Si sale bien, la señal vuelve a 100. El botón «Sincronizar» del chat abre el mixer en el canal de ese amigo, con la ronda empezada. En la noche 1, el mixer dice que la señal está estable y el botón no aparece.
  - **El celular** (`scenes/ui/phone_view.tscn`, provisional): un feed de 12 publicaciones que se repite sin fin y se scrollea con la rueda o con el touchpad. Mientras se scrollea, Sanity sube 4 por segundo. Las publicaciones son datos (`PhonePostData`, en `data/catalog.tres`).
  - **El mixer y el celular son modos exclusivos:** se abren sin paneles y se cierran con clic derecho, con `Esc`, con un clic fuera o al terminar la noche.
  - **7 sonidos provisionales** en `audio/sfx/`, generados por `tools/make_placeholder_sounds.py`.
- **Textos nuevos**, borradores reales que tú corriges: en `messages.csv`, `FRIEND_VIDEO_SENT`; en `ui.csv`, `CHAT_VIDEO_*`, `CHAT_SIGNAL_*`, `CHAT_OFFLINE`, `CHAT_SYNC`, `ENTRY_VIDEO`, `ENTRY_OFFLINE`, `DOWNLOAD_*`, `MIXER_*` y `END_CHOSEN_OFFLINE`; y el nuevo `data/text/phone.csv`, con las 12 publicaciones y el nombre de la red social, "copuchas".
- **Capturas revisadas** (`C:\dev\capturas\mixer.png`, `download.png` y `phone.png`), idénticas byte a byte a las que tomó S14 al validar el plan. Se cumple todo lo que pide el plan:
  - en el mixer: "TÚ" y "GONZALO" bajo los VU-metros, los aplausos en azul, León en 72, Gonzalo elegido en 18 y Agustín en 0 y en rojo, "ESCUCHA A GONZALO" y la ayuda. En el PC, León tiene 4 barras, Gonzalo 1 y Agustín ninguna, con "Sin señal";
  - en la descarga: el mensaje de León, la barra verde con "▼ DESCARGANDO 39 % · 17", el botón "SINCRONIZAR" y la pestaña "AGUSTÍN 31 •". En el PC, "Video 17" en León y "31" en Agustín;
  - en el celular: "02:07", la señal, la batería, "copuchas" en naranja y las publicaciones (autor, paisaje, "♥" con su número y el texto en dos líneas), sin salirse de la pantalla.
- `docs/04`: nueva sección **J** (probar el mantenimiento) y arreglos en C, G, H e I, que hablaban de "Clic en Mixer" y de videos que llegaban solos. `docs/06`: el Plan 6 queda ejecutado. `docs/02` §10: `PhonePostData` y los valores nuevos de `BalanceData`. `docs/00_log.md`: S15 ✅ y S16 ▶.
- 17 commits en `main` (uno por tarea), subidos a GitHub al terminar.

### Errores encontrados

- **El plan se aplicó tal como está escrito, con un solo cambio cosmético:** en la Tarea 1, el bloque nuevo de `test/test_balance.gd` dejaba una sola línea en blanco antes de la función siguiente, y el resto del archivo usa dos. Se agregó la que faltaba.
- **En la Tarea 13, el primer import muestra `Cannot open file 'res://data/text/phone.es.translation'`:** `project.godot` ya registra la traducción, y es ese mismo import el que la crea. No es un error del código: el filtro del plan (`SCRIPT|Parse`) no lo muestra, y un segundo import y las pruebas salen sin errores.
- **Errores de Claude, sin efecto en el juego:** el script que comparaba los conteos falló una vez aunque el conteo coincidía, porque el Godot de Windows termina sus líneas con `\r`; se corrigió y la Tarea 2 siguió desde su paso 3. Al actualizar `docs/00_log.md` quedaron unas filas de la tabla vieja de S15, que se quitaron antes del commit.
- **Ya conocido:** en una entrada del PC en alerta, los segundos tocan el ícono ⚠ del arte. Se ve otra vez en `phone.png` ("Video 16").

### Pendientes Código

- [x] **S15: ejecutar el Plan 6.**
- [ ] **S16: escribir el Plan 7 (screamers y director)**, con Opus 5.5 en esfuerzo high (`docs/00_log.md`). El director también puede decidir cuándo llegan los videos y las interferencias, que hoy se reparten parejo en la noche (`docs/13`, "Fuera de este plan").
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 7 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos (desde el Plan 6, también el de `phone.csv`).
- [ ] Plan 8: "Reducir destellos" debe apagar el parpadeo de las entradas y de los LED del mixer; decidir con Benja si "Temporizadores ×1,5" alarga también los plazos de los videos.
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 9: reemplazar los sonidos provisionales de `audio/sfx/` (con los mismos nombres) y ponerlos en sus buses (hoy todos van a Master). Faltan sonidos para cuando llega un video y cuando se recibe (`docs/13`, "Fuera de este plan").
- [ ] Cuando llegue el arte: reemplazar el dibujo provisional del mixer y del celular, y las barras de señal de las entradas (`docs/13`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte (correr el temporizador unos píxeles, o el ícono en el arte).
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si Benja quiere ajustarlos en el Inspector: pasar `QUESTION_COST`, `THINKING_TIME` y `FIRST_REQUEST_DELAY` a `BalanceData` (`docs/12`, "Fuera de este plan").
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar el mantenimiento** (`docs/04`, J, unos 20 minutos): la señal, Audio Sync, los videos y el celular.
- [ ] **Probar la noche** (`docs/04`, I, unos 15 minutos). Si cambias un valor de `data/balance.tres` a propósito, avísale a Claude: `test_balance.gd` lo compara con `docs/02`.
- [ ] **Probar el chat y el cuaderno con el estilo nuevo** (`docs/04`, G y H, unos 20 minutos). En la noche 3, si el mensaje inicial no trae lo que decide la regla, pregunta: así está diseñada.
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] **Corregir los textos que escribió Claude:**
  - `messages.csv`: el lugar, las características, las observaciones, los señuelos, las respuestas "nada", la decisión del amigo, las reacciones y las 2 reacciones de un amigo herido;
  - `notebook.csv`: el folclore, las acciones, las preguntas y las reglas de El Trauco;
  - `ui.csv`: el aviso de daño (`CHAT_DAMAGE`), `PC_VIDEOS`, `ENTRY_STUNNED` y los textos de la pantalla final (`END_*`). Conserva los marcadores entre llaves, como `{friend}`;
  - **del Plan 6 (S15):** en `messages.csv`, el aviso del video (`FRIEND_VIDEO_SENT`); en `ui.csv`, los avisos de videos y señal (`CHAT_VIDEO_*`, `CHAT_SIGNAL_*` y `CHAT_OFFLINE`), el botón «Sincronizar» (`CHAT_SYNC`), las entradas (`ENTRY_VIDEO` y `ENTRY_OFFLINE`), la descarga (`DOWNLOAD_*`), el mixer (`MIXER_*`) y `END_CHOSEN_OFFLINE`; y todo `phone.csv`: las 12 publicaciones y el nombre de la red social, "copuchas".
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`** (desde el 2 de noviembre). Benja avisa cuando una pieza esté lista y se integra en una sesión aparte. Lo más urgente, para los planes 4 a 7:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres` los recibe;
  - para el chat, ahora es opcional: el estilo de terminal ya está hecho en Godot, y el arte de burbujas, botones y pestañas puede reemplazarlo;
  - **para el Plan 5, que hoy usa piezas provisionales:** el celular sin la hora y una tira de dígitos LCD "0123456789:", los diales rediseñados (manómetro con ícono y LED) y las pantallas de victoria y derrota. Opcional: las marcas de vida de las entradas;
  - **para el Plan 6, que hoy los dibuja provisionales en Godot (decisión de Benja, sesión 14):** el mixer visto desde arriba (el cuerpo, los dos VU-metros azules, la perilla de un fader, los LED y una fila de luces para el ritmo; 440×430, o 220×215 a ×2), el celular ampliado con unas 12 publicaciones o con la animación del scroll (260×520, o 130×260 a ×2) y las barras de señal de las entradas (`docs/06` §3 y `docs/03` §6);
  - para el Plan 7 (S16): los screamers y las luces (`pcLightOver`, `pcLightUnder` y `pcDesklight`) como archivos aparte (`docs/06` §3).
- [ ] Al probar con personas (semana 5): fijarse si notan que en la noche 3 hay que preguntar. Si no, una ayuda posible es marcar en el cuaderno qué observaciones ya contó el amigo (iría a la lista de `docs/05`).

---

## Sesión 14 — 31 de octubre al 2 de noviembre de 2026 — Plan 6 escrito: mantenimiento

Benja pidió escribir el Plan 6 con `superpowers:writing-plans`, con tres preferencias suyas: Audio Sync en un mixer visto desde arriba, con sonido y que se empieza con un clic; los videos descargados en el chat, con tiempos nuevos; y un celular provisional atractivo. Se escribió en Opus 5.5, justo después de S13 (la fecha objetivo era el 12 de noviembre). La sesión se cortó una vez por falta de créditos, sin pérdidas.

### Realizado

- **Nuevo `docs/13_plan_mantenimiento.md`:** el Plan 6 en 17 tareas con código completo. Lleva las pruebas de 251 a 326:
  - lógica pura en `scripts/core/`: la señal de cada amigo (`FriendState`), las interferencias (`InterferenceSchedule`), los videos que esperan su descarga (`VideoSchedule`), la noche (`NightState`: Trust con amigos sin señal y Sanity al scrollear) y una ronda de Audio Sync (`AudioSyncRound`);
  - las reglas de un amigo sin señal, y los avisos de la noche en el chat: el video que manda un amigo, el que se recibe o se pierde, y la señal que se pierde o vuelve;
  - las entradas del PC con 5 barras de señal, el parpadeo de una interferencia, "Sin señal" y "Video 12";
  - la barra de descarga en el chat, que se mantiene presionada, y el botón «Sincronizar», que abre el mixer en el canal del amigo;
  - el mixer visto desde arriba (dos VU-metros azules, las luces del ritmo y un fader por amigo) y el celular (un feed de 12 publicaciones que se repite sin fin), los dos provisionales y dibujados en Godot;
  - 7 sonidos provisionales que genera `tools/make_placeholder_sounds.py`: la base (bombo y platillo), el aplauso del amigo, el golpe de Matías, el acierto, el error y la estática;
  - las publicaciones del celular como datos (`PhonePostData`), con sus textos en un CSV nuevo, `data/text/phone.csv`;
  - la sección J de `docs/04` (probar el mantenimiento) y los arreglos a C, G, H e I, que se aplican al ejecutar el plan.
- **Decisiones de Benja** (en `CLAUDE.md`, el diseño v2 §6, §8.7 y §10, y `docs/02` §2, §4, §4.1, §5.2 y §6):
  - **Audio Sync en el mixer visto desde arriba**, que Benja va a dibujar: el VU-metro azul de la izquierda muestra el ritmo de Matías, y el de la derecha, el del amigo. Una base marca el tiempo, el amigo aplaude un ritmo y Matías lo imita con clics o con la barra espaciadora. Se empieza con un clic en el mixer;
  - **«Sincronizar» desde el chat:** Benja propuso un botón en el chat del amigo, y Claude lo recomendó en lugar de elegir el canal desde la entrada del PC (que habría hecho dos cosas con el mismo clic). Abre el mixer en el canal de ese amigo y empieza la ronda. La entrada del PC siempre abre el chat;
  - **los videos se descargan en el chat**, manteniendo presionada su barra: 15 s para empezar (antes eran 10), 20 s para terminar desde que empieza y 10 s de descarga; con la señal bajo 50, 15 s (recomendado por Claude), y sin señal, no avanza;
  - **un amigo sin señal:** Benja propuso que eligiera mal, con su mensaje tapado entero y Trust bajando mientras esté desconectado. Claude completó lo que faltaba y Benja lo confirmó: le siguen llegando situaciones, decide cuando se le acaba el tiempo (así se puede reconectar antes), elige al azar una de las 3 acciones que no son la correcta, con el daño de siempre y sin que esa decisión baje Trust, y mientras haya amigos sin señal, Trust baja 1 punto cada 4 s por cada uno y no se recupera;
  - **el celular es provisional** hasta que Benja lo anime.
- **El plan se verificó en Godot 4.7.2:**
  - todo su código se ejecutó en una copia aparte, con 326 pruebas OK, sin errores al correr, y tres capturas revisadas: `C:\dev\capturas\plan6_mixer.png` (el mixer en una ronda), `plan6_download.png` (la descarga de un video, con el botón «Sincronizar») y `plan6_phone.png` (el celular);
  - después, un script aplicó el plan **tal como está escrito** a una copia limpia: los 34 conteos de pruebas coinciden, incluidas las fallas esperadas, todos los bloques a reemplazar aparecen una sola vez, y el código resultante es idéntico al probado, también los sonidos. Se validó dos veces: antes y después de agregar el botón «Sincronizar»;
  - además, el plan final se volvió a aplicar (sin Godot) al último commit del proyecto, con el mismo resultado;
  - las copias ya se borraron.
- El código del plan lo armó un script que toma cada bloque de los commits de la copia de trabajo, así que sus tabuladores son los del código probado.
- `docs/03` y `docs/06` §3: el arte del mixer visto desde arriba y del celular ampliado, con tamaños sugeridos. `docs/06` §1 y §2: el Plan 6 queda escrito. `docs/00_log.md`: S14 ✅ y S15 ▶.

### Errores encontrados

- **El diseño v2 y `docs/02` se contradecían** sobre un amigo desconectado: el diseño decía que decide solo si le llega una situación, y `docs/02` (y una nota del Plan 5), que no recibe solicitudes. Se resolvió con la decisión de Benja, y los dos documentos dicen ahora lo mismo.
- **El diseño v2 decía que el canal de Audio Sync se elige también desde la entrada del PC,** lo que choca con que el mixer sea un modo exclusivo. Benja eligió el botón «Sincronizar» del chat, y el diseño ya no menciona la entrada.
- **Errores de Claude, sin efecto en el plan:** al escribir el código, un reemplazo en `desk.gd` usó un comentario distinto del real y no se aplicó; se corrigió en la copia de trabajo. También se coló en un commit de la copia un script auxiliar, que se quitó antes de armar el plan; la validación confirma que el plan no lo crea.
- **La sesión se cortó por falta de créditos** justo al terminar la primera validación. Al retomar se comprobó que no había nada a medias: los documentos editados estaban completos y la validación había terminado bien.
- **Detalle visual, anterior al Plan 6:** en una entrada del PC en alerta (el arte rojo), los segundos del temporizador tocan el ícono ⚠ del arte. Pasa igual con las solicitudes. Se ve en `plan6_phone.png`.

### Pendientes Código

- [x] **S14: escribir el Plan 6 (mantenimiento).**
- [ ] **S15: ejecutar el Plan 6** (`docs/13`, 17 tareas), con Sonnet 5.5 en esfuerzo high y Godot cerrado (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 7 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos (desde el Plan 6, también el de `phone.csv`).
- [ ] Plan 8: "Reducir destellos" debe apagar el parpadeo de las entradas y de los LED del mixer; decidir con Benja si "Temporizadores ×1,5" alarga también los plazos de los videos.
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Plan 9: reemplazar los sonidos provisionales de `audio/sfx/` (con los mismos nombres) y ponerlos en sus buses.
- [ ] Cuando llegue el arte: reemplazar el dibujo provisional del mixer y del celular, y las barras de señal de las entradas (`docs/13`, "Fuera de este plan").
- [ ] Menor: que los segundos de una entrada en alerta no toquen el ícono ⚠ del arte (correr el temporizador unos píxeles, o el ícono en el arte).
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si Benja quiere ajustarlos en el Inspector: pasar `QUESTION_COST`, `THINKING_TIME` y `FIRST_REQUEST_DELAY` a `BalanceData` (`docs/12`, "Fuera de este plan").
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Después de S15: probar el mantenimiento** (`docs/04`, J, unos 20 minutos).
- [ ] **Probar la noche** (`docs/04`, I, unos 15 minutos). Si cambias un valor de `data/balance.tres` a propósito, avísale a Claude: `test_balance.gd` lo compara con `docs/02`.
- [ ] **Probar el chat y el cuaderno con el estilo nuevo** (`docs/04`, G y H, unos 20 minutos). En la noche 3, si el mensaje inicial no trae lo que decide la regla, pregunta: así está diseñada.
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] **Corregir los textos que escribió Claude:**
  - `messages.csv`: el lugar, las características, las observaciones, los señuelos, las respuestas "nada", la decisión del amigo, las reacciones y las 2 reacciones de un amigo herido;
  - `notebook.csv`: el folclore, las acciones, las preguntas y las reglas de El Trauco;
  - `ui.csv`: el aviso de daño (`CHAT_DAMAGE`), `PC_VIDEOS`, `ENTRY_STUNNED` y los textos de la pantalla final (`END_*`). Conserva los marcadores entre llaves, como `{friend}`;
  - **desde S15:** en `messages.csv`, el aviso del video (`FRIEND_VIDEO_SENT`); en `ui.csv`, los avisos de videos y señal (`CHAT_VIDEO_*`, `CHAT_SIGNAL_*` y `CHAT_OFFLINE`), el botón «Sincronizar» (`CHAT_SYNC`), las entradas (`ENTRY_VIDEO` y `ENTRY_OFFLINE`), la descarga (`DOWNLOAD_*`), el mixer (`MIXER_*`) y `END_CHOSEN_OFFLINE`; y todo `phone.csv`: las 12 publicaciones y el nombre de la red social, "copuchas".
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] **Arte: la lista completa está en `arte_pendiente.md`** (desde el 2 de noviembre). Benja avisa cuando una pieza esté lista y se integra en una sesión aparte. Lo más urgente, para los planes 4 a 6:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres` los recibe;
  - para el chat, ahora es opcional: el estilo de terminal ya está hecho en Godot, y el arte de burbujas, botones y pestañas puede reemplazarlo;
  - **para el Plan 5, que hoy usa piezas provisionales:** el celular sin la hora y una tira de dígitos LCD "0123456789:", los diales rediseñados (manómetro con ícono y LED) y las pantallas de victoria y derrota. Opcional: las marcas de vida de las entradas;
  - **para el Plan 6 (decisión de Benja, sesión 14):** el mixer visto desde arriba (el cuerpo, los dos VU-metros azules, la perilla de un fader, los LED y una fila de luces para el ritmo; 440×430, o 220×215 a ×2), el celular ampliado con unas 12 publicaciones o con la animación del scroll (260×520, o 130×260 a ×2) y las barras de señal de las entradas (`docs/06` §3 y `docs/03` §6).
- [ ] Al probar con personas (semana 5): fijarse si notan que en la noche 3 hay que preguntar. Si no, una ayuda posible es marcar en el cuaderno qué observaciones ya contó el amigo (iría a la lista de `docs/05`).

---

## Sesión 13 — 31 de octubre de 2026 — Plan 5 ejecutado: consecuencias, medidores y noche

Ejecutado inline con `superpowers:executing-plans`, en Opus 5.5 con esfuerzo max (el registro proponía Sonnet 5.5 · high). Se adelantó al 31 de octubre (la fecha objetivo era del 10 al 12 de noviembre). Benja autorizó todos los commits del plan en `main` y, al terminar, el push.

### Realizado

- **Las 13 tareas de `docs/12`, con 251 pruebas OK y 0 fallidas** (`~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/run_tests.gd`), sin errores ni avisos al correr. Coincidieron todos los conteos del plan, incluidas las fallas esperadas (185 → 188, 193, 196, 201, 215, 220, 224, 231, 236, 239, 246 y 251).
  - El código se copió de los bloques del plan con un script, para conservar sus tabuladores. Antes de tocar el proyecto, el mismo script aplicó el plan completo a una copia, para comprobar que cada texto a reemplazar aparecía una sola vez. El código final es idéntico al de esa copia.
  - **Valores de equilibrio:** `data/balance.tres` (`BalanceData`), que el catálogo referencia. Se ajusta en el Inspector (`docs/04`, I, "Para ajustar").
  - **Lógica pura en `scripts/core/`:** `Consequence`, `FriendState`, `VideoSchedule`, `NightState` y `EndingText`.
  - **`RequestManager`** crea el estado de la noche y aplica cada consecuencia antes de la reacción del amigo. No le da solicitudes a un amigo aturdido o muerto, y con Trust bajo hay menos tiempo para responder. Sin respuesta, el amigo cuenta qué hizo y, en otro mensaje, cómo le fue.
  - **Aviso de daño en el chat:** el amigo herido grita y, debajo, el juego avisa en rojo y centrado cuánta vida le queda ("León recibió daño: 2/3"). Marca la pestaña del amigo.
  - **`NightManager`**, el reloj de la noche: avanza las solicitudes y el estado, y al terminar la noche todo se detiene.
  - **Escritorio:** los diales conectados, la hora en el celular, "Videos: 1 de 3" en el PC, las marcas de vida y el aturdimiento en las entradas, la viñeta de Sanity (`shaders/vignette.gdshader`) y la pantalla final (`scenes/ui/end_screen.tscn`), que explica la derrota y permite reintentar.
- **Textos nuevos**, borradores reales que tú corriges:
  - `data/text/messages.csv`: las 2 reacciones de un amigo herido (`REACTION_RISKY_HURT` y `REACTION_WRONG_HURT`);
  - `data/text/ui.csv`: el aviso de daño (`CHAT_DAMAGE`), los videos del PC (`PC_VIDEOS`), el aturdimiento de la entrada (`ENTRY_STUNNED`) y los textos de la pantalla final (`END_*`).
- **Capturas revisadas** (`C:\dev\capturas\night.png` y `night_lost.png`). Se cumple todo lo que pide el plan:
  - a las 03:00, el celular dice "03:01" sin restos del "00:00" dibujado, y el PC, "Videos: 1 de 3". León está oscurecido, con 1 marca llena y 2 vacías y "Aturdido 14"; Gonzalo está en alerta, con su tiempo. Las agujas marcan Connection 100, Sanity 25 y Trust 55, y la viñeta oscurece los bordes en bandas;
  - en la derrota: "Perdiste la noche", "Gonzalo murió.", la entidad, las 3 observaciones, la regla 4, la acción correcta en verde, la elegida en rojo y el botón "Reintentar". Detrás, en el chat, están el grito y el aviso "── Gonzalo recibió daño: 0/3 ──", muy tenues porque la pantalla final tapa el 92 %.
- `docs/04`: nueva sección **I** (probar la noche). `docs/06`: el Plan 5 queda ejecutado. `docs/02`: `BalanceData` en §6 y §10. `docs/00_log.md`: S13 ✅ y S14 ▶.
- 13 commits en `main` (uno por tarea), subidos a GitHub al terminar.

### Errores encontrados

- **El plan no necesitó correcciones:** se aplicó tal como está escrito.

### Pendientes Código

- [x] **S13: ejecutar el Plan 5.**
- [ ] **S14: escribir el Plan 6 (mantenimiento)**, con Opus 5.5 en esfuerzo high (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 6 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos.
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Si Benja quiere ajustarlos en el Inspector: pasar `QUESTION_COST`, `THINKING_TIME` y `FIRST_REQUEST_DELAY` a `BalanceData` (`docs/12`, "Fuera de este plan").
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar la noche** (`docs/04`, I, unos 15 minutos). Si cambias un valor de `data/balance.tres` a propósito, avísale a Claude: `test_balance.gd` lo compara con `docs/02`.
- [ ] **Probar el chat y el cuaderno con el estilo nuevo** (`docs/04`, G y H, unos 20 minutos). En la noche 3, si el mensaje inicial no trae lo que decide la regla, pregunta: así está diseñada.
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] **Corregir los textos que escribió Claude:**
  - `messages.csv`: el lugar, las características, las observaciones, los señuelos, las respuestas "nada", la decisión del amigo, las reacciones y las 2 reacciones nuevas de un amigo herido;
  - `notebook.csv`: el folclore, las acciones, las preguntas y las reglas de El Trauco;
  - `ui.csv`: el aviso de daño (`CHAT_DAMAGE`), `PC_VIDEOS`, `ENTRY_STUNNED` y los textos de la pantalla final (`END_*`). Conserva los marcadores entre llaves, como `{friend}`.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 4 a 6:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres` los recibe;
  - para el chat, ahora es opcional: el estilo de terminal ya está hecho en Godot, y el arte de burbujas, botones y pestañas puede reemplazarlo;
  - **para el Plan 5, que hoy usa piezas provisionales:** el celular sin la hora y una tira de dígitos LCD "0123456789:", los diales rediseñados (manómetro con ícono y LED) y las pantallas de victoria y derrota. Opcional: las marcas de vida de las entradas;
  - **para el Plan 6 (S14):** el mixer en piezas (base, VU-metro de 5 niveles, perilla de fader y LED), el celular ampliado con unas 12 publicaciones y las barras de señal (`docs/06` §3).
- [ ] Al probar con personas (semana 5): fijarse si notan que en la noche 3 hay que preguntar. Si no, una ayuda posible es marcar en el cuaderno qué observaciones ya contó el amigo (iría a la lista de `docs/05`).

---

## Sesión 12 (continuación) — 31 de octubre de 2026 — Notas de prueba: chat de terminal, textos reales y aviso de daño

Benja probó el juego (estado del Plan 4) y dejó tres notas: había demasiado texto y marcas `[PROTO]`, el chat se veía aburrido, y siempre "salía mal" aunque eligiera la acción correcta. Se resolvieron en la misma sesión, en Opus 5.5, con las skills de depuración sistemática, brainstorming y diseño. La sesión se cortó una vez por falta de créditos. Al retomar se comprobó que no había nada a medias: el proyecto seguía limpio y el trabajo estaba en copias aparte.

### Realizado

- **Nota 3 (siempre "salía mal"): no es un error del juego.** Lo que se encontró:
  - responder la acción correcta con los botones del chat da "funcionó" en 40 de 40 solicitudes, y las condiciones de cada regla de El Trauco coinciden con su texto en el cuaderno;
  - en la noche 3, el mensaje inicial trae 2 de las 3 observaciones: así está diseñada, para que haya que preguntar. En 3000 solicitudes, solo el 51 % se puede decidir con el mensaje inicial, y quien responde sin preguntar se equivoca el 29 % de las veces;
  - además, una característica decía "Vio a un hombrecito", que se confunde con "quién vio a quién primero". Los textos nuevos lo evitan.
- **Nota 1 (textos):**
  - todos los textos de `messages.csv` y `notebook.csv` son ahora borradores reales, sin `[PROTO]`. Los amigos hablan en primera persona y en mensajes cortos ("Me vio primero. Me está mirando."). Tú los corriges (regla 8 de `CLAUDE.md`, actualizada);
  - cada mensaje lleva el nombre de quien escribe, "LEÓN:" o "MATÍAS:", en su color. El de Matías se cambia en `CHAT_PLAYER_NAME` (`ui.csv`);
  - el aviso de daño y el grito del amigo herido entran en el Plan 5 (abajo), porque necesitan la vida de los amigos.
- **Nota 2 (estilo del chat), aprobado por Benja con una maqueta:**
  - la fuente Departure Mono (pixel, licencia OFL), en `fonts/departure_mono/`, sin suavizado y a 11 px. También se usa en las entradas del PC;
  - el tema nuevo `scenes/ui/chat_theme.tres`: fondo azul casi negro detrás del vidrio del panel, líneas CRT suaves (`shaders/scanlines.gdshader`), una barra de color a la izquierda de cada mensaje, pestañas en el color de cada amigo y preguntas en mayúsculas;
  - los colores nuevos de los amigos: León rosa, Gonzalo azul y Agustín lila;
  - 8 pruebas nuevas: 185 pruebas OK.
- **Plan 5 actualizado (`docs/12`):**
  - la Tarea 7 nueva, el aviso de daño en el chat: el amigo herido grita ("¡ME ATACÓ! CONCÉNTRATE, MATI.") y el juego avisa en rojo y centrado cuánta vida le queda ("León recibió daño: 2/3"). Es un mensaje del juego (`ChatMessage.Sender.SYSTEM`), sin nombre y sin estática;
  - la hora del celular, los videos del PC y la pantalla final usan la fuente nueva;
  - ahora son 13 tareas, de 185 a 251 pruebas. Se volvió a validar sobre una copia limpia: los 27 conteos de pruebas coinciden, y el código resultante es idéntico al probado.
- Capturas en `C:\dev\capturas\`: `chat.png`, `notebook.png`, `chat_mock_1.png`, `chat_mock_2.png`, `night.png` y `night_lost.png` (las dos últimas, del Plan 5 con el aviso de daño).
- Las decisiones de Benja quedaron en `CLAUDE.md`, el diseño v2 (§1, §7, §9 y §18), `docs/02` (§5.2 y §9), `docs/03` §10 (la tipografía elegida) y `docs/06` §3. `docs/04`, G y H: lo que cambia al probar.

### Errores encontrados

- **El cálculo del resultado no fallaba** (nota 3). El problema era la información incompleta de la noche 3, que es intencional, y un texto confuso. El detalle está arriba.
- **El interior del panel del chat era translúcido:** la habitación se veía detrás del texto. Ahora hay un fondo oscuro detrás del vidrio.
- **Los colores de los amigos se confundían** con los de las pistas: León (ámbar), Agustín (verde) y Gonzalo (celeste, como Matías). Se cambiaron.
- **La barra de color de cada mensaje habría hecho caer el juego** si el tema del chat pasara a usar texturas. Se protegió.
- **Al agregar el aviso de daño, una prueba del Plan 4 contaba los mensajes** después de una respuesta que podía herir al amigo. Ahora esa prueba no tiene heridas.
- **Con el fondo oscuro, el chat tapa el celular:** la primera captura del Plan 5 ahora va con el chat cerrado.
- **El plan reemplaza líneas completas:** un ancla del aviso de daño era solo el comienzo de una línea. Se corrigió antes de validar.
- **La sesión se cortó por falta de créditos.** No hubo pérdidas: el proyecto estaba limpio y el trabajo, en copias aparte.

### Pendientes Código

- [x] **S12: escribir el Plan 5**, y actualizarlo con el aviso de daño.
- [ ] **S13: ejecutar el Plan 5** (`docs/12`, 13 tareas), con Sonnet 5.5 en esfuerzo high y Godot cerrado (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 6 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos.
- [ ] Plan 9: incluir `fonts/departure_mono/OFL.txt` en la exportación del juego, como pide la licencia de la fuente.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Si Benja las quiere: varias versiones de cada reacción, para que no se repitan.
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar el chat y el cuaderno con el estilo nuevo** (`docs/04`, G y H, unos 20 minutos). En la noche 3, si el mensaje inicial no trae lo que decide la regla, pregunta: así está diseñada.
- [ ] **Después de S13:** probar la noche (`docs/04`, I, unos 15 minutos).
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] **Corregir los textos que escribió Claude:**
  - `messages.csv`: el lugar, las características, las observaciones, los señuelos, las respuestas "nada", la decisión del amigo y las reacciones;
  - `notebook.csv`: el folclore, las acciones, las preguntas y las reglas de El Trauco;
  - desde S13: las 2 reacciones de herido (`messages.csv`) y, en `ui.csv`, el aviso de daño (`CHAT_DAMAGE`) y los textos de la pantalla final (`END_*`).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 4 a 6:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres` los recibe;
  - para el chat, ahora es opcional: el estilo de terminal ya está hecho en Godot, y el arte de burbujas, botones y pestañas puede reemplazarlo;
  - **para el Plan 5:** el celular sin la hora y una tira de dígitos LCD "0123456789:", los diales rediseñados (manómetro con ícono y LED) y las pantallas de victoria y derrota. Opcional: las marcas de vida de las entradas;
  - también faltan las barras de señal, el mixer en piezas y el celular ampliado (`docs/06` §3).
- [x] Elegir una tipografía pixel: Departure Mono (`docs/03` §10). Si prefieres otra, se cambia en el tema del chat.
- [ ] Al probar con personas (semana 5): fijarse si notan que en la noche 3 hay que preguntar. Si no, una ayuda posible es marcar en el cuaderno qué observaciones ya contó el amigo (iría a la lista de `docs/05`).

---

## Sesión 12 — 31 de octubre de 2026 — Plan 5 escrito: consecuencias, medidores y noche

Benja pidió escribir el Plan 5 con `superpowers:writing-plans`, justo después de ejecutar el Plan 4 (la fecha objetivo era el 9 de noviembre). Se escribió en Opus 5.5, con esfuerzo high.

### Realizado

- **Nuevo `docs/12_plan_consecuencias_noche.md`:** el Plan 5 en 12 tareas con código completo. Lleva las pruebas de 177 a 239:
  - `data/balance.tres` (`BalanceData`): los valores de equilibrio que valen para todas las noches, editables en el Inspector;
  - lógica pura en `scripts/core/`: `Consequence` (daño, Trust y mayor riesgo), `FriendState` (vida, aturdimiento y señal de un amigo), `VideoSchedule` (los envíos y la cuota), `NightState` (la hora, Sanity, Trust, los amigos, los videos y cómo termina la noche) y `EndingText` (los textos de la pantalla final);
  - `RequestManager` crea el estado de la noche y aplica cada consecuencia antes de la reacción del amigo, que ahora depende de si quedó herido. Un amigo aturdido o muerto no recibe solicitudes. Sin respuesta, el amigo cuenta qué hizo y, en otro mensaje, cómo le fue;
  - `NightManager`, el reloj de la noche: avanza las solicitudes y el estado, y avisa cuando la noche se gana o se pierde. Al terminar, todo se detiene;
  - en el escritorio: los diales conectados, la hora en el celular, "Videos: 1 de 3" en el PC, las marcas de vida y el aturdimiento en las entradas, la viñeta de Sanity (un shader en bandas) y la pantalla final, que explica la derrota y permite reintentar;
  - los textos: los del PC, de la entrada y de la pantalla final en `ui.csv`, sin `[PROTO]`; en `messages.csv`, 2 reacciones `[PROTO]` nuevas (herido), y las 3 que había cambian, porque ahora también siguen a una decisión del amigo;
  - la sección I de `docs/04` (probar la noche), que se agrega al ejecutar el plan.
- **Decisiones de Benja:**
  - los videos se reciben solos hasta el Plan 6, que agrega aceptarlos en 10 s y descargarlos. Así, una noche ya se gana o se pierde con el Plan 5 (`docs/06` §2);
  - si a un amigo aturdido le toca enviar un video, lo envía apenas se recupera. Vale también para el video extra (`CLAUDE.md`, diseño v2 §9 y §10.4, y `docs/02` §5.2);
  - cada dial conserva el color de su aguja: Connection verde, Sanity roja y Trust amarilla (`CLAUDE.md` y diseño v2 §6).
- **El plan se verificó en Godot 4.7.2:**
  - todo su código se ejecutó en una copia aparte, con 239 pruebas OK y dos capturas revisadas: el escritorio a las 03:00 con la viñeta (`C:\dev\capturas\night.png`) y la pantalla de derrota (`C:\dev\capturas\night_lost.png`);
  - después, un script aplicó el plan **tal como está escrito** a una copia limpia: los 23 conteos de pruebas que indica coinciden, incluidas las fallas esperadas, y el código resultante es idéntico al probado;
  - las copias ya se borraron.
- `docs/06`: el Plan 5 queda escrito, y las filas de los planes 5 y 6 dicen qué parte de los videos va en cada uno. `docs/00_log.md`: S12 ✅ y S13 ▶.

### Errores encontrados

- **La primera viñeta casi no se veía:** con Sanity en 25, la escena oscura la escondía. Se ajustó el shader para que el borde avance más hacia el centro. En la captura final se nota, y el chat sigue legible.
- **En la primera captura, el contador de videos no era el esperado:** al poner la hora en 03:00, llegaron también los envíos programados anteriores. La captura del plan ahora vacía los envíos antes de empezar.
- **Un texto `[PROTO]` con una coma iba sin comillas** en `messages.csv`, y habría partido la línea en dos columnas. Se corrigió antes de escribir el plan.

### Pendientes Código

- [x] **S12: escribir el Plan 5.**
- [ ] **S13: ejecutar el Plan 5** (`docs/12`), con Sonnet 5.5 en esfuerzo high y Godot cerrado (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 6 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar el cuaderno en Godot** (`docs/04`, H, unos 10 minutos).
- [ ] **Probar las solicitudes y el chat en Godot** (`docs/04`, G, unos 10 minutos). Ojo: desde el Plan 4, el chat se cierra con clic derecho sobre él, con `Esc` o con un clic fuera de los paneles.
- [ ] **Después de S13:** probar la noche (`docs/04`, I, unos 15 minutos).
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] Reemplazar los textos `[PROTO]` de `data/text/messages.csv` (desde S13, son 5 reacciones: las 3 de antes, que cambian, y las 2 de un amigo herido) y `notebook.csv`. Cada fragmento, como una oración completa con su punto.
- [ ] Revisar los textos de la pantalla final (`END_*` en `ui.csv`, desde S13). Son de interfaz y están escritos, pero puedes cambiarlos conservando los marcadores entre llaves.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 4 a 6:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres` ya existe y los recibe;
  - para el chat: burbujas, botones (4 estados), pestañas y "escribiendo…". El tema `scenes/ui/chat_theme.tres` está listo para recibirlos;
  - **para el Plan 5:** el celular sin la hora y una tira de dígitos LCD "0123456789:", los diales rediseñados (manómetro con ícono y LED) y las pantallas de victoria y derrota. Opcional: las marcas de vida de las entradas;
  - también faltan las barras de señal, el mixer en piezas y el celular ampliado (`docs/06` §3).
- [ ] Elegir una tipografía pixel (`docs/03` §10). Debe tener `▒` (U+2592).

---

## Sesión 11 — 31 de octubre de 2026 — Plan 4 ejecutado: cuaderno

Ejecutado inline con `superpowers:executing-plans`, en Opus 5.5 (el registro proponía Sonnet 5.5). Benja autorizó todos los commits del plan en `main`, sin push.

### Realizado

- **Las 7 tareas de `docs/11`, con 177 pruebas OK y 0 fallidas** (`~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/run_tests.gd`), sin errores al correr. Coincidieron todos los conteos del plan, incluidas las fallas esperadas (148 → 151, 156, 158, 160, 168 y 177). El código se copió de los bloques del plan con un script, para conservar sus tabuladores exactos.
  - **Lógica pura en `scripts/core/`:** `NotebookMemory` (la página abierta de cada amigo) y `NotebookPage` (la página de una entidad en BBCode).
  - **`MessageBuilder`** agrega la respuesta de Matías y la reacción del amigo según el resultado. **`RequestManager`** agrega `answer()`: una acción de la página de otra entidad es incorrecta.
  - **Cuaderno:** `scenes/ui/notebook_panel.tscn` y `scripts/ui/notebook_panel.gd`, a la derecha (449×696, en x 820–1269), con el tema provisional `scenes/ui/notebook_theme.tres`.
  - **Chat:** 4 botones de respuesta con las acciones de la página abierta para ese amigo, y la señal `friend_selected`. La conversación se achicó de 448 a 370 px.
  - **Escritorio:** crea la memoria, conecta el chat con el cuaderno, vuelve al índice cuando llega una solicitud nueva y cierra los paneles con `Esc` o con un clic fuera. El celular y el mixer cierran los paneles.
- **Textos nuevos:**
  - `data/text/notebook.csv`, sin `[PROTO]`: los títulos de las secciones y los formatos de las líneas (`NOTEBOOK_*`);
  - `data/text/ui.csv`, sin `[PROTO]`: "Elige una entidad en el índice", "Ayudando a {friend}" y "Acciones de {entity}";
  - `data/text/messages.csv`, como `[PROTO]` (Benja los reemplaza): las 3 reacciones (`REACTION_CORRECT`, `REACTION_RISKY` y `REACTION_WRONG`).
- **Captura del cuaderno revisada** (`C:\dev\capturas\notebook.png`). Se cumple todo lo que pide el plan:
  - en el chat de León, las 2 características en verde, la barra con "El Trauco", las 4 preguntas, "Acciones de El Trauco" y los 4 botones;
  - en el cuaderno, "Ayudando a León", la pestaña de El Trauco marcada, el folclore, las características y las observaciones con su pregunta entre paréntesis, y las reglas con la acción correcta en verde y la de mayor riesgo en rojo, después de "Mayor riesgo:";
  - en el PC, León seleccionada, y los diales tapados por el cuaderno.
- `docs/04`: nueva sección **H** (probar el cuaderno), y las secciones C y G ya no dicen que el cuaderno llega en el Plan 4. `docs/06`: el Plan 4 queda ejecutado. `docs/00_log.md`: S11 ✅ y S12 ▶.
- 7 commits en `main`, sin push.

### Errores encontrados

- **El plan no necesitó correcciones:** se aplicó tal como está escrito.
- En la captura siguen los dos detalles conocidos de la Sesión 9: la pestaña de León dice 29 y su entrada 30 (el desfase de un frame), y las oraciones del mensaje quedan pegadas porque los textos `[PROTO]` no terminan en punto.

### Pendientes Código

- [x] **S11: ejecutar el Plan 4.**
- [ ] **S12: escribir el Plan 5 (consecuencias, medidores y noche)**, con Opus 5.5 en esfuerzo high (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 5 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar el cuaderno en Godot** (`docs/04`, H, unos 10 minutos). Lo ideal es antes de S12.
- [ ] **Probar las solicitudes y el chat en Godot** (`docs/04`, G, unos 10 minutos). Ojo: desde el Plan 4, el chat se cierra con clic derecho sobre él, con `Esc` o con un clic fuera de los paneles.
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] Reemplazar los textos `[PROTO]` de `data/text/messages.csv` (ahora también las 3 reacciones) y `notebook.csv`. Cada fragmento, como una oración completa con su punto.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 4 a 6:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres` ya existe y los recibe;
  - para el chat: burbujas, botones (4 estados), pestañas y "escribiendo…". El tema `scenes/ui/chat_theme.tres` está listo para recibirlos;
  - también faltan las barras de señal, el celular sin la hora y los dígitos LCD, los diales rediseñados, el mixer en piezas y el celular ampliado (`docs/06` §3).
- [ ] Elegir una tipografía pixel (`docs/03` §10). Debe tener `▒` (U+2592).

---

## Sesión 10 — 30 y 31 de octubre de 2026 — Plan 4 escrito: cuaderno

Benja pidió escribir el Plan 4 con `superpowers:writing-plans`, justo después de ejecutar el Plan 3. Se escribió en Opus 5.5, con esfuerzo max. La sesión se interrumpió una vez (el equipo se reinició) y no se perdió nada del proyecto.

### Realizado

- **Push a GitHub** de los 12 commits de S9 (autorizado por Benja).
- **Nuevo `docs/11_plan_cuaderno.md`:** el Plan 4 en 7 tareas con código completo. Lleva las pruebas de 148 a 177:
  - lógica pura en `scripts/core/`: `NotebookMemory` (la página abierta de cada amigo) y `NotebookPage` (la página de una entidad en BBCode);
  - `MessageBuilder` agrega la respuesta de Matías y la reacción del amigo, y `RequestManager` agrega `answer()`;
  - `NotebookPanel`: el índice, con una pestaña por entidad conocida, y la página: folclore, boceto, características y observaciones con la pregunta que las trae, reglas (la correcta en verde y la de mayor riesgo en rojo, también nombrada) y acciones. Tema provisional de papel;
  - el chat: 4 botones de respuesta con las acciones de la página abierta para ese amigo. Sin página, dice "Abre el cuaderno para responder";
  - el escritorio conecta el chat con el cuaderno y cierra los paneles con `Esc` o con un clic fuera. Cada panel se cierra con clic derecho, y el celular y el mixer cierran los paneles;
  - los textos: los títulos y formatos de la página en `notebook.csv`, los de los paneles en `ui.csv` y las reacciones `[PROTO]` en `messages.csv`;
  - la sección H de `docs/04` (probar el cuaderno), que se agrega al ejecutar el plan.
- **Decisiones de Benja** (en `CLAUDE.md`, el diseño v2 §7 y §12, y `docs/02` §5.1):
  - cuando a un amigo le llega una solicitud nueva, su cuaderno vuelve al índice;
  - mientras no existan las consecuencias (Plan 5), el amigo reacciona según el resultado, con textos `[PROTO]`;
  - el chat y el cuaderno son independientes: abrir uno no abre ni cierra el otro, y son los únicos paneles que pueden estar abiertos a la vez. El celular y el mixer son modos exclusivos;
  - el cuaderno va a la derecha, como espejo del chat (449×696, en x 820–1269), y tapa los diales mientras está abierto;
  - el clic derecho sobre un panel lo cierra; `Esc` o un clic fuera de los paneles cierra los dos.
- **El plan se verificó en Godot 4.7.2:**
  - todo su código se ejecutó en una copia aparte, con 177 pruebas OK y una captura del cuaderno junto al chat (`C:\dev\capturas\notebook.png`);
  - después, el plan **tal como está escrito** se aplicó a una copia limpia: los 14 conteos de pruebas que indica coinciden, y el código resultante es idéntico al probado;
  - las copias ya se borraron.
- `docs/02` §9: la frase entre asteriscos de una característica también es su nombre en el cuaderno, así que tiene que entenderse sola. `docs/03` y `docs/06` §3: el tamaño de la página del cuaderno.
- `docs/06` y `docs/00_log.md` actualizados: S10 ✅ y S11 ▶.

### Errores encontrados

- **El cuaderno al centro tapaba el PC.** Así lo decía el diseño (§7), pero si se abría solo, no había cómo llegar a las entradas para abrir el chat y responder. Benja decidió que va a la derecha y es independiente del chat. El diseño v2 está actualizado.
- **Con dos paneles, el chat ya no puede cerrarse solo con un clic fuera** (Plan 3): un clic en el cuaderno del escritorio lo habría cerrado. Por eso el cierre con `Esc` y con un clic fuera pasa al escritorio, que es el último en recibir la entrada.
- **En dos pasos "Verificar que fallan", la falla real no era la que Claude predijo** (tareas 4 y 6). Godot carga un archivo de pruebas que llama a un método que todavía no existe, y la prueba falla al correr. El plan tiene las salidas reales, comprobadas en la copia limpia.
- **La interrupción borró el scratchpad.** La copia de trabajo estaba en `C:\dev`, así que no se perdió nada; se rehicieron los ayudantes.
- **Error de Claude:** un ayudante de la validación usaba `sys.path[0]`, que con `python3 -I` no es la carpeta del script, y no agregó los textos de la Tarea 2. Se corrigió y se repitió el paso. El plan no tenía el error.

### Pendientes Código

- [x] **S10: escribir el Plan 4.**
- [ ] **S11: ejecutar el Plan 4** (`docs/11`), con Sonnet 5.5 en esfuerzo high y Godot cerrado (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 5 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar las solicitudes y el chat en Godot** (`docs/04`, G, unos 10 minutos). Lo ideal es antes de S11, porque el Plan 4 cambia cómo se cierra el chat.
- [ ] **Después de S11:** probar el cuaderno (`docs/04`, H, unos 10 minutos).
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos, y esa frase tiene que entenderse sola: también es su nombre en el cuaderno.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] Reemplazar los textos `[PROTO]` de `data/text/messages.csv` y `notebook.csv`. Cada fragmento, como una oración completa con su punto.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 4 a 6:
  - **la interfaz del cuaderno:** la página (449×696, como `screen_sprite`; va a la derecha), las pestañas del índice y los bocetos de las entidades (unos 96×96). El tema `scenes/ui/notebook_theme.tres`, que se crea en S11, los recibe;
  - para el chat: burbujas, botones (4 estados), pestañas y "escribiendo…". El tema `scenes/ui/chat_theme.tres` está listo para recibirlos;
  - también faltan las barras de señal, el celular sin la hora y los dígitos LCD, los diales rediseñados, el mixer en piezas y el celular ampliado (`docs/06` §3).
- [ ] Elegir una tipografía pixel (`docs/03` §10). Debe tener `▒` (U+2592).

---

## Sesión 9 — 30 de octubre de 2026 — Plan 3 ejecutado: solicitudes y chat

Ejecutado inline con `superpowers:executing-plans`, en Opus 5.5 (el registro proponía Sonnet 5.5), primero en esfuerzo xhigh y después en max. Benja autorizó todos los commits del plan en `main`, sin push.

### Realizado

- **Las 12 tareas de `docs/10`, con 148 pruebas OK y 0 fallidas** (`~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/run_tests.gd`). Los 25 conteos de pruebas del plan coincidieron, incluidas las fallas esperadas. El código se copió de los bloques del plan con un script, para conservar sus tabuladores exactos.
  - **Datos:** `DecoyData` (señuelo), `ContentCatalog.decoys` con `decoys_for_place()`, y `NightData.decoys_in_first_message` (1, 1, 2, 2 y 3 en las noches).
  - **Validador:** avisa si una entidad tiene todas sus características dentro de las de otra, y revisa los señuelos (ids, lugares, cantidad por lugar y noche, y sus textos).
  - **Lógica pura en `scripts/core/`:** `FriendRequest`, `ChatMessage`, `ChatStatic`, `RequestGenerator` y `MessageBuilder`.
  - **`RequestManager`**, un nodo de `desk.tscn` que juega la noche 3 (El Trauco) con el ritmo provisional.
  - **Chat:** `ChatMessageView` (burbuja) y `ChatPanel` reescrito, con el tema provisional `scenes/ui/chat_theme.tres`.
  - **Escritorio:** las entradas del PC parpadean y muestran el tiempo. El panel se queda con los clics de su área, y lo que tiene debajo no se resalta.
- **Textos nuevos:**
  - `data/text/messages.csv`, como `[PROTO]` (Benja los reemplaza): los 6 señuelos (`DECOY_*`), las respuestas "nada" (`ANSWER_NOTHING_*`) y "decidí solo" (`FRIEND_DECIDED_ALONE`, con `{action}`);
  - `data/text/ui.csv`, sin `[PROTO]`: las 4 preguntas del diseño (§8.4), "Abre el cuaderno para responder", la barra de identificación (con `{marked}` y `{total}`) y "Matías piensa…".
- **Captura del chat revisada** (`C:\dev\capturas\chat.png`). Se cumple todo lo que pide el plan:
  - pestañas con su tiempo y el `•` de mensajes sin leer;
  - palabras tapadas con `▒▒▒`, frases en ámbar, una característica en verde y un señuelo en rojo;
  - la pregunta de Matías a la derecha y la respuesta debajo;
  - la barra en "1 de 2", con las 4 preguntas y el aviso del cuaderno;
  - en el PC, León seleccionada (brillo ×1,3) y Gonzalo en alerta.
- `docs/04`: nueva sección **G** (probar el chat). `docs/06`: el Plan 3 queda ejecutado. `docs/00_log.md`: S9 ✅ y S10 ▶; además, el historial quedó en orden (S7 antes de S8).
- 12 commits en `main`, sin push.

### Errores encontrados

- **El plan no necesitó correcciones:** se aplicó tal como está escrito.
- **Las entradas del PC van un frame atrás de las pestañas del chat.** `desk.gd` las actualiza antes de que `RequestManager` avance el tiempo en ese frame. En la captura se nota como 1 s de diferencia (pestaña 23, entrada 24) porque cayó justo en un cambio de segundo: sus esperas son de 4 s y 3 s exactos. Al jugar no se nota (un frame dura unos 16 ms).
- **Las oraciones de un mensaje quedan pegadas** ("…entre los árboles [PROTO] Vio a un…"), porque los textos `[PROTO]` no terminan en punto. Se arregla cuando Benja escriba cada fragmento como una oración completa, con su punto (`docs/02` §9).
- **En la captura se ve el caso de camuflaje ya conocido:** los 2 señuelos eran de Ambiente y de Sonido, así que la respuesta a "¿Qué ves?" trajo solo las 2 características. Benja decidió probarlo así (pendiente abajo).
- Al cambiar el esfuerzo a max se interrumpió una llamada de la Tarea 1. No alcanzó a escribir nada y se repitió.

### Pendientes Código

- [x] **S9: ejecutar el Plan 3.**
- [ ] **S10: escribir el Plan 4 (cuaderno)** en `docs/11`, con Opus 5.5 en esfuerzo high (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine, agregar El Tue Tué y La Calchona a la noche 1, y cambiar a 1 el **Night Number** de `RequestManager`.
- [ ] Planes 4 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Probar las solicitudes y el chat en Godot** (`docs/04`, G, unos 10 minutos). Lo ideal es antes de S10.
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] Reemplazar los textos `[PROTO]` de `data/text/messages.csv` y `notebook.csv`. Cada fragmento, como una oración completa con su punto.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 4 a 6:
  - para S10, si se puede, **la interfaz del cuaderno**: la página, las pestañas del índice y los bocetos de las entidades;
  - para el chat: burbujas, botones (4 estados), pestañas y "escribiendo…". El tema `scenes/ui/chat_theme.tres` está listo para recibirlos;
  - también faltan las barras de señal, el celular sin la hora y los dígitos LCD, los diales rediseñados, el mixer en piezas y el celular ampliado (`docs/06` §3).
- [ ] Elegir una tipografía pixel (`docs/03` §10). Debe tener `▒` (U+2592).

---

## Sesión 8 — 26 y 27 de octubre de 2026 (noche) — Plan 3 escrito: solicitudes y chat

Benja pidió **ejecutar** el Plan 3, pero `docs/10` no existía: S8, que lo escribe, seguía pendiente. Benja eligió escribirlo ahora, sin esperar las entidades refinadas. Se usó `superpowers:writing-plans`, en Opus 5.5.

### Realizado

- **Nuevo `docs/10_plan_solicitudes_chat.md`:** el Plan 3 en 12 tareas con código completo. Lleva las pruebas de 78 a 148:
  - datos: `DecoyData` (señuelo), `ContentCatalog.decoys` y `NightData.decoys_in_first_message`;
  - validador: ninguna entidad puede tener todas sus características dentro de las de otra; además revisa los señuelos (ids, lugares y cantidad por lugar y noche);
  - lógica pura en `scripts/core/`: `FriendRequest`, `ChatMessage` (mensaje separado en piezas), `ChatStatic`, `RequestGenerator` y `MessageBuilder`;
  - `RequestManager`, un nodo de `desk.tscn` con un ritmo provisional hasta el director del Plan 7;
  - `ChatMessageView` (burbuja con enlaces, escritura progresiva y vibración) y `ChatPanel` reescrito: pestañas, barra de identificación, preguntas y "Abre el cuaderno para responder";
  - las entradas del PC parpadean y muestran el tiempo; el panel ya no deja pasar los clics al mixer y al celular;
  - 6 señuelos `[PROTO]` y los textos nuevos en `data/text/*.csv` (los diálogos, como `[PROTO]`);
  - la sección G de `docs/04` (probar el chat), que se agrega al ejecutar el plan.
- **Decisiones de Benja** (en `CLAUDE.md`, el diseño v2 §8.2–8.4 y `docs/02` §2–4, §6, §9 y §10):
  - el mensaje inicial trae **2 características camufladas entre señuelos**. Los señuelos son frases clickeables que no ayudan a identificar; al clickearlos vibran y se ponen rojos, sin otro costo;
  - hay **1, 1, 2, 2 y 3 señuelos** por noche;
  - una **barra fija** muestra el avance de la identificación;
  - la estática tapa una frase **entera o nada**;
  - con **5 s o menos no se puede preguntar**;
  - las respuestas repiten solo lo del mensaje inicial, sin señuelos nuevos (se prueba así).
- **El plan se verificó en Godot 4.7.2:**
  - todo su código se ejecutó en una copia aparte del proyecto, con 148 pruebas OK y una captura del chat revisada (`C:\dev\capturas\chat_probe.png`);
  - después, el plan **tal como está escrito** se aplicó a una copia limpia: los 25 conteos de pruebas que indica coinciden, y el código resultante es idéntico al probado;
  - las copias ya se borraron.
- `docs/06` y `docs/00_log.md` actualizados: S8 ✅ y S9 ▶.

### Errores encontrados

- **Se pidió ejecutar un plan que no existía.** El registro decía que S8 (escribirlo) era la siguiente. Se resolvió preguntándole a Benja.
- **Error heredado del Plan 1: el clic atravesaba el panel del chat.** El panel no detenía el mouse, así que un clic sobre él llegaba al mixer o al celular, que quedan debajo, y además se resaltaban. El plan lo corrige: el panel pasa a `mouse_filter = STOP` y los objetos no se resaltan si el mouse está sobre un panel. Esto se revisa a mano (`docs/04`, G), porque sin ventana Godot no mueve el mouse.
- **Sin ventana, Godot no informa las advertencias del analizador de GDScript** (ni con `treat_warnings_as_errors`, ni con `--check-only`). Se revisaron a mano y se corrigieron dos nombres que tapaban otros: `free` y `log`.
- **Una copia hecha con `git archive` no trae los `.translation`** (están en `.gitignore`), y sus pruebas de traducción fallan hasta el primer import. No afecta al proyecto.
- **`▒` no está en la fuente por defecto:** se ve gracias a la fuente de respaldo del sistema. La tipografía pixel que se elija debe incluirlo.
- **Camuflaje en las respuestas:** si ningún señuelo es de la categoría preguntada, la respuesta delata las características. Benja decidió probarlo así.
- **Se borró el scratchpad de la sesión a mitad del trabajo.** Se rehízo el plan, se volvió a validar y no se perdió nada del proyecto.

### Pendientes Código

- [x] **S8: escribir el Plan 3.**
- [ ] **S9: ejecutar el Plan 3** (`docs/10`), con Sonnet 5.5 en esfuerzo high y Godot cerrado (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine, y agregar El Tue Tué y La Calchona a la noche 1.
- [ ] Planes 4 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos.
- [ ] Si al probar las respuestas delatan demasiado las características: agregarles señuelos (`docs/10`, "Fuera de este plan").
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Después de S9:** probar el chat en Godot (`docs/04`, G, unos 10 minutos).
- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] Refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos.
- [ ] **Escribir los señuelos** (`data/catalog.tres` y `messages.csv`). Cada lugar necesita al menos los que pide la noche (hasta 3); las pruebas avisan si faltan.
- [ ] Reemplazar los textos `[PROTO]` de `data/text/messages.csv` y `notebook.csv`.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 3 a 6. Para el chat: burbujas, botones (4 estados), pestañas y "escribiendo…". El tema `scenes/ui/chat_theme.tres` está listo para recibirlos. También faltan las barras de señal, el celular sin la hora y los dígitos LCD, los diales rediseñados, el mixer en piezas y el celular ampliado (`docs/06` §3).
- [ ] Elegir una tipografía pixel (`docs/03` §10). Debe tener `▒` (U+2592).

---

## Sesión 7 — 26 de octubre de 2026 (noche) — Plan 2 ejecutado: datos y textos

Ejecutado inline con `superpowers:executing-plans`, en Opus 5.5 (el registro proponía Sonnet 5.5). Benja autorizó todos los commits del plan en `main`, sin push.

### Realizado

- **Commit previo** con el trabajo de S6 que había quedado sin commitear: `docs/08`, los cambios de los documentos y `look_camera.gd.uid`.
- **Las 10 tareas de `docs/08`, con 78 pruebas OK y 0 fallidas** (`~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/run_tests.gd`):
  - clases de datos con `class_name` en `scripts/data/`: `ClueCategory`, `TraitData`, `ActionData`, `ObservationData`, `RuleData`, `EntityData`, `FriendData`, `NightData` y `ContentCatalog`;
  - `scripts/core/rule_evaluator.gd` (regla que se aplica, resultado de una respuesta y todas las situaciones posibles) y `scripts/core/content_validator.gd` (entidad, catálogo y textos, con los errores en español);
  - `data/text/messages.csv`, `notebook.csv` y `ui.csv`, con textos `[PROTO]`, registrados en `project.godot` con el español como idioma de respaldo;
  - `data/entities/trauco.tres` (ejemplo de formato), `data/friends/*.tres`, `data/nights/night_1.tres` a `night_5.tres` (valores de `docs/02` §6) y `data/catalog.tres`;
  - `test_catalog.gd` valida el contenido real cada vez que se corren las pruebas;
  - `docs/04`, sección F: revisar una entidad en el Inspector y cómo agregar una.
- **Textos `[PROTO]`** (Benja los reemplaza): `data/text/messages.csv` (lugar, características y valores de las observaciones del Trauco) y `data/text/notebook.csv` (folclore, acciones, preguntas y reglas). Los nombres y los lugares de las noches, en `ui.csv`, no son prototipo.
- `docs/06`: el Plan 2 queda marcado como ejecutado.
- **Push a GitHub** de los 11 commits (autorizado por Benja).
- **Pedido de Benja: nuevo `docs/09_propuesta_entidades.md`**, un borrador de El Tue Tué, La Calchona y El Trauco basado en el folclore (Wikipedia, BioBioChile, Currículum Nacional y Museo de Chiloé), para que Benja lo refine. Cada entidad trae características, acciones, observaciones, reglas, la intención de los mensajes, un ejemplo de solicitud e ideas de arte y sonido. Pasó el validador real (`validate_catalog`) sin errores. Por eso el Plan 3 pasa a `docs/10`.

### Errores encontrados

- **Godot 4.7.2 no genera el `.en.translation` si la columna `en` está entera vacía**, y el plan registraba los seis archivos `.translation`. Hay que tener al menos una celda `en` llena para que exista el `.en`. Se registran solo los tres `.es`; con `locale/fallback="es"` el inglés muestra el español (la prueba lo confirma). El `.en` se registra en el Plan 8, junto con la opción de idioma. `docs/08` está corregido.
- **Dos pruebas del plan pasaban aunque faltara el archivo que revisan.** En GDScript, un error en tiempo de ejecución (`null.rules`) corta la función sin registrar una falla, así que `test_reglas_del_ejemplo` y dos pruebas de `test_catalog.gd` daban OK sin el `.tres`. Se agregaron guardas que fallan si el archivo no carga y luego salen de la prueba. **Para los próximos planes:** comprobar con `check()` que lo cargado no sea `null` antes de usarlo.
- Al importar con las traducciones ya registradas pero sin generar, Godot muestra `Cannot open file …translation` una vez. Es esperado y desaparece en el import siguiente.

### Pendientes Código

- [x] **S7: ejecutar el Plan 2.**
- [ ] **S8: escribir el Plan 3** (solicitudes y chat) en `docs/10`, con Opus 5.5 en esfuerzo xhigh (`docs/00_log.md`).
- [ ] Pasar a `.tres` las entidades que Benja refine (en S8 o antes, si lo pide).
- [ ] Planes 4 a 9 según `docs/00_log.md`.
- [ ] Plan 8: registrar los `.en.translation` cuando la columna `en` tenga textos.
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Revisar El Trauco en el Inspector** (`docs/04`, F, unos 5 minutos).
- [ ] **Antes de S8 (2 de noviembre):** refinar las 3 entidades a partir del borrador de `docs/09_propuesta_entidades.md` (plantilla de `docs/02` §7). Las características llevan su frase clickeable entre asteriscos.
- [ ] Reemplazar los textos `[PROTO]` de `data/text/messages.csv` y `notebook.csv` cuando el Trauco definitivo esté diseñado.
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara: si convence, se queda; si no, se apaga (*Look Enabled*) y se quita el parallax.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 3 a 6: interfaz del chat y del cuaderno, barras de señal, celular sin la hora y dígitos LCD, diales rediseñados, mixer en piezas y celular ampliado (`docs/06` §3).
- [ ] Elegir una tipografía pixel (`docs/03` §10).

---

## Sesión 6 — 26 de octubre de 2026 (noche) — Plan 2 escrito: datos y textos

Plan escrito con `superpowers:writing-plans`, en Opus 5.5.

### Realizado

- **Nuevo `docs/08_plan_datos_textos.md`:** el Plan 2 en 10 tareas con código completo. Lleva las pruebas de 36 a 78:
  - clases `Resource` con `class_name` en `scripts/data/`: `TraitData`, `ActionData`, `ObservationData`, `RuleData`, `EntityData`, `FriendData`, `NightData` y `ContentCatalog`;
  - `scripts/core/rule_evaluator.gd`: qué regla se aplica, si una respuesta es correcta, de mayor riesgo o incorrecta, y todas las situaciones posibles;
  - `scripts/core/content_validator.gd`: revisa el contenido real al correr las pruebas y avisa en español (cantidades de la plantilla, ids que no existen, reglas que nunca se aplican, características compartidas por más de 2 entidades y textos que faltan);
  - `data/text/messages.csv`, `notebook.csv` y `ui.csv`, con textos `[PROTO]`;
  - El Trauco de ejemplo, los 3 amigos, las 5 noches (valores de `docs/02` §6) y `data/catalog.tres`;
  - sección F de `docs/04`: revisar una entidad en el Inspector y cómo agregar una.
- **Decisión de Benja:** la frase clickeable de una característica va **entre asteriscos** (`vio un *hombrecito*`). Anotada en `CLAUDE.md` y en `docs/02` §9.
- **Decisiones técnicas** (detalle en `docs/08`):
  - las reglas nombran las acciones por id;
  - cada noche lista sus entidades nuevas (ya no existe `intro_night`);
  - un catálogo reúne amigos y noches;
  - la columna `en` queda vacía.

  `docs/02` §10 ya está actualizado con el modelo nuevo.
- **Formato verificado en Godot 4.7.2** con un proyecto de prueba aparte, ya borrado:
  - arrays y diccionarios tipados en `.tres`;
  - el CSV se importa a `data/text/<archivo>.<idioma>.translation`;
  - una celda `en` vacía muestra el español;
  - `TranslationServer` funciona en las pruebas sin interfaz.

### Errores encontrados

- **Los corchetes de `docs/02` §9 chocaban con `[PROTO]` y con el BBCode del chat.** Se reemplazaron por asteriscos.
- **Enlazar el mismo sub-recurso de una acción desde una regla es frágil en el Inspector:** si se crea uno nuevo en vez de copiarlo, la regla queda apuntando a otra acción. Por eso las reglas usan ids.
- **Un `class_name` nuevo no existe para Godot hasta actualizar la caché de clases.** El plan importa (`--import`) después de crear cada clase.

### Pendientes Código

- [ ] **S7: ejecutar el Plan 2** (`docs/08`), con Sonnet 5.5 en esfuerzo high y Godot cerrado (`docs/00_log.md`).
- [x] **S6: escribir el Plan 2.**
- [ ] Planes 3 a 9 según `docs/00_log.md`.
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Menor: `tools/__pycache__/` quedó en git; agregarlo a `.gitignore` y quitarlo del repositorio cuando Benja apruebe.

### Pendientes Externos

- [ ] **Después de S7:** revisar El Trauco en el Inspector (`docs/04`, F).
- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara: si convence, se queda; si no, se apaga (*Look Enabled*) y se quita el parallax.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [ ] **Antes de S8 (2 de noviembre):** diseñar El Tue Tué, La Calchona y El Trauco con la plantilla de `docs/02` §7. Las características llevan su frase clickeable entre asteriscos.
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 3 a 6: interfaz del chat y del cuaderno, barras de señal, celular sin la hora y dígitos LCD, diales rediseñados, mixer en piezas y celular ampliado (`docs/06` §3).
- [ ] Elegir una tipografía pixel (`docs/03` §10).

---

## Sesión 5 — 26 de octubre de 2026 (noche) — Plan 1 ejecutado: escena del escritorio

Ejecutado inline con `superpowers:executing-plans`, en Opus 5.5. Benja autorizó todos los commits del plan en `main`, sin push.

### Realizado

- **Las 14 tareas de `docs/07`, con 32 pruebas OK y 0 fallidas** (`~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/run_tests.gd`):
  - ejecutor de pruebas propio en `test/`;
  - pantalla de 1280×720, aspect `keep`, filtro Nearest, snap a píxel, color de fondo y `desk.tscn` como escena principal;
  - `pc_sprite` sin las capas `Entry` y `screen_sprite` importado como textura (el cambio de importador por archivo funcionó, sin necesidad del plan B);
  - matemática del dial, del parallax y de la opacidad por píxel;
  - shader de contorno y `ClickableSprite`, `DialGauge`, `ChatEntry` y `ChatPanel` provisional;
  - `scenes/desk/desk.tscn`, con todo el arte en su lugar, el parallax de la pared (±3, ±2) y el del exterior (±2, ±1 extra).
- **Comparación con la maqueta (`tools/compare_png.py`): 89,6 % al principio y 99,3 % después de que Benja integró la sombra en `background_sprite`.** Fuera de las zonas explicadas solo difieren **63 px (0,01 %)**, así que todo el arte está en su posición exacta. Las diferencias por zona, en la primera comparación:

  | Zona | Píxeles | Causa |
  | --- | --- | --- |
  | Esquina superior derecha (x ≥ 1000) | 9,70 % → 0,03 % | A `background_sprite` le faltaba la capa de sombra; Benja la integró |
  | Diales | 0,28 % | Las agujas apuntan según su valor (1,0 = 120°), no hacia arriba |
  | Última fila | 0,28 % | La maqueta tiene transparentes las filas y = 718–719 (error conocido del maestro) |
  | Termómetro | 0,07 % | No está en `background_sprite`; Benja decidió dejarlo fuera |
  | Entradas | 0,07 % | Ahora tienen los nombres |

- **Escalado a 1080p (Tarea 13):**
  - `--write-movie` graba siempre a 1280×720, así que el ×1,5 se simuló con Nearest sobre recortes del teclado y de un dial;
  - los grosores alternan entre 1 y 2 px; se nota de cerca, pero no rompe la imagen;
  - **recomendación: mantener Nearest en la v1** y dejar el shader de escalado suave en la lista posterior a la v1. Benja decide tras probarlo en su monitor (`docs/04`, D).
- `docs/04`: nuevas secciones C (revisar la escena), D (probar el escalado) y E (mover un objeto).
- **Cambios pedidos por Benja tras probar el juego:**
  - **Termómetro fuera** del arte y del juego (`CLAUDE.md`, diseño v2, `docs/03`, `docs/06` y `art/positions.md`).
  - **El chat se cierra con un clic fuera del panel.** El clic no se consume: si cae en la entrada de otro amigo, se abre su chat.
  - **Cámara que mira hacia el mouse (a prueba)**, en lugar del parallax por planos: zoom ×1,05 y desplazamiento hacia el mouse hasta el margen del zoom. Una prueba confirma que el punto bajo el mouse es el mismo que sin zoom, así que todo sigue alcanzable. Se ajusta o se apaga en el Inspector (`LookCamera`: *Look Enabled*, *Look Zoom* y *Follow Speed*). `parallax_rig.gd` se borró.
  - 36 pruebas OK, 0 fallidas; la comparación con la maqueta (sin cámara) sigue en 99,3 %.
- 15 commits en `main`, con push a GitHub (autorizado por Benja). Después, 3 commits más por los cambios pedidos, sin push.

### Errores encontrados

- **El ejecutor de pruebas del plan tenía dos fallas** (corregidas en `test/run_tests.gd`):
  - una suite cuyo script no cargaba se saltaba en silencio y no contaba como falla;
  - `SceneTree._initialize()` corre **antes** de que la raíz entre al árbol, así que los nodos agregados ahí no recibían `_ready` ni tenían viewport. Ahora las suites corren diferidas (`call_deferred`).
- **El shader de contorno del plan no compilaba en GL Compatibility:** no acepta `TEXTURE` como argumento `sampler2D` de una función propia. Ahora el muestreo va dentro de `fragment()`.
- **A `background_sprite` le faltaba la capa de sombra** de la esquina superior derecha. Benja la integró y aplanó el archivo: corregido. El termómetro queda fuera por decisión de Benja.
- **La aguja rotada se ve dentada incluso a ×1**, porque girar pixel art con Nearest deforma sus bordes. Tenerlo en cuenta en el rediseño de los diales (por ejemplo, agujas pre-dibujadas en varios ángulos).
- **Godot reescribe `project.godot` al importar:** quitó `aspect="keep"` porque es el valor por defecto, y reordenó líneas. No es un problema (la prueba lo confirma).
- **`Camera2D` ya tiene una propiedad `enabled`**: la de la cámara nueva se llama `look_enabled`.
- **El zoom de la cámara (×1,05) escala el pixel art** y puede dar píxeles de ancho desparejo que titilan al moverse. Es una excepción a la regla 10, aceptada para probar.
- **Error de Claude:** una línea suelta (`cat >` sin entrada) colgó el primer comando 5 minutos. No afectó al proyecto.

### Pendientes Código

- [ ] **S6: escribir el Plan 2** (datos y textos), con Opus 5.5 en esfuerzo high (`docs/00_log.md`).
- [x] Volver a comparar con la maqueta tras el arreglo de `background_sprite`: 99,3 %.
- [x] Commitear los `.uid` generados por Godot.
- [ ] Planes 3 a 9 según `docs/00_log.md`.
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [x] **S5: ejecutar el Plan 1.**

### Pendientes Externos

- [ ] **Revisar la escena en Godot** (`docs/04`, C), sobre todo la cámara: si convence, se queda; si no, se apaga (*Look Enabled*) y se quita el parallax.
- [ ] **Probar el escalado a pantalla completa y decidir** si se queda Nearest (`docs/04`, D).
- [x] Termómetro: queda fuera del juego.
- [x] Sombra de la esquina superior derecha integrada en `background_sprite`.
- [ ] **Antes de S8 (2 de noviembre):** diseñar El Tue Tué, La Calchona y El Trauco con la plantilla de `docs/02` §7.
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 3 a 6: interfaz del chat y del cuaderno, barras de señal, celular sin la hora y dígitos LCD, diales rediseñados, mixer en piezas y celular ampliado (`docs/06` §3).
- [ ] Elegir una tipografía pixel (`docs/03` §10).
- [x] Push a GitHub de los commits de esta sesión (autorizado).

---

## Sesión 4 — 26 de octubre de 2026 (tarde) — Orden del arte, repositorio y registro de sesiones

### Realizado

- **Arte nuevo verificado contra el maestro:**
  - `background_sprite` (1280×720) va en (0, 0) y ya cubre la última fila de píxeles;
  - `exterior_sprite` (251×297) calza al 100 % con el hueco del vidrio, en (273, 121).
- **`art/` ordenado** (autorizado por Benja):
  - `arrrow_sprite` pasó a llamarse `arrow_sprite`;
  - el maestro y su PNG quedaron en `art/_layout/` (`scene_layout.*`), que Godot ignora;
  - se borraron los `.import` sobrantes;
  - Godot reimportó todo: 17 sprites, ninguno con error.
- **Plan 1 (`docs/07`) actualizado:**
  - fondo con `background_sprite`, ya no con el maestro;
  - exterior recortado al vidrio, con su propio parallax (±2, ±1 sobre la pared);
  - nombres nuevos y maqueta en `art/_layout/scene_layout.png`;
  - corregida la verificación de importación (las exitosas no escriben `valid`);
  - regla de commits agregada.
- **Nuevo `docs/00_log.md`:** registro de sesiones con la siguiente (S5), qué documentos son planes que se ejecutan, la secuencia S5 a S23 con modelo y esfuerzo, y los cambios a la secuencia.
- **`CLAUDE.md`:** leer `docs/00_log.md` al empezar y actualizarlo al cerrar; preguntar antes de cada commit; remoto de GitHub; ubicación de la maqueta.
- `art/positions.md` y `docs/06` §3 actualizados.
- **Primer commit y push** a `https://github.com/benjasaldias/SpookDial.git` (autorizado por Benja).

### Errores encontrados

- **`docs/07` esperaba `valid=true` en los `.import`**, pero las importaciones exitosas no escriben esa línea. Corregido.
- **`exterior_sprite` mide justo lo que el vidrio:** al moverse deja ver 1 a 2 px del exterior pintado en `window_sprite`. Es aceptable; si se nota, agrandarlo 8 px por lado (`art/positions.md`).

### Pendientes Código

- [ ] **S5: ejecutar el Plan 1** (`docs/07`), con Sonnet 5.5 en esfuerzo high y Godot cerrado (`docs/00_log.md`).
- [ ] Planes 2 a 9 según `docs/00_log.md`.
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [x] Primer commit y push.
- [x] Ordenar `art/sprites/`.

### Pendientes Externos

- [ ] **Antes de S8 (2 de noviembre):** diseñar El Tue Tué, La Calchona y El Trauco con la plantilla de `docs/02` §7.
- [ ] Godot: volver al proyecto de OneDrive en el Project Manager, si todavía no lo hiciste (`docs/04`, A).
- [ ] Arte para los planes 3 a 6: interfaz del chat y del cuaderno, barras de señal, celular sin la hora y dígitos LCD, diales rediseñados, mixer en piezas y celular ampliado (`docs/06` §3).
- [ ] Opcional: `exterior_sprite` y `background_sprite` con 8 px extra por lado.
- [ ] Elegir una tipografía pixel (`docs/03` §10).
- [x] `background_sprite` y `exterior_sprite`.
- [x] Crear el repositorio en GitHub.

---

## Sesión 3 — 26 de octubre de 2026 — Diseño cerrado, arte revisado y Plan 1

### Realizado

- **Decisiones de Benja** (en `CLAUDE.md` y en el diseño v2):
  - los amigos **nunca dicen el nombre** de la entidad; se identifica de memoria o **clickeando todas las características destacadas** (espera de unos 3 s);
  - se responde desde la página abierta del cuaderno;
  - cada regla marca la **acción correcta** y la **de mayor riesgo**, que da un video extra;
  - **no existe "Grabar"**;
  - la cuota la cubren los **envíos programados**;
  - si cualquiera de los 3 diales llega a 0, se pierde la noche;
  - el proyecto **se queda en OneDrive**.
- **"Grabar" corregido:** salió por error de una propuesta rechazada de la sesión 1. Se quitó del diseño v2, de `docs/02` y de `CLAUDE.md`.
- **Diseño v2:** §8 (identificación, preguntas, respuesta y reglas), §9 (consecuencias), §10 (diales y cuota), §12 (cuaderno) y §20 (nada por confirmar). `docs/02` reescrito.
- **Calendario recalibrado** en `docs/05` (vamos una semana atrás). El buscador por rasgos sale de la lista posterior a la v1, porque lo reemplazan las características clickeables.
- **Arte revisado:** los 15 archivos de `art/sprites/` se compararon píxel a píxel con el maestro, y las posiciones exactas quedaron en `art/positions.md`. Inventario y faltantes en `docs/06` §3.
- **Nuevo `docs/06_plan_v1.md`:** la v1 dividida en 9 planes, con arquitectura, criterios de cierre y arte faltante por plan.
- **Nuevo `docs/07_plan_escena_arte.md`:** el Plan 1 paso a paso (skill `superpowers:writing-plans`), en 14 tareas con código completo, 32 pruebas, comparación visual con la maqueta y prueba de escalado a 1080p.
- **Entorno:**
  - ruta de Aseprite corregida en `editor_settings-4.7.tres` (con respaldo previo);
  - los 16 `.aseprite` reimportados y verificados (animaciones y tamaños correctos);
  - copia de `C:\dev\spook-dial` borrada, tras confirmar que no tenía nada propio;
  - git reiniciado en OneDrive con su carpeta interna en `/mnt/c/dev/spook-dial.git`;
  - MCP `godot` configurado para la carpeta de OneDrive (y quitado de `C:\dev`).

### Errores encontrados

- **Los 16 `.aseprite` estaban con `valid=false`.** La ruta de Aseprite del paso B nunca se guardó en Godot. Corregida.
- **Godot no reintenta importaciones fallidas.** Borrar el `.md5` no basta: hay que borrar el `.import` (o el `.md5` y el `.res`). Anotado en `CLAUDE.md` y corregido en la Tarea 3 del Plan 1.
- **OneDrive interfiere con la edición:** varias ediciones respondieron "no such file", aunque el cambio quedó escrito. Anotado en `CLAUDE.md`.
- **"Grabar" se había colado en el diseño v2** sin que Benja lo aprobara. Corregido.
- **Pendiente de arte:**
  - el celular sigue con "00:00" dibujado;
  - los diales siguen con cara de reloj;
  - la ventana no tiene el exterior separado;
  - no existe `wall_sprite` (se usa el maestro como fondo provisional);
  - en `art/sprites/` sobran un PNG duplicado y un `icon.svg.import`.

### Pendientes Código

- [ ] **Siguiente sesión: ejecutar el Plan 1** (`docs/07`), con Godot cerrado durante los pasos sin interfaz.
- [ ] Primer commit y push cuando Benja cree el repositorio en GitHub (con su aprobación).
- [ ] Ordenar `art/sprites/` (`docs/06` §3) cuando Benja lo apruebe.
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Planes 2 a 9: escribir cada uno en detalle al comenzar su semana (`docs/06` §2).
- [x] Corregir la ruta de Aseprite y verificar la importación (sesión 2).
- [x] Plan de implementación del Hito 1: reemplazado por los Planes 1 a 4 de `docs/06`.

### Pendientes Externos

- [ ] **Godot:** volver al proyecto de OneDrive en el Project Manager (`docs/04`, A).
- [ ] **Crear el repositorio privado en GitHub.**
- [ ] **Entidades:** las 3 primeras (El Tue Tué, La Calchona y El Trauco) con la plantilla nueva de `docs/02` §7. Hacen falta para la semana 2.
- [ ] **Arte para el Plan 1:**
  - `wall_sprite` (Background + Shading + Thermometer, idealmente 1296×736);
  - separar el exterior de la ventana.
- [ ] **Arte para los planes 3 a 5:**
  - interfaz del chat y del cuaderno;
  - barras de señal;
  - celular sin la hora y dígitos LCD;
  - diales rediseñados (`docs/06` §3).
- [ ] Aprobar el orden de `art/sprites/` y decidir si se renombra `arrrow_sprite`.
- [ ] Elegir una tipografía pixel (candidatas en `docs/03` §10).
- [ ] Sonido (semana 6).
- [x] Revisar el diseño v2 y responder sus puntos por confirmar.
- [x] Corregir la ruta de Aseprite: la corrigió Claude.

---

## Sesión 2 — 15 de octubre de 2026 (noche) — Decisiones, diseño v2 y cambio a C:\dev

### Realizado

- Benja respondió las 17 preguntas de la sesión 1 y 4 más (ubicación, cuota, identificación y diseño v2). Todas las decisiones quedaron en `CLAUDE.md`. Las más importantes:
  - acciones propias por entidad, con reglas estilo Keep Talking;
  - final único, con la cuota de contenido como condición para ganar cada noche;
  - señal por amigo con Audio Sync individual;
  - 7 entidades, con los Brujos de Chiloé solo en la historia;
  - el juego es estrictamente el escritorio;
  - entrega el **10 de diciembre**.
- Diseño v2 escrito en `spook_dial_design.md`. El original quedó en `spook_dial_design_v1.md`.
- `docs/02_bucle_central.md` reescrito: reglas por entidad, estática, señal por amigo, valores iniciales, plantilla de entidad, textos en CSV y modelo de datos.
- Nuevo `docs/05_plan_produccion.md`: alcance por prioridad (v1, prioridad 2 y lo de después), calendario al 10 de diciembre y riesgos.
- `docs/03_plan_arte.md` actualizado: plano de pared con parallax leve, `room_wall` y `room_desk`, perillas de los faders, barras de señal y calendario.
- `docs/01` marcado como histórico, con una tabla de qué pasó con cada propuesta. `docs/04` reescrito con el estado de cada paso.
- Proyecto copiado a `C:\dev\spook-dial`, sin `.godot/`. La copia de OneDrive queda como respaldo.
- Git inicializado en `C:\dev\spook-dial` (rama `main`, `core.filemode=false`), sin commits.
- Script `~/tools/godot-wsl.sh`: ejecuta el Godot de Windows desde WSL traduciendo las rutas.
- MCP `godot` configurado **solo para `C:\dev\spook-dial`** (scope local): `GODOT_MCP_ROOT=/mnt/c/dev` y `GODOT_EXECUTABLE=~/tools/godot-wsl.sh`. La configuración global, que usan los otros proyectos de `~/godot-games`, no se tocó.
- Verificado:
  - Aseprite Wizard 9.8.0 está instalado y activado, con SpriteFrames como importador por defecto;
  - el proyecto copiado **carga sin errores en Godot 4.7.2 con el plugin activado** (importación sin interfaz);
  - Aseprite 1.3.18.6 responde en la ruta de Steam;
  - el MCP resuelve la carpeta y el ejecutable correctos.
- Cargado el skill `superpowers:brainstorming`: el diseño v2 es su "spec" y queda esperando la revisión de Benja.

### Errores encontrados

- **La ruta de Aseprite no quedó guardada en Godot.** `editor_settings-4.7.tres` todavía tiene la por defecto (`C:\Steam\…`), así que importar `.aseprite` fallaría (`docs/04`, B).
- **Godot de Windows no puede abrir proyectos dentro de WSL** (su explorador no sale de C:). La copia de `~/godot-games/spook-dial` quedó desactualizada; no es la que Benja movió.
- **El servidor MCP llama a Godot con rutas de Linux**, que el ejecutable de Windows no entiende. Resuelto con `~/tools/godot-wsl.sh`.
- **`project.godot` tiene `aspect = expand`.** Se ajusta tras la prueba de escalado.

### Pendientes Código

- [x] Reconfigurar el MCP y hacer `git init` (sesión 1).
- [x] Actualizar `spook_dial_design.md` a v2 (sesión 1).
- [x] ~~Instalar Aseprite Wizard desde GitHub~~: lo instaló Benja.
- [ ] Borrar `~/godot-games/spook-dial` cuando Benja lo pida.
- [ ] Primer commit y push cuando Benja cree el repositorio en GitHub (con su aprobación).
- [ ] Cuando Benja apruebe el diseño v2: plan de implementación del Hito 1 con `superpowers:writing-plans`.
- [ ] Prueba de escalado a 1080p (×1,5): filtro Nearest contra un shader de escalado suave, más el parallax de la ventana y la pared. Con el resultado, fijar la pantalla en `project.godot`.
- [ ] Estructura de carpetas y autoloads (`GameState`, `EventBus`, `AudioManager`, `SaveManager`).
- [ ] Modelo de datos (`docs/02` §10) y carga de textos desde `data/text/*.csv`, con prototipos `[PROTO]`.
- [ ] Hito 1, prototipo del bucle central (`docs/05`, v1 #1 y #2) con 3 entidades y arte provisional.
- [ ] Shader de contorno para el resaltado al pasar el mouse, y detección de clic por píxel.

### Pendientes Externos

- [ ] **Revisar el diseño v2** (`spook_dial_design.md`) y decidir los 3 puntos "por confirmar" de su §20.
- [ ] `docs/04`:
  - A: cambiarse a `C:\dev` en Godot y en VS Code;
  - B: corregir la ruta de Aseprite;
  - C: prueba con un archivo.
- [ ] Crear el repositorio privado en GitHub.
- [ ] Arte P0:
  - corregir los 2 errores del maestro;
  - separar los planos (`room_wall` con 8 px extra por lado, `room_desk` y `exterior`) y los objetos (`docs/03` §5 y §7);
  - dejar en blanco la pantalla del PC y la hora del celular;
  - anotar las posiciones en `art/positions.md`.
- [ ] Arte P1: interfaz del chat, entradas con barras de señal, avatares, íconos, diales rediseñados, mixer en piezas (con las perillas de los faders), LED, dígitos LCD y cursor.
- [ ] Entidades: El Tue Tué, La Calchona y El Trauco con la plantilla de `docs/02` §7 **antes del 25 de octubre**; las 7 antes del 18 de noviembre.
- [ ] Elegir una tipografía pixel con ñ, tildes, ¿ y ¡ (candidatas en `docs/03` §10).
- [ ] Sonido (desde el Hito 3): lista de efectos y ambientes, y bibliotecas con licencia clara.
- [x] Responder las preguntas abiertas.
- [x] Decidir la ubicación del proyecto.
- [x] Recargar VS Code: los plugins y el MCP se cargaron en esta sesión.
- [x] Confirmar la fecha de entrega: 10 de diciembre, completo y jugable.

---

## Sesión 1 — 15 de octubre de 2026 — Planificación (sin código)

### Realizado

- Lectura completa de `spook_dial_design.md` y análisis crítico en `docs/01_analisis_diseno.md`: 14 contradicciones, 14 debilidades, alcance recortado, calendario de 11 semanas y 17 preguntas abiertas.
- Análisis del arte, del PNG y del archivo maestro `SpookDial_Sprites.aseprite`, leído sin modificarlo:
  - 20 capas con sus coordenadas;
  - 2 frames y sus diferencias;
  - el arte es nativo a 1280×720, con detalle de 1 px y 268 colores.
- Diseño del bucle central (chat, cuaderno-buscador, preguntas de seguimiento y "Pedir contenido") en `docs/02_bucle_central.md`.
- Plan de arte en `docs/03_plan_arte.md` e instrucciones de Godot en `docs/04_instrucciones_godot.md`.
- Archivos creados: `CLAUDE.md`, `resumen.md`, `docs/` (con `.gdignore`), `art/_layout/.gdignore` y `art/positions.md` (con las coordenadas actuales y el centro de cada dial).
- Decisiones de Benja:
  - si un amigo muere, se reinicia la noche;
  - se mantiene la resolución de 1280×720;
  - Audio Sync se juega en el mixer;
  - el termómetro es decorativo;
  - la entrega es en unos 2,5 meses, y Benja trabaja solo con Claude.
- Verificado:
  - Godot 4.7.2 (Windows) se puede ejecutar desde WSL;
  - el servidor MCP `godot` arranca sin errores;
  - existe Aseprite Wizard v9.8.0 para Godot 4 (pide 4.3 o más; no confirma 4.7).

### Errores encontrados

- **Arte:** la cel de `Background` está en y = −2, así que las filas y = 718–719 quedan **transparentes** en ambos frames (también en el PNG exportado).
- **Arte:** en el frame 2, el brillo verde del LED del micrófono (36 px semitransparentes en x 856–861, y 590–595) está pintado en la capa `SoundMixer` y no en `Microphone`.
- **Arte:** el frame 2 mezcla cambios independientes: el color de las entradas del PC, los ojos de la ventana, la franja de luz de luna en el escritorio, el sombreado del mixer y el LED del micrófono. En una sola línea de tiempo no se pueden animar por separado; se resuelve separando archivos (`docs/03`).
- **Arte y diseño:** los diales parecen relojes (tienen 12 marcas) y se distinguen solo por color (verde, rojo y amarillo). Es un problema de lectura y de daltonismo.
- **Diseño:** 14 contradicciones o vacíos en `spook_dial_design.md` (muerte, Sanity, Trust, contenido extra, Connection, Audio Sync, chat "gibberish", objetos, entidades, finales…). El detalle y la resolución están en `docs/01` §1.
- **Entorno:** el proyecto vive en OneDrive (riesgo de conflictos de sincronización con `.godot/`) y no tiene git.
- **Entorno:** hay una copia duplicada del proyecto en `~/godot-games/spook-dial`. El MCP `godot` solo puede trabajar ahí (`GODOT_MCP_ROOT`), no en la carpeta real.
- **Entorno:** los plugins `superpowers` y `godot` se instalaron minutos antes de la sesión y no se cargaron, igual que las herramientas del MCP `godot`. Hay que recargar VS Code.

### Pendientes Código

- [ ] Cuando Benja decida la ubicación del proyecto: reconfigurar el MCP `godot` (`GODOT_MCP_ROOT`), hacer `git init` con su aprobación y borrar la copia duplicada.
- [ ] Si Benja no pudo instalar Aseprite Wizard desde AssetLib: instalar la v9.8.0 desde GitHub en `addons/`.
- [ ] Prueba de escalado a 1080p (×1,5): filtro Nearest contra un shader de escalado suave, más el parallax de la ventana. Con el resultado, fijar la configuración de pantalla en `project.godot`.
- [ ] Estructura de carpetas y autoloads (`GameState`, `EventBus`, `AudioManager`, `SaveManager`).
- [ ] Modelo de datos como Resources (`TraitData`, `EntityStateData`, `EntityData`, `FriendData`, `NightData`), según `docs/02` §13.
- [ ] Hito 1, prototipo del bucle central con arte provisional:
  - escena del escritorio con objetos clickeables;
  - panel de chat;
  - generador de solicitudes y temporizadores;
  - cuaderno-buscador con marcadores;
  - medidores y reloj de la noche;
  - victoria, derrota y reinicio con pantalla explicativa.
- [ ] Shader de contorno para el resaltado al pasar el mouse, y detección de clic por píxel.
- [ ] Actualizar `spook_dial_design.md` a v2 cuando Benja responda las preguntas, con su aprobación.

### Pendientes Externos

- [ ] **Responder las preguntas abiertas** (`docs/01` §7).
- [ ] Decidir la ubicación del proyecto (recomendado: `C:\dev\spook-dial`, fuera de OneDrive) y si se usa GitHub (`docs/04`, A).
- [ ] Recargar VS Code (*Developer: Reload Window*) para cargar `superpowers`, `godot` y el MCP.
- [ ] Godot: instalar y configurar Aseprite Wizard, y hacer la prueba (`docs/04`, B a F).
- [ ] Arte P0:
  - corregir los 2 errores del maestro;
  - separar los planos y los objetos (`docs/03` §5 y §7);
  - dejar en blanco la pantalla del PC y la hora del celular;
  - separar el exterior de la ventana;
  - anotar las posiciones en `art/positions.md`.
- [ ] Arte P1: interfaz del chat, entradas del PC, avatares, íconos de acción y de rasgo, diales rediseñados con íconos, mixer en piezas, LED genérico, dígitos LCD y cursor.
- [ ] Escritura: bestiario de 6 entidades con la plantilla de `docs/02` §14, y las voces de los amigos.
- [ ] Elegir una tipografía pixel con ñ, tildes, ¿ y ¡ (candidatas en `docs/03` §10).
- [ ] Confirmar la fecha exacta de entrega y qué exige.
- [ ] Sonido (desde el Hito 3): lista de efectos y ambientes, y bibliotecas con licencia clara.
