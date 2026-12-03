# La historia por noche (S21b)

Sesión S21b, 12 de noviembre de 2026, con Benja. Es un documento de contenido, sin código: el plan de implementación sale de aquí, en otra sesión.

- **La noche 1 está aprobada** por Benja, con sus textos corregidos, e **implementada en S21l** (Plan 9.7, `docs/31`), en los 3 modos.
- **Después de probarla** (Plan 9.8, `docs/32`): un amigo sin nada que jugar está grabando ("• REC"), lo que pide ayuda va marcado en rojo, la noche espera a que se abra la llamada, el vlog va al doble de lento y la noche con historia termina a las 06:30.
- **La noche 2 está implementada** (S21m, 25-nov, Plan 9.12, `docs/38`), con el guion oficial de Benja y en los 3 modos (§5). Antes estaba pospuesta, a la espera de ese guion.
- **Las noches 3 a 5 tienen borrador completo y versión mínima** (F3, 17-nov): Benja cerró los "Por decidir" (§1 y §6) y Claude escribió los guiones en el documento compartido.
- **Las noches 3 a 5 están implementadas** (S21r, 17-nov, Plan 9.11, `docs/37`), completas y en los 3 modos, con la versión 1019 del documento compartido: sus textos son los borradores de F3 y Benja los corrige en `messages.csv` (`STORY_N3_*`, `STORY_N4_*` y `STORY_N5_*`). Lo que quedaba "Por confirmar" se implementó con la propuesta de Claude (`docs/37` §1).
- **El primer borrador oficial de Benja de las noches 1, 3, 4 y 5 está en el juego** (S21s, 25-nov): las decisiones ya no se responden con sentido común (la pista está en otro chat, antes o en una noche anterior), el botón dice poco y Matías lo amplía, el mensaje único de Matías (noches 3 y 5, 5 s y se envía solo) y ninguna noche tiene accidentes comunes. Detalle en `CLAUDE.md` (decisión del 25-11-2026) y en `resumen.md`, Sesión 21s. El guion de cada noche manda tal como está en el documento compartido; la noche 2 entró en S21m.

