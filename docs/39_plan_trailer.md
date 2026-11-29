# Plan del tráiler de KALKU (S21y)

**Para qué:** la entrega 5 pide un video de cerca de 1 minuto con gameplay, en YouTube (oculto o no listado), con el título "Nombre Juego – entrega 5" y el enlace al juego en la descripción. Benja pidió un tráiler al estilo de los de survival horror (como el de Five Nights at Freddy's): muchos cortes, zooms a lo que se está haciendo, tarjetas negras con texto breve y sonidos que transmitan el suspenso y el ritmo rápido del juego. Aprobado en el chat el 27-11-2026.

**El nombre:** Benja eligió **KALKU** (en mapudungun, el brujo que trabaja con fuerzas malignas: los brujos están detrás de todo y quieren a Matías). En el tráiler va solo el título; el juego, el menú e itch.io se cambian aparte.

## Lo que tiene que entender quien lo vea

1. Tus 3 amigos graban un vlog de terror y tú los guías por chat sin salir del escritorio.
2. Se pregunta, se identifica a la criatura y se responde con las reglas del cuaderno.
3. Todo pasa a la vez: la señal se cae (Audio Sync), hay videos que descargar y los amigos salen heridos.
4. El cuarto también ataca: la criatura en la ventana, la Mano y Sanity.
5. Son 5 noches con criaturas del folclore chileno.

## Estructura (60,5 s)

| Tramo | Qué se ve | Sonido |
| --- | --- | --- |
| **Acto 1** (0–13,2 s) | Tarjeta "Tus 3 amigos graban un vlog de terror." · la llamada grupal ("Holaaa a todos y bienvenidos a Acá Penan!!") · tarjeta "Tú los guías. Sin salir de tu escritorio." · el cuarto, desde la luna hasta el plano general, con viento · el reloj del celular · la entrada de León en alerta, con zoom de golpe | El coro y el soundscape grave; golpes graves en las tarjetas; la alarma de León |
| **Acto 2** (13,2–35,4 s) | El pedido de ayuda · **PREGUNTA.** · las características y el nombre · **IDENTIFICA.** · el cuaderno y la tabla hasta el ✓ · **RESPONDE.** · el acierto · la respuesta mala ("¡ME ATACÓ!…" y el daño) · "Si uno muere, se acaba la noche." · la estática y Audio Sync · la descarga · **"Y no estás solo."** en rojo | Un latido a 100 por minuto (el tempo de Audio Sync en la noche 2), un golpe en cada tarjeta, los sonidos del juego, y silencio en la última tarjeta |
| **Acto 3** (35,4–46 s) | La criatura en la ventana, las cortinas que se cierran y se abren (sigue ahí) · la Mano y el flash · Snapgram con la foto perturbadora · los 3 medidores bajando ("Si una llega a 0, pierdes.") | El coro bajo, el soundscape y la respiración de la criatura |
| **Acto 4** (46–54,5 s) | La tinta · **5 NOCHES.** · el cuaderno que se cierra · las luces · **7 CRIATURAS DEL FOLCLORE CHILENO.** · la interferencia · **"¡Mati, ayuda!!"** de León, Gonzalo y Agustín, "¿Estás ahí?", "¡Contesta, porfa!", "Te necesito." con cuadros sueltos de la criatura, la Mano y las barras · las 3 entradas en alerta · **"MATI, MANDA AYUDA POR FAVOR!!"** · los ojos | El latido al doble, las 3 alarmas, un riser y la crecida más fuerte del coro |
| **Final** (54,5–60,5 s) | 1 s de negro y silencio · **KALKU** sobre el cuarto del menú como cinta VHS | Un golpe que cae, el final del coro y los glitches del menú |

## Cómo se hace

- **Las tomas son el juego real**, guionado: `test/record_trailer.gd` arma cada situación con una semilla fija (noche, consulta, criatura) y la juega con un cursor visible. Como la ventana no puede ser más grande que la pantalla, el juego se dibuja en un `SubViewport` fuera de pantalla a **3840×2160** (×3 exacto) y cada cuadro se guarda como PNG; el audio lo graba el Movie Maker (`--fixed-fps 30`). Cada toma deja `marks.json`: en qué cuadro pasa cada cosa y dónde está (por ejemplo, el mensaje "¡Mati, ayuda!!" o la fila de la tabla), para que la edición sepa dónde hacer zoom.
- `tools/trailer/record_takes.sh` graba las 13 tomas en `C:\dev\trailer\takes\` (fuera de OneDrive: pesan).
- `tools/trailer/edl.py` es el guion de edición: cada tramo, su toma, su cámara, su texto y lo que suena. **Para cambiar un corte se cambia un número** y se vuelve a correr `tools/trailer/render_trailer.py`, que monta el video a 2560×1440 (`--preview`, a 1280×720 y más rápido).
- `tools/trailer/trailer_audio.py` sintetiza el latido, los golpes, el riser, los barridos y los clics, y reordena el coro por sus frases.
- **La música:** el coro que eligió Benja (`audio/music/tomas_herudek-…`) reordenado por sus respiraciones para que su crecida más fuerte caiga en el clímax, con el soundscape (`universfield-…`) solo en sus graves debajo del comienzo y del cuarto. Las dos son de Pixabay: guardar el certificado de licencia de cada una por si YouTube reclama.
- **La mezcla** queda a −14 LUFS (lo que normaliza YouTube), con los picos bajo −1 dB.

## Para YouTube (lo sube Benja)

- **Título:** KALKU – entrega 5
- **Descripción:** el enlace al juego (https://benjasaldias.itch.io/spook-dial, o el nuevo si cambia) y el crédito de la música.
- **Visibilidad:** oculto o no listado.
