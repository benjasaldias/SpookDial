extends RefCounted
## Lo que muestra la pantalla de victoria (S21aa, pedido de Benja), como el resumen de Cuphead: cuánto duró la noche, lo
## que esperaron los amigos por pedido de ayuda contra la meta, las vidas que les quedan y los videos contra la cuota,
## con los puntos que dan la espera y las vidas a la nota (NightGrade) y la letra. Lógica pura: lo lee de NightState.

const NightState := preload("res://scripts/core/night_state.gd")
const NightGrade := preload("res://scripts/core/night_grade.gd")

## Lo que duró la noche, en segundos: la hora de la noche, sin las pausas ni la espera de la llamada, que la congelan.
var seconds := 0
## Lo que esperó en promedio cada pedido de ayuda, y la meta de la dificultad, en segundos redondeados.
var wait := 0
var wait_goal := 0
## Los puntos de la espera y de las vidas, de 0 a NightGrade.MAX_POINTS.
var wait_points := 0
var life_points := 0
## Las vidas que les quedan a los 3 amigos, y las que tenían al empezar la noche: 9, o menos en Extremo, donde un amigo
## empieza herido (esa herida no cuenta para la nota, así que tampoco se muestra como perdida).
var lives := 0
var lives_max := 0
## Los videos recibidos y la cuota. Con la calavera se puede pasar de la cuota.
var videos := 0
var quota := 0
## La nota: S, A, B o C.
var grade := "C"


func _init(state: NightState) -> void:
	seconds = floori(state.elapsed)
	wait = roundi(state.average_wait())
	wait_goal = roundi(state.wait_goal)
	wait_points = NightGrade.wait_points(state.average_wait(), state.wait_goal, state.balance)
	life_points = NightGrade.life_points(state.lives_lost())
	for friend in state.friends:
		lives += friend.health
		lives_max += friend.health + friend.health_lost
	videos = state.videos.received
	quota = state.videos.quota
	grade = NightGrade.letter_for(state)


## `total` segundos como "MM:SS".
static func clock(total: int) -> String:
	return "%02d:%02d" % [floori(total / 60.0), total % 60]
