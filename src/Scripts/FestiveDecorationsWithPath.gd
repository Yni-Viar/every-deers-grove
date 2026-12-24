extends FestiveDecorations

@export var particles_prefab: PackedScene
@export var path: Path3D
@export var amount_of_particles: int = 64

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	if path != null && particles_prefab != null && visible:
		for i in range(amount_of_particles):
			var node: PathFollow3D = particles_prefab.instantiate()
			path.add_child(node)
			node.progress_ratio = 1.0 / 64 * i



# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass
