# Revisión de las 7 criaturas como puzzles (sesión F2)

Sesión F2 del audit (`docs/34`), 16 de noviembre de 2026. Las 7 criaturas son un borrador de Claude del 4 de noviembre, y Benja las corrige antes del congelamiento del contenido (25 de noviembre). Aquí está lo que se midió, lo que falla, lo que se cambió (como borrador nuevo, con las pruebas en verde) y lo que queda para Benja.

**Lo que tienes que hacer tú está en la última sección: "Tu lista".**

## Resumen

1. **Las 7 se distinguen preguntando, y ninguna tiene filas ambiguas.** Cada criatura tiene al menos 2 pares de características que la distinguen en cada noche. El cuaderno dice "vale la primera fila que se cumpla", así que cuando 2 filas se cumplen a la vez manda la de arriba. Pasa en 5 criaturas y es la trampa de orden de Keep Talking, no una ambigüedad.
2. **El Basilisco y el Imbunche, las criaturas del final, eran las más fáciles de adivinar.** Responder sin preguntar nada acertaba el 63 % de las veces, y la calavera se adivinaba sin leer la fila el 88 %. **Cambié sus reglas:** ahora se aciertan a ciegas el 38 % y el 50 % de las veces, y piden "¿Qué ves?" primero.
3. **Los señuelos delataban a la criatura** en hasta el 57 % de las consultas: uno que solo sale en el bosque es del Trauco. Contradecía tu decisión del 26-oct ("no ayudan a identificar"). **Corregido:** ahora ninguno delata nada, y una prueba lo revisa.
4. **El lugar delataba a la criatura:** 6 de los 7 lugares eran de una sola. **Elegiste compartirlos** y quedaron de a 2 criaturas por lugar.
5. **Tres respuestas se contradecían** (el Tue Tué "se oye un grito" junto a "no se oye ningún grito"; el Cuero "flota" junto a "está en la orilla"). **Corregidas.**
6. **Las reacciones ya son propias de cada criatura** (A6): 21 textos nuevos, con un cambio chico de código. Con daño se sigue usando el grito de siempre.
7. **Lo que no cambié y conviene que sepas:** en 5 de las 7 criaturas, la fila 1 es el audio y cubre la mitad de los casos, así que "¿Qué oyes?" es siempre la primera pregunta. Lo dejé así porque ya probaste esas reglas (las noches 1 a 3). Está en las ideas para F8.

## Cómo se midió

`test/analyze_entities.gd` imprime todo lo de este informe. Cuenta exacto, sin azar: enumera cada criatura, cada par de características, la pista, el lugar y cada situación, con las mismas probabilidades del juego. Para volver a medir después de corregir:

```bash
~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/analyze_entities.gd
```

Además, 3 pruebas nuevas en `test_catalog.gd` cuidan lo medido cuando corrijas: cada criatura trae sus 3 reacciones, **ninguna se acierta a ciegas más de la mitad de las veces** y **ningún señuelo delata a la criatura**. Si una corrección rompe una de ellas, el mensaje dice cuál y por qué.

Las medidas:

- **Filas:** de cada 100 consultas de esa criatura, cuántas caen en cada fila.
- **A ciegas:** cuánto acierta quien responde la acción correcta más común sin preguntar nada. Con 4 acciones, lo ideal es cerca de 25 a 40 %.
- **Calavera a ciegas:** cuánto acierta la calavera quien elige siempre la misma, sin leer la fila.
- **Preguntas para decidir:** las que hacen falta para saber la acción correcta con la mejor estrategia, sabiendo ya la criatura (en promedio y en el peor caso).
- **Preguntas totales:** dos jugadores. El de **Normal** pregunta lo que le falta para marcar las 2 características y después decide. El **experto** reconoce a la criatura con la primera respuesta (el audio o una observación son de una sola criatura) y pregunta solo lo que pide la página. En Difícil y Extremo no se marca nada, así que ahí manda la columna del experto.

