extends BaseMobScript
class_name CustomDeerScript
## Apply seasonal outfits
## Applied only for built-in classes.
## Made by Yni, licensed under MIT License.

#@export var main_body_material: Material
#@export var main_head_material: Material
@export var custom_body_materials: Dictionary[String, Material]
@export var custom_head_materials: Dictionary[String, Material]
@export_node_path("MeshInstance3D") var body_path: NodePath
@export_node_path("MeshInstance3D") var head_path: NodePath

@export var key: String = "":
	set(val):
		key = val
		change_pelt()

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func change_pelt():
	if custom_head_materials.has(key):
		get_node(body_path).set_surface_override_material(0, custom_body_materials[key])
		get_node(head_path).set_surface_override_material(0, custom_head_materials[key])
	else:
		get_node(body_path).set_surface_override_material(0, null)
		get_node(head_path).set_surface_override_material(0, null)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
