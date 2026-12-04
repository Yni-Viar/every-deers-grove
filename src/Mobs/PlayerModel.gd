extends Node

@onready var player_model_root: Node3D = $PlayerModel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	player_model_root.global_position = get_parent().global_position
	player_model_root.rotation = Vector3.ZERO
	if player_model_root.get_child_count() > 0:
		for child in player_model_root.get_children():
			if child is CustomDeerScript:
				child.rotation = get_parent().global_rotation
