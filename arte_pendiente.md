# Arte pendiente

Todo el arte que falta para la v1, en un solo lugar. Actualizado el 9 de diciembre de 2026 (la cinemática final, `docs/46`, versión 3).

- **Cómo usar esta lista:** dibuja en el orden que prefieras y avísale a Claude cuando una pieza esté lista. La integración se hace en una sesión aparte.
- **Mientras tanto:** todo lo marcado "provisional" ya funciona en el juego con un reemplazo hecho en Godot, así que nada bloquea la programación.
- **Lo que dibujó Claude** (10 de noviembre) está en `art/ui/` y lo genera `tools/make_ui_art.py`, con la paleta de tus sprites. Ya no es provisional, pero lo puedes redibujar: deja tu PNG con el mismo nombre en `art/ui/` y no vuelvas a correr el script, porque lo pisaría.
- **El arte se congela el 25 de noviembre** (`docs/05`).
- **Detalle técnico** (separar en Aseprite, tags y carpetas): `docs/03_plan_arte.md`. Estado de los archivos actuales: `docs/06_plan_v1.md` §3.

## Reglas para todo el arte

- 1 píxel de arte = 1 unidad de Godot, con la paleta actual (268 colores). Nada se escala, salvo las **vistas ampliadas**, que se pueden dibujar a la mitad y mostrar a ×2 exacto.
- Archivos `.aseprite` en `art/sprites/` (o en las carpetas de `docs/03` §8), con nombres en inglés y en `snake_case`. Las capas de referencia llevan el prefijo `ref_` y van ocultas.
- Texto: no hace falta dibujarlo. Los nombres, números y la hora los escribe Godot con la fuente Departure Mono.
- Si un objeto cambia de posición, anota la nueva en `art/positions.md`.

---

## 1. Alta: reemplaza piezas provisionales que ya están en el juego

