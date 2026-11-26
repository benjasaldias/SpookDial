# Plan 9.12: la historia de la noche 2 (S21m)

Sesión S21m, 25 de noviembre de 2026, Opus 5.5. Plan y ejecución en la misma sesión. La fuente es el export del documento compartido "Spook Dial — Guiones de las 5 noches" (el primer borrador oficial de Benja), que manda tal como está. Las reglas de la historia son las de `CLAUDE.md` (regla 9 y las decisiones del 17 y del 25-11-2026) y `docs/21` §2.

---

## 1. Las noches 1, 3, 4 y 5 contra el guion

Se compararon con un script (en el scratchpad) que muestra cada `data/story/night_N.tres` con sus textos de `messages.csv`: los momentos, el orden, quién habla, las decisiones, las opciones (el botón y lo que escribe Matías), las respuestas, los efectos y las marcas. **La estructura es igual en las 4 noches.** Hay una sola diferencia de texto:

| Noche | Clave | En el juego | En el guion |
| --- | --- | --- | --- |
| 1 | `STORY_N1_AGUSTIN_NO_ANSWER` (Agustín solo, sin respuesta) | No contestaste y corrí. Era más rápido que yo, me atacó antes de llegar. **Mati, si me muero te voy a penar** | No contestaste y corrí. Era más rápido que yo, me atacó antes de llegar |

Se copia tal cual. Los espacios dobles o finales del export (por ejemplo, "consciencia?  No" en la noche 5) no se copian.

## 2. La noche 2 en momentos

La noche 2 es la misma en los 3 modos (`data/story/night_2.tres`, enlazada desde `data/nights/normal/`, `hard/` y `extreme/night_2.tres`), con sus textos `STORY_N2_*` en `messages.csv`, tal como están en el guion. En Extremo, "la ola 2" es la última ola común (la quinta), como en las otras noches.

| # | Momento | Pasos |
| --- | --- | --- |
| 1 | `NIGHT_START` (llamada) | Las 6 líneas de la intro |
| 2 | `BEFORE_FIRST_WAVE` | Las 5 líneas del susto en la llamada · **separarse** · **Agustín queda inconsciente** · Gonzalo, en su chat ("me quedé solo en el sendero") · León, en su chat ("encontré al Agu") · León: "Tiene un corte en la frente…" (ver la pregunta 1) |
| 3 | `AFTER_FIRST_WAVE` | **Agustín despierta** · sus 3 líneas · León: "Despertó!!…" · las 2 semillas (Agustín en su chat, León en el suyo) |
| 4 | `BEFORE_LAST_WAVE` | Gonzalo: "Escucho algo en el muelle. Voy a ver" y "Mati, hay alguien parado en el agua" |
| 5 | `DURING_LAST_WAVE` (**nuevo**) | **Gonzalo se queda sin señal** · la decisión de León (abajo) · si fue "En el muelle", Agustín: "su linterna está tirada en el muelle…" · **espera a que Matías sincronice a Gonzalo** · Gonzalo: "Mati!! Me caí al agua…" y "Estoy bien. Estoy debajo del muelle…" · León: "Lo vimos!! Ya vamos" |
| 6 | `AFTER_LAST_WAVE` | Si Gonzalo sigue sin señal, León: "Encontramos al Gonza, pero su celu no conecta. Sincronízalo, Mati" · **reunirse** · las 3 líneas de la llamada (las de Gonzalo, tapadas si sigue sin señal) |
| 7 | `BEFORE_FINALE` | Las 3 líneas de antes de la final |
| 8 | `AFTER_FINALE` | Las 8 líneas del cierre |

**La decisión de León** (alarma, 15 s, en su chat): "Volvimos al sendero y el Gonza no está. Dónde está??". La pista está en el chat de Gonzalo ("Escucho algo en el muelle").

