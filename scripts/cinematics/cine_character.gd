@tool
class_name CineCharacter
extends Node2D
## Un personaje de las cinemáticas (docs/46): los sprites de Benja (el cuerpo, con sus tags IU, WU, WD, ID, IR, IL,
## Levitate…, y aparte la cara asustada de León y la mochila de Gonzalo) y las poses que no tienen (sentado, tendido,
## inconsciente…), que dibujó Claude y Benja puede reemplazar. Se anima desde el AnimationPlayer con `anim` (un tag del
## cuerpo o de las poses), `scared` (la cara asustada encima), `gear` (la mochila puesta) y `spot` (dónde están sus
## pies; siempre en píxeles enteros).

## El origen es el punto entre los pies: la fila 55 de cada cuadro, al centro.
const FEET_ROW := 55
## Hacia dónde mira cada tag del cuerpo, en grados (0: a la derecha; 90: hacia abajo). Una linterna en su mano
## (CineLight.held) alumbra hacia allá.
const FACING := {&"IU": -90.0, &"WU": -90.0, &"ID": 90.0, &"WD": 90.0, &"IR": 0.0, &"IL": 180.0}

## El cuerpo y la cara: art/cinematics/characters/*_frames.tres (tools/cinematics/export_characters.py).
@export var body_frames: SpriteFrames:
	set(value):
		body_frames = value
		_refresh()
@export var face_frames: SpriteFrames:
	set(value):
		face_frames = value
		_refresh()
## Lo que lleva puesto (la mochila de Gonzalo): otra capa de Benja, encima del cuerpo y en su mismo cuadro.
@export var gear_frames: SpriteFrames:
	set(value):
		gear_frames = value
		_refresh()
## Las poses que dibujó Claude (art/cinematics/sprites/*_poses_sprite.aseprite).
@export var pose_frames: SpriteFrames:
	set(value):
		pose_frames = value
		_refresh()
## Lo que está haciendo: un tag del cuerpo (ID, WD, Levitate…) o de las poses (TiedDown, Kneel…).
@export var anim: StringName = &"ID":
	set(value):
		anim = value
		_refresh()
## La cara asustada, encima del cuerpo (donde la tag la tiene dibujada).
@export var scared := false:
	set(value):
		scared = value
		_refresh()
## La mochila puesta (donde la tag la tiene dibujada: de espaldas).
@export var gear := false:
	set(value):
		gear = value
		_refresh()
## Dónde están sus pies, en píxeles del escenario. Se redondea: el arte nunca queda en medio píxel.
@export var spot := Vector2.ZERO:
	set(value):
		spot = value
		position = value.round()
## Cuántos píxeles flota sobre su lugar (León, al levitar): se dibuja más arriba sin cambiar su orden por Y.
@export var lift := 0:
	set(value):
		lift = value
		_refresh()
## Hacia dónde mira cada pose que lleva algo en la mano (tag → grados), y dónde lo lleva (tag → píxeles desde sus
## pies): el celular de Matías en el suelo, al pararse y con la cámara del vlog.
@export var pose_facing: Dictionary[StringName, float] = {}
@export var pose_hand: Dictionary[StringName, Vector2] = {}

## Lo opaco de cada cuadro ya leído (su textura → un BitMap), para silhouette().
static var _opaque: Dictionary = {}

var _body: AnimatedSprite2D
var _face: AnimatedSprite2D
var _gear: AnimatedSprite2D
var _pose: AnimatedSprite2D


func _init() -> void:
	_body = _make_sprite(&"Body")
	_face = _make_sprite(&"Face")
	_gear = _make_sprite(&"Gear")
	_pose = _make_sprite(&"Pose")


func _ready() -> void:
	position = spot.round()
	_refresh()


func _make_sprite(sprite_name: StringName) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.name = sprite_name
	sprite.centered = false
	add_child(sprite, false, Node.INTERNAL_MODE_FRONT)
	return sprite


## Qué sprite muestra el tag `tag`: el cuerpo, si lo tiene; si no, las poses.
func shows_body(tag: StringName) -> bool:
	return body_frames != null and body_frames.has_animation(tag)


func _refresh() -> void:
	if _body == null:
		return
	var on_body := shows_body(anim)
	var on_pose := not on_body and pose_frames != null and pose_frames.has_animation(anim)
	_show(_body, body_frames, on_body)
	_show(_pose, pose_frames, on_pose)
	_show(_face, face_frames, on_body and scared and face_frames != null and face_frames.has_animation(anim))
	_show(_gear, gear_frames, on_body and gear and gear_frames != null and gear_frames.has_animation(anim))


