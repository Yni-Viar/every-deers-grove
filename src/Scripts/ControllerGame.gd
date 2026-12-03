extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_wrap_trigger_east_body_entered(body: Node3D) -> void:
	if body is MovableNpc:
		wrap_player_around(body, Vector2i.RIGHT)


func _on_wrap_trigger_west_body_entered(body: Node3D) -> void:
	if body is MovableNpc:
		wrap_player_around(body, Vector2i.LEFT)


func _on_wrap_trigger_north_body_entered(body: Node3D) -> void:
	if body is MovableNpc:
		wrap_player_around(body, Vector2i.UP)


func _on_wrap_trigger_south_body_entered(body: Node3D) -> void:
	if body is MovableNpc:
		wrap_player_around(body, Vector2i.DOWN)


func wrap_player_around(player: Node3D, axis: Vector2i) -> void:
	match axis:
		Vector2i.RIGHT:
			player.global_position.x -= 1024.0
		Vector2i.LEFT:
			player.global_position.x += 1024.0
		Vector2i.UP:
			player.global_position.z += 1024.0
		Vector2i.DOWN:
			player.global_position.z -= 1024.0
