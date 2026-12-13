extends StaticBody3D

@export var tree_lod_0: PackedScene
@export var tree_lod_1: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tree: PackedScene
	if Settings.setting_res.graphic_quality == SettingsResource.Quality.MINIMAL || Settings.setting_res.graphic_quality == SettingsResource.Quality.PERFORMANT:
		tree = tree_lod_1
	else:
		tree = tree_lod_0
	if tree != null:
		var child: Node3D = tree.instantiate()
		add_child(child)
	if get_tree().root.get_node_or_null("Main/Game/WeatherController") != null:
		var current_season: WeatherController.Season = get_tree().root.get_node("Main/Game/WeatherController").current_season
		if current_season == WeatherController.Season.WINTER_SOLSTICE:
			if get_node_or_null("AriseParticles") != null:
				$AriseParticles.show()
