class_name StoryStepData
extends Resource
## Un paso de un momento de la historia: una línea de un amigo, separarse, reunirse, una decisión o una interferencia
## breve (la de la noche 4; decisión de Benja en F3). Con los 3 juntos, las líneas van a la llamada grupal; separados, al
## chat de quien habla. Desde S21m (la noche 2, docs/38), también un amigo que queda inconsciente y el que despierta, un
## amigo que se queda sin señal y esperar a que Matías lo sincronice.

## KNOCK_OUT: el amigo queda inconsciente (no recibe consultas, accidentes ni decisiones, y sus videos se atrasan) hasta un
## WAKE. SIGNAL_CUT: el amigo se queda sin señal. AWAIT_SIGNAL: espera a que el amigo vuelva a tener señal (Matías lo
## sincroniza) y deja su marca; si antes llega un momento posterior, su momento termina ahí. Los 4 van al final para no
## cambiar los .tres que ya existen.
enum Kind { LINE, SEPARATE, JOIN, DECISION, INTERFERENCE, KNOCK_OUT, WAKE, SIGNAL_CUT, AWAIT_SIGNAL }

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
## KNOCK_OUT, WAKE, SIGNAL_CUT y AWAIT_SIGNAL: a qué amigo le pasa (un amigo del catálogo).
@export var friend: FriendData
## AWAIT_SIGNAL: la marca que deja cuando el amigo vuelve a tener señal (la leen los pasos que siguen).
@export var sets_flag: StringName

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
