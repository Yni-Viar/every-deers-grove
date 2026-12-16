extends Node3D
class_name WeatherController

enum Weather {SUNNY, RAINING, SNOWING}

enum Season {NONE, WINTER, SPRING, SUMMER, AUTUMN, CHRISTMAS, HALLOWEEN, WINTER_SOLSTICE, NEW_YEAR, CHRISTMAS_DAY}

@export var current_weather: Weather = Weather.SUNNY:
	set(val):
		if current_weather != val:
			change_stream(val)
		current_weather = val

@export var current_season: Season = Season.NONE

@export var sun_rotation: float = -90.0

var weather_changed: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	season_checker()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if multiplayer.is_server():
		sun_rotation -= 0.002083
		if sun_rotation <= -180.0:
			sun_rotation += 360.0
		
		# If sun is 90 or -90 degrees - call weather change
		if sun_rotation < -80.0 && sun_rotation > -100.0:
			if !weather_changed:
				if sun_rotation - 0.003 < -90.0 && get_tree().root.get_node_or_null("Main/Game") != null:
					current_weather = [Weather.SUNNY, Weather.SNOWING if current_season in [Season.WINTER, Season.CHRISTMAS, Season.WINTER_SOLSTICE, Season.NEW_YEAR, Season.CHRISTMAS_DAY] else Weather.RAINING].pick_random()
					weather_changed = true
		elif sun_rotation < 100.0 && sun_rotation > 80.0:
			if !weather_changed:
				if sun_rotation - 0.003 < 90.0 && get_tree().root.get_node_or_null("Main/Game") != null:
					current_weather = [Weather.SUNNY, Weather.SNOWING if current_season in [Season.WINTER, Season.CHRISTMAS, Season.WINTER_SOLSTICE, Season.NEW_YEAR, Season.CHRISTMAS_DAY] else Weather.RAINING].pick_random()
					weather_changed = true
		else: # Unlock weather changing
			weather_changed = false
	day_time()


func day_time():
	$DirectionalLight3D.rotation_degrees.x = sun_rotation
	# If night - do not show sun
	if $DirectionalLight3D.rotation_degrees.x < 0 && $DirectionalLight3D.rotation_degrees.x > -180.0 && current_season != Season.WINTER_SOLSTICE:
		$DirectionalLight3D.show()
	else:
		$DirectionalLight3D.hide()
	
	# Determine fog color
	var fog_determiner: float = sin(abs($DirectionalLight3D.rotation.x))
	if $DirectionalLight3D.rotation_degrees.x > 0.0 && $DirectionalLight3D.rotation_degrees.x < 180.0:
		fog_determiner = 0.0
	match current_season:
		Season.HALLOWEEN:
			$WorldEnvironment.environment.fog_light_color = Color(1.0 * fog_determiner, 0.5 * fog_determiner, 0.0)
		Season.WINTER_SOLSTICE:
			$WorldEnvironment.environment.fog_light_color = Color(0.0, 0.0, 0.0, 1.0)
		_:
			$WorldEnvironment.environment.fog_light_color = Color(0.518 * fog_determiner, 0.553 * fog_determiner, 0.608 * fog_determiner)
	

## Weather controller
func change_stream(state: Weather) -> void:
	match state:
		Weather.SUNNY:
			$DirectionalLight3D.show()
			$Snow.hide()
			$Rain.hide()
			var tween: Tween = create_tween()
			tween.tween_property($AudioStreamPlayer, "volume_db", -64.0, 2.0)
			await tween.finished
			$AudioStreamPlayer.stream = load("res://Sounds/Ambient/159583__jonasrocha__amazon-forest.ogg")
			$AudioStreamPlayer.play()
			tween = create_tween()
			tween.tween_property($AudioStreamPlayer, "volume_db", -20.0, 2.0)
		Weather.RAINING:
			$Snow.hide()
			var tween: Tween = create_tween()
			tween.tween_property($AudioStreamPlayer, "volume_db", -48.0, 1.0)
			await tween.finished
			$Rain.show()
			$AudioStreamPlayer.stream = load("res://Sounds/Ambient/430765__joedeshon__long_easy_rain_08_cc0.ogg")
			$AudioStreamPlayer.play()
			tween = create_tween()
			tween.tween_property($AudioStreamPlayer, "volume_db", 0.0, 2.0)
		Weather.SNOWING:
			$Rain.hide()
			var tween: Tween = create_tween()
			tween.tween_property($AudioStreamPlayer, "volume_db", -48.0, 1.0)
			await tween.finished
			$AudioStreamPlayer.stop()
			$Snow.show()

