extends Node3D
class_name Tree3D

@export var falling_leaves: bool = true
@export_node_path("MeshInstance3D") var leaves: NodePath
@export var low_end: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Settings.setting_res.graphic_quality == SettingsResource.Quality.MINIMAL && low_end:
		if DisplayServer.get_name() != "headless" && !OS.has_feature("dedicated_server"):
			get_node(leaves).set_surface_override_material(0, load("res://addons/Godot_Foliage/Mesh/foliage_lowend.material"))
	call_deferred("winter_tree")

func winter_tree():
	if get_tree().root.get_node_or_null("Main/Game/WeatherController") != null && !leaves.is_empty() && falling_leaves:
		var current_season: WeatherController.Season = get_tree().root.get_node("Main/Game/WeatherController").current_season
		if current_season in [WeatherController.Season.AUTUMN, WeatherController.Season.WINTER, WeatherController.Season.HALLOWEEN, WeatherController.Season.CHRISTMAS, WeatherController.Season.WINTER_SOLSTICE, WeatherController.Season.CHRISTMAS_DAY, WeatherController.Season.NEW_YEAR]:
			get_node(leaves).hide()
