# De dónde sale el arte de las cinemáticas

El arte de la cinemática final (`docs/46`) tiene 2 orígenes: los sprites de Benja y los placeholders de Claude. Desde la versión 5 (10-dic) no usa arte de terceros. Godot ignora los `.md` y los `.txt` de esta carpeta.

## Los sprites de Benja

Los personajes (León, Matías, Gonzalo y Agustín) son los sprites de Benja (`art/sprites/*_sprite.aseprite`), sin tocarlos. `tools/cinematics/export_characters.py` los exporta por capa con el CLI de Aseprite a `art/cinematics/characters/`: el cuerpo (sin la capa Scared, ni la capa Wings de Matías) y, aparte, la cara asustada. Si Benja cambia un sprite, se vuelve a correr ese script.

**Los brujos** son el `sorcerer_sprite.aseprite` de Benja (v5): el mismo script exporta su capa neutral sola y con cada accesorio (hat, skull, horns y mask), cada combinación en su tira (`sorcerer_<combinación>`), y sus ojos rojos aparte (`sorcerer_eyes.png`).

Las poses que sus sprites no tienen (sentado, de rodillas, amarrado, tendido, con el celular, con la cámara) las arma `tools/cinematics/art_poses.py` con los mismos píxeles de Benja, movidos y completados donde la pose lo pide (`art/cinematics/sprites/*_poses_sprite.aseprite`).

## Los placeholders de Claude

Todo lo demás de `art/cinematics/sprites/` y `art/cinematics/tiles/` lo dibujó Claude con `tools/make_cinematic_art.py` (y los módulos de `tools/cinematics/`), con la paleta de los sprites de Benja. Benja los puede reemplazar con un archivo del mismo nombre, con los mismos tags (la lista, en `arte_pendiente.md`).

## Los packs de Nasha's Horror Tales (ya no se usan)

Hasta la versión 4, los 4 brujos eran cultistas del pack **Nasha's Horror Tales: Cult Basement v1.0**, copiados tal cual a `vendor/cult_basement/` con su `LICENSE.txt`. Desde la versión 5 ninguna escena los usa y los créditos no los nombran. La carpeta sigue en el proyecto hasta que Benja diga que se borra. **Su licencia permite usarlos y modificarlos en un juego, pero no redistribuirlos como assets sueltos ni usarlos para entrenar IA**: no se suben a un repositorio público ni se comparten aparte del juego.

Del pack Forest Cabin no se usó nada: la cabaña se hizo a la escala de los personajes de Benja (los muebles del pack quedaban 2,7 veces más grandes).