## 1. Decidir (con la criatura ya conocida)

| Criatura | Filas | A ciegas | Calavera a ciegas | Preguntas (media / peor) | Primera pregunta |
| --- | --- | --- | --- | --- | --- |
| El Tue Tué | 33 · 17 · 33 · 17 % | 33 % | 50 % | 1,33 / 2 | ¿Qué oyes? |
| La Calchona | 25 · 50 · 25 % | 50 % | 75 % | 1,50 / 2 | ¿Qué oyes? |
| El Cuero | 50 · 25 · 25 % | 50 % | 75 % | 1,50 / 2 | ¿Qué oyes? |
| La Viuda | 50 · 25 · 13 · 13 % | 50 % | 63 % | 1,25 / 2 | ¿Qué oyes? |
| El Trauco | 50 · 25 · 13 · 13 % | 50 % | 63 % | 1,50 / 2 | ¿Qué oyes? |
| **El Basilisco, antes** | 50 · 25 · 13 · 13 % | **63 %** | **88 %** | 1,50 / 2 | ¿Qué oyes? |
| **El Basilisco, ahora** | 25 · 38 · 38 % | 38 % | 63 % | 1,50 / 2 | ¿Qué ves? |
| **El Imbunche, antes** | 50 · 25 · 13 · 13 % | **63 %** | **88 %** | 1,75 / 3 | ¿Qué oyes? |
| **El Imbunche, ahora** | 25 · 25 · 25 · 25 % | 50 % | 75 % | 2,00 / 2 | ¿Qué ves? |

- **En todas, el audio cambia la acción correcta**, como pide el diseño (7-nov): en el 100 % de las situaciones de las 5 primeras y en el 50 % del Basilisco y del Imbunche, donde ahora cuenta junto a otra cosa.
- **Las filas que se tapan** (una de abajo también se cumple, pero manda la de arriba) son 11 pares: en el Cuero, la Viuda, el Trauco, el Basilisco y el Imbunche. Es la trampa de orden de Keep Talking, y el cuaderno la explica arriba de la tabla.
- **Ninguna fila es inalcanzable** (eso ya lo revisaba el validador).
- **El tiempo alcanza:** el peor caso de Normal son 4 preguntas (20 s del temporizador), y lo más justo del juego es Extremo 5 con Trust en 0: 23 s. En Extremo el jugador no marca nada, y el experto necesita 2 como mucho (10 s).

## 2. Identificar

| Noche (modo) | El primer mensaje ya la delata, antes | Ahora (lugares compartidos) | Un señuelo la delata, antes | Ahora |
| --- | --- | --- | --- | --- |
| 1 (Normal) | 93 a 95 % | 87 a 90 % | 7 a 14 % | 0 % |
| 3 (Normal) | 68 a 85 % | 50 a 68 % | 0 a 23 % | 0 % |
| 5 (Normal) | 45 a 69 % | 22 a 29 % | 0 a 43 % | 0 % |
| 3 (Difícil) | 25 a 50 % | 0 a 25 % | 0 a 32 % | 0 % |
| 5 (Difícil) | 20 a 40 % | 0 % | 0 a 57 % | 0 % |
| 1 (Extremo) | 40 % | 30 % | 21 a 43 % | 0 % |
| 5 (Extremo) | 10 a 20 % | 0 % | 0 a 57 % | 0 % |

