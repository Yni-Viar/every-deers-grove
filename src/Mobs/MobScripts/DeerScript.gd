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

var current_emote: MovableNpc.Emote:
	set(val):
		current_emote = val
		if get_node_or_null(get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path) != null:
			if current_emote != MovableNpc.Emote.NONE:
				custom_emote_playing = true
		#custom_emote_playing = true if current_emote != MovableNpc.Emote.NONE else false

var custom_emote_playing: bool = false:
	set(val):
		custom_emote_playing = val
		if custom_emote_playing:
			emotion_animation()

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func change_pelt():
	if custom_head_materials.has(key):
		get_node(body_path).set_surface_override_material(0, custom_body_materials[key])
		get_node(body_path).set_surface_override_material(1, custom_head_materials[key])
	else:
		get_node(body_path).set_surface_override_material(0, null)
		get_node(body_path).set_surface_override_material(1, null)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if get_node_or_null(get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path) == null:
		Settings.error_handler("Player is missing!")
	elif get_node(get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path).global_position.distance_to(global_position) < 64.0 && !custom_emote_playing:
		match current_state:
			MovableNpc.State.IDLE:
				if animation_tree.get("parameters/AwakeState/current_state") == "sleep":
					animation_tree.set("parameters/AwakeState/transition_request", "awake")
				if !is_zero_approx(animation_tree.get("parameters/StateMachine/blend_amount")):
					animation_tree.set("parameters/StateMachine/blend_amount", move_toward(animation_tree.get("parameters/StateMachine/blend_amount"), 0.0, 4 * delta))
				if !is_equal_approx(animation_tree.get("parameters/MotionStateMachine/blend_amount"), -1.0):
					animation_tree.set("parameters/MotionStateMachine/blend_amount", move_toward(animation_tree.get("parameters/MotionStateMachine/blend_amount"), -1.0, 2 * delta))
			MovableNpc.State.WALKING:
				if animation_tree.get("parameters/AwakeState/current_state") == "sleep":
					animation_tree.set("parameters/AwakeState/transition_request", "awake")
				if !is_equal_approx(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0):
					animation_tree.set("parameters/StateMachine/blend_amount", move_toward(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0, 4 * delta))
				if !is_equal_approx(animation_tree.get("parameters/MotionStateMachine/blend_amount"), -1.0):
					animation_tree.set("parameters/MotionStateMachine/blend_amount", move_toward(animation_tree.get("parameters/MotionStateMachine/blend_amount"), -1.0, 2 * delta))
			MovableNpc.State.RUNNING:
				if animation_tree.get("parameters/AwakeState/current_state") == "sleep":
					animation_tree.set("parameters/AwakeState/transition_request", "awake")
				if !is_equal_approx(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0):
					animation_tree.set("parameters/StateMachine/blend_amount", move_toward(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0, 4 * delta))
				if !is_equal_approx(animation_tree.get("parameters/MotionStateMachine/blend_amount"), 0.0):
					animation_tree.set("parameters/MotionStateMachine/blend_amount", move_toward(animation_tree.get("parameters/MotionStateMachine/blend_amount"), 0.0, 2 * delta))
			MovableNpc.State.SPRINTING:
				if animation_tree.get("parameters/AwakeState/current_state") == "sleep":
					animation_tree.set("parameters/AwakeState/transition_request", "awake")
				if !is_equal_approx(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0):
					animation_tree.set("parameters/StateMachine/blend_amount", move_toward(animation_tree.get("parameters/StateMachine/blend_amount"), 1.0, 4 * delta))
				if !is_equal_approx(animation_tree.get("parameters/MotionStateMachine/blend_amount"), 1.0):
					animation_tree.set("parameters/MotionStateMachine/blend_amount", move_toward(animation_tree.get("parameters/MotionStateMachine/blend_amount"), 1.0, 2 * delta))
			MovableNpc.State.SLEEPING:
				if animation_tree.get("parameters/AwakeState/current_state") == "awake":
					animation_tree.set("parameters/AwakeState/transition_request", "sleep")

func emotion_animation() -> void:
	if custom_emote_playing:
		match current_emote:
			MovableNpc.Emote.NONE:
				animation_tree.set("parameters/CoreState/blend_amount", 0.0)
				custom_emote_playing = false
			MovableNpc.Emote.NOD:
				if animation_tree.get("parameters/AwakeState/current_state") == "sleep":
					animation_tree.set("parameters/AwakeState/transition_request", "awake")
				animation_tree.set("parameters/Transition/transition_request", "emote_nod")
				animation_tree.set("parameters/CoreState/blend_amount", 1.0)
				await animation_tree.animation_finished
				get_node(get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path).emote = MovableNpc.Emote.NONE
				animation_tree.set("parameters/CoreState/blend_amount", 0.0)
				custom_emote_playing = false
			MovableNpc.Emote.REAR:
				if animation_tree.get("parameters/AwakeState/current_state") == "sleep":
					animation_tree.set("parameters/AwakeState/transition_request", "awake")
				animation_tree.set("parameters/Transition/transition_request", "emote_rear")
				animation_tree.set("parameters/CoreState/blend_amount", 1.0)
				await animation_tree.animation_finished
				get_node(get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path).emote = MovableNpc.Emote.NONE
				animation_tree.set("parameters/CoreState/blend_amount", 0.0)
				custom_emote_playing = false
			MovableNpc.Emote.KICK:
				if animation_tree.get("parameters/AwakeState/current_state") == "sleep":
					animation_tree.set("parameters/AwakeState/transition_request", "awake")
				animation_tree.set("parameters/Transition/transition_request", "emote_kick")
				animation_tree.set("parameters/CoreState/blend_amount", 1.0)
				await animation_tree.animation_finished
				get_node(get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path).emote = MovableNpc.Emote.NONE
				animation_tree.set("parameters/CoreState/blend_amount", 0.0)
				custom_emote_playing = false