| Botón | Lo que escribe Matías | Responde | Efecto |
| --- | --- | --- | --- |
| ✓ En el muelle | En el muelle. Escuchó algo por allá | Agustín, en su chat: "su linterna está tirada en el muelle. Mati dónde está??" | Ninguno |
| ✗ En el bosque | En el bosque. Debe andar buscándolos | León: "Lo buscamos en el bosque y nada…" | Trust −10, y la próxima consulta de León y de Agustín, 10 s menos |
| ✗ Más adelante | Más adelante. Siguió sin ustedes | León: "Seguimos por el sendero y nada…" | Igual |
| Sin respuesta | — | León: "No me dijiste nada y lo buscamos por todos lados…" | Igual |

La respuesta de Agustín es un paso con la marca de "En el muelle", como las líneas de León después de la decisión del encendedor en la noche 5: no hace falta código nuevo.

## 3. Lo que falta programar

Se confirmó con el guion: **sí** hacen falta el amigo inconsciente y cortar la señal; **no** hace falta una decisión que dañe a otro amigo (la de primeros auxilios se quitó, y la del muelle no daña). Además, el guion pide 2 cosas que no estaban en la lista: **esperar a que Matías sincronice a un amigo** (con lo que dice León si llega la calma antes) y **un momento durante la ola 2**.

1. **Inconsciente** (`StoryStepData.Kind.KNOCK_OUT` y `WAKE`, con `friend`). `StoryRunner` lleva quién está inconsciente (`unconscious`, `is_unconscious()`), y `RequestManager` lo copia a `FriendState.unconscious` en cada paso. Un amigo inconsciente no está disponible (`is_available()`): no recibe consultas, accidentes, decisiones ni mensajes únicos, y sus videos se atrasan hasta que despierta, como con un amigo aturdido. Si el momento que lo despierta se corta o se salta, despierta igual (como separarse y reunirse), y al terminar la historia despiertan todos. El validador revisa que cada `KNOCK_OUT` tenga un `WAKE` del mismo amigo más adelante.
2. **Cortar la señal** (`Kind.SIGNAL_CUT`, con `friend`; `StoryRunner.Command.SIGNAL_CUT`). La señal del amigo pasa a 0 y su chat dice, como siempre, que se quedó sin señal. Desde ahí es un amigo sin señal como cualquiera (ver la pregunta 2). No se aplica si su momento se salta.
3. **Esperar la señal** (`Kind.AWAIT_SIGNAL`, con `friend` y `sets_flag`). Espera a que el amigo vuelva a tener señal y deja su marca. Mientras espera, la historia no retiene la ola siguiente; si antes llega un momento posterior (la calma antes de la final), su momento termina ahí, sin las líneas que faltan. Así sale "Si llega la calma antes de la final y Gonzalo sigue sin señal": la línea de León del momento 6 va sin la marca.
4. **Un momento durante la última ola común** (`StoryBeatData.Moment.DURING_LAST_WAVE`, que se agrega al final del enum para no cambiar los `.tres`; `StoryBeatData.rank()` da su orden en la noche, para el validador). Empieza cuando empieza la última ola común y se corta si empieza la final. Su decisión espera a que León esté libre, como toda decisión.
5. **Las líneas no se mezclan con una consulta.** Separados, una línea en el chat de un amigo espera a que no tenga una consulta ni una decisión abiertas (`advance(..., is_playing)`). Hoy no pasa nunca (la historia va en las calmas), pero en la ola 2 la línea de Agustín ("su linterna está tirada en el muelle") podría caer en medio de su consulta, que puede tener el señuelo "La linterna parpadea".
6. **Al empezar una ola, la historia va primero.** Cuando el director empieza una ola, `RequestManager` avanza la historia antes de repartir las consultas: en la ola 2, Gonzalo se queda sin señal y León pregunta antes de que llegue la primera consulta. En las otras noches no cambia nada (al empezar una ola, lo de "antes de" se corta).