- **Preguntas totales del jugador de Normal:** de 1,9 a 2,9 en promedio y 4 en el peor caso. **Del experto:** de 1,25 a 2 (2 como mucho). Saber reconocer a la criatura ahorra 1 pregunta por consulta: es la habilidad que premia el juego.
- **Pares de combinación** (ninguna de las 2 características es única, y solo juntas la delatan): solo la Calchona los tiene, desde la noche 3 ("pelo largo" y "olor a ungüento", o "olor a ungüento" y "hebras"). En el resto, cada par trae al menos una característica única. Que el Trauco y la Calchona compartan 2 características funciona de otra forma: una pista con "pelo largo" o "hebras" ya no basta, y hay que preguntar.
- **Ninguna criatura se identifica sin preguntar nada en Difícil y Extremo desde la noche 3** (con los lugares compartidos). En Normal, la pista y el lugar todavía la delatan seguido en las primeras noches, que es lo que se busca en el modo fácil.
- **Lo que delata más que las características:** el audio y las observaciones. Cada criatura tiene su audio en "¿Qué oyes?" (un grito, un balido, un silbido, tacos, pasos, un gallo, un llanto), y cada observación es de una sola criatura ("Al fondo hay antorchas encendidas"). Quien conoce las criaturas las reconoce con la primera respuesta, sin marcar nada. No lo cambié: es parte de aprender el juego. Si los testers lo usan para saltarse las características, es una idea para F8.

## 3. Por criatura

Las fuentes del folclore están al final.

### El Tue Tué (noche 1)

| | |
| --- | --- |
| **Medido** | El mejor puzzle de los 7: 4 filas repartidas (33 · 17 · 33 · 17 %), se acierta a ciegas el 33 %. Se decide con 1 o 2 preguntas. |
| **Problemas** | "Se oye un *grito de dos notas*" podía salir en la misma respuesta que "No se oye ningún grito" (en una de cada 5 consultas que preguntan "¿Qué oyes?"). La variante "Arriba en una rama hay un pájaro" chocaba con "Está dando vueltas sobre la casa". |
| **Cambié** | El grito de dos notas va en pasado ("Hace rato se oyó…", sus 4 formas), y lo que se oye ahora dice "Ahora está callado, no grita." La fila 3 dice "Si ahora no grita". La variante del pájaro: "Hay un pájaro raro, *tiene ojos de gente*." |
| **Folclore** | Fiel: es el Chonchón (la cabeza del brujo que vuela, el ungüento, el grito "tué tué" que anuncia una muerte). **La sal:** las fuentes dicen que responderle "vuelve mañana por sal" hace que al otro día llegue el brujo a pedirla, y una dice que nunca hay que decirlo. En el juego es la correcta si no grita. **Decidiste dejarla así.** Las tijeras en cruz no salen en las fuentes (ya lo decía `docs/09`). |
| **Para Benja** | Nada obligatorio. |

### La Calchona (noche 1)

| | |
| --- | --- |
| **Medido** | 3 filas (25 · 50 · 25 %), se acierta a ciegas el 50 % ("Dejarle un plato de comida") y la calavera, el 75 %. Con 2 observaciones de 2 valores no da para mucho más, y para la noche 1 está bien. |
| **Problemas** | Ninguno de forma. En la fila 3, la calavera es "Dejarle un plato de comida", que no suena tentadora (la calavera da el video extra). |
| **Cambié** | Solo la reacción propia. |
| **Folclore** | Fiel: las pociones, el marido que las tira, la oveja negra con pelo de mujer, el plato de comida. "No perdona a quien se acerca a burlarse" no sale en las fuentes. |
| **Para Benja** | Si quieres, una calavera más tentadora en la fila 3 ("Acercarse a verle la cara" ya es la calavera de las otras 2 filas). |

### El Cuero (noche 2)

| | |
| --- | --- |
| **Medido** | 3 filas (50 · 25 · 25 %), a ciegas el 50 % y la calavera, el 75 %. La fila 1 (el silbido) tapa a la 2 (en la orilla) en 1 de cada 4 consultas: buena trampa de orden. |
| **Problemas** | "Flota algo *plano y peludo*" y "Veo *una piel extendida* sobre el agua" chocaban con "Está en la orilla, estirado sobre una piedra". |
| **Cambié** | "Hay algo *plano y peludo, como una alfombra*." y "Veo *una piel extendida*, con garras en los bordes." |
| **Folclore** | Fiel: sale a secarse a la orilla, envuelve y arrastra, y le temen a las espinas de quisco (la defensa principal en las fuentes). El silbido es invención del juego. |
| **Para Benja** | Nada obligatorio. |

