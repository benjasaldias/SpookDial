class_name StoryStepData
extends Resource
## Un paso de un momento de la historia: una línea de un amigo, separarse, reunirse, una decisión o una interferencia
## breve (la de la noche 4; decisión de Benja en F3). Con los 3 juntos, las líneas van a la llamada grupal; separados, al
## chat de quien habla.

enum Kind { LINE, SEPARATE, JOIN, DECISION, INTERFERENCE }

@export var kind: Kind = Kind.LINE
## LINE: quién habla (un amigo del catálogo) y qué dice (messages.csv).
@export var speaker: FriendData
@export var text_key: String
## LINE: aparece de golpe, sin escribirse ni sonar: las líneas que se dijeron durante una interferencia (noche 4). Las
## seguidas salen juntas.
@export var instant := false
## LINE: abre el chat de quien habla, si el chat está abierto (el último mensaje de la noche 5).
@export var opens_chat := false
## INTERFERENCE: cuánto dura. Las 3 entradas del PC y el chat se llenan de estática y la historia no dice nada nuevo; no
## cambia la señal ni Trust.
@export var seconds := 3.0
## DECISION: la decisión que llega como un accidente.
@export var decision: StoryDecisionData

@export_group("Condición")
## El paso va solo si una decisión anterior dejó esta marca…
@export var requires_flag: StringName
## …o solo si no la dejó (vacío: siempre).
@export var unless_flag: StringName


## El paso va con estas marcas.
func applies(flags: Array[StringName]) -> bool:
	if not requires_flag.is_empty() and not flags.has(requires_flag):
		return false
	return unless_flag.is_empty() or not flags.has(unless_flag)
