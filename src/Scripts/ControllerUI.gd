extends Control

var input_amount: Dictionary[int, Vector2] = {}
var dragged: bool = false
var touchscreen_photomode_toggle_key: bool = false
var cooldown: bool = false
var advanced_photomode: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("photomode") && !(get_tree().root.get_node("Main/Game/StaticPlayer").photo_mode && !advanced_photomode):
		$ScrollContainer/HBoxContainer.visible = !$ScrollContainer/HBoxContainer.visible
		$Panel.hide()
		$FPSCounter.visible = !$FPSCounter.visible
		get_tree().root.get_node("Main/Game/StaticPlayer").photo_mode = !get_tree().root.get_node("Main/Game/StaticPlayer").photo_mode
		advanced_photomode = !advanced_photomode

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var abilities: MovableNpc.Abilities = get_tree().root.get_node("Main/Game/StaticPlayer").get_player_abilities()
	$ScrollContainer/HBoxContainer/Magic.disabled = true if abilities == MovableNpc.Abilities.NONE else false
	var emote: MovableNpc.Emote = get_tree().root.get_node("Main/Game/StaticPlayer").get_player_emotions()
	$ScrollContainer/HBoxContainer/EmoteNod.disabled = true if emote == MovableNpc.Emote.NOD else false
	$ScrollContainer/HBoxContainer/EmoteRear.disabled = true if emote == MovableNpc.Emote.REAR else false
	$ScrollContainer/HBoxContainer/EmoteKick.disabled = true if emote == MovableNpc.Emote.KICK else false


func _on_camera_toggle_pressed() -> void:
	Input.action_press("toggle_mode")
	await get_tree().process_frame
	Input.action_release("toggle_mode")


func _on_info_pressed() -> void:
	$Panel.visible = !$Panel.visible


func _on_magic_pressed() -> void:
	if !cooldown:
		get_parent().get_node("StaticPlayer").interact("BodyMagic")
		cooldown = true
		await get_tree().create_timer(1.0).timeout
		cooldown = false


func _on_vocalize_pressed() -> void:
	if !cooldown:
		get_parent().get_node("StaticPlayer").vocalize()
		cooldown = true
		await get_tree().create_timer(1.0).timeout
		cooldown = false


func _on_playable_area_gui_input(event: InputEvent) -> void:
	if Settings.touchscreen:
# BEGIN https://github.com/godotengine/godot-demo-projects/blob/master/mobile/multitouch_cubes/GestureArea.gd
# Copyright (c) 2014-present Godot Engine contributors.
# Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.
# Licensed under MIT license
		var finger_count := input_amount.size()

		if finger_count == 0:
			# No fingers => Accept press.
			if event is InputEventScreenTouch:
				if event.pressed:
					# A finger started touching.

					input_amount[event.index] = event.position

		elif finger_count == 1:
			# One finger => For rotating around X and Y.
			# Accept one more press, unpress or drag.
			if event is InputEventScreenTouch:
				if input_amount.has(event.index):
					# Only touching finger released.
# END https://github.com/godotengine/godot-demo-projects/blob/master/mobile/multitouch_cubes/GestureArea.gd
					if dragged:
						dragged = false
					else:
						if get_tree().root.get_node("Main/Game/StaticPlayer").photo_mode:
							touchscreen_photomode_toggle_key = !touchscreen_photomode_toggle_key
							get_tree().root.get_node("Main/Game/StaticPlayer/Freecam/FreeCamera3D")._w = touchscreen_photomode_toggle_key
						else:
							get_tree().root.get_node("Main/Game/StaticPlayer").interact("Point")
							get_tree().root.get_node("Main/Game/StaticPlayer").interact("Interact")
# BEGIN https://github.com/godotengine/godot-demo-projects/blob/master/mobile/multitouch_cubes/GestureArea.gd
# Copyright (c) 2014-present Godot Engine contributors.
# Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.
# Licensed under MIT license
					input_amount.clear()

			elif event is InputEventScreenDrag:
				if input_amount.has(event.index):
					# Touching finger dragged.
# END https://github.com/godotengine/godot-demo-projects/blob/master/mobile/multitouch_cubes/GestureArea.gd
					dragged = true
					get_tree().root.get_node("Main/Game/StaticPlayer").rotate_player(event)
	else:
		if Input.is_action_pressed("click"):
			get_tree().root.get_node("Main/Game/StaticPlayer").interact("Point")
			#Input.action_release("click")
		if Input.is_action_just_pressed("click"):
			get_tree().root.get_node("Main/Game/StaticPlayer").interact("Interact")


func _on_open_settings_pressed() -> void:
	$Settings.show()


func _on_photomode_pressed() -> void:
	get_tree().root.get_node("Main/Game/StaticPlayer").photo_mode = !get_tree().root.get_node("Main/Game/StaticPlayer").photo_mode


func _on_emote_nod_pressed() -> void:
	get_tree().root.get_node("Main/Game/StaticPlayer").emote(MovableNpc.Emote.NOD)


func _on_emote_rear_pressed() -> void:
	get_tree().root.get_node("Main/Game/StaticPlayer").emote(MovableNpc.Emote.REAR)


func _on_emote_kick_pressed() -> void:
	get_tree().root.get_node("Main/Game/StaticPlayer").emote(MovableNpc.Emote.KICK)