### La Viuda (noche 2)

| | |
| --- | --- |
| **Medido** | 4 filas (50 · 25 · 13 · 13 %), a ciegas el 50 %, se decide con 1,25 preguntas (2 de sus 3 observaciones se oyen). Las filas 2 y 3 dan la misma acción ("Seguir caminando"). |
| **Problemas** | "No me ha dicho nada, solo me mira." chocaba con su velo ("no se le ve la cara"). "Bajó *vapor helado*" se confundía con el señuelo "se me ve el aliento". |
| **Cambié** | "No me ha dicho nada. Está ahí parada, nomás." La neblina helada (compartida con el Cuero): "Bajó *una neblina blanca y helada*." |
| **Folclore** | **No encontré una fuente chilena** de la Viuda que pide cruzar un estero (sí versiones argentinas y ecuatorianas de una mujer de negro). Puede estar en Plath, *Geografía del mito y la leyenda chilenos*, que no se pudo leer en línea. |
| **Para Benja** | Si la conoces de otra fuente, perfecto; si no, aceptarla como versión del juego. |

### El Trauco (noche 3)

| | |
| --- | --- |
| **Medido** | 4 filas (50 · 25 · 13 · 13 %), a ciegas el 50 %, 3 trampas de orden. Comparte 2 características con la Calchona, como pide la decisión del 7-nov. |
| **Problemas** | "Hay *tres golpes fuertes*… y crujen los árboles" se confundía con el señuelo "Crujen las ramas". |
| **Cambié** | "Hay *tres golpes fuertes, uno tras otro*, como de hacha." Sus reglas no cambiaron (una prueba las fija). |
| **Folclore** | Fiel: la estatura, el hacha de 3 golpes, el bastón (pahueldún), la mirada que tuerce y **la arena para que cuente los granos** (Plath). **El pelo largo y enredado no sale en ninguna fuente:** está para compartirlo con la Calchona. |
| **Para Benja** | Decidir si el Trauco conserva "pelo largo y enredado" (abajo, en "Tu lista"). |

### El Basilisco (noche 4)

| | |
| --- | --- |
| **Medido antes** | "Salir de la casa sin correr" era la correcta en 5 de cada 8 consultas (las filas 1 y 3 daban la misma), y "Levantar la tabla" era la calavera en 7 de cada 8. |
| **Cambié** | Reglas nuevas (3 filas): **1.** Si hay un huevo chico y el gallo canta una vez → quemar el huevo (☠ levantar la tabla). **2.** Si hay una tabla levantada → salir de la casa sin correr (☠ levantar la tabla). **3.** En cualquier otro caso → taparse la boca y la nariz (☠ quemar el huevo). A ciegas, 38 %; la calavera, 63 %; mismas preguntas (1,5). La fila 1 tapa a la 2 cuando hay huevo, tabla levantada y un solo canto. |
| **Folclore** | Fiel: el huevo de un gallo viejo, se esconde bajo la casa, se alimenta del aliento de los que duermen y se mata quemando el huevo (o la casa). |
| **Para Benja** | Revisar los textos de las 2 filas nuevas. |

### El Imbunche (noche 4)

| | |
| --- | --- |
| **Medido antes** | "Salir retrocediendo" era la correcta en 5 de cada 8 consultas, y "Entrar a grabar el fondo" era la calavera en 7 de cada 8. Era el único que podía pedir 3 preguntas para decidir. |
| **Cambié** | Reglas nuevas: **1.** Si se oye un llanto y hay antorchas → salir retrocediendo (☠ entrar a grabar). **2.** Si hay antorchas encendidas → quedarse afuera (☠ entrar a grabar). **3.** Si la entrada está tapada → dejarle pan en la entrada (☠ entrar a grabar). **4.** En cualquier otro caso → salir retrocediendo (☠ dejarle pan). Las 4 filas salen parejo (25 % cada una), a ciegas el 50 %, la calavera el 75 %, y siempre 2 preguntas ("¿Qué ves?" y después "¿Qué oyes?" o "¿Hay rastros?"). |
| **Folclore** | Fiel: el guardián de la cueva de los brujos (la de Quicaví), la pierna torcida, los gruñidos y el llanto que anuncia desgracias. El pan en la entrada es invención del juego. |
| **Para Benja** | Revisar los textos de las filas 1 y 3. La opción letal de la noche 5 (`docs/21` §6) no choca con estas reglas. |

