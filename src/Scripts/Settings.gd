extends Node

signal settings_saved

var setting_res: SettingsResource

## If we don't specify regions, which have additional legal requirements, we are in trouble.
## Available flags:
## generic_XX, where XX is country id
## no_halloween - disables Halloween
## no_neural_ai - disables AI interactions
const LEGAL_REQ_REGIONS: Dictionary[String, PackedStringArray] = {
	"ru_RU": ["generic_ru"]
}

const PLATFORM_REQS: Dictionary[String, PackedStringArray] = {
	"Web": ["no_neural_ai"]
}

var features: Dictionary[String, bool] = {
	"no_halloween": false,
	"no_neural_ai": false
}

## Touchscreen check
var touchscreen: bool = false

## If we don't specify regions, which have additional legal requirements, we are in trouble.
var region: String = "":
	set(val):
		region = val
		legal_req = is_legal_req()
var legal_req: bool = false

# Called when the node enters the scene tree for the first time.
func _init() -> void:
	if !DirAccess.dir_exists_absolute("user://screenshots/"):
		DirAccess.make_dir_absolute("user://screenshots/")
	load_resource()
	audio_settings(1, setting_res.music_volume)
	
	# Set the region (needed for obeying contries' laws)
	region = OS.get_locale()
	if legal_req:
		var l_requirements: Array = LEGAL_REQ_REGIONS[region]
		for req in l_requirements:
			features[req] = true

func _ready() -> void:
	change_renderer()
	touchscreen = DisplayServer.is_touchscreen_available()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("take_screenshot") && OS.get_name() != "Android":
		# Retrieve the captured image. Used from Godot Demos
		var img: Image = get_viewport().get_texture().get_image()
		
		var date_time = Time.get_datetime_string_from_system().replace(":", "-")
		var index: int = 0
		while FileAccess.file_exists("user://screenshots/".path_join(date_time + "_" + str(index) + ".png")):
			index += 1
		img.save_png("user://screenshots/".path_join(date_time + "_" + str(index) + ".png"))



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

## Sometimes ago it was a great function. Now it is just a stub, that calls ResourceStorage and loads settings
func load_resource():
	var settings_from_file = ResourceStorage.load_resource("user://Settings.json", "SettingsResource")
	if settings_from_file != null:
		setting_res = settings_from_file
		set_default_keybinds()
	else:
		load_default_settings()

func load_default_settings():
	match OS.get_name():
		"Android":
			var res = load("res://Scripts/SettingsResource/Presets/Lowest.tres")
			save_resource(res)
			setting_res = res
		_:
			var res = load("res://Scripts/SettingsResource/Presets/Mid.tres")
			save_resource(res)
			setting_res = res
	set_default_keybinds()

## Sometimes ago it was a great function. Now it is just a stub, that calls ResourceStorage and saves settings
func save_resource(res):
	ResourceStorage.save_resource("user://Settings.json", res)
	settings_saved.emit()


## Sets default keybinds.
func set_default_keybinds():
	for value in setting_res.keybinds.keys():
		set_keybind(value, setting_res.keybinds[value][0], setting_res.keybinds[value][1])

## Keybind backend.
func set_keybind(action_name: String, key_type: int, key: int):
	InputMap.action_erase_events(action_name)
	match key_type:
		0:
			var event: InputEventKey = InputEventKey.new()
			event.physical_keycode = key as Key
			InputMap.action_add_event(action_name, event)
		1:
			var event: InputEventMouseButton = InputEventMouseButton.new()
			event.button_index = key as MouseButton
			InputMap.action_add_event(action_name, event)
		2:
			print("Gamepad support is not implemented.")
	setting_res.keybinds[action_name] = [key_type, key]
	save_resource(setting_res)

## Initial region checking
func is_legal_req() -> bool:
	return LEGAL_REQ_REGIONS.has(region)

## Check if the feature is enabled
func feature_legality_checker(feature: String) -> bool:
	return features[feature]

func error_handler(text: String):
	OS.alert(text, "Error! Encountered no-eyed deer!")
	var file: FileAccess = FileAccess.open("user://server_is_active.txt", FileAccess.WRITE)
	file.store_string("")
	get_tree().quit(1)

## Set audio.
func audio_settings(bus: int, val: float):
	AudioServer.set_bus_volume_db(bus, linear_to_db(val))
	if val < 0.01:
		AudioServer.set_bus_mute(bus, true)
	elif val >= 0.01 && AudioServer.is_bus_mute(bus):
		AudioServer.set_bus_mute(bus, false)

## Works ONLY on PCs
func change_renderer():
	if OS.get_name() != "Web" && OS.get_name() != "Android":# && !Engine.is_editor_hint():
		match Settings.setting_res.renderer:
			0:
				if RenderingServer.get_current_rendering_method() != "gl_compatibility":
					OS.set_restart_on_exit(true, ["--rendering-method", "gl_compatibility"])
					get_tree().quit()
			1:
				# Failsafe for Godot 4.7.0
				if Engine.get_version_info()["minor"] == 7 && !setting_res.beta_mode:
					Console.print_error("There are bugs in Godot 4.7: ", true)
					Console.print_error(" ( https://github.com/godotengine/godot/issues/120534 ) (prevents using Vulkan in integrated AMD GPUs).", true)
					# To developers - we can't use Godot 4.6 because of broken Web build.
					Console.print_error(" ( https://github.com/godotengine/godot/issues/120409 ) (prevents using Vulkan on very old GPUs, which was working in 4.6)", true)
					Console.print_error("Until they get fixed, we'll keep Compatibility renderer as the only option", true)
				elif RenderingServer.get_current_rendering_method() != "mobile":
					OS.set_restart_on_exit(true, ["--rendering-method", "mobile"])
					get_tree().quit()
			2:
				# Failsafe for Godot 4.7.0
				if Engine.get_version_info()["minor"] == 7 && !setting_res.beta_mode:
					Console.print_error("There are bugs in Godot 4.7: ", true)
					Console.print_error(" ( https://github.com/godotengine/godot/issues/120534 ) (prevents using Vulkan in integrated AMD GPUs).", true)
					# To developers - we can't use Godot 4.6 because of broken Web build.
					Console.print_error(" ( https://github.com/godotengine/godot/issues/120409 ) (prevents using Vulkan on very old GPUs, which was working in 4.6)", true)
					Console.print_error("Until they get fixed, we'll keep Compatibility renderer as the only option", true)
				elif RenderingServer.get_current_rendering_method() != "forward_plus":
					OS.set_restart_on_exit(true, ["--rendering-method", "forward_plus"])
					get_tree().quit()