`StoryRunner.advance()` recibe 2 `Callable` opcionales más, al final: `is_online` (para esperar la señal) y `is_playing` (para el punto 5). Sin ellos, todos tienen señal y nadie juega.

## 4. Cómo se ve

- **Agustín inconsciente:** su entrada del PC se oscurece, como aturdido, y dice "Inconsciente" en vez del tiempo (`ENTRY_UNCONSCIOUS`). En su chat, la barra de abajo dice "AGUSTÍN ESTÁ INCONSCIENTE" en vez de "• REC · AGUSTÍN ESTÁ GRABANDO" (`CHAT_UNCONSCIOUS`). Son borradores de Claude para la lista de Benja.
- **Gonzalo sin señal:** lo de siempre: el aviso rojo en su chat, la entrada en gris con "Sin señal", las barritas que parpadean y su chat tapado. Se sincroniza en el mixer, desde el chat o desde la llamada.
- **Las semillas del momento 3:** Agustín y León ya están juntos, pero la llamada es solo con los 3, así que cada uno escribe en su chat (como Gonzalo y Agustín en el hoyo de la noche 3).
- **Si Matías sincroniza a Gonzalo antes de contestar a León,** las líneas de Gonzalo esperan a que termine la decisión y su respuesta: León nunca pregunta dónde está Gonzalo después de verlo.

## 5. El equilibrio

`test/balance_model.gd` juega la historia real, así que necesita las mecánicas nuevas:

- un amigo inconsciente no recibe consultas;
- el corte de señal agrega una tarea de sincronizar (`sync_seconds()` de la noche) que quien juega bien hace enseguida, y Trust baja con el amigo sin señal hasta terminarla;
- `is_online` y `is_playing` para la historia, y la historia avanza primero cuando empieza una ola.

Después: `test_balance.gd` (toda noche de los 3 modos ganable, la historia entera jugando bien, ninguna noche antes de las 04:30) y `test/dump_night_lengths.gd`. Las calmas de la noche 2 (Normal 80 a 100 s, Difícil 65 a 85 s y Extremo 30 a 40 s) **solo cambian si una prueba falla**; si cambian, se anota cuánto en la sección 8.

Antes (sin historia, 20 semillas): Normal 2 termina a las 04:32 (holgura 3,08, batería 23 %), Difícil 2 a las 04:32 (2,09, 24 %) y Extremo 2 a las 05:36 (1,30, 59 %).

## 6. Pruebas

- `test_story_runner.gd`: inconsciente y despertar (también al cortarse su momento), el corte de señal, la espera de la señal (con y sin la marca, sin retener la ola y cortada por la calma), el momento durante la última ola común (empieza con ella y se corta con la final) y la línea que espera a que su amigo no juegue.
- `test_request_manager.gd`: el amigo inconsciente sin consultas y que despierta, la señal cortada con su aviso, las líneas al sincronizar, la línea de León si llega la calma sin sincronizar y la decisión que llega antes que la primera consulta de la ola 2.
- `test_catalog.gd`: la noche 2 con historia en los 3 modos (la misma), sus momentos, la decisión y sus efectos, el texto nuevo de la noche 1 y los errores nuevos del validador.
- `test/random_player.gd`: cuenta "amigo inconsciente" y "señal cortada por la historia", para ver que la prueba al azar los cruza.
- Al final: `run_tests.gd` completo, `test_balance.gd`, `tools/play_random.sh 400 12 1` y 100 noches de la noche 2 sola (`night=2`), con el Godot 4.7.2 de Linux y el editor de Windows cerrado.

## 7. Preguntas y respuestas de Benja

