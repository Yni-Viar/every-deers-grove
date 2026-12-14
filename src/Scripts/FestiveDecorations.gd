extends Node3D
class_name FestiveDecorations

@export var season: Array[WeatherController.Season]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if get_tree().root.get_node_or_null("Main/Game/WeatherController") != null:
		var current_season: WeatherController.Season = get_tree().root.get_node("Main/Game/WeatherController").current_season
		if season.has(current_season):
			show()
		else:
			hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass
