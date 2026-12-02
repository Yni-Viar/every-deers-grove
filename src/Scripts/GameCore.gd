extends Node3D
class_name GameCore

enum Weather {SUNNY, RAINING}

signal fully_connected(id: int)

## Player scene, that will become a player afterwards
@export var player_prefab: PackedScene
## List of the players
@export var players_list: Dictionary[int, Dictionary] = {}
# Player tickets
#@export var tickets: Array[int] = []
## Prop registry
@export var registry: GameRegistry

@export var weather: Weather = Weather.SUNNY:
	set(val):
		if weather != val && weather != null:
			change_stream(val)
		weather = val

var current_look: Dictionary[String, Variant]

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if multiplayer.is_server():
		## Server methods
		multiplayer.peer_connected.connect(add_player)
		multiplayer.peer_disconnected.connect(remove_player)
		## Add players
		for id in multiplayer.get_peers():
			add_player(id)
		add_player(1)
	#if (OS.get_name() == "Android" || OS.get_name() == "Web") && InputMap.action_get_events("look").size() > 0:
		#if OS.get_name() == "Android":
			#InputMap.action_erase_event("look", InputMap.action_get_events("look")[0])
		#else:
			#$UI/HBoxContainer/Close.hide()
			#$UI/HBoxContainer/Regenerate.hide()
			#$UI/HBoxContainer/ToggleRain.hide()
		#var event: InputEventMouseButton = InputEventMouseButton.new()
		#event.button_index = MOUSE_BUTTON_LEFT
		#InputMap.action_add_event("look", event)
		#
	#await get_tree().process_frame
	#$TerrainGenerator.generate(true)

func _input(event: InputEvent) -> void:
	pass
	#if OS.get_name() != "Web" && OS.get_name() != "Android":
		#if event.is_action_pressed("drag"):
			#is_window_dragging = true
			#mouse_offset = get_viewport().get_mouse_position()
		#if event.is_action_released("drag"):
			#is_window_dragging = false
			#mouse_offset = Vector2.ZERO
			#current_mouse_position = Vector2.ZERO
		#if is_window_dragging:
			#DisplayServer.window_set_position(current_mouse_position - mouse_offset)
			#current_mouse_position = DisplayServer.mouse_get_position()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	pass
	#if Input.is_action_just_pressed("regenerate") && OS.get_name() != "Web":
		#$TerrainGenerator.clear()
		#$TerrainGenerator.generate(true)
	#if Input.is_action_just_pressed("rain") && OS.get_name() != "Web":
		#if !is_raining:
			#rain_weather()
	#if DisplayServer.window_is_focused():
		#if !$AudioStreamPlayer.playing:
			#$AudioStreamPlayer.play()
	#elif $AudioStreamPlayer.playing:
		#$AudioStreamPlayer.stop()


func rain_weather() -> void:
	weather = Weather.RAINING
	await get_tree().create_timer(90.0).timeout
	weather = Weather.SUNNY

func change_stream(state: Weather) -> void:
	match state:
		Weather.SUNNY:
			$Rain.hide()
			var tween: Tween = create_tween()
			tween.tween_property($DirectionalLight3D, "light_color", Color(0.625, 0.625, 0.625, 1.0), 1.0)
			tween.tween_property($AudioStreamPlayer, "volume_db", -64.0, 2.0)
			await tween.finished
			$AudioStreamPlayer.stream = load("res://Sounds/Ambient/159583__jonasrocha__amazon-forest.ogg")
			tween = create_tween()
			tween.tween_property($AudioStreamPlayer, "volume_db", -20.0, 2.0)
		Weather.RAINING:
			var tween: Tween = create_tween()
			tween.tween_property($AudioStreamPlayer, "volume_db", -48.0, 1.0)
			await tween.finished
			$Rain.show()
			$AudioStreamPlayer.stream = load("res://Sounds/Ambient/430765__joedeshon__long_easy_rain_08_cc0.ogg")
			tween = create_tween()
			tween.tween_property($DirectionalLight3D, "light_color", Color(0.973, 0.973, 0.918, 1.0), 1.0)
			tween.tween_property($AudioStreamPlayer, "volume_db", 0.0, 2.0)

func _on_close_pressed() -> void:
	get_parent().exit()