1. **La línea de León "Tiene un corte en la frente…"** (en el guion, "Ola 1"). Recomendada: justo después de "encontré al Agu", antes de la ola 1, porque la historia nunca va en medio de una ola salvo las decisiones (`docs/21` §2) y esta línea viene de cuando era una decisión. Otra: durante la ola 1, cuando León no tenga una consulta abierta. **Benja eligió la recomendada.**
2. **Gonzalo sin señal por la historia.** Recomendada: como cualquier amigo sin señal: Trust baja 1 cada 4 s hasta sincronizarlo, y si una consulta suya vence sin señal, elige mal. No agrega otra forma de perder (es la de siempre, y la regla 9 nombra "desaparecer sin señal"), pero no sincronizarlo puede hacer perder. Otra: mientras siga sin señal por la historia, esa baja no deja a Trust bajo 1. **Benja eligió la recomendada.**
3. **Extremo 2** (pregunta durante la ejecución). Al empezar la ola 2 llegaban juntas la decisión de León, la sincronización de Gonzalo (2 rondas, 12,8 s) y 2 consultas, y jugando bien la segunda consulta vencía por 2 a 6 s en las 20 semillas. Recomendada: cuando la historia deja a un amigo sin señal, lo que falta de la ola se atrasa 10 s, como con un amigo herido (`hurt_respite`, en los 3 modos). Otra: subir el tiempo para responder de Extremo 2 de 42 a 50 s (lo mínimo que pasaba), más que Extremo 1 (45 s). **Benja eligió la recomendada.**

## 8. Resultado

**Ejecutado en S21m**, tal como dicen las secciones 2 a 4, con 2 cambios:

- **El respiro de 10 s al cortarse la señal** (pregunta 3): `RequestManager` llama a `director.friend_hurt()` al cumplir `SIGNAL_CUT`, y el modelo también.
- **El corte y la espera en el mismo paso:** si `SIGNAL_CUT` y `AWAIT_SIGNAL` se cumplían en el mismo paso, la espera veía al amigo todavía con señal (quien cumple las órdenes corta la señal después) y pasaba de largo. En la noche 2 no pasaba, porque la decisión de León va entre los dos, pero `StoryRunner.advance()` ahora recuerda a quién cortó en ese paso. Lo encontró la prueba nueva de `test_story_runner.gd`.

**Lo medido** con `test/dump_night_lengths.gd` (20 semillas, quien juega bien). Solo cambió la noche 2; las otras 12 noches quedaron idénticas:

| Noche 2 | Antes (sin historia) | Con la historia |
| --- | --- | --- |
| Normal | 04:32 (04:18 a 04:42), holgura 3,08, batería 23 %, espera 16,3 s | 05:06 (04:52 a 05:16), holgura 3,26, batería 27 %, espera 15,6 s |
| Difícil | 04:32 (04:16 a 04:45), holgura 2,09, batería 24 %, espera 20,8 s | 05:06 (04:50 a 05:19), holgura 2,38, batería 27 %, espera 19,6 s |
| Extremo | 05:36 (05:23 a 05:46), holgura 1,30, batería 59 %, espera 15,1 s | 06:13 (05:59 a 06:22), holgura 1,45, batería 63 %, espera 15,4 s |

**Las calmas no cambiaron** (Normal 2, 80 a 100 s; Difícil 2, 65 a 85 s; Extremo 2, 30 a 40 s): ninguna prueba falló con ellas. Las de Normal 2 y Difícil 2 se habían alargado en S21s porque, sin accidentes, la noche terminaba antes de las 04:30; con la historia termina a las 05:06, así que podrían volver a lo de antes (Normal 75 a 95 s) si Benja quiere la noche más corta.

**Las pruebas:** 932 OK (17 nuevas: 8 de `StoryRunner`, 5 de `RequestManager`, 2 del catálogo y el validador, una del chat y una de la entrada del PC), y 500 noches al azar sin fallas con el Godot 4.7.2 de Linux: `tools/play_random.sh 400 12 1` (56 ganadas) y 100 de la noche 2 sola (`night=2`, 21 ganadas), que cruzaron al amigo inconsciente, la espera de la sincronización, a Gonzalo encontrado y 66 decisiones de León.
