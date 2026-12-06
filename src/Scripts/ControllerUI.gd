extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_camera_toggle_pressed() -> void:
	Input.action_press("toggle_mode")
	await get_tree().process_frame
	Input.action_release("toggle_mode")


func _on_info_pressed() -> void:
	$Panel.visible = !$Panel.visible


func _on_magic_pressed() -> void:
	get_parent().get_node("StaticPlayer").interact("BodyMagic")


func _on_vocalize_pressed() -> void:
	get_parent().get_node("StaticPlayer").vocalize()


func _on_playable_area_gui_input(event: InputEvent) -> void:
	if Input.is_action_pressed("click"):
		get_tree().root.get_node("Main/Game/StaticPlayer").interact("Point")
		Input.action_release("click")
