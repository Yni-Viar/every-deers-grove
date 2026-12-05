extends StaticBody3D

@export_node_path("MeshInstance3D") var leaves: NodePath

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	call_deferred("winter_tree")

func winter_tree():
	if get_tree().root.get_node_or_null("Main/Game/WeatherController") != null && !leaves.is_empty():
		var current_season: WeatherController.Season = get_tree().root.get_node_or_null("Main/Game/WeatherController").current_season
		if current_season in [WeatherController.Season.AUTUMN, WeatherController.Season.WINTER, WeatherController.Season.HALLOWEEN, WeatherController.Season.CHRISTMAS]:
			get_node(leaves).hide()
