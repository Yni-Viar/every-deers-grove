extends Node3D
class_name BaseMobScript

@export var animation_player: AnimationPlayer
@export var animation_remaps: Dictionary[MovableNpc.State, String]
var current_state: MovableNpc.State

# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass # Replace with function body.
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _physics_process(delta: float) -> void:
	#pass

func set_state(state: MovableNpc.State) -> void:
	if animation_player != null:
		current_state = state
		animation_player.play(animation_remaps[state])

func set_custom_state(anim: String) -> void:
	if animation_player != null:
		animation_player.play(anim)
		await animation_player.animation_finished
		set_state(current_state)