## 4. Los lugares compartidos

Elegiste que cada lugar sea de 2 criaturas, para que el lugar acote sin decidir. Quedó así (`place_keys` de cada `data/entities/*.tres`):

| Lugar | Criaturas |
| --- | --- |
| El patio de la cabaña | Tue Tué y Calchona |
| La leñera | Tue Tué y Trauco |
| El bosque | Trauco y Tue Tué |
| El gallinero de la casa abandonada | Basilisco y Tue Tué |
| El camino de tierra | Calchona y Viuda |
| El potrero | Calchona y Viuda |
| Un claro del bosque | Trauco y Calchona |
| La orilla del lago | Cuero y Viuda |
| El puente del estero | Viuda y Cuero |
| El muelle viejo | Cuero e Imbunche |
| El acantilado, sobre la cueva | Imbunche y Cuero |
| La casa abandonada | Basilisco e Imbunche (como en la noche 4 de `docs/21`) |
| La entrada de la cueva | Imbunche y Trauco |

**Lugares que se adelantan:** la noche 4 es "Casa abandonada y cueva", y ahora la casa abandonada se nombra desde la noche 1 (el Tue Tué en el gallinero) y la cueva desde la 2 (el Cuero en el acantilado) y la 3 (el Trauco en la entrada). Antes ya pasaba algo parecido (la Calchona en el camino de tierra, que es de la noche 2). Si te molesta, se puede reordenar para que cada criatura use solo lugares de su noche o de las anteriores, a cambio de que la cueva y el gallinero vuelvan a ser de una sola criatura.

**Lo que cambia en la noche 1:** solo el lugar que dicen los pedidos de ayuda. Por ejemplo, el Tue Tué ahora también aparece "en el bosque" o "en el gallinero". La historia (la llamada y el vlog) no cambia. Algunas observaciones nombran la cueva o la orilla y pueden salir en otro lugar de la criatura (el Imbunche en el muelle, mirando la cueva). Se leen bien y, como pediste, no las toqué.

## 5. Los señuelos

Los señuelos que solo salen en ciertos lugares ahora salen en lugares de al menos 2 criaturas conocidas en cada noche (`data/catalog.tres`). Cambiaron los lugares de 6: "musgo en los troncos", "crujen las ramas", "la ropa tendida", "el cerco de alambre de púas", "una puerta rechina" y "gotea agua". Sus textos no cambiaron.

Las confusiones de palabras entre señuelos y características quedaron corregidas (la neblina helada contra "se me ve el aliento", y los 3 golpes del Trauco contra "crujen las ramas"). Las demás coincidencias que encuentra el script son palabras sueltas ("cara", "huellas", "olor") que no confunden al leer la frase entera.

## 6. La voz

Los textos de las criaturas suenan a narrador neutro ("Hay un pájaro con cara de persona."), lejos de la voz de la noche 1 que aprobaste ("Un peo lol", "a la cresta", "pa que me encuentren"). Elegiste dejar ejemplos y decidir tú al corregir. Así sonarían 3, sin cambiar la frase destacada:

| Hoy | En la voz de la noche 1 |
| --- | --- |
| Hay un pájaro con *cara de persona*. | Mati hay un pájaro con *cara de persona*, te lo juro |
| Se oyen *pasos de tacos* en la tierra. | weón se oyen *pasos de tacos* y aquí es pura tierra |
| Hay *marcas de arrastre* hacia el agua. | hay *marcas de arrastre* que van pal agua… |