| Pieza | Tamaño | Qué incluye | Qué hay hoy |
| --- | --- | --- | --- |
| ~~**Mixer visto desde arriba**~~ ✅ Claude (`art/ui/mixer_body.png` y `mixer_fader_cap.png`). Si lo redibujas: | 440×430, o 220×215 a ×2 | El cuerpo visto desde arriba; **dos VU-metros azules** (el de la izquierda muestra el ritmo de Matías y el de la derecha, el del amigo), con su aguja aparte o en frames por nivel; la perilla de un fader (Godot la usa en los 3 canales y la sube o baja según la señal); un LED por canal; una fila de luces para el ritmo (8 o 16, encendida y apagada). Las perillas y los botones de adorno, como en tu mixer del escritorio. | Pixel art de Claude; Godot dibuja encima las agujas, las luces, las perillas de los faders y los textos. Ver `C:\dev\capturas\arte_mixer.png`. |
| ~~**Marco del celular ampliado**~~ ✅ Claude (`art/ui/phone_frame.png`), en el azul de tu celular del escritorio | 260×520, o 130×260 a ×2 | Solo el celular de frente, con la pantalla vacía: el agujero de la pantalla va de (14, 18) a (246, 496). Godot dibuja encima la hora, el feed y las fotos. Las fotos ya están (`art/phone/`). | Pixel art de Claude. Ver `C:\dev\capturas\arte_snapgram.png`. |
| ~~**Botón del flash**~~ ✅ Claude (`art/ui/phone_flash_button.png`, S21j: el rayo solo no parecía un botón) | 3 cuadros de 14×14 en fila: normal, con el mouse encima y apretado | Un botón con relieve que se estira como 9-slice (márgenes de 4): borde negro, luz arriba y sombra gruesa abajo; apretado, hundido. El rayo y "FLASH" los pone Godot encima. | Pixel art de Claude. Si lo cambias, hay que volver a grabar los videos `hand` y `phone` de las tarjetas (`tools/make_tutorial_videos.sh hand phone`). |
| ~~**Barras de señal**~~ ✅ Claude (`art/ui/signal_bars.png`; sin señal llevan una x) | 19×12 | 6 estados: de 0 a 5 barras. Que se distingan llenas de vacías sin depender del color. | Pixel art de Claude. |
| **Diales rediseñados** | Como `dial_sprite` (112×113) | Cara de manómetro con un ícono para cada uno (Connection, Sanity y Trust) y un LED de alerta. La aguja sigue siendo `arrow_sprite`. | `dial_sprite` con cara de reloj. |
| ~~**Celular del escritorio sin la hora** y **dígitos**~~ ✅ tuyos (S21w, 26-nov) | `phone_sprite` (86×55, con los dos puntos y su animación) y `digits_sprite` (10 cuadros de 11×12, uno por dígito, con el dígito de nombre) | El celular con la burbuja y el perrito, y los dígitos inclinados como la pantalla. | Godot pone los 4 dígitos en x 29, 40, 55 y 66, y y 5, dentro del celular (2 px entre los dos puntos y cualquier dígito). Si cambias el tamaño de los dígitos o mueves los dos puntos, avisa para moverlos. |
| **Bocetos del cuaderno** (la hoja y las pestañas ya están: ✅ Claude) | Unos 96×96 | **Un boceto por entidad** (7 en total), dibujado como a lápiz en la hoja cuadriculada. | La hoja de cuaderno universitario (`art/ui/notebook_page.png`) y las pestañas como notas adhesivas, en Departure Mono. Sin bocetos. Ver `C:\dev\capturas\arte_notebook.png`. |
| ~~**Medallones de la nota**~~ ✅ tuyos (`art/sprites/medallion_sprite.aseprite`, 28-nov) | 36×36, un cuadro por nota con su tag (`C`, `B`, `A` y `S`) | El juego los muestra a ×7 (252×252). Tu capa negra de fondo llena el cuadro: el juego vuelve transparente solo el negro de las esquinas, el que toca el borde, y el de adentro se queda. Si dejas las esquinas transparentes en Aseprite, no cambia nada. | Integrados en S21aa. Si cambias el tamaño, avisa para acomodar el resplandor y el nombre. |
| Rombos de los puntos (opcional) | 11×11 cada uno | `end_pip_full.png` (en grises: Godot lo tiñe del metal de la nota) y `end_pip_empty.png` (un engaste oscuro). | Provisionales de Claude (`art/ui/end_pip_*.png`). |
| Pantalla de derrota (opcional) | 1280×720 | Un fondo propio para "Perdiste la noche", si quieres más que el marco. La victoria ya no usa marco (S21aa): es el escritorio que se aclara como un amanecer. | El escritorio oscurecido y un marco de placa (`art/ui/menu_frame.png`, de Claude) con botones de aparato. Ver `C:\dev\capturas\s21aa\s21aa_1280_lost.png`. |

## 2. Media: piezas de las entradas del PC y del escritorio

| Pieza | Tamaño | Qué incluye | Qué hay hoy |
| --- | --- | --- | --- |
| Íconos de estado de las entradas | 12 a 16 px, en una grilla de 16×16 | Conectado, desconectado, esperando, herido, aturdido y video. | Godot lo dice con texto ("Sin señal", "Aturdido 12", "Video 12"). |
| Marcas de vida de las entradas | Unos 6×10 | Llena y vacía. | Rectángulos de Godot. |
| Fondo neutro de las entradas | 243×26 | Un fondo que Godot tiñe para alerta, sin señal o seleccionada. **Ojo:** hoy, en el frame rojo de alerta, los segundos del temporizador tocan el ícono ⚠; si rehaces ese frame, deja libres unos 8 px a la derecha. | `entry_sprite` (`idle` y `warning`). |
| Ícono del contador de videos | Pequeño | Va junto a "Videos: 1 de 3" en el PC. | Solo texto. |
| Luces del PC y del escritorio | Como en el maestro | `pcLightOver`, `pcLightUnder` y `pcDesklight` como archivos aparte, para que Godot cambie su intensidad y color (Plan 7). | Pintadas en el fondo. |
| LED genérico | Unos 8×8 | Encendido y apagado. Se reutiliza en el micrófono y los diales. | El brillo del micrófono está pintado. |
| Avatares de los amigos | Unos 24×24 | 3 amigos × 3 expresiones: normal, asustado y herido. | No hay avatares: el chat muestra el nombre en su color. |
| Cursor | 16×16 o 32×32 | Normal y mano. | El cursor del sistema. |

