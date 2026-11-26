class_name StoryBeatData
extends Resource
## Un momento de la historia de una noche (docs/21 §2): cuándo llega y lo que pasa, en orden. La historia llega al empezar,
## al terminar una ola, unos segundos antes de la siguiente y al cerrar, nunca en medio de una ola (salvo una decisión que
## no alcanzó a terminar). En Extremo, que tiene más olas, la "ola 2" de la historia es la última ola común: las del medio
## no tienen historia.

enum Moment {
	## Al empezar la noche, en el minuto de silencio.
	NIGHT_START,
	## Unos segundos antes de la primera ola (lead_seconds).
	BEFORE_FIRST_WAVE,
	## Al terminar la primera ola, en su calma.
	AFTER_FIRST_WAVE,
	## Unos segundos antes de la última ola común.
	BEFORE_LAST_WAVE,
	## Al terminar la última ola común: la calma antes de la ola final.
	AFTER_LAST_WAVE,
	## Unos segundos antes de la ola final.
	BEFORE_FINALE,
	## Cuando terminó la ola final y no queda nada abierto: el cierre.
	AFTER_FINALE,
	## Al empezar la última ola común, durante ella (S21m, la noche 2: Gonzalo se queda sin señal y León pregunta dónde
	## está). Va al final para no cambiar los .tres; en la noche llega entre BEFORE_LAST_WAVE y AFTER_LAST_WAVE (rank()).
	DURING_LAST_WAVE,
}

## El orden de cada momento en la noche (Moment → posición): los momentos de una historia van en este orden.
const RANKS := {
	Moment.NIGHT_START: 0,
	Moment.BEFORE_FIRST_WAVE: 1,
	Moment.AFTER_FIRST_WAVE: 2,
	Moment.BEFORE_LAST_WAVE: 3,
	Moment.DURING_LAST_WAVE: 4,
	Moment.AFTER_LAST_WAVE: 5,
	Moment.BEFORE_FINALE: 6,
	Moment.AFTER_FINALE: 7,
}

@export var moment: Moment = Moment.NIGHT_START
## En los momentos "antes de", cuántos segundos antes de la ola empieza.
@export var lead_seconds := 15.0
## Lo que pasa, en orden.
@export var steps: Array[StoryStepData] = []


## La posición del momento en la noche: los momentos de una historia van de menor a mayor.
func rank() -> int:
	return RANKS[moment]


## Es un momento "antes de" una ola: usa lead_seconds.
func is_before_wave() -> bool:
	return moment in [Moment.BEFORE_FIRST_WAVE, Moment.BEFORE_LAST_WAVE, Moment.BEFORE_FINALE]


## Es un momento que empieza al terminar una ola: espera a que Matías pueda leerlo (StoryRunner).
func is_after_wave() -> bool:
	return moment in [Moment.AFTER_FIRST_WAVE, Moment.AFTER_LAST_WAVE, Moment.AFTER_FINALE]
