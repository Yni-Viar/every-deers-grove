extends Area3D

@export var mana_to_gain: float = 0.5
var specimen: MovableNpc

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass


func _on_body_entered(body: Node3D) -> void:
	if body is MovableNpc:
		if body.is_multiplayer_authority():
			$Timer.start()
			specimen = body


func _on_timer_timeout() -> void:
	if specimen != null:
		specimen.mana += mana_to_gain


func _on_body_exited(body: Node3D) -> void:
	if body is MovableNpc:
		if multiplayer.is_server():
			$Timer.stop()
			specimen = null