## 3. Para los planes 7 y 8

| Pieza | Para qué | Notas |
| --- | --- | --- |
| **Screamers** | Plan 7 | Manos o un rostro que tapan la pantalla (2 o 3 frames) y una criatura que se asome por la ventana, si quieres animarla. La figura de la ventana (`enemy_sprite`) aparece como screamer y, desde el 4 de noviembre, es la criatura que se asoma (sin animación de entrada). ~~La mancha de tinta~~ ✅ Claude: 3 cuadros que salpican y chorreones que bajan (`art/ui/ink_*.png`). |
| Animación de las cortinas al abrirse y cerrarse | Plan 9 | Opcional. Hoy cambian de golpe entre `Open` y `Closed`, los 2 estados que dibujó Benja. El viento (`Wind`, ✅ tuyo, S21w) solo se ve con las cortinas abiertas. **Ojo:** los cuadros 1 y 17 de `Wind` no son iguales a `Open` en la cortina derecha (el borde cambia 1 o 2 px), así que al empezar y al terminar una ráfaga ese borde salta un poco. Si quieres que no salte, deja el primer y el último cuadro de `Wind` iguales a `Open`. |
| ~~Las barras de Connection, Sanity y Trust~~ ✅ Claude | Plan 9 | Una placa de instrumento (`art/ui/hud_bars.png`) con barras de LED en segmentos. |
| ~~La batería del celular del escritorio~~ | Plan 9 | Se quitó la barrita verde (decisión de Benja, S21w): cruzaba la burbuja. La batería se ve al abrir el celular. |
| Luces del PC y del escritorio | Plan 7 | Las de la sección 2. Mientras tanto, el apagón oscurece todo el cuarto por igual. |
| Logo e íconos de Snapgram | S21c | Opcional. El logo hoy es "Snapgram" en Departure Mono a 22 px. Los íconos miden 11×11 (me gusta, comentar, enviar, guardar, inicio, buscar, publicar, videos y perfil), y hoy están hechos píxel por píxel en `scripts/ui/phone_icons.gd`. |
| **Logo** ✅ Benja | Plan 8 | `art/sprites/kalku_title_logo_sprite.aseprite` (140×40), a ×3 en el menú (30-nov). El fondo del menú es el arte del título (`scenes/menu/title_art.tscn`), con la silueta de Matías de Benja (`mati_title_sprite.aseprite`, 572×390). |
| Pantalla entre noches | Plan 8 | La página del canal, con el contenido de la noche. |
| **La Mano** (`hand_sprite`, ✅ tuya, 3 cuadros) | Plan 9.1 | Ya está en el juego, y en el video de su tarjeta de la noche 0 (si cambia, hay que volver a grabarlo: `tools/make_tutorial_videos.sh`). **Ojo:** el lado derecho del cuarto es casi negro, así que a mitad de camino la Mano no se ve (`C:\dev\capturas\plan91_mano_camino.png`): recién aparece en los últimos 3 o 4 s, sobre la pared, y antes solo la delata el crujido. Si quieres que se vea antes, sirven unos pelos o un borde un poco más claros en el brazo. Opcional: un cuadro de "agarre" propio y una animación de retirada al flash (hoy desaparece de golpe). |
| El ícono de la llamada grupal ✅ Claude | Plan 9.7 | Un auricular que suena, de 11×11 y en blanco (`art/ui/chat_call.png`, de `tools/make_ui_art.py`): Godot lo pinta del color de la terminal en el encabezado del chat y en las entradas del PC. Si lo redibujas, del mismo tamaño y en blanco. |
| Las marcas de la tabla del cuaderno ✅ Claude | Plan 9.2 | ✓, ✗ y la calavera, de 9×9 (`art/ui/mark_*.png`, de `tools/make_ui_art.py`). Si las redibujas, del mismo tamaño. |
| Un boceto de Gonzalo para su página de la noche 0 | Plan 9.2 | Opcional, como los bocetos de las entidades. |
| El rayo de la linterna | Plan 9.1 | Opcional. Hoy es un ícono de 11×11 hecho píxel por píxel (`PhoneIcons.FLASHLIGHT`, en `scripts/ui/phone_icons.gd`), en la barra superior del celular ampliado. |
| Los íconos de las preguntas ✅ Claude | Plan 9.3 | 9×9 y en blanco, porque el botón les da su color (`art/ui/chat_icon_sight`, `_sound`, `_environment` y `_traces`): un ojo, un parlante (la oreja no se leía a ese tamaño), una nube con niebla y la huella de una pata. Más el ✓ verde y la estática (`chat_icon_check` y `chat_icon_static`). Si los redibujas, del mismo tamaño. Ver `C:\dev\capturas\plan93_1920_static.png`. |
| El cuaderno junto al nombre de la entidad ✅ Claude | Plan 9.3 | 11×11 (`art/ui/chat_icon_notebook.png`): la tapa verde, la etiqueta, la espiral y el canto de las hojas. |
| La señal del botón de sincronizar ✅ Claude | Plan 9.3 | `art/ui/chat_signal.png`: 5 cuadros de 15×12 (de 0 a 4 barritas) en 3 filas (verde, ámbar y rojo); sin señal, una ×. Si la redibujas, con la misma grilla. |
| Las hojas de respuesta ✅ Claude | Plan 9.3 | Texturas 9-slice de 19×19 con márgenes de 4 (`art/ui/chat_answer_normal`, `_hover`, `_pressed` y `_disabled`): el papel del cuaderno, con un cuadro de 11 que se repite, el borde y la sombra. La nota adhesiva del número es la de las pestañas del cuaderno (`notebook_tab.png`). Ver `C:\dev\capturas\plan93_1280_chat.png`. |
| El candado de la dificultad bloqueada ✅ Claude | Plan 9.4 | 11×11 (`art/ui/menu_lock.png`): un candado de acero gris con su arco y el ojo de la cerradura, que el menú muestra al doble junto a "Difícil" mientras no se termine Normal. Si lo redibujas, del mismo tamaño. Ver `C:\dev\capturas\plan94_1280_choice_locked.png`. |

