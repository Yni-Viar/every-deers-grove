extends PathFollow3D
class_name PathWalker
## Made by Yni, licensed under MIT License.
## Vacuum cleaner function.

#@export var enable_interact: bool = true
var enabled: bool = true
var transition: bool = false
var counter: int = 1

# Called when the node enters the scene tree for the first time.
func _ready():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	if enabled:
		progress += 10 * delta