Los guiones se trabajan en el documento compartido **"Spook Dial — Guiones de las 5 noches"** (https://claude.ai/artifact/6FbUx39GCLyCPsjrJA7Aqo). Ahí Benja edita los textos. Este archivo copia lo aprobado y fija las reglas; si los dos no coinciden, manda la última versión que aprobó Benja.

---

## 1. Decisiones de Benja

| # | Pregunta | Decisión |
| --- | --- | --- |
| 1 | ¿Quién decide qué criatura le toca a cada amigo y dónde está? | **La historia habla de las criaturas de la noche, pero el juego no cambia:** cada consulta sigue eligiendo la criatura y el lugar al azar. Benja acepta el plot hole ("es algo que un jugador entiende"). Lo único nuevo: **cada criatura nueva de la noche sale al menos una vez**. |
| 2 | ¿Cómo se ve una conversación del grupo? | **Una llamada grupal** (idea de Benja): cuando están los 3 juntos, el chat se muestra como llamada grupal, con un ícono que lo deja claro, y no se puede cambiar de chat. Cuando se separan, vuelven los 3 chats. |
| 3 | ¿Qué pasa con la historia al repetir una noche? | Se repite igual. |
| 4 | ¿En qué modos va? | Igual en Normal, Difícil y Extremo. La prueba de equilibrio incluye sus efectos. |
| 5 | ¿Cómo se llama el canal? | **Acá Penan.** |
| 6 | ¿Y las cinemáticas? | Quedan solo la intro y el final, opcionales (prioridad 2). Lo de entre noches lo cuenta el chat. |
| — | La regla 9 | Enmendada (abajo). |
| — | Personalidades | Aprobadas como las propuso Claude (§3). |
| — | Las líneas *[semilla]* (pistas de la traición de León) | Van: Benja corrigió la de la noche 1. |
| 7 | Noche 3: ¿quién cae en la trampa? (F3, 17-nov) | **Gonzalo y Agustín** caen a un hoyo; León iba adelante y no cae (semilla). |
| 8 | Noche 3: ¿cómo salen? | **2 decisiones, una por calma:** tras la ola 1, alguien camina arriba del hoyo y Gonzalo pregunta si le habla (lo bueno es callarse); tras la última ola común, León vuelve con una cuerda y Matías le dice cómo sacarlos (2 buenas con su costo y 2 malas). |
| 9 | Noche 4: ¿qué hace León sin que lo noten? | **Miente, y es canon** (idea de Benja): le dice a Matías "El Gonza dice que bajemos al sótano. Bajamos?", con 3 respuestas iguales ("No bajen"); después, una **interferencia breve congela el chat**, y la llamada vuelve con León diciéndoles "El Mati dice que bajemos". El jugador ve la traición y no la puede evitar. |
| 10 | Noche 4: ¿el sótano tiene consecuencia en el juego? | **Solo historia:** ahí está el lore de los brujos (el libro con las criaturas, el mapa a la cueva y un papel con el nombre de Matías). Las 3 respuestas y no contestar terminan igual, sin efecto. |
| 11 | Noche 4: el lore | **Los brujos de Chiloé están detrás de todo** (Benja): mandan a las criaturas, que los siguen noche a noche, y la noche 4 lo revela. **No se llega a la cueva antes de la noche 5.** |
| 12 | Noche 5: ¿cómo encaja "todos los lugares"? | **Toda la noche en la cueva, y la cueva trae sus lugares:** las consultas dicen partes de la cueva, cada una de 2 criaturas, con señuelos de cueva. Todas las criaturas están ahí porque los brujos las trajeron. Reemplaza a "Todos los lugares" del diseño §14. |
| 13 | ¿El Imbunche pasa a la noche 5? | **No: se queda en la noche 4**, en la casa (lo mandaron los brujos), y sus consultas de la noche 4 no dicen la cueva. |
| 14 | La opción letal del Imbunche | **Entra:** "Entrar a grabar hasta el fondo" mata al amigo en todas las filas (nunca es correcta ni calavera), con su propio símbolo en el cuaderno. **Un amigo que decide solo también la puede elegir** (sin respuesta, 1 de cada 4; sin señal, 1 de cada 3). Es una regla de la criatura, no de la historia: cambia la decisión del 26-oct ("las otras dos son incorrectas"), solo para el Imbunche. |
| 15 | Noche 5: ¿cómo termina lo de León? | Antes de la final se dan cuenta y lo sacan a la fuerza; **salen los 3, con León lúcido por un rato**, y su último mensaje, "Ellos te quieren a ti, Matías", da paso a la cinemática final. |
| 16 | La cinemática final (idea de Benja; **reemplazada el 1-dic**) | **Desde el 1-dic (Benja):** una trampa de los brujos, con final malo y abierto. El León que sale de la cueva en la noche 5 es un Piuchén con su forma ("No me acuerdo de nada" es su coartada, y "Ellos te quieren a ti, Matías", un mensaje de los brujos). Gonzalo y Agustín van a quemar el altar, el Piuchén destroza el PC de Matías y Matías llega a la cueva justo para ver el ritual sobre el León verdadero. Guion con acotaciones: "KALKU — Guion de la cinemática final" (https://claude.ai/artifact/XaJKSJcr7DFopaZp65Bb6h). Antes (17-nov): los brujos invadían la base, los amigos salvaban a Matías y los 3 iban a la cueva. |
| — | La espera después de una ola (pedido de Benja en F3, tras probar la noche 1) | **La ola termina cuando Matías terminó todo** (consultas, accidentes, decisiones y videos por descargar), y lo que cuenta la historia al terminar una ola **espera 3 s para leer cómo le fue al amigo, también separados**. Implementado en F3 (§2). |

**La regla 9, enmendada:**

> **El juego es estrictamente el escritorio.** La historia se cuenta en el chat durante la noche: lo que los amigos le escriben a Matías y la llamada grupal cuando están juntos. Puede usar las mecánicas que ya existen (separarse, quedar inconsciente, desaparecer sin señal, un accidente o una decisión con forma de accidente), pero **nunca agrega otra forma de perder, nunca mata a un amigo y nunca cambia qué criatura llega ni qué acción es la correcta**. Las cinemáticas opcionales quedan para la intro y el final.

## 2. Cómo funciona

- **La llamada grupal:**
  - **solo con los 3 juntos y sin nada que jugar** (propuesta de Claude, sin objeción de Benja);
  - las 3 entradas del PC la abren y muestran el ícono;
  - cada línea lleva el nombre de quien habla, en su color, y suena con su voz;
  - la estática de cada línea depende de la señal de quien habla, y un amigo sin señal llega tapado;
  - arriba están las barritas de los 3, y cada una abre el mixer en su canal;
  - **si llega una consulta, un accidente, una decisión o un video, la llamada se separa en los 3 chats.** Mezclar 2 o 3 consultas en una conversación sería imposible, porque cada una depende del chat de su amigo (preguntas, hojas, temporizador, señal y descarga). Cuando ya no queda nada abierto y siguen juntos, la llamada vuelve, con lo que se habló antes.
- **Cuándo llega la historia:**
  - al empezar la noche (el minuto de silencio: la intro del vlog);
  - al terminar una ola;
  - 15 s antes de la siguiente (el build-up, que además avisa que viene una ola);
  - después de la ola final (el cierre);
  - cuando pasa algo, por ejemplo cuando se responde una decisión.

  **Nunca en medio de una ola**, salvo las decisiones y, en la noche 2, lo que pasa durante la ola 2 (el corte de señal de Gonzalo, la decisión de León y lo que dicen al sincronizarlo; S21m). Separados, una línea espera a que su amigo no tenga una consulta ni una decisión abiertas, para no mezclarse con ellas. En Extremo, que tiene más olas, los momentos se anclan a la primera ola, a la última ola común y a la final; las del medio no tienen historia.
- **Los mensajes de historia** marcan el chat como no leído, **sin alarma** (la alarma sigue siendo solo para lo que se juega). Son cortos y leerlos es opcional.
- **Al terminar una ola** (pedido de Benja, F3): la ola termina cuando no queda nada abierto (consultas, accidentes, decisiones y videos por descargar), y lo que cuenta la historia en ese momento (después de una ola, antes de la final y al cerrar) espera a que pasen `call_delay` segundos (3) sin nada que jugar, también con los amigos separados. Por eso lo de cada calma va corto, escalonado y, si es largo, en la llamada.
- **Las decisiones** llegan como un accidente: con alarma, 15 s y sus opciones. No contestar cuenta como la peor.
- **La historia nunca mata:** un daño de la historia, como el de un accidente, no le quita vida a un amigo que tiene 1.
- **Las consultas no cambian:** la criatura y el lugar siguen saliendo al azar. Cada criatura nueva de la noche sale al menos una vez, y **solo se fuerza cuando hace falta:** si quedan tantas consultas como criaturas nuevas que todavía no salieron, las que quedan son esas. Así siguen siendo casi igual de probables (sin esto, en la noche 2 de Normal el Cuero faltaría en un 18 % de las noches).
- **En la historia se nombra a las criaturas** ("dicen que acá penan el Tue Tué y la Calchona"): es un vlog sobre ellas. En las consultas los amigos siguen sin decir el nombre. **La historia no usa las frases de las características** ("cara de persona", "neblina helada"), para no confundirlas con pistas.
- **Cuando están juntos,** la consulta no usa "Me perdí" ni "Me separé de los demás" (`PREDICAMENT_1` y `_4`).

## 3. Personajes y canal

El canal se llama **Acá Penan**, y cada noche es un capítulo.

| Personaje | Rol | Cómo escribe |
| --- | --- | --- |
| León | El presentador: carismático y bromista, molesta a los demás. Termina traicionándolos (noches 4 y 5). | Suelto, con "!!" y "Jajaja" |
| Gonzalo | El líder: práctico, serio y medio gruñón. Decide a dónde van y piensa en el canal. | Poco y pausado, con frases cortas |
| Agustín | El miedoso: nervioso, arranca cuando se asusta. Es el alivio cómico. | Rápido, con frases cortas seguidas |
| Matías | El experto desde la base. No sale en cámara, pero lo nombran. Le dicen Mati. | — |

Estilo, como escribe Benja: sin ¿ ni ¡ al principio y sin punto al final del último mensaje.

## 4. Noche 1 · La cabaña del campo (aprobada)

Llegan juntos, algo los asusta y se separan: Gonzalo en la cabaña, León en el establo y Agustín en el bosque. Antes de la ola final, Matías los ayuda a reunirse en la cabaña.

| Momento | Quién | Texto | Efecto en el juego |
| --- | --- | --- | --- |
| 00:00 · llamada grupal | León | Holaaa a todos y bienvenidos a Acá Penan!! | Empiezan juntos |
| | León | Hoy vamos a una cabaña en medio del campo, donde dicen que penan el Tue Tué y la Calchona | |
| | Gonzalo | Y desde la base nos ayuda nuestro experto, el Mati | |
| | Agustín | hola Mati sisi bacán ok. ya, grabemos rápido y nos vamos | |
| | León | Jajaja el Agus ya se quiere ir y todavía ni llegamos | |
| 15 s antes de la ola 1 · llamada grupal | Agustín | ???? qué fue eso | |
| | León | Un peo lol | |
| | Agustín | No imbécil, algo pasó volando arriba del techo | |
| | Gonzalo | Era un pájaro, Agustín | |
| | León | LOCO ESO NO ERA UN PÁJARO | |
| | Agustín | Ah chao yo me voy a la cresta | |
| | Gonzalo | Escóndanse!! Nos reunimos en la cabaña!! | Termina la llamada: se separan |
| Al separarse · cada uno en su chat | Gonzalo | Estoy adentro de la cabaña. Desde la ventana se ve todo el campo | |
| | León | Me metí al establo. Huele a caballo, pero no hay ningún caballo | |
| | Agustín | Corrí por el camino de tierra y llegué al bosque. Mati no me dejes solo | |
| Al terminar la ola 1 | León | Ya, mientras tanto les muestro el establo. Hay monturas viejas y un libro de 1987 | |
| | León | Random igual el libro, dejen un comentario si apoyan la alfabetización del ganado | |
| | Gonzalo | Grabé la cocina. Hay platos recién servidos pero nadie cerca | |
| | Agustín | Estoy todo despersonalizado amigos es como que estoy viendo mi propia película de terror found footage | |
| | León *[semilla]* | Mati, me hablaste? Escuché mi nombre | |
| 15 s antes de la ola 2 | Gonzalo | Algo está caminando en el techo | |
| | León | Se apagó la ampolleta del establo, no encuentro la salida | |
| | Agustín | algo se mueve entre los árboles. Se mueve cuando yo me muevo. Voy a tener que correr más rápido. MATI, MANDA AYUDA POR FAVOR!! | |
| Al terminar la ola 2 · reunirse | Gonzalo | Ya, esto se está poniendo feo. Mati, asegúrate de que todos lleguen bien a la cabaña | |
| | Gonzalo | Prendí la luz del pórtico pa que me encuentren. Es amarilla y está fijada al marco de la puerta | |
| Decisión de León (alarma, 15 s) | León | Salí del establo. Veo tres luces, una amarilla y dos blancas que se mueven rápido y juntas. A cuál voy?? | Ver la tabla de la decisión de León |
| | León (va a la amarilla) | Llegué a la cabaña. Estoy con el Gonza, gracias Mati | |
| | León (va a las blancas) | Llegué donde el Agus y lo ayudé a escapar. Vamos a la cabaña ahora | Agustín decide con León (plural) |
| | León (sin respuesta) | No me contestaste y grité por ayuda. Algo me empezó a perseguir, estoy agotado | Igual que "Grita y ve de dónde responden" |
| Decisión de Agustín (alarma, 15 s; después de la de León) | Agustín | Solo: Mati, creo que esta cosa me va a alcanzar antes de que llegue a la cabaña. Qué hago? · Con León: Mati, creo que esta cosa nos va a alcanzar antes de que lleguemos a la cabaña. Qué hacemos? | ✓ Esconderse · ✗ Correr |
| | Agustín (acierto) | Solo: "Pasó de largo, no me vio!!" y después "llegué!! llegué. gracias Mati" · Con León: "Pasó de largo, no nos vio!!" y después "llegamos!! gracias Mati" | |
| | Agustín (error) | Solo: Me alcanzó!! Estoy sangrando Mati, si me muero te voy a penar · Con León: Nos alcanzó!! Mati, si nos morimos te vamos a penar | Trust −10 y daño a Agustín. Si está con León, el daño es para el que tenga más vida |
| | Agustín (sin respuesta) | Solo: "No contestaste y corrí" y el texto del error · Con León: "No contestaste y corrimos" y el texto del error | Igual que el error |
| Cuando llegan · llamada grupal | Gonzalo | Ya estamos todos. Nadie se separa más | Juntos otra vez |
| | Agustín | Pensé que me estaban siguiendo... | |
| | León | Al bosque...? Jajaja | |
| 15 s antes de la ola final | León | Mati… hay algo dando vueltas a la cabaña | |
| | Gonzalo | Apaguen las linternas | |
| | Agustín | está en todas las ventanas a la vez | |
| Después de la ola final · llamada grupal | León | Y eso fue todo por hoy en Acá Penan!! | |
| | Gonzalo | Sobrevivimos al Tue Tué y a la Calchona, apenas. No vayan a decirnos que es IA | |
| | Agustín | dale like si quieres que no volvamos nunca más | |
| | León | Gracias Mati!! Nos vamos a la base | |

**La decisión de León** (diseño de Benja). Las dos luces blancas que se mueven juntas son la linterna de Agustín, que arranca. Hay 2 opciones buenas, cada una con su costo, y 2 malas:

| Opción de Matías | Qué pasa | Efecto (los valores son de partida) |
| --- | --- | --- |
| ✓ Anda a la amarilla | León llega a la cabaña; Agustín queda solo | La próxima consulta de Agustín, 10 s menos |
| ✓ Anda a las blancas | León rescata a Agustín y siguen juntos | La próxima consulta de León, 10 s menos, y Trust −10 |
| ✗ Vuelve al establo y espera ahí | — | Trust −20 y la próxima consulta de los 3, 10 s menos |
| ✗ Grita y ve de dónde responden | — | Igual que la anterior |
| Sin respuesta | León grita y algo lo persigue | Igual que la anterior |

Benja escribió "baja bastante Trust" y "le quita tiempo"; los −20, −10 y 10 s son de Claude, para probar. Benja había propuesto 3 s; Claude propuso 10, porque 3 s sobre 90 no se notan.

**Lo que había que resolver en el plan** (resuelto en S21l, `docs/31`): la final espera a las decisiones, a lo más 45 s (decisión de Benja); el daño y el aturdimiento son los de un accidente; y las respuestas de León a las 2 opciones malas, que el guion no tenía, son borradores de Claude en `messages.csv` (`STORY_N1_LEON_STABLE_REPLY` y `_SHOUT_REPLY`), igual que las de Matías a Agustín ("Escóndete" y "Corre"; con León, "Escóndanse" y "Corran").

- **Las dos decisiones van una después de la otra,** porque la de Agustín depende de si León fue con él. Con los mensajes, son unos 40 s. En Extremo, la calma antes de la final es de 20 a 30 s: el plan tiene que decidir si la final espera a que terminen o si las decisiones se acortan.
- **El daño del error de Agustín** sigue la regla de que la historia nunca mata: no le quita vida a quien tiene 1. Si están juntos, el daño es para el que tenga más vida; si los dos tienen 1, a ninguno.
- **Si un amigo está aturdido o sin señal cuando le toca decidir,** la decisión espera, como un accidente.

## 5. Noche 2 · El sendero del lago (implementada en S21m)

**El guion es el primer borrador oficial de Benja** (25-nov), en el documento compartido, e **implementado en S21m** (Plan 9.12, `docs/38`), igual en los 3 modos: `data/story/night_2.tres` y los textos `STORY_N2_*` de `messages.csv`. El borrador de Claude que estaba aquí (con la decisión de primeros auxilios) quedó reemplazado. El resumen:

- **Intro, juntos:** el sendero que bordea el lago, "donde han habido muchos encuentros paranormales".
- **Antes de la ola 1:** algo se mueve en el agua ("ES ENORME") y Agustín arranca al bosque. León va a buscarlo y Gonzalo se queda en el sendero. **Agustín queda inconsciente** desde que se separan hasta que termina la ola 1: no recibe consultas ni decisiones y sus videos se atrasan. León lo encuentra ("Tiene un corte en la frente, pero respira"); esa línea va antes de la ola 1 (decisión de Benja en S21m: la historia no va en medio de una ola, salvo las decisiones y lo que pasa al sincronizar).
- **Al terminar la ola 1:** Agustín despierta y no se acuerda de nada. Las semillas ("León, tú estabas conmigo cuando me caí?" y "Te caíste solo, broder…") van cada una en su chat: León y Agustín están juntos, pero la llamada es solo con los 3.
- **Antes de la ola 2:** Gonzalo, en su chat: "Escucho algo en el muelle. Voy a ver" (la pista) y "hay alguien parado en el agua".
- **Al empezar la ola 2** (en Extremo, la última ola común): **Gonzalo se queda sin señal**, y lo que falta de la ola se atrasa 10 s, como con un amigo herido (decisión de Benja en S21m: sin eso, Extremo 2 no se ganaba). Desde ahí es un amigo sin señal como cualquiera: Trust baja 1 cada 4 s hasta sincronizarlo, y una consulta suya que vence sin señal elige mal (decisión de Benja en S21m). León pregunta "Dónde está??": ✓ "En el muelle" (sin efecto; contesta Agustín, en su chat), ✗ "En el bosque" y ✗ "Más adelante" (Trust −10 y la próxima consulta de León y de Agustín, 10 s menos), y sin respuesta, igual que las malas.
- **Cuando Matías sincroniza a Gonzalo:** "Me caí al agua y el celu no prendía… Estoy debajo del muelle", y León: "Lo vimos!! Ya vamos". Si Matías lo sincroniza antes de contestar a León, esas líneas esperan a la decisión.
- **Si llega la calma antes de la final sin sincronizarlo:** León dice "Encontramos al Gonza, pero su celu no conecta. Sincronízalo, Mati", y se reúnen igual, con las líneas de Gonzalo tapadas hasta que lo sincronizan.
- **Reunidos, la llamada,** la ola final y el cierre del vlog.

## 6. Noches 3 a 5 (borradores de F3)

Benja cerró los "Por decidir" en F3 (17-nov; §1, decisiones 7 a 16), y Claude escribió los guiones completos y su versión mínima. **Implementados en S21r** (`docs/37`): la versión completa, así que la mínima no se usa. **Los textos están en el documento compartido** (secciones "Arco de las noches 3 a 5", "Noche 3", "Noche 4", "Noche 5", "Versión mínima" y "Cinemática final"), donde Benja los corrige; manda la última versión de ese documento. Aquí queda el resumen y lo que hay que implementar.

**El arco:** los brujos de Chiloé están detrás de todo. Mandan a las criaturas y las van soltando donde graban los amigos, porque quieren a Matías. León los oye desde la primera noche ("Escuché mi nombre") y los va llevando hacia su cueva.

| Noche | Lugar | Criaturas nuevas | Qué pasa | Decisiones |
| --- | --- | --- | --- | --- |
| 3 | El bosque | El Trauco | León toma un atajo; **Gonzalo y Agustín caen a un hoyo**, y él no. León va por una cuerda y la encuentra amarrada a un árbol, "como si alguien la hubiera dejado". Antes de la final están juntos. | Tras la ola 1, Gonzalo: alguien camina arriba, ¿le habla? (✓ callarse). Tras la última ola común, León: cómo sacarlos con la cuerda (2 buenas con su costo, 2 malas con daño). |
| 4 | La casa abandonada | El Basilisco y el Imbunche | Se separan para grabar la casa: velas, caras raspadas, un calendario de 1987 y un sótano con candado nuevo. Se reúnen en la puerta del sótano y Gonzalo dice que no bajaría. **León miente** (canon) y bajan. En el sótano, el libro de los brujos, el mapa a la cueva y un papel con el nombre de Matías. | León: "El Gonza dice que bajemos al sótano. Bajamos?", con 3 respuestas "No bajen", sin efecto. Después, la interferencia breve y la llamada con "El Mati dice que bajemos". |
| 5 | La cueva de los brujos | — | Toda la noche en la cueva, con todas las criaturas. León ya no dice "Holaaa" y le dice "Matías". Se separan por 3 túneles; Agustín y Gonzalo se dan cuenta de lo de León; en la sala grande lo sacan a la fuerza y salen los 3, con León lúcido por un rato. Último mensaje, en el chat de León: "Ellos te quieren a ti, Matías". | Tras la ola 1, Gonzalo: "Tú dijiste que bajáramos al sótano?" (✓ la verdad; mentir o no contestar, Trust −10). Tras la última ola común, Gonzalo: "El León se quiere quedar con ellos" (✓ sacarlo a la fuerza; dejarlo o grabarlo, Trust −20; terminan igual). |

**La versión mínima** (si no alcanza la completa): la intro y el cierre del vlog en la llamada, con los 3 juntos toda la noche y sin decisiones. El cierre de cada noche cuenta lo esencial (el hoyo, el libro de los brujos y la mentira, y "Ellos te quieren a ti, Matías"). Los lugares de la cueva y la acción letal no dependen de la historia: entran con cualquiera de las 2.

**Lo que se midió** (con la fórmula de `StoryRunner.line_seconds()`): el silencio inicial necesita de 39 a 46 s (la primera ola llega a los 60), la calma después de la ola 1, de 15 a 32 s, la de antes de la última ola común, 15 s, y la de antes de la final, de 53 a 58 s. Las 2 primeras caben en los 3 modos. La de antes de la final alarga unos segundos las calmas de Normal y Difícil (40 a 65 s) y entre 15 y 25 s las de Extremo (30 a 40 s), como ya pasa en la noche 1. El director las alarga solo (Plan 9.8).

## 7. Lo que necesita la implementación (para el plan)

Implementado en S21l (Plan 9.7, `docs/31`), salvo lo de la noche 2, al final de esta sección.

| Pieza | Qué hace | Base que ya existe |
| --- | --- | --- |
| Guion de la noche | Los momentos de la historia como datos de la noche (`.tres`), con sus líneas en `messages.csv` | `ChatScriptData`, `ChatLineData` y `NightData.scripted_chat` |
| Disparadores | Al empezar, al terminar una ola, 15 s antes de la siguiente, después de la final y al responder una decisión | `PacingDirector` (fases y `next_at`) |
| Llamada grupal | El chat como llamada cuando están juntos, con quién habla en cada línea, su ícono (pixel art de Claude en `art/ui/`) y la separación automática | `ChatPanel`, que hoy tiene una pestaña por amigo |
| Juntos o separados | Estado de la historia por amigo; los "predicaments" de un amigo solo se filtran | `RequestGenerator` |
| Decisión de la historia | Como un accidente, con opciones que pueden dar 2 aciertos, bajar Trust y restar segundos a la próxima consulta de un amigo | `IncidentData` y `FriendIncident` |
| Texto según otra decisión | Las líneas de Agustín cambian si León fue con él | — |
| Criaturas nuevas al menos una vez | Forzar solo cuando faltan | `RequestGenerator.generate()` |
| Equilibrio | La prueba de los 3 modos cuenta las decisiones y sus castigos | `test/balance_model.gd` y `test_balance.gd` |

Para la noche 2 (S21m, Plan 9.12, `docs/38`): un amigo inconsciente (`StoryStepData.Kind.KNOCK_OUT` y `WAKE`), cortar la señal de un amigo (`SIGNAL_CUT`, con el respiro de un amigo herido), esperar a que Matías lo sincronice (`AWAIT_SIGNAL`, con su marca) y un momento durante la última ola común (`StoryBeatData.Moment.DURING_LAST_WAVE`). La decisión que dañaba a otro amigo no hizo falta: la de primeros auxilios se quitó del guion.

### Para las noches 3 a 5 (F3)

**Implementado en S21r** (Plan 9.11, `docs/37`), tal como dice esta sección, salvo 3 cosas que el plan agregó: el último mensaje de la noche 5 abre el chat de León (`StoryStepData.opens_chat`); "El pasto está mojado" ya no sale en la cueva, y el tiempo para responder de Extremo 3 sube de 40 a 41 s (con la historia, la buena opción más cara de la cuerda baja Trust 10 y la ola final quedaba justa por menos de 1 s).

Lo que necesita el plan que las implemente, sin volver a preguntar lo de §6. Los guiones están en el documento compartido. Cada momento de sus tablas corresponde a un `StoryBeatData.Moment`: "00:00" es `NIGHT_START`; "15 s antes de la ola 1" y "Al separarse", `BEFORE_FIRST_WAVE` (con `SEPARATE` en medio); "Al terminar la ola 1", `AFTER_FIRST_WAVE`; "15 s antes de la última ola común", `BEFORE_LAST_WAVE`; "Al terminar la última ola común", `AFTER_LAST_WAVE`; "15 s antes de la ola final", `BEFORE_FINALE`, y "Después de la ola final", `AFTER_FINALE`. La noche 3 no necesita nada nuevo: usa lo de la noche 1 (líneas, separarse, reunirse y decisiones con daño, Trust y segundos menos).

| Pieza | Qué hace | Base que ya existe |
| --- | --- | --- |
| Los guiones | `data/story/night_3.tres`, `night_4.tres` y `night_5.tres`, iguales en los 3 modos, con sus textos `STORY_N3_*`, `STORY_N4_*` y `STORY_N5_*` en `messages.csv`. La noche 5 termina con `SEPARATE` y la línea de León en su chat. | `data/story/night_1.tres` |
| La decisión sin efecto (noche 4) | 3 opciones con la misma etiqueta ("No bajen"), sin respuestas ni efecto; no contestar, igual. | `StoryDecisionData` (ya alcanza) |
| La interferencia breve (noche 4) | Un paso nuevo de la historia (`StoryStepData.Kind`) con sus segundos (3): las 3 entradas y el chat con estática y sin nada nuevo. Después, las líneas de la llamada aparecen de golpe, sin escribirse (opcional). No cambia la señal, Trust ni la espera de la nota. | La estática de las interferencias (`ChatStatic`) |
| Los lugares por noche | Antes de la noche 5, ninguna consulta dice la cueva: se quitan `PLACE_CAVE` y `PLACE_CLIFF` (al Trauco le quedan el bosque, el claro y la leñera; al Cuero, el lago, el muelle y el puente, y al Imbunche, la casa y el muelle; cada lugar sigue siendo de 2 criaturas). En la noche 5, solo los 4 lugares de la cueva y sus 4 señuelos (abajo). El plan elige cómo; por ejemplo, `EntityData.cave_place_keys` y `NightData.in_cave`. El validador revisa que cada lugar de la cueva sea de 2 criaturas. | `RequestGenerator` (el lugar), `ContentCatalog.decoys_for_place` |
| La acción letal del Imbunche | La misma acción en todas sus filas (`go_deeper`). La regla la marca; `RuleEvaluator` devuelve un resultado nuevo, letal, y la consecuencia le quita toda la vida al amigo: muere y se pierde la noche, como con cualquier muerte. El cuaderno la muestra con su propio símbolo (propuesta: una lápida roja, pixel art de Claude en `art/ui/`) y una leyenda ("mata al amigo"). Un amigo que decide solo la puede elegir: sin respuesta, al azar entre las 4 acciones; sin señal, entre las 3 que no son la correcta. El validador, `test/analyze_entities.gd` y `test_catalog` la cuentan (ninguna criatura se acierta a ciegas más de la mitad de las veces), y el modelo de equilibrio nunca la elige. | `RuleEvaluator`, `Consequence`, el cuaderno, `ContentValidator` |
| Los textos del Imbunche sin la cueva | En la noche 4 aparece en la casa: `OBS_IMBUNCHE_TORCHES_Q` pasa a "¿Hay luces adentro?" y `ACTION_IMBUNCHE_GO_DEEPER`, a "Entrar a grabar hasta el fondo" (borradores de Claude, a la lista de Benja). | `notebook.csv` |

**Las reglas del Imbunche con la acción letal** (borrador de Claude): las acciones correctas son las de F2 (`docs/36`); solo cambian las calaveras, porque "Entrar a grabar hasta el fondo" deja de ser calavera y pasa a ser letal en las 4 filas.

| Fila | Condición | ✓ Correcta | Calavera | ✗ Incorrecta | Letal |
| --- | --- | --- | --- | --- | --- |
| 1 | Se oye un llanto y hay luces adentro | Salir retrocediendo | Dejarle pan | Quedarse afuera | Entrar a grabar hasta el fondo |
| 2 | Hay luces adentro | Quedarse afuera | Salir retrocediendo | Dejarle pan | Ídem |
| 3 | La entrada está tapada | Dejarle pan | Quedarse afuera | Salir retrocediendo | Ídem |
| 4 | En cualquier otro caso | Salir retrocediendo | Quedarse afuera | Dejarle pan | Ídem |

A ciegas se acierta el 50 % (salir retrocediendo, 2 filas de 4), como en F2, y la calavera también el 50 % (quedarse afuera); hay que volver a medirlo con `test/analyze_entities.gd`.

**Los lugares de la cueva** (noche 5; borradores de Claude):

| Clave propuesta | Texto | Criaturas |
| --- | --- | --- |
| `PLACE_CAVE` (ya existe) | Estoy en la entrada de la cueva. | El Imbunche y el Trauco |
| `PLACE_CAVE_TUNNEL` | Estoy en un túnel angosto de la cueva. | El Basilisco y el Imbunche |
| `PLACE_CAVE_LAGOON` | Estoy en la laguna de adentro de la cueva. | El Cuero y la Viuda |
| `PLACE_CAVE_HALL` | Estoy en la sala grande de la cueva. | El Tue Tué y la Calchona (en el folclore, brujos que se transforman) |

Señuelos de la cueva, que salen en los 4 lugares: `DECOY_DRIPPING_WATER` (ya existe: "*Gotea agua* desde arriba") y 3 nuevos: "*El eco* repite lo que digo", "Hay *murciélagos* colgando del techo" y "*Las paredes están mojadas*". Ninguno puede parecerse a una característica (lo revisa `test_catalog`).

**Después de implementarlas:** `test_balance` (las calmas de las noches 3 a 5 se alargan con la historia), `tools/play_random.sh 400 12 1`, `test/analyze_entities.gd` y una noche de cada una jugada de verdad. Si no alcanza antes del congelamiento (25-nov), va la versión mínima.

## 8. Alcance

El lore pasa a la v1 como el punto **10ter** de `docs/05`, en este orden: el sistema y la noche 1 primero; la noche 2 cuando Benja la apruebe (entró en S21m), y las noches 3 a 5 cuando Benja corrija sus borradores (F3, 17-nov). **Si falta tiempo,** el mínimo es la intro y el cierre del vlog en la llamada grupal de cada noche, sin decisiones. Las cinemáticas quedan en prioridad 2, solo la intro y el final.
