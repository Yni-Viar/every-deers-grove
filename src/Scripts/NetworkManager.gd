extends Node
class_name NetworkManager

enum State {NONE, HOST, JOINING, JOINED}

const MANA_LIMIT: int = 4

## This is necessary for deer skin commissions to work with account system
const PREDEFINED_USERS: Dictionary = {
	"yniviar": {
		"name": "yniviar",
		"pelt": "yniviar",
		"deer_gender": true,
		"position": [0.0, 23.0, 0.0],
		"mana": 0.0
	}, 
	"vixiexx": {
		"name": "vixiexx",
		"pelt": "vixiexx",
		"deer_gender": false,
		"position": [0.0, 23.0, 0.0],
		"mana": 0.0
	}
}

const DATA_COMPATIBILITY: PackedInt64Array = [0, 4, 0]

const LOAD_SINGLE_THREADED_FALLBACK: bool = true

const main_server: ServerSettings = preload("res://Scripts/Resources/DefaultServer.tres")

## Server data
var server_settings: ServerSettings
var _server_settings_internal: PackedByteArray = []
var _server_settings_protected: Dictionary = PREDEFINED_USERS

var _auth_order: Dictionary[int, String] = {}

## Need for networking
var peer: ENetMultiplayerPeer

## Scene file path
const scene_to_load: String = "res://Scenes/Game.tscn"
## need for loading screen
#var loading: bool = false
## Player name
var player_name: String = ""
## Password
var password: String = ""

var state: State = State.NONE

var temp: FileAccess

var temp_counter: float = 1.0

var aes = AESContext.new()

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_on_load()

func _on_load():
	#load settings
	if FileAccess.file_exists("user://server_settings.json"):
		server_settings = ResourceStorage.load_resource("user://server_settings.json", "ServerSettings")
	else:
		server_settings = load("res://Scripts/Resources/DefaultServerSettings.tres")
		ResourceStorage.save_resource("user://server_settings.json", server_settings)
	if DisplayServer.get_name() == "headless" || OS.has_feature("dedicated_server"):
		print("Launching server...")
		if !server_settings.ports.is_empty():
			var attempts: int = 0
			for port in server_settings.ports:
				if FileAccess.file_exists("user://grove-lock-" + str(port) + ".lock"):
					if Time.get_unix_time_from_system() - FileAccess.get_modified_time("user://grove-lock-" + str(port) + ".lock") < 2:
						attempts += 1
						continue
					else:
						break
				else:
					break
			if attempts == server_settings.ports.size():
				print("[ERROR] Could not launch any instance of the game")
			else:
				host(server_settings.ports[attempts])
		else:
			print("[ERROR] You need to set up available ports in user://server_settings.json")
	elif FileAccess.file_exists("user://grove-lock-" + str(server_settings.port) + ".lock") && OS.get_name() != "Android":
		if Time.get_unix_time_from_system() - FileAccess.get_modified_time("user://grove-lock-" + str(server_settings.port) + ".lock") < 2.0:
			print("Cannot launch 2 or more instances of every deer's grove!!!")
			$Control.show()
		else:
			host(server_settings.port)
	else:
		host(server_settings.port)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if temp != null:
		if temp_counter > 0.0:
			temp_counter -= delta
		else:
			temp.store_8(ord(' '))
			temp.flush()
			temp_counter = 1.0
	#if loading:
	#	var progress: Array
	#	var status = ResourceLoader.load_threaded_get_status(scene_to_load, progress)
	#	match status:
	#		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
	#			pass
	#			#get_tree().root.get_node("Main/LoadingScreen/MainPanel/ProgressBar").value = progress[0] * 100
	#		ResourceLoader.THREAD_LOAD_LOADED:
	#			#get_tree().root.get_node("Main/LoadingScreen/MainPanel/ProgressBar").value = 100
	#			prepare_level(ResourceLoader.load_threaded_get(scene_to_load))
	#		ResourceLoader.THREAD_LOAD_FAILED:
	#			Console.print_error("Could not load...", true)

