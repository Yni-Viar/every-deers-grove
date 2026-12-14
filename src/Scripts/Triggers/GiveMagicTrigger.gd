extends Area3D

var specimen: MovableNpc

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass


func _on_body_entered(body: Node3D) -> void:
	if body is MovableNpc:
		if multiplayer.is_server():
			$Timer.start()
			specimen = body


func _on_timer_timeout() -> void:
	if specimen != null && multiplayer.is_server():
		specimen.rpc("set_abilities", MovableNpc.Abilities.MAGIC_BODY)


func _on_body_exited(body: Node3D) -> void:
	if body is MovableNpc:
		if multiplayer.is_server():
			$Timer.stop()
			specimen = null