Las 21 reacciones nuevas ya van en una voz más suelta.

## 7. Ideas para F8 (no implementadas)

- **"¿Qué oyes?" siempre primero.** En el Tue Tué, la Calchona, el Cuero, la Viuda y el Trauco, el audio decide la fila 1 y cubre la mitad de las consultas, así que se responde la mitad de las veces con una pregunta. El Basilisco y el Imbunche ya no son así. Repartir más las filas pediría cambiar reglas que probaste.
- **La calavera se adivina** en la Calchona y el Cuero (75 %): casi siempre es la misma acción. Si se quiere que la calavera se lea en la tabla, cada página necesita 2 calaveras distintas que se repartan.
- **El experto se salta las características** reconociendo el audio o una observación (sección 2). Si los testers lo hacen y se aburren, una idea es que alguna observación hable de algo que comparten 2 criaturas.
- **El Trauco sin pelo largo** (si eliges cambiarlo): una característica compartida con la Calchona que sí sea fiel, como "huellas chicas y redondas" (el Trauco tiene muñones en vez de pies, y la Calchona, pezuñas de oveja).

## 8. Textos nuevos y cambiados (para corregir)

**Nuevos, en `data/text/messages.csv`** (lo que cuenta el amigo después de la acción, si no quedó herido; sirven para cualquier acción con ese resultado, también cuando decide solo, así que no pueden agradecerle a Matías). **Cuánto se ven:** con daño sale el grito de siempre, y la calavera hiere el 70 % de las veces y un error el 60 % (`data/balance.tres`). Así que la de acierto se ve siempre, la de error 4 de cada 10 veces y la de calavera 3 de cada 10: corrige primero las de acierto.

| Clave | Texto |
| --- | --- |
| `REACTION_TUE_TUE_CORRECT` | Se fue volando pa otro lado. Uf, zafé. |
| `REACTION_TUE_TUE_RISKY` | Lo tengo grabado!! Me pasó rozando la cabeza. |
| `REACTION_TUE_TUE_WRONG` | Empezó a gritar encima de mí. Me fui corriendo. |
| `REACTION_CALCHONA_CORRECT` | Dejó de balar y se quedó quieta. Ya pasó. |
| `REACTION_CALCHONA_RISKY` | La tuve a nada y lo grabé todo. Qué asco ese pelo. |
| `REACTION_CALCHONA_WRONG` | Se puso a bufar y me corrió. Alcancé a arrancar. |
| `REACTION_CUERO_CORRECT` | Se hundió de vuelta en el agua. No lo veo más. |
| `REACTION_CUERO_RISKY` | Se me tiró encima y lo grabé!! Casi me arrastra al agua. |
| `REACTION_CUERO_WRONG` | Se vino hacia mí, todo mojado. Arranqué de la orilla. |
| `REACTION_VIUDA_CORRECT` | Se dio vuelta y se perdió en la neblina. Todavía no respiro. |
| `REACTION_VIUDA_RISKY` | La grabé de cerca. Mati, debajo del velo no había nada. |
| `REACTION_VIUDA_WRONG` | Se me vino encima, altísima. Corrí sin mirar atrás. |
| `REACTION_TRAUCO_CORRECT` | Se metió entre los árboles y desapareció. Qué bajito era. |
| `REACTION_TRAUCO_RISKY` | Lo grabé!! Pero me miró fijo y siento el cuello raro. |
| `REACTION_TRAUCO_WRONG` | Se enojó y empezó a golpear los árboles. Salí corriendo. |
| `REACTION_BASILISCO_CORRECT` | Abajo del piso quedó todo en silencio. Creo que zafamos. |
| `REACTION_BASILISCO_RISKY` | Lo vi!! Una culebra con cresta de gallo. Está grabado. |
| `REACTION_BASILISCO_WRONG` | Se me cerró la garganta y empecé a toser. Salí como pude. |
| `REACTION_IMBUNCHE_CORRECT` | Dejó de gruñir. Me alejo despacito. |
| `REACTION_IMBUNCHE_RISKY` | Lo tengo grabado. Se vino saltando y corrí como nunca. |
| `REACTION_IMBUNCHE_WRONG` | Se vino saltando y gruñendo. Me caí, pero me paré y corrí. |

