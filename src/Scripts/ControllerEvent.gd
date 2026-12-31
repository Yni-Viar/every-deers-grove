extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_clear_your_skin_body_entered(body: Node3D) -> void:
	if body is MovableNpc:
		if multiplayer.is_server():
			if randi_range(0, 31) == 7:
				body.rpc_id(int(body.name), "become_human_for_little")
			else:
				body.rpc_id(int(body.name), "clear_magic")
