extends Node3D
class_name GameCore


## Player scene, that will become a player afterwards
@export var player_prefab: PackedScene
## List of the players
@export var players_list: Dictionary[int, Dictionary] = {}
# Player tickets
#@export var tickets: Array[int] = []

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_on_load()

func _on_load() -> void:
	RenderingServer.viewport_set_measure_render_time(get_tree().root.get_viewport_rid(), true)
	if multiplayer.is_server():
		## Server methods
		multiplayer.peer_connected.connect(add_player)
		multiplayer.peer_disconnected.connect(remove_player)
		## Add players
		for id in multiplayer.get_peers():
			add_player(id)
		add_player(1)
	initialize_graphics()

#func _input(event: InputEvent) -> void:
#	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _physics_process(delta: float) -> void:
#	pass

func _on_close_pressed() -> void:
	get_parent().exit()

## Adds player to server.
func add_player(id: int):
	## Player scene, that will become a player afterwards
	var player_scene: MovableNpc
	player_scene = player_prefab.instantiate()
	player_scene.name = str(id)
	$Players.add_child(player_scene, true)
	client_login(id)
	Console.print_info("Player " + str(id) + " has joined the server!", true)


## Removes the player from server
func remove_player(id: int):
	if $Players.get_node_or_null(str(id)) != null:
		if multiplayer.is_server():
			_save_player(id, $Players.get_node(str(id)).mob_pelt, $Players.get_node(str(id)).global_position)
		$Players.get_node(str(id)).queue_free()
		Console.print_info("Player " + str(id) + " has left the server!", true)

## Saves or loads player preferences on server.
@rpc("any_peer")
func client_login(id: int):
	if multiplayer.is_server():
		if id != 1:
			players_list[id] = get_parent()._server_settings_protected[get_parent()._auth_order[id]]
			rpc_id(id, "spawn_player", id, get_parent()._server_settings_protected[get_parent()._auth_order[id]])
			await get_tree().physics_frame
			for node in get_tree().get_nodes_in_group("ManualSynchronizator"):
				if node is BuildingController:
					node.rpc_id(id, "sync_properties", node.used_cells)
				elif node is GardenHouse:
					node.rpc_id(id, "sync_properties", node.color, node.height)
			get_parent()._auth_order.erase(id)
		else:
			var default_settings: Dictionary = {
				"name": "host",
				"pelt": "default",
				"deer_gender": false if rng.randi_range(0, 1) != 1 else true,
				"position": [0.0, 1.0, 0.0] if DisplayServer.get_name() == "headless" else [0.0, 23.0, 0.0],
				"mana": 0.0,
			}
			spawn_player(id, default_settings)

## Player spawn after auth.
@rpc("any_peer", "call_local")
func spawn_player(id: int, settings: Dictionary) -> void:
	players_list[id] = settings
	var spawn_point_array: Array = players_list[id]["position"]
	var spawn_point: Vector3
	if spawn_point_array.size() != 3:
		spawn_point = Vector3(0, 23, 0)
	else:
		var result: Vector3 = Vector3(spawn_point_array[0], spawn_point_array[1], spawn_point_array[2])
		# Handle client crashes
		if result.is_zero_approx():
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
		$Players.get_node(player_name).mob_res = "res://Mobs/MobPrefabs/Elk_m.tscn"
	else:
		$Players.get_node(player_name).mob_res = "res://Mobs/MobPrefabs/Doe_m.tscn"
	$Players.get_node(player_name).global_position = pos
	$Players.get_node(player_name).mob_pelt = deer_pelt
	if $Players.get_node(player_name).get_node_or_null("PlayerName") != null && int(player_name) != 1:
		$Players.get_node(player_name).get_node("PlayerName").text = players_list[int(player_name)]["name"]


## Despite the name, it actually logs out - to join another server
func _on_join_pressed() -> void:
	get_tree().root.get_node("Main").server_disconnected()

## Saves player preferences on server
@rpc("any_peer")
func _save_player(id: int, deer_pelt: String, pos: Vector3):
	players_list[id]["position"] = [pos.x, pos.y, pos.z]
	players_list[id]["pelt"] = deer_pelt
	get_parent()._server_settings_protected[players_list[id]["name"]] = players_list[id]
	get_parent().save_player_data()
	players_list.erase(id)

func initialize_graphics() -> void:
	# Enable or disable glow
	$WeatherController/WorldEnvironment.environment.glow_enabled = Settings.setting_res.glow
	# Enable SSAO
	if RenderingServer.get_current_rendering_method() == "forward_plus" || \
	 RenderingServer.get_current_rendering_method() == "gl_compatibility":
		$WeatherController/WorldEnvironment.environment.ssao_enabled = Settings.setting_res.ssao
	
	$WeatherController/WorldEnvironment.environment.tonemap_mode = Settings.setting_res.tonemapper
	if Settings.setting_res.tonemapper != Environment.TONE_MAPPER_LINEAR || \
	 Settings.setting_res.tonemapper != Environment.TONE_MAPPER_AGX:
		$WeatherController/WorldEnvironment.environment.tonemap_white = 2.0
	else:
		$WeatherController/WorldEnvironment.environment.tonemap_white = 1.0
	
	$WeatherController/WorldEnvironment.environment.ambient_light_color = Color(0.5, 0.5, 0.5)
	
	if Settings.setting_res.graphic_quality == SettingsResource.Quality.MINIMAL || Settings.setting_res.graphic_quality == SettingsResource.Quality.PERFORMANT:
		for node in get_tree().get_nodes_in_group("Terrain"):
			if node is HTerrain:
				for child in node.get_children():
					if child is HTerrainDetailLayer:
						child.hide()
	
	## Enable/disable reflection probes (cubemap)
	for node in get_tree().get_nodes_in_group("ReflectionProbe"):
		if node is ReflectionProbe:
			if !Settings.setting_res.reflection_probe: # || Settings.setting_res.ssr:
				node.hide()
			else:
				if node.visible:
					Console.print_info("ReflectionProbe is shown on start! This make performance worse!", true)
				node.max_distance = 56.0
				
				node.show()
				
				## Reflection probe generation workaround
				const WAIT_PER_PROBE: int = 18
				for i in WAIT_PER_PROBE:
					await get_tree().process_frame
	
	$StaticPlayer/Freecam/FreeCamera3D.fov = Settings.setting_res.fov
	$StaticPlayer/Head/Camera3D.fov = Settings.setting_res.fov

func _on_settings_settings_changed() -> void:
	initialize_graphics()

@rpc("any_peer", "call_local")
func save_mana_preferences() -> void:
	if get_tree().root.get_node("Main/Game").players_list.has(multiplayer.get_remote_sender_id()):
		get_tree().root.get_node("Main/Game").players_list[multiplayer.get_remote_sender_id()]["mana"] = $Players.get_node(str(multiplayer.get_remote_sender_id())).mana
		if get_tree().root.get_node("Main/Game").players_list[multiplayer.get_remote_sender_id()]["mana"] > float(get_parent().MANA_LIMIT) + 0.015625:
			# Get out of here, cheater!
			get_parent().rpc_id(multiplayer.get_remote_sender_id(), "kick")
