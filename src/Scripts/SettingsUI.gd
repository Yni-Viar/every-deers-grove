extends VBoxContainer
## Made by Yni, licensed under MIT License.

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Renderer.selected = Settings.setting_res.renderer
	$Glow.button_pressed = Settings.setting_res.glow
	$BasicReflection.button_pressed = Settings.setting_res.reflection_probe
	$SSAO.button_pressed = Settings.setting_res.ssao
	$Music/MusicVolume.value = Settings.setting_res.music_volume
	$Tonemapper.selected = Settings.setting_res.tonemapper
	$HalfResolution.button_pressed = Settings.setting_res.half_resolution
	$GraphicQuality.selected = Settings.setting_res.graphic_quality
	$FOV.value = Settings.setting_res.fov
	$FOVLabel.text = tr("FOV") + str(int(Settings.setting_res.fov))
	$MouseSensitivity.value = Settings.setting_res.mouse_sensitivity
	if OS.get_name() == "Android":
		# Disable Mobile and Forward+ renderers on Android and all of Godot 4.7.x, if beta_mode is not used.
		$Renderer.set_item_disabled(1, true)
		$Renderer.set_item_disabled(2, true)
		$Renderer.hide()
		$Label3.hide()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass

func _on_music_volume_drag_ended(value_changed: bool) -> void:
	if value_changed:
		Settings.audio_settings(1, $Music/MusicVolume.value)
		Settings.setting_res.music_volume = $Music/MusicVolume.value
		Settings.save_resource(Settings.setting_res)
		get_parent().get_parent().settings_changed.emit()

func _on_basic_reflection_toggled(toggled_on: bool) -> void:
	Settings.setting_res.reflection_probe = toggled_on
	Settings.save_resource(Settings.setting_res)
	get_parent().get_parent().settings_changed.emit()

func _on_glow_toggled(toggled_on: bool) -> void:
	Settings.setting_res.glow = toggled_on
	Settings.save_resource(Settings.setting_res)
	get_parent().get_parent().settings_changed.emit()

func _on_ssao_toggled(toggled_on: bool) -> void:
	Settings.setting_res.ssao = toggled_on
	Settings.save_resource(Settings.setting_res)
	get_parent().get_parent().settings_changed.emit()


func _on_tonemapper_item_selected(index: int) -> void:
	Settings.setting_res.tonemapper = index as Environment.ToneMapper
	Settings.save_resource(Settings.setting_res)
	get_parent().get_parent().settings_changed.emit()


func _on_renderer_item_selected(index: int) -> void:
	Settings.setting_res.renderer = index as SettingsResource.Renderer
	Settings.save_resource(Settings.setting_res)
	Settings.change_renderer()


func _on_half_resolution_toggled(toggled_on: bool) -> void:
	get_tree().root.scaling_3d_scale = 0.5 if toggled_on else 1.0
	Settings.setting_res.half_resolution = toggled_on
	Settings.save_resource(Settings.setting_res)
	get_parent().get_parent().settings_changed.emit()


func _on_graphic_quality_item_selected(index: int) -> void:
	Settings.setting_res.graphic_quality = index as SettingsResource.Quality
	Settings.save_resource(Settings.setting_res)
	get_parent().get_parent().settings_changed.emit()


func _on_fov_drag_ended(value_changed: bool) -> void:
	if value_changed:
		Settings.setting_res.fov = $FOV.value
		$FOVLabel.text = tr("FOV") + str(int(Settings.setting_res.fov))
		Settings.save_resource(Settings.setting_res)
		get_parent().get_parent().settings_changed.emit()

func _on_mouse_sensitivity_drag_ended(value_changed: bool) -> void:
	if value_changed:
		Settings.setting_res.mouse_sensitivity = $MouseSensitivity.value
		Settings.save_resource(Settings.setting_res)
		get_parent().get_parent().settings_changed.emit()
