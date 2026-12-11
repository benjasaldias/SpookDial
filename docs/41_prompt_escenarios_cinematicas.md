# Prompt: los escenarios de las cinemáticas

> **Absorbido (9-dic):** no se ejecutó por separado. Los escenarios los arma la sesión de `docs/44_prompt_animacion_cinematica.md`, junto con la animación; donde difieren (los nombres de los placeholders, la hoja de contacto sin esperar a Benja), manda `docs/44`.

Prompt de la sesión que arma los escenarios de la intro y del final (pedido de Benja, 1-dic). Se usa con **Opus 5.5 en esfuerzo xhigh**. Se copia entero, desde la línea siguiente.

---

Lee CLAUDE.md, docs/00_log.md y resumen.md. Esta es una sesión aparte de S22: armar los escenarios de las cinemáticas (la intro y el final). No es la animación: solo los escenarios, listos para animarlos en otra sesión.

## Lo que ya decidió Benja (1-dic)
- Las cinemáticas son pixel art en vista 3/4, en un cuadro de 180×180 que se muestra a ×3 (540×540), centrado sobre negro y con el texto debajo. Es una excepción a la regla 10, como los medallones: anótala en CLAUDE.md y en el diseño v2.
- La escala la ponen los personajes de Benja, en art/sprites/: leon_sprite.aseprite, gonzalo_sprite.aseprite, agustin_sprite.aseprite y matias_sprite.aseprite. Cuadros de 36×64, figura chibi de unos 30 px de alto, pies en la fila 55. Tags: IU, WU, WD (wD en Gonzalo y Agustín), ID, IR e IL; León y Matías tienen además Levitate, y Matías, una capa Wings. 1 píxel de arte = 1 unidad; no se escala nada.
- Los personajes van como sprites separados con sus tags y se juntan en Godot con un AnimationPlayer. Esta sesión deja los escenarios listos para eso.
- Un escenario puede ser más grande que el cuadro: después la cámara lo recorre.

