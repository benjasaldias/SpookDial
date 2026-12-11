class_name CineLighting
extends Node
## Ilumina una cinemática (docs/46): cada cuadro junta las luces que se ven (CineLight, en el grupo cine_light) y se
## las pasa a los materiales de la luz de las cinemáticas. Al empezar, le pone el material iluminado a todo lo que se
## dibuja bajo `root`, salvo lo que brilla solo (el grupo cine_glow: las llamas, la pantalla, la luz REC, los rayos y
## los ojos) y lo que ya trae su propio material (el aire).

const LitMaterial := preload("res://shaders/cine_lit.tres")
const MAX_LIGHTS := 16

## Lo que se ilumina.
@export var root: Node
## La luz que hay en todas partes: se anima desde el AnimationPlayer (la lluvia gris de día, casi nada de noche).
@export var ambient := Color(0.02, 0.022, 0.035)
## Los materiales que reciben las luces, además del iluminado: el aire.
@export var materials: Array[ShaderMaterial] = []


func _ready() -> void:
	if root != null:
		apply_materials(root)


## Le pone el material iluminado a cada sprite de `node` que no lo tenga, salvo lo que brilla solo.
func apply_materials(node: Node) -> void:
	if node.is_in_group(&"cine_glow"):
		return
	if node is CanvasItem and not node is Control and (node as CanvasItem).material == null:
		(node as CanvasItem).material = LitMaterial
	for child in node.get_children(true):
		apply_materials(child)


func all_materials() -> Array[ShaderMaterial]:
	var result: Array[ShaderMaterial] = [LitMaterial]
	result.append_array(materials)
	return result


func _process(_delta: float) -> void:
	var shapes := PackedVector4Array()
	var colors := PackedVector4Array()
	var cones := PackedVector4Array()
	for node in get_tree().get_nodes_in_group(&"cine_light"):
		var light := node as CineLight
		if light == null or not light.is_visible_in_tree() or shapes.size() >= MAX_LIGHTS:
			continue
		var energy := light.current_energy()
		if energy <= 0.0:
			continue
		var at := light.current_position()
		shapes.append(Vector4(at.x, at.y, light.radius, energy))
		colors.append(Vector4(light.color.r, light.color.g, light.color.b, light.halo))
		var aim := light.current_direction()
		var cone_cos := cos(deg_to_rad(light.cone_degrees)) if light.cone_degrees > 0.0 else -2.0
		cones.append(Vector4(aim.x, aim.y, cone_cos, light.cone_softness))
	var count := shapes.size()
	while shapes.size() < MAX_LIGHTS:
		shapes.append(Vector4.ZERO)
		colors.append(Vector4.ZERO)
		cones.append(Vector4(0.0, 1.0, -2.0, 0.0))
	for material in all_materials():
		material.set_shader_parameter(&"light_count", count)
		material.set_shader_parameter(&"light_shape", shapes)
		material.set_shader_parameter(&"light_color", colors)
		material.set_shader_parameter(&"light_cone", cones)
		material.set_shader_parameter(&"ambient", Vector3(ambient.r, ambient.g, ambient.b))