## Check current season, based on PC time.
func season_checker():
	# For previews
	if OS.get_cmdline_args().has("--summer"):
		current_season = Season.SUMMER
		return
	match Time.get_datetime_dict_from_system()["month"]:
		1:
			var day: int = Time.get_datetime_dict_from_system()["day"]
			if day == 1:
				current_season = Season.NEW_YEAR
			elif day <= 7:
				current_season = Season.CHRISTMAS
			else:
				current_season = Season.WINTER
			for node in get_tree().get_nodes_in_group("Terrain"):
				if node is HTerrain:
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/snow_albedo_bump.png"))
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/snow_normal_roughness.png"))
					node.get_texture_set().set_texture(1, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/snow_albedo_bump.png"))
					node.get_texture_set().set_texture(1, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/snow_normal_roughness.png"))
					for child in node.get_children():
						if child is HTerrainDetailLayer:
							child.hide()
			#for node in get_tree().get_nodes_in_group("Tree"):
				#if node is Tree3D:
					#node.winter_tree()
		2:
			current_season = Season.WINTER
			for node in get_tree().get_nodes_in_group("Terrain"):
				if node is HTerrain:
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/snow_albedo_bump.png"))
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/snow_normal_roughness.png"))
					node.get_texture_set().set_texture(1, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/snow_albedo_bump.png"))
					node.get_texture_set().set_texture(1, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/snow_normal_roughness.png"))
					for child in node.get_children():
						if child is HTerrainDetailLayer:
							child.hide()
			#for node in get_tree().get_nodes_in_group("Tree"):
				#if node is Tree3D:
					#node.winter_tree()
		3, 4, 5:
			current_season = Season.SPRING
			for node in get_tree().get_nodes_in_group("Terrain"):
				if node is HTerrain:
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/ground_albedo_bump.png"))
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/ground_normal_roughness.png"))
		6, 7, 8:
			current_season = Season.SUMMER
		9, 11: # this was NOT intended!!!
			current_season = Season.AUTUMN
			for node in get_tree().get_nodes_in_group("Terrain"):
				if node is HTerrain:
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/autumn_albedo_bump.png"))
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/autumn_normal_roughness.png"))
		10:
			current_season = Season.HALLOWEEN
			for node in get_tree().get_nodes_in_group("Terrain"):
				if node is HTerrain:
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/autumn_albedo_bump.png"))
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/autumn_normal_roughness.png"))
		12:
			var day: int = Time.get_datetime_dict_from_system()["day"]
			if day == 21 || day == 22:
				current_season = Season.WINTER_SOLSTICE
			elif day == 24 || day == 25:
				current_season = Season.CHRISTMAS_DAY
			elif day == 31:
				current_season = Season.NEW_YEAR
			else:
				current_season = Season.CHRISTMAS
			for node in get_tree().get_nodes_in_group("Terrain"):
				if node is HTerrain:
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/snow_albedo_bump.png"))
					node.get_texture_set().set_texture(0, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/snow_normal_roughness.png"))
					node.get_texture_set().set_texture(1, HTerrainTextureSet.TYPE_ALBEDO_BUMP, load("res://Assets/Terrain/snow_albedo_bump.png"))
					node.get_texture_set().set_texture(1, HTerrainTextureSet.TYPE_NORMAL_ROUGHNESS, load("res://Assets/Terrain/snow_normal_roughness.png"))
					for child in node.get_children():
						if child is HTerrainDetailLayer:
							child.hide()
			#for node in get_tree().get_nodes_in_group("Tree"):
				#if node is Tree3D:
					#node.winter_tree()
		_:
			print("Date not available")
			current_season = Season.NONE