## General host method.
func host(port: int):
	if OS.get_name() != "Android":
		temp = FileAccess.open("user://grove-lock-" + str(port) + ".lock", FileAccess.WRITE_READ)
		temp.store_8(0)
	#prevent crashes
	if state != State.NONE:
		if DisplayServer.get_name() != "headless" && !OS.has_feature("dedicated_server"):
			$Control.show()
		return
	print("Initializing server...")
	peer = ENetMultiplayerPeer.new()
	peer.create_server(port, server_settings.max_players)
	if FileAccess.file_exists("user://server_settings_internal.bin"):
		var internal_data: FileAccess = FileAccess.open("user://server_settings_internal.bin", FileAccess.READ)
		_server_settings_internal = internal_data.get_buffer(internal_data.get_length())
	else:
		save_data(JSON.stringify({}))
	if FileAccess.file_exists("user://server_settings_protected.json"):
		var player_data: FileAccess = FileAccess.open("user://server_settings_protected.json", FileAccess.READ)
		var data = JSON.parse_string(player_data.get_as_text())
		if data is Dictionary:
			for player in data:
				if data[player] is Dictionary:
					# 0.3.0 added mana
					if !data[player].has("mana"):
						data[player]["mana"] = 0.0
			_server_settings_protected = data
			save_player_data()
	else:
		save_player_data()
	print("Starting server...")
	multiplayer.multiplayer_peer = peer
	# This goes after `multiplayer.multiplayer_peer = peer`.
	multiplayer.auth_timeout = 16.0
	multiplayer.auth_callback = func(peer_id: int, payload: PackedByteArray):
		var authentication_successful: bool = false
		var auth_data: Dictionary = JSON.parse_string(payload.get_string_from_utf8())
		# Your authentication logic (such as checking the supplied username/password against a database)
		if FileAccess.file_exists("user://incr.bin"):
			var file = FileAccess.open("user://incr.bin", FileAccess.READ)
			var key = file.get_as_text() # Key must be either 16 or 32 bytes.
			# Decrypt ECB
			aes.start(AESContext.MODE_ECB_DECRYPT, key.to_utf8_buffer())
			var decrypted = aes.update(_server_settings_internal)
			aes.finish()
			var data = JSON.parse_string(decrypted.get_string_from_utf8())
			if data != null:
				if data is Dictionary:
					# Checks, if the version of client and server is equal.
					if auth_data["version"] is Array:
						for i in range(auth_data["version"].size()):
							if auth_data["version"][i] != DATA_COMPATIBILITY[i]:
								return
					else:
						return
					# Login
					if data.has(auth_data["username"]):
						# If mana is more, than 4 - ban player.
						if int(_server_settings_protected[auth_data["username"]]["mana"]) > MANA_LIMIT:
							return
						if int(data[auth_data["username"]]) == hash(auth_data["password"]):
							# Use this to implement saving data on server
							_auth_order[peer_id] = auth_data["username"]
							authentication_successful = true
					#Register
					else:
						data[auth_data["username"]] = hash(auth_data["password"])
						save_data(JSON.stringify(data))
						var default_settings: Dictionary = {
							"name": auth_data["username"],
							"pelt": "default",
							"deer_gender": false if rng.randi_range(0, 1) != 1 else true,
							"position": [0.0, 23.0, 0.0],
							"mana": 0.0
						}
						#Save preferences
						if !_server_settings_protected.has(auth_data["username"]):
							_server_settings_protected[auth_data["username"]] = default_settings
						save_player_data()
						# Use this to implement saving data on server
						_auth_order[peer_id] = auth_data["username"]
						authentication_successful = true
						
		
		# Tell the MultiplayerAPI that the authentication was successful
		if authentication_successful:
			multiplayer.complete_auth(peer_id)
	multiplayer.peer_connected.connect(add_player_server)
	#multiplayer.peer_disconnected.connect(remove_player)
	print("Server started, loading game scene...")
	#if DisplayServer.get_name() != "headless" && !OS.has_feature("dedicated_server"):
	load_game()
	#else:
	#	$Game._on_load()
	state = State.HOST
## General join method.
func join():
	#prevent crashes
	if state != State.JOINING:
		$Control.show()
		return
	peer = ENetMultiplayerPeer.new()
	peer.create_client(server_settings.ip_address, server_settings.port)
	multiplayer.multiplayer_peer = peer
	# This goes after `multiplayer.multiplayer_peer = peer`.
	multiplayer.auth_callback = func():
		# We have to set this on the client for the `peer_authenticating`
		# signal to emit.
		pass
	# Auth sending
	multiplayer.peer_authenticating.connect(func(peer_id: int):
			var auth_data = {
				"username": player_name,
				"password": password,
				"version": DATA_COMPATIBILITY
			}
			multiplayer.send_auth(1, JSON.stringify(auth_data).to_utf8_buffer())

			# Tell the MultiplayerAPI that the authentication was successful.
			multiplayer.complete_auth(peer_id)
	)
	multiplayer.connected_to_server.connect(connected_to_server)
	multiplayer.connection_failed.connect(connection_failed)
	multiplayer.server_disconnected.connect(server_disconnected)

## Loads the game server-side.
## NOT to be confused with LoadLevel, LoadGame is a serverside function, while LoadLevel - clientside.
## Both needed to spawn a level to every player via Multiplayer Spawner.
func load_game():
	if multiplayer.is_server():
		call_deferred("prepare_level")