func _show(sprite: AnimatedSprite2D, frames: SpriteFrames, shown: bool) -> void:
	sprite.visible = shown
	if not shown:
		return
	if sprite.sprite_frames != frames:
		sprite.sprite_frames = frames
	if sprite == _face or sprite == _gear:
		# La cara y la mochila no avanzan solas: siguen el cuadro del cuerpo (_process).
		if sprite.animation != anim:
			sprite.animation = anim
		sprite.pause()
	elif sprite.animation != anim:
		sprite.play(anim)
	elif not sprite.is_playing() and frames.get_animation_loop(anim):
		# Una que se ve una vez (Levitate) y ya terminó se queda en su último cuadro: no se vuelve a empezar.
		sprite.play(anim)
	var size := frames.get_frame_texture(anim, 0).get_size()
	sprite.offset = Vector2(-floorf(size.x / 2.0), -FEET_ROW - lift)


func _process(_delta: float) -> void:
	# La cara y la mochila van en el mismo cuadro que el cuerpo.
	for layer in [_face, _gear]:
		if layer.visible and layer.animation == _body.animation and layer.frame != _body.frame:
			layer.frame = _body.frame


## Hacia dónde mira ahora, en grados (0: a la derecha; 90: hacia abajo), o NAN si su tag no lo dice.
func facing_degrees() -> float:
	if FACING.has(anim):
		return FACING[anim]
	return pose_facing.get(anim, NAN)


## Dónde lleva ahora lo que tiene en la mano, en píxeles desde sus pies: lo que dice la pose, o `right_hand` (la mano
## mirando a la derecha) puesto según hacia dónde mira: mirando a la izquierda, al otro lado; de espaldas, en su mano
## derecha (a la derecha de la pantalla), y de frente, al revés.
func hand_position(right_hand: Vector2) -> Vector2:
	if pose_hand.has(anim):
		return pose_hand[anim]
	var degrees := facing_degrees()
	if is_nan(degrees) or is_equal_approx(degrees, 0.0):
		return right_hand
	if is_equal_approx(degrees, 180.0) or is_equal_approx(degrees, 90.0):
		return Vector2(-right_hand.x, right_hand.y)
	return right_hand


## Lo que se ve de él ahora, en sus coordenadas (el origen entre los pies): `rect`, el rectángulo que lo encierra, y
## `mask`, un byte por píxel de ese rectángulo (fila por fila), 1 donde algo suyo es opaco. Sirve para dibujar detrás
## de él lo que sale de su cuerpo (la tormenta de León) sin taparlo. Sin la imagen de un cuadro (el modo sin pantalla
## puede no tenerla), ese cuadro no cuenta.
func silhouette() -> Dictionary:
	var parts: Array[Dictionary] = []
	var bounds := Rect2i()
	for sprite: AnimatedSprite2D in [_body, _pose, _face, _gear]:
		if sprite == null or not sprite.visible or sprite.sprite_frames == null:
			continue
		var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		var opaque := _opaque_of(texture)
		if opaque == null:
			continue
		var rect := Rect2i(Vector2i((sprite.position + sprite.offset).round()), opaque.get_size())
		parts.append({"rect": rect, "opaque": opaque})
		bounds = rect if bounds.size == Vector2i.ZERO else bounds.merge(rect)
	var mask := PackedByteArray()
	mask.resize(bounds.size.x * bounds.size.y)
	for part in parts:
		var rect: Rect2i = part["rect"]
		var opaque: BitMap = part["opaque"]
		for y in rect.size.y:
			var row := (rect.position.y - bounds.position.y + y) * bounds.size.x + rect.position.x - bounds.position.x
			for x in rect.size.x:
				if opaque.get_bit(x, y):
					mask[row + x] = 1
	return {"rect": bounds, "mask": mask}


static func _opaque_of(texture: Texture2D) -> BitMap:
	if texture == null:
		return null
	if _opaque.has(texture):
		return _opaque[texture]
	var opaque: BitMap = null
	var image := texture.get_image()
	if image != null and not image.is_empty():
		if image.is_compressed():
			image.decompress()
		opaque = BitMap.new()
		opaque.create_from_image_alpha(image, 0.01)
	_opaque[texture] = opaque
	return opaque
