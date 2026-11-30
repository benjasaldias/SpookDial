class_name TutorialCardData
extends Resource
## Una tarjeta del final de la noche 0 (pedido de Benja, 11 de noviembre): un video del juego en bucle, un título y unas
## frases cortas. Los videos los graba tools/make_tutorial_videos.sh.

## El título (ui.csv).
@export var title_key: String
## Lo que explica, en frases cortas (ui.csv).
@export var text_key: String
## El video, en bucle (video/tutorial/*.ogv), grabado en español.
@export var video: VideoStream
## El mismo video grabado en otro idioma, porque se ven textos del escritorio (F6): el código del idioma ("en") → su
## video (video/tutorial/en/*.ogv).
@export var localized_videos: Dictionary = {}


## El video en `language` o, si no hay uno grabado en ese idioma, el de `video`.
func video_for(language: String) -> VideoStream:
	var localized: VideoStream = localized_videos.get(language.get_slice("_", 0)) as VideoStream
	return localized if localized != null else video
