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

@onready var animation_tree: AnimationTree = $AnimationTree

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
func _physics_process(delta: float) -> void:
	if get_node_or_null(get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path) == null:
		Settings.error_handler("Player is missing!")
	elif get_node(get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path).global_position.distance_to(global_position) < 64.0:
		match current_state:
			MovableNpc.State.IDLE:
				if !is_zero_approx(animation_tree.get("parameters/StateMachine/blend_amount")):
					animation_tree.set("parameters/StateMachine/blend_amount", move_toward(animation_tree.get("parameters/StateMachine/blend_amount"), 0.0, 4 * delta))
				if !is_equal_approx(animation_tree.get("parameters/MotionStateMachine/blend_amount"), -1.0):
					animation_tree.set("parameters/MotionStateMachine/blend_amount", move_toward(animation_tree.get("parameters/MotionStateMachine/blend_amount"), -1.0, 2 * delta))
			MovableNpc.State.WALKING:
				if !is_equal_approx(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0):
					animation_tree.set("parameters/StateMachine/blend_amount", move_toward(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0, 4 * delta))
				if !is_equal_approx(animation_tree.get("parameters/MotionStateMachine/blend_amount"), -1.0):
					animation_tree.set("parameters/MotionStateMachine/blend_amount", move_toward(animation_tree.get("parameters/MotionStateMachine/blend_amount"), -1.0, 2 * delta))
			MovableNpc.State.RUNNING:
				if !is_equal_approx(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0):
					animation_tree.set("parameters/StateMachine/blend_amount", move_toward(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0, 4 * delta))
				if !is_equal_approx(animation_tree.get("parameters/MotionStateMachine/blend_amount"), 0.0):
					animation_tree.set("parameters/MotionStateMachine/blend_amount", move_toward(animation_tree.get("parameters/MotionStateMachine/blend_amount"), 0.0, 2 * delta))
			MovableNpc.State.SPRINTING:
				if !is_equal_approx(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0):
					animation_tree.set("parameters/StateMachine/blend_amount", move_toward(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0, 4 * delta))
				if !is_equal_approx(animation_tree.get("parameters/MotionStateMachine/blend_amount"), 1.0):
					animation_tree.set("parameters/MotionStateMachine/blend_amount", move_toward(animation_tree.get("parameters/MotionStateMachine/blend_amount"), 1.0, 2 * delta))
