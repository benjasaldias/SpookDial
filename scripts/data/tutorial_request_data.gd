class_name TutorialRequestData
extends Resource
## Una solicitud fija de la noche 0, el tutorial (decisión de Benja): quién la pide, qué entidad es y qué
## observa el amigo, para que cada paso enseñe lo que tiene que enseñar. Desde el 11 de noviembre, León la usa para
## describir a Gonzalo en su chat del tutorial.

## Quién la pide: uno de los amigos del catálogo.
@export var friend: FriendData
## Tiene que estar en las páginas de la noche 0.
@export var entity: EntityData
## Valor de cada observación: id de la observación → id del valor. Las que falten se eligen al azar.
@export var situation: Dictionary[StringName, StringName] = {}
## El mensaje inicial trae una pista: una de las 2 características.
@export var with_hint := true
## Los señuelos de la solicitud, fijos. Sin ninguno, salen al azar entre los del lugar.
@export var decoys: Array[DecoyData] = []
## Si es más de 0, es una demostración (decisión de Benja, D6): el amigo pide ayuda, no se puede preguntar ni
## responder, y su tiempo, de estos segundos, corre desde que se abre su chat. Al llegar a 0 cuenta qué hizo solo, sin
## efecto. Con 0, se responde como la de León, con el temporizador en espera.
@export var demo_seconds := 0.0

@export_group("Ronda")
## Desde el 3 de diciembre (decisión de Benja, Plan 9.13, docs/42), las solicitudes del tutorial que no son la
## demostración son rondas en que León y Agustín molestan a Gonzalo, cada una con otra fila de su página. Lo que dice cada
## amigo va en ui.csv.
## Llega ya identificada: el nombre se ve desde el principio y sus características vienen marcadas (rondas 2 y 3).
@export var identified := false
## Lo que dice el amigo de la ronda anterior para mandar a Matías a este chat. Vacío si no hace falta.
@export var call_key := ""
## Lo que cuenta este amigo al abrir su chat, en orden (rondas 2 y 3).
@export var intro_keys: Array[String] = []
## Lo que dice para que se abra la página de la entidad con su nombre, si no está abierta (rondas 2 y 3).
@export var page_key := ""
## Lo que dice cuando Matías elige la correcta.
@export var done_key := ""
## Lo que dice si Matías elige otra acción: id de la acción → clave. Explica por qué no es la fila que Matías creyó.
## Tiene que estar cada acción que no es la correcta.
@export var corrections: Dictionary[StringName, String] = {}
## Después de la correcta pide la de la calavera, que manda un video para descargar. Solo la última ronda.
@export var asks_risky := false
## Lo que dice si, pidiendo la calavera, Matías elige otra acción: id de la acción → clave. Tiene que estar cada acción
## que no es la de mayor riesgo.
@export var risky_corrections: Dictionary[StringName, String] = {}


## Es una ronda (no la demostración de Gonzalo).
func is_round() -> bool:
	return demo_seconds <= 0.0