## El material
- 2 packs de Nasha's Horror Tales. Su LICENSE.txt permite el uso comercial y la edición, pero no redistribuir los archivos como assets; el crédito es opcional.
  - /mnt/c/Users/benja/OneDrive/Desktop/nashas_horror_tales_free_forest_cabin_v1.0
  - /mnt/c/Users/benja/OneDrive/Desktop/nashas_horror_tales_cult_basement_v1.0
  Cada uno trae sprites/ (un PNG por objeto, con un nombre que lo describe), tiles/ (suelos, muros y transiciones de 32×32), manifest.json y engine/tilesets/*.tres (TileSet de Godot 4, sin terrenos). Todo es estático: no hay animaciones.
- El problema de escala: las personas de los packs miden 80 px y son más realistas, y los personajes de Benja miden unos 30 px. Sirve directo lo que no tiene un tamaño fijo: rocas, tierra, grava, agua, musgo, raíces, cristales, estalactitas, hongos y arbustos, y quizá el círculo de piedras y los obeliscos. Lo hecho por personas (puertas, camas, mesas, ventanas, muros de ladrillo o de tablas) queda unas 2,7 veces grande.
- **Los brujos son los cultistas encapuchados del pack Cult Basement** (sprites/investigators_locals_and_cultists/ y los fantasmas encapuchados de creatures_tentacled_things_and_ghosts/), tal cual, a 80 px (decisión de Benja). Que sean más del doble de alto que los chicos es a propósito: adultos que se elevan sobre ellos. Úsalos casi en silueta, con la luz.
- **Lo que Benja todavía no dibuja** (lo hará después): el escritorio de Matías en 3/4 (PC encendido y PC roto con chispas, mixer, micrófono y silla), el fuego animado (la vela, las velas del túnel que se encienden una a una y el fuego del altar), **el Piuchén** (cae del techo, golpea el monitor y deja los ojos abiertos en la viga), la sombra de León con alas, **los rayos rojos de la levitación**, León tendido, Gonzalo y Agustín de rodillas, la cámara del vlog con la luz REC y lo que falte de la cabaña a su escala. **Mientras, haz placeholders tuyos**: pixel art simple con la paleta de los sprites de Benja (como el arte de interfaz de tools/make_ui_art.py), al tamaño y en la posición definitivos, con nombres que digan que son provisionales (`*_placeholder.png`) y en una carpeta aparte (art/cinematics/placeholders/). Cada placeholder va a arte_pendiente.md con su tamaño, su vista, sus cuadros si se anima y dónde está en la escena, para que Benja lo reemplace con un archivo del mismo nombre sin tocar la escena.

## Los 4 escenarios
Antes, lee docs/21 (§1 y §6), la cinemática final del diseño v2 y **el guion con acotaciones**, "KALKU — Guion de la cinemática final" (https://claude.ai/artifact/XaJKSJcr7DFopaZp65Bb6h; léelo con la herramienta de docs, no con WebFetch). El guion manda: su última sección dice qué pide cada escena. En resumen:
1. **La cabaña base** (cerca de Puerto Montt), escenas 1 y 3: el área común de día (literas, mochilas, León amarrado a una silla en el centro) y el escritorio de Matías de noche, iluminado solo por la pantalla y por una vela junto a León, con la pared donde cae su sombra y una viga en el techo. Es también el escenario de la intro.
2. **La entrada trasera de la cueva**, escena 2: la costa de noche, rocas mojadas, neblina y una grieta apenas más alta que una persona, con luz de velas al fondo.
3. **Un túnel de la cueva**, escena 4: angosto, húmedo, con una fila de velas en el suelo hacia el fondo.
4. **El salón del ritual**, escena 5: enorme, con el techo perdido en la oscuridad, el círculo de piedras al centro, el altar con su fuego al fondo, una roca junto a la boca del túnel para que Matías se esconda, y alto libre sobre el círculo para que León levite.

## Cómo trabajar
1. Primero, la prueba de escala, antes de armar nada. Haz una hoja de contacto con los 4 personajes parados junto a los tiles y objetos candidatos, a ×3, y otra con un pedazo de cada escenario. Para cada objeto, di si sirve tal cual, si sirve con un cambio que puedas hacer tú (recortar o recolorear a la paleta) o si no sirve. Muéstrasela a Benja y confirmen qué falta antes de seguir. Lo que falte y no esté en la lista de placeholders de arriba, pídeselo con una lista concreta: qué es, su tamaño en px, la vista y los cuadros si se anima.
2. Que la luz unifique los estilos. Son escenas de noche: prueba iluminarlas como el arte del título (shaders/title_light.gdshader, su paleta y la trama de Bayer; CLAUDE.md, "El arte del título"), con pocas fuentes de luz: la pantalla de Matías, la luna, linternas y el fuego. Si con la oscuridad y una paleta común los packs y los personajes parecen del mismo juego, úsalo; si no, díselo a Benja con capturas.
3. Copia al proyecto solo los archivos que uses, en art/cinematics/vendor/<pack>/, con su LICENSE.txt. Anota de dónde sale cada uno en art/cinematics/creditos.md. Los .aseprite y PNG de Benja son de solo lectura.
4. Cada escenario es una escena, scenes/cinematics/<lugar>.tscn, con:
   - TileMapLayer para el suelo y los muros;
   - los objetos como sprites en posiciones enteras, ordenados por Y;
   - la luz;
   - un Marker2D con nombre (MatiasDesk, LeonTied, LeonRitual, BrujoSpawn1…) en cada punto donde un personaje entra o se para, para la sesión de animación.
   Haz además una escena de prueba que muestre cada escenario en el cuadro de 180×180 a ×3, con los personajes en sus marcadores, en ID.
5. Los personajes los importa Aseprite Wizard, y gonzalo_sprite.aseprite y matias_sprite.aseprite todavía no tienen .import. Importa con el editor cerrado, usando ~/tools/godot-wsl.sh --headless --path "$PWD" --import (el Godot de Linux no sirve para .aseprite). León y Matías usan WD y los otros, wD: no cambies sus archivos; avísale a Benja o resuélvelo al cargar. La capa Wings de Matías no debe verse por defecto: si se importa visible, excluye su capa (layer/exclude_layers_pattern) y avísale a Benja.
6. Saca capturas a ×3 de cada escenario, con y sin la luz, en C:\dev\capturas\cinematicas\.

## Lo que no se hace aquí
La animación, el guion, los textos, el reproductor de cinemáticas y la conexión con el juego. Si algo de eso hace falta para probar, solo lo mínimo.

## Al cerrar
Lo de la regla 4: la entrada en resumen.md y docs/00_log.md, con esta sesión, el arte que falta y la sesión que anima. Agrega a arte_pendiente.md los placeholders y lo que Benja tiene que dibujar o conseguir, y a docs/04 los pasos en el editor, si los hay. Pregunta antes de cada commit.