func _on_camera_toggle_pressed() -> void:
	Input.action_press("toggle_mode")
	await get_tree().process_frame
	Input.action_release("toggle_mode")


func _on_toggle_rain_pressed() -> void:
	Input.action_press("rain")
	await get_tree().process_frame
	Input.action_release("rain")


func _on_info_pressed() -> void:
	$UI/Panel.visible = !$UI/Panel.visible

## Adds player to server.
func add_player(id: int):
	## Player scene, that will become a player afterwards
	var player_scene: MovableNpc
	player_scene = player_prefab.instantiate()
	player_scene.name = str(id)
	$Players.add_child(player_scene, true)
	client_login(id, get_parent().player_name)
	print("Player " + str(id) + " has joined the server!")


## Removes the player from server
func remove_player(id: int):
	if get_node_or_null(str(id)) != null:
		rpc_id(1, "_save_player", id, $Players.get_node(str(id)).mob_res, $Players.get_node(str(id)).mob_pelt, $Players.get_node(str(id)).global_position)
		$Players.get_node(str(id)).queue_free()
		print("Player " + str(id) + " has left the server!")

@rpc("any_peer")
func client_login(id: int, incoming_name: String):
	if multiplayer.is_server():
		if id != 1:
			if get_parent()._server_settings_protected.has(incoming_name):
				rpc_id(id, "spawn_player", id, get_parent()._server_settings_protected[incoming_name])
			else:
				var default_settings: Dictionary = {
					"name": incoming_name,
					"pelt": "default",
					"deer_gender": false if rng.randi_range(0, 1) != 1 else true,
					"position": [0.0, 23.0, 0.0]
				}
				get_parent()._server_settings_protected[incoming_name] = default_settings
				rpc_id(id, "spawn_player", id, default_settings)
		else:
			var default_settings: Dictionary = {
				"name": "host",
				"pelt": "default",
				"deer_gender": false if rng.randi_range(0, 1) != 1 else true,
				"position": [0.0, 23.0, 0.0]
			}
			spawn_player(id, default_settings)

@rpc("any_peer", "call_local")
func spawn_player(id: int, settings: Dictionary) -> void:
	players_list[id] = settings
	var spawn_point_array: Array = players_list[id]["position"]
	var spawn_point: Vector3
	if spawn_point_array.size() != 3:
		spawn_point = Vector3(0, 23, 0)
	else:
		spawn_point = Vector3(spawn_point_array[0], spawn_point_array[1], spawn_point_array[2])
	set_player_class(str(id), players_list[id]["deer_gender"], players_list[id]["pelt"], spawn_point)
	for player in players_list:
		if str(player) != str(multiplayer.get_unique_id()):
			set_player_class(str(player), players_list[player]["deer_gender"], $Players.get_node(str(player)).mob_pelt, $Players.get_node(str(player)).global_position)

## Sets player class for a specified player. (RpcId)
@rpc("any_peer", "call_local")
func set_player_class(player_name: String, deer_type: bool, deer_pelt: String, pos: Vector3):
	if deer_type:
		$Players.get_node(player_name).mob_res = "res://Mobs/MobPrefabs/Elk.tscn"
	else:
		$Players.get_node(player_name).mob_res = "res://Mobs/MobPrefabs/doe.tscn"
	$Players.get_node(player_name).global_position = pos
	$Players.get_node(player_name).mob_pelt = deer_pelt



func _on_join_pressed() -> void:
	if !multiplayer.is_server():
		get_parent().player_name = $UI/Panel/ScrollContainer/VBoxContainer/HBoxContainer/Name.text
		get_parent().password = $UI/Panel/ScrollContainer/VBoxContainer/HBoxContainer/Password.text
		get_tree().root.get_node("Main").server_settings = get_tree().root.get_node("Main").main_server
		get_tree().root.get_node("Main").server_disconnected()
		await get_tree().create_timer(0.375).timeout
		get_tree().root.get_node("Main").join()

@rpc("any_peer")
func _save_player(id: int, deer_pelt: String, pos: Vector3):
	players_list[id]["position"] = [pos.x, pos.y, pos.z]
	players_list[id]["pelt"] = deer_pelt
	get_parent()._server_settings_protected[players_list[id]["name"]] = players_list[id]
	players_list.erase(str(id))
