extends SceneTree
## Graba los cuadros del GIF del arte del título (S22, 30 de noviembre): un loop sin cortes. Empieza con una ráfaga de
## viento (las cortinas y la luz de la luna se mueven), sigue con el cuarto quieto y termina justo antes de que todo vuelva
## a estar como en el primer cuadro: dura un múltiplo exacto del ciclo del micrófono, lo único que se anima siempre. No es
## una prueba: corre con el Movie Maker, a 50 cuadros por segundo (2 centésimas por cuadro, lo que mide un GIF). Lo usa
## tools/export_title_art.sh, que lee la línea "CUADROS=" para saber cuántos cuadros tiene el loop, y lo hace empezar en el
## primer cuadro que cambia (el comienzo de la ráfaga).
## Uso (editor cerrado): ~/tools/godot-wsl.sh --path "$PWD" --fixed-fps 50 --write-movie '<carpeta>\cuadro.png' \
##     -s res://test/record_title_art.gd -- <titulo | a | b>

const TITLE_ART := preload("res://scenes/menu/title_art.tscn")
const TitleCovers := preload("res://test/title_covers.gd")
const BALANCE := preload("res://data/balance.tres")

const FPS := 50
## El ciclo de la animación del micrófono (art/sprites/microphone_sprite.aseprite: 600 + 150 + 200 + 150 ms).
const MICROPHONE_CYCLE_FRAMES := 55
## Cuánto se queda quieto el cuarto, como mínimo, después de la ráfaga.
const CALM_SECONDS := 1.5
## La semilla del viento: con esta, la ráfaga da 3 vueltas de las cortinas (wind_loops va de 2 a 4), y el GIF sale igual
## cada vez.
const WIND_SEED := 1


func _initialize() -> void:
	_record.call_deferred()


func _record() -> void:
	var framing: String = OS.get_cmdline_user_args()[0]
	var art := TITLE_ART.instantiate()
	root.add_child(art)
	if framing != "titulo":
		TitleCovers.apply(art, framing, {})
	var wind: Node = art.get_node("Wind")
	wind.setup(BALANCE, WIND_SEED, true)
	# La ráfaga empieza con el primer avance del viento: el loop cuenta desde ahí (antes, las cortinas están en su reposo
	# inicial, que no es idéntico al que dejan después de una ráfaga).
	var waited := 0
	while not wind.is_blowing() and waited < FPS:
		await process_frame
		waited += 1
	var frame := 0
	while wind.is_blowing():
		await process_frame
		frame += 1
	var needed := frame + roundi(CALM_SECONDS * FPS)
	var total := ceili(needed / float(MICROPHONE_CYCLE_FRAMES)) * MICROPHONE_CYCLE_FRAMES
	print("CUADROS=%d" % total)
	while frame < total + 2:
		await process_frame
		frame += 1
	quit()