**Cambiados, en `data/text/messages.csv`:**

| Clave | Antes | Ahora |
| --- | --- | --- |
| `TRAIT_TWO_NOTE_CRY` | Se oye un *grito de dos notas*, como de queltehue. | Hace rato se oyó un *grito de dos notas*, como de queltehue. |
| `TRAIT_TWO_NOTE_CRY_2` | Algo hace *tue… tué*, como si gritara en dos partes. | Antes algo hizo *tue… tué*, como si gritara en dos partes. |
| `TRAIT_TWO_NOTE_CRY_3` | Se escucha un *chillido que sube y baja*, siempre igual. | Se escuchó un *chillido que sube y baja*, siempre igual. |
| `TRAIT_TWO_NOTE_CRY_4` | Hay un *grito partido en dos*, uno alto y uno bajo. | Hubo un *grito partido en dos*, uno alto y uno bajo. |
| `OBS_TUE_TUE_CRIES_NONE` | No se oye ningún grito. | Ahora está callado, no grita. |
| `TRAIT_BIRD_WITH_FACE_2` | Arriba en una rama hay un pájaro, pero *tiene ojos de gente*. | Hay un pájaro raro, *tiene ojos de gente*. |
| `TRAIT_FLOATING_HIDE_2` | Flota algo *plano y peludo, como una alfombra*. | Hay algo *plano y peludo, como una alfombra*. |
| `TRAIT_FLOATING_HIDE_3` | Veo *una piel extendida* sobre el agua. | Veo *una piel extendida*, con garras en los bordes. |
| `TRAIT_ICY_MIST_4` | Todo se llenó de *vapor helado*. | Bajó *una neblina blanca y helada*. |
| `OBS_VIUDA_REQUEST_NOTHING` | No me ha dicho nada, solo me mira. | No me ha dicho nada. Está ahí parada, nomás. |
| `TRAIT_THREE_BLOWS_4` | Hay *tres golpes fuertes, uno tras otro*, y crujen los árboles. | Hay *tres golpes fuertes, uno tras otro*, como de hacha. |

**Cambiados, en `data/text/notebook.csv`:**

| Clave | Antes | Ahora |
| --- | --- | --- |
| `RULE_TUE_TUE_3` | Si no se oye ningún grito | Si ahora no grita |
| `RULE_BASILISCO_1` | Si el gallo canta dos veces | Si hay un huevo chico y el gallo canta una vez |
| `RULE_BASILISCO_2` | Si hay un huevo chico y arrugado | Si hay una tabla levantada |
| `RULE_BASILISCO_3` | Si hay una tabla levantada | (se borró: el Basilisco tiene 3 filas) |
| `RULE_IMBUNCHE_1` | Si se oye un llanto | Si se oye un llanto y hay antorchas |

## Tu lista

Antes del 25 de noviembre:

