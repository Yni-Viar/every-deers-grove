extends RigidBody3D

@export var initialized: bool = false
@export var reset_position: Vector3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	wrap_player_around()

func wrap_player_around() -> void:
	if global_position.x > 512.0:
		global_position.x -= 1024.0
	elif global_position.x < -512.0:
		global_position.x += 1024.0
	if global_position.y < -12.0:
		global_position = reset_position
	if global_position.z > 512.0:
		global_position.z -= 1024.0
	elif global_position.z < -512.0:
		global_position.z += 1024.0