## 4. Opcional (pulido, si sobra tiempo)

- El chat: burbujas, botones en 4 estados, pestañas y "escribiendo…" en 3 frames. El estilo de terminal hecho en Godot ya funciona, así que esto es solo si quieres reemplazarlo.
- `exterior_sprite` y `background_sprite` con 8 px más por lado, para que la cámara se mueva más.
- `blink` de los ojos de la ventana y `twinkle` de la estrella.
- La franja de luz de luna como archivo aparte.
- Manchas de humedad que crecen noche a noche.
- Cinemáticas opcionales (prioridad 2): una ilustración por escena. **Desde el 1-dic, la final es animada** (pixel art en 3/4, cuadro de 180×180 a ×3; guion en "KALKU — Guion de la cinemática final", https://claude.ai/artifact/XaJKSJcr7DFopaZp65Bb6h). Lo que dibuja Benja, con placeholders de Claude mientras tanto (`docs/41`): **el Piuchén** (caída desde el techo, golpe al monitor y ojos en la viga), **los rayos rojos de la levitación de León** (capas que se suman, de pocos a todos), **el escritorio de Matías en 3/4** (PC encendido y PC roto con chispas), la vela animada y la sombra de León con alas, León tendido y Gonzalo y Agustín de rodillas, la cámara del vlog con la luz REC, y la silueta de la cara de Matías con la sangre que cae (créditos).

## 5. La cinemática final: los placeholders de Claude (9-dic)

La cinemática final (`docs/46`) ya funciona entera con piezas de Claude, hechas para verse como entrega final. **Puedes reemplazar cualquiera:** guarda tu `.aseprite` con el mismo nombre en `art/cinematics/sprites/`, con los mismos tags (en inglés) y el mismo tamaño de lienzo, e impórtalo; la escena lo toma sola. Los archivos de Claude son `.aseprite` de verdad, con sus cuadros y sus tags: los puedes abrir y retocar.

- **Vista 3/4**, a la escala de tus personajes (unos 34 px de alto). La paleta es la de tus sprites.
- **El punto de apoyo es el centro de la fila de abajo** (en las poses, la fila 55 al centro, como tus sprites): si cambias el tamaño del lienzo, la pieza se corre.
- **Lo que brilla** (pantalla, llamas, REC, rayos, ojos, sangre) se ve sin luz; lo demás lo ilumina la escena, así que en Aseprite se ve más claro que en la cinemática.
- **Prioridad de Benja** (lo que el guion pide que dibujes): el Piuchén (`piuchen`, `piuchen_eyes`), el escritorio y el PC (`cabin_desk`, `cabin_screen`, `pc_sparks`), el fuego del altar y la sombra de León. **La sombra la animas tú** (v5, 10-dic): sus medidas y tiempos están en `docs/46`, "La sombra de León, para que la dibujes" (el lienzo puede llegar a 88×64; hoy es de 72×56).
- **Los tiles** son PNG de 16×16 en `art/cinematics/tiles/`: `cabin_tiles.png` (fila 0, el piso; fila 1, el muro de troncos; fila 2, el muro de arriba, el zócalo y los 2 costados) y `cave_tiles.png` (fila 0, el suelo de roca; fila 1, la pared; fila 2, la pared que se apaga hacia el techo, su pie, el sendero y un charco). Se reemplazan con el mismo nombre y la misma distribución.
- **Lo que se dibuja con código, no con sprites** (v2, 9-dic): **la tormenta roja** de la levitación (`CineStorm`: cada rayo cambia en cada cuadro, así que no cabe en una hoja; sus colores, cuántos y qué tan largos se ajustan en el Inspector del nodo `Storm`, hijo de León en el salón) y **la sangre que sigue cayendo en los créditos** (`CineBlood`: continúa las 2 líneas de sangre de tu Levitate). Si quieres dibujar rayos, se suman como sprites encima de la tormenta.
- **De tus sprites salen, sin tocarlos** (`tools/cinematics/export_characters.py`): la cabeza de Matías de los créditos (su Levitate recortado del pelo al mentón, `art/cinematics/characters/matias_head.png`, a ×4, con su cara asustada encima: v3) y las cabezas que hablan en el recuadro del diálogo (tus `*_talk_sprite`). Si cambias un sprite, se vuelve a correr ese script. La cara asustada de los créditos sale de la capa **Scared** de `matias_sprite.aseprite` (v4: la volviste a poner; si la quitas, sale de la copia del commit `6144ddd`, `art/cinematics/characters/source/matias_scared_levitate.png`). La cara asustada de León sale de su capa **Scared**, aunque esté oculta (v6: el script no veía las capas ocultas y León levitó sin ella en la v4 y la v5); el script salta las capas que no están. Tu **disappear** de León se usa en la cabaña (v4), cuando se transforma en el Piuchén; desde la v5, sentado y amarrado: la pose `TiedDisappear` de `leon_poses_sprite`, hecha cuadro a cuadro con tus píxeles.
- **Los brujos son tu `sorcerer_sprite`** (v5, 10-dic): 6 alrededor del círculo, cada uno con tu capa neutral sola o con un accesorio (2 neutrales, cuernos, sombrero, calavera y máscara). `export_characters.py` exporta las 5 combinaciones a `art/cinematics/characters/sorcerer_*` y sus ojos rojos aparte, que brillan. Si cambias el sprite (o le agregas un accesorio), se vuelve a correr ese script. Los cultistas del pack ya no se usan: la carpeta `art/cinematics/vendor/` se borra cuando lo digas.
- La hoja de contacto de todas las piezas a ×3, con sus nombres: `C:\dev\capturas\cinematicas\placeholders.png` (`/usr/bin/python3 tools/make_cinematic_art.py --sheet`).
- **No vuelvas a correr `make_cinematic_art.py`** sobre una pieza que ya redibujaste: la pisaría (con nombres, rehace solo esas: `make_cinematic_art.py candle piuchen`).

| Archivo (`art/cinematics/sprites/`) | Tamaño | Tags | Qué es y dónde se ve |
| --- | --- | --- | --- |
| `cabin_beam_sprite.aseprite` | 208×12 | Idle | Escenas 1 y 3: la viga del techo, delante del muro (los ojos del Piuchén se abren sobre ella) |
| `cabin_window_sprite.aseprite` | 26×24 | Idle | Escenas 1 y 3: el marco de la ventana, sobre el escritorio |
| `cabin_window_glass_sprite.aseprite` | 20×16 | Day, Night | El vidrio con la lluvia (brilla): gris de día, azul de noche |
| `cabin_door_sprite.aseprite` | 24×40 | Closed, Open, Bang | La puerta de la cabaña; Bang es la puerta que golpea con el viento (escena 3) |
| `cabin_bunk_sprite.aseprite` | 44×52 | Idle | La litera de la izquierda, donde lee Agustín |
| `cabin_desk_sprite.aseprite` | 56×46 | Day, Night, Broken | El escritorio de Matías con el PC: Day (audífonos sobre la mesa), Night y Broken (después del golpe) |
| `cabin_screen_sprite.aseprite` | 20×13 | Off, On, Cracked, Dead | La pantalla del PC (brilla): apagada, con el chat, rajada con chispas y muerta |
| `pc_sparks_sprite.aseprite` | 32×28 | Burst, None | Las chispas del monitor roto (brillan) |
| `pc_smoke_sprite.aseprite` | 24×36 | Rise | El humo del PC roto |
| `desk_chair_sprite.aseprite` | 22×24 | Up, Fallen | La silla de Matías caída (sentado, la silla es parte de su pose) |
| `leon_chair_sprite.aseprite` | 24×30 | Tied, Empty | La silla de León, con las cuerdas y vacía |
| `cut_ropes_sprite.aseprite` | 22×8 | Idle | Las cuerdas en el suelo cuando la silla queda vacía |
| `jerrycan_sprite.aseprite` | 12×14 | Idle | El bidón de parafina. **Desde la v4 no se usa** (Benja: sin objetos de relleno pegados a los personajes) |
| `backpack_sprite.aseprite` | 14×14 | Floor, Back | La mochila de Gonzalo, con los azules de tu capa backpack. **Desde la v4 no se usa:** la mochila es solo tu capa backpack, que Gonzalo se pone junto a la litera |
| `papers_sprite.aseprite` | 12×10 | Sheet, MapFolded, MapOpen | **No se usa desde la v3** (Benja quitó el mapa de Agustín en la escena 2). En la escena 1, la hoja y el mapa son tus holdingSheet y holdingMap |
| `notebook_prop_sprite.aseprite` | 12×8 | Open, Closed | El cuaderno de Matías sobre el escritorio y en el suelo |
| `candle_sprite.aseprite` | 9×20 | Idle, Lean, Out, Off | La vela junto a la silla de León (escena 3): tiembla, se inclina sin viento y se apaga |
| `leon_shadow_sprite.aseprite` | 72×56 (hasta 88×64) | Still, Grow, Wings | La sombra de León en el muro: quieta, crece y abre las alas (negra y transparente). **La animas tú** (v5): medidas en `docs/46`. Se apaga con León, sin que lo dibujes |
| `cave_crack_sprite.aseprite` | 30×46 | Idle | La grieta de la entrada trasera (escena 2), en la pared del acantilado |
| `crack_glow_sprite.aseprite` | 8×12 | Flicker | La luz naranja al fondo de la grieta (brilla) |
| `sea_spray_sprite.aseprite` | 72×30 | Burst, None | La espuma del mar que revienta abajo, sin verse (brilla tenue) |
| `fog_band_sprite.aseprite` | 220×34 | Idle | La neblina de la costa (transparente, se mueve de lado) |
| `cave_rock_sprite.aseprite` | 40×32 | Big, Small, Pointy | Rocas sueltas de la costa, del túnel y del salón (Big es donde se esconde Matías) |
| `tunnel_candle_sprite.aseprite` | 7×13 | Off, Ignite, Lit | Las 8 velas del túnel: apagadas, encendiéndose solas y prendidas |
| `vlog_camera_sprite.aseprite` | 16×10 | Idle | La cámara del vlog tirada en el túnel |
| `rec_light_sprite.aseprite` | 3×3 | Blink, Off | La luz REC de la cámara (brilla y parpadea) |
| `altar_sprite.aseprite` | 56×34 | Idle | El altar de piedra al fondo del salón |
| `altar_fire_sprite.aseprite` | 30×20 | Burn | El fuego bajo del altar (brilla) |
| `ritual_stone_sprite.aseprite` | 12×10 | A, B, C | Las 12 piedras del círculo (3 formas) |
| `piuchen_sprite.aseprite` | 64×64 | Fall, Hit, None | **El Piuchén**: cae desde el techo (Fall) y golpea el monitor (Hit); se le ve 1 s a la luz de la pantalla |
| `piuchen_eyes_sprite.aseprite` | 14×5 | Closed, Open, Stare | Los ojos del Piuchén sobre la viga (brillan): se abren y se quedan mirando |
| `leon_poses_sprite.aseprite` | 64×64 | TiedDown, TiedUp, TiedDisappear, Lying | León amarrado (cabeza gacha y levantada), deshaciéndose en la silla (TiedDisappear: tu disappear pasado a la pose sentada, 12 cuadros en 0,9 s, se ve una vez; v5) y tendido en el círculo (Lying: tu cuadro unconcious, girado). Hecho con tus píxeles |
| `leon_ropes_sprite.aseprite` | 64×64 | Tied | Las cuerdas de León amarrado, aparte (v5): se quedan enteras mientras él se deshace y después caen al suelo (`cut_ropes`) |
| `matias_poses_sprite.aseprite` | 64×64 | SitBack, SitStill, SitTurn, FloorPhone, PhoneUp, HoldCam, Notebook | Matías sentado al PC (escribiendo, quieto, dándose vuelta), en el suelo con el celular, de pie con el celular, con la cámara y con el cuaderno. Hecho con tus píxeles |
| `gonzalo_poses_sprite.aseprite` | 64×64 | Down | Gonzalo inconsciente en el suelo del salón, boca abajo (su cuadro de espaldas, girado; sin la mochila, que queda a su lado). Hecho con tus píxeles |
| `agustin_poses_sprite.aseprite` | 64×64 | Down, SitRead, Sit | Agustín inconsciente en el suelo del salón (como Gonzalo), sentado leyendo la hoja (tu holdingSheet) y sentado sin ella. Hecho con tus píxeles |
| `handheld_sprite.aseprite` | 6×6 | Flashlight, Phone | La linterna (su foco) y el celular con la pantalla prendida, en la mano (brillan). Desde la v3 solo se usa la linterna del suelo del salón (Benja quitó el celular de Agustín) |


## Ya no hace falta

- Las piezas del mixer del escritorio (`mixer_vu` y `mixer_fader_knob`): Audio Sync se juega en la vista desde arriba, así que `mixer_sprite` puede quedar de una sola pieza.
- El termómetro, el ícono "Grabar" y el de la quinta pregunta: se eliminaron del juego.