1. **Corregir las 21 reacciones** (sección 8): que suenen a cada amigo, que no nombren a la criatura y que sirvan para cualquier acción con ese resultado.
2. **Corregir los 16 textos cambiados** (sección 8), sobre todo las reglas nuevas del Basilisco y del Imbunche en el cuaderno.
3. **Decidir el pelo largo del Trauco:** se queda (es un juego) o se cambia por algo fiel que comparta con la Calchona (sección 7). Si se cambia, son 2 `.tres` y unos 5 textos: díselo a Claude.
4. **La calavera del Basilisco en "en cualquier otro caso"** es "Quemar el huevo", pero en 2 de sus 3 situaciones el amigo dijo que no ve ningún huevo (pasa en 1 de cada 4 consultas del Basilisco; antes, en 1 de cada 8). Cambiarla por "Levantar la tabla" lo arregla, pero la calavera vuelve a adivinarse a ciegas el 88 % de las veces. Tú decides.
5. **Los lugares que se adelantan** (sección 4): dejarlos o reordenarlos.
6. **Si quieres, la voz** (sección 6): pasar las características y observaciones a la voz de la noche 1 al corregirlas.
7. **Volver a medir** si cambias una regla: `~/tools/godot-wsl.sh --headless --path "$PWD" -s res://test/analyze_entities.gd`, y las pruebas.
8. **Los textos de S21r** (la cueva y la acción letal, `docs/37`): `ACTION_IMBUNCHE_GO_DEEPER` ("Entrar a grabar hasta el fondo") y `OBS_IMBUNCHE_TORCHES_Q` ("¿Hay luces adentro?") en `notebook.csv`, con la leyenda de la lápida (`NOTEBOOK_LETHAL_LEGEND`, "letal: mata a tu amigo"); en `messages.csv`, los 3 lugares nuevos de la cueva (`PLACE_CAVE_TUNNEL`, `_LAGOON` y `_HALL`), los 3 señuelos nuevos (`DECOY_ECHO`, `DECOY_BATS` y `DECOY_WET_WALLS`) y el último mensaje del amigo que hizo la acción letal (`REACTION_LETHAL`); en `ui.csv`, `END_LETHAL` y los nombres de las noches 4 y 5. Con la acción letal, el Imbunche cambió sus calaveras (fila 1, dejarle pan; fila 2, salir retrocediendo; filas 3 y 4, quedarse afuera): se sigue acertando a ciegas el 50 %, y la calavera, el 50 %.

## Fuentes del folclore

- Tue Tué: [Wikipedia, "Chonchon"](https://en.wikipedia.org/wiki/Chonchon); [Revista Nothofagus (U. de Los Lagos)](https://revistanothofagus.ulagos.cl/index.php/nothofagus/article/download/62/59), sobre "vuelve mañana por sal"; [CHV Noticias](https://www.chilevision.cl/noticias/tendencias/de-la-rubia-de-kennedy-a-el-caleuche-cinco-historias-de-terror-chilenas-para-recordar-en-halloween/); y las de `docs/09`.
- La Calchona: [Wikipedia, "Calchona"](https://es.wikipedia.org/wiki/Calchona) y [Currículum Nacional](https://www.curriculumnacional.cl/614/articles-25677_recurso_pdf.pdf) (las de `docs/09`).
- El Cuero: [Wikipedia, "Cuero (legendary creature)"](https://en.wikipedia.org/wiki/Cuero_(legendary_creature)) y [pantheon.org, "Trelquehuecuve"](https://pantheon.org/articles/t/trelquehuecuve.html).
- La Viuda: sin fuente chilena verificada. Para buscarla, Plath, *Geografía del mito y la leyenda chilenos* ([Memoria Chilena](https://www.memoriachilena.gob.cl/602/w3-article-96555.html)).
- El Trauco: Plath, *Geografía del mito y la leyenda chilenos* ([antología de la U. de Chile](https://uchile.cl/cultura/oplath/antologia/geogmitos/geogmitoyleyenda15a.html)), sobre la arena y el pahueldún; [Wikipedia, "Trauco"](https://es.wikipedia.org/wiki/Trauco).
- El Basilisco: [Wikipedia, "Basilisco Chilote"](https://en.wikipedia.org/wiki/Basilisco_Chilote).
- El Imbunche: [Wikipedia, "Imbunche"](https://en.wikipedia.com/wiki/Imbunche), [Wikipedia, "Warlocks of Chiloé"](https://en.wikipedia.org/wiki/Warlocks_of_Chilo%C3%A9) y [Plath, "Cueva de Quicaví"](https://uchile.cl/cultura/oplath/mapa/chiloe/cuevadequicavi.htm).