## First part of client-side loading
#func load_level(path: String):
	# Used in case of encountering Godot bug
	#if !LOAD_SINGLE_THREADED_FALLBACK:
	#	ResourceLoader.load_threaded_request(path)
	#	loading = true
	#else:
	#prepare_level(path)

## First part of client-side loading
func prepare_level():
	if get_node_or_null("Game") != null:
		for node in get_node("Game").get_children():
			get_node("Game").remove_child(node)
			node.queue_free()
		get_node("Game").queue_free()
	#loading = false
	add_child(load("res://Scenes/Game.tscn").instantiate(), true)

## Emitted when successfully connected to server.
func connected_to_server():
	Console.print_info("Connected to the server!", true)
	state = State.JOINED

## Emitted when connection is failed.
func connection_failed():
	multiplayer.multiplayer_peer = null
	peer.close()
	Console.print_info("Connection failed!", true)
	$Control.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	state = State.NONE

## Emitted when server is disconnected.
func server_disconnected():
	multiplayer.multiplayer_peer = null
	peer.close()
	if get_node_or_null("Game") != null:
		get_node("Game").queue_free()
	#loading = false
	Console.print_info("You are disconnected from the server.", true)
	$Control.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	state = State.NONE

## Gets player's IP-address. PLEASE, CHECK CONSOLE FOR UNAUTHORIZED ACCESS
func get_peer(id: int):
	print("SECURITY WARNING!!! SOMEONE GOT IP-ADDRESS")
	return peer.get_peer(id).get_remote_address()

## Kicks a player. PLEASE, CHECK CONSOLE FOR UNAUTHORIZED ACCESS
@rpc("any_peer")
func kick():
	print("SECURITY WARNING!!! SOMEONE TRIED TO KICK A PLAYER")
	server_disconnected()



func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST, NOTIFICATION_CRASH:
			exit()

## Shutdown method
func exit() -> void:
	if !multiplayer.is_server():
		server_disconnected()
	get_tree().quit()

func add_player_server(id: int):
	if peer != null && state == State.HOST:
		peer.get_peer(id).set_timeout(8192.0, 16384.0, 24576.0)

## Saves auth data
func save_data(data: String):
	var key: String = "123456789ABCDEF"
	var result: PackedByteArray = data.to_utf8_buffer()
	if result.size() % 16 != 0:
		var amount = result.size() + (16 - (result.size() % 16))
		var prev_size = result.size()
		result.resize(amount)
		for i in range(prev_size, amount):
			result[i] = 0x20
	if FileAccess.file_exists("user://incr.bin"):
		var file = FileAccess.open("user://incr.bin", FileAccess.READ)
		key = file.get_as_text() # Key must be either 16 or 32 bytes.
	else:
		print("[WARNING] Using HIGHLY INSECURE KEY, DO NOT USE IN PRODUCTION!!!!")
	# Encrypt ECB
	aes.start(AESContext.MODE_ECB_ENCRYPT, key.to_utf8_buffer())
	var encrypted: PackedByteArray = aes.update(result)
	aes.finish()
	
	_server_settings_internal = encrypted
	
	var db: FileAccess = FileAccess.open("user://server_settings_internal.bin", FileAccess.WRITE)
	db.store_buffer(encrypted)

## Save player preferences
func save_player_data():
	var data = JSON.stringify(_server_settings_protected)
	var internal_data: FileAccess = FileAccess.open("user://server_settings_protected.json", FileAccess.WRITE)
	internal_data.store_string(data)

## Join to server via UI
func _on_advanced_join_pressed() -> void:
	if state == State.NONE:
		# prevent crashes
		state = State.JOINING
		$Control.hide()
		player_name = $Control/VBoxContainer/AdvancedLogin/HBoxContainer/Name.text
		password = $Control/VBoxContainer/AdvancedLogin/HBoxContainer/Password.text
		if $Control/VBoxContainer/AdvancedLogin/HBoxContainer/IPAddress != null && \
		   $Control/VBoxContainer/AdvancedLogin/HBoxContainer/Port != null:
			if $Control/VBoxContainer/AdvancedLogin/HBoxContainer/IPAddress.text != null && \
			   $Control/VBoxContainer/AdvancedLogin/HBoxContainer/Port.text != null:
				if !$Control/VBoxContainer/AdvancedLogin/HBoxContainer/IPAddress.text.is_empty() && \
				   $Control/VBoxContainer/AdvancedLogin/HBoxContainer/Port.text.is_valid_int():
					server_settings = ServerSettings.new()
					server_settings.ip_address = $Control/VBoxContainer/AdvancedLogin/HBoxContainer/IPAddress.text
					server_settings.port = int($Control/VBoxContainer/AdvancedLogin/HBoxContainer/Port.text)
					ResourceStorage.save_resource("user://server_settings.json", server_settings)
					join()
					return
		server_settings = get_tree().root.get_node("Main").main_server
		join()
