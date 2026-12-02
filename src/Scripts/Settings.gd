extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func error_handler(text: String):
	OS.alert(text, "Error! Encountered no-eyed deer!")
	var file: FileAccess = FileAccess.open("user://server_is_active.txt", FileAccess.WRITE)
	file.store_string("")
	get_tree().quit(1)
