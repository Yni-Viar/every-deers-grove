extends InteractableStatic
class_name GardenHouse

const lower_house_pos: float = 8.6
const upper_house_pos: float = 16.0
@export var color: Color = Color(0.435, 0.62, 0.78, 1.0)
@export var height: float = 0.5
@export var mesh: MeshInstance3D
@export var audio_to_play: AudioStream

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if audio_to_play != null:
		$InteractSound.stream = audio_to_play
	colorful_joy(color, lerp(lower_house_pos, upper_house_pos, height))

@rpc("any_peer", "call_local")
func sync_properties(rng_color: Color, selected_height: float) -> void:
	colorful_joy(rng_color, selected_height)
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass

func interact(player: Node3D, pos: Vector3):
	if player is MovableNpc:
		if player.is_multiplayer_authority():
			rpc("colorful_joy", Color(randf(), randf(), randf()), pos.y)

@rpc("any_peer", "call_local")
func colorful_joy(rng_color: Color, rng_range: float):
	color = rng_color
	height = rng_range
	if audio_to_play != null:
		$InteractSound.pitch_scale = 0.5 + rng_range
		$InteractSound.play()
	if DisplayServer.get_name() != "headless" && !OS.has_feature("dedicated_server"):
		var color_shader: ShaderMaterial = mesh.mesh.surface_get_material(0)
		color_shader.set_shader_parameter("lower_color", color)
		color_shader.set_shader_parameter("height", height)
		mesh.mesh.surface_set_material(0, color_shader)
