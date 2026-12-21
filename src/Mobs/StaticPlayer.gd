extends Node3D
## Static player
## Made by Yni, licensed under MIT License.
class_name StaticPlayer

enum CameraMode {ALL, UPPERLOOK, THIRD_PERSON, SIZE}

@export var camera_mode: CameraMode = CameraMode.ALL:
	set(val):
		if val != CameraMode.ALL:
			if current_camera_mode != val:
				preset_toggle_onstart(val)
		camera_mode = val
@export var current_camera_mode: CameraMode = CameraMode.THIRD_PERSON
@export var target_puppet_path: String = "":
	set(val):
		target_puppet_path = val
		if get_node_or_null(target_puppet_path) != null:
			if get_node(target_puppet_path) is MovableNpc && get_node(target_puppet_path).is_multiplayer_authority():
				if get_node(target_puppet_path).navigation_initialized && get_node_or_null("Head/Camera3D") != null:
					$Head/Camera3D.current = true
#Fixes keyboard animation glitch
@export var walk_cooldown: int = 1
var prev_x_coordinate: float = 0
var scroll_factor: float = 1.0
var transition: NodePath

var photo_mode: bool = false:
	set(val):
		photo_mode = val
		if get_node_or_null("Head/Camera3D") != null && get_node("Freecam/FreeCamera3D") != null:
			$Head/Camera3D.current = !photo_mode
			$Freecam/FreeCamera3D.current = photo_mode
			$Freecam/FreeCamera3D.global_position = global_position

# Used for keyboard navigation
var target_keyboard_position: float = 0.0
#Fixes keyboard animation glitch
var walk_timer: int = 0

var current_overlays: Array[String] = []

const RAY_LENGTH = 512

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.is_action_pressed("look"):
			rotate_player(event)
	if event is InputEventScreenDrag:
		rotate_player(event)
	#if event.is_action_pressed("scroll_up"):
		#scroll_factor += 0.125
		#scroll_factor = clamp(scroll_factor, 1.0, 8.0)
		#$$Head/SpringArm3D/Camera3D.fov = 75.0 / scroll_factor
	#if event.is_action_pressed("scroll_down"):
		#scroll_factor -= 0.125
		#scroll_factor = clamp(scroll_factor, 1.0, 8.0)
		#$$Head/SpringArm3D/Camera3D.fov = 75.0 / scroll_factor


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	#Handle smooth camera transitions
	if transition != null && !transition.is_empty():
		var to_pos: Vector3 = get_node(transition).position
		$Head/Camera3D.position = $Head/Camera3D.position.move_toward(to_pos, 32 * delta)
		if $Head/Camera3D.position.is_equal_approx(to_pos):
			transition = NodePath()
	if Input.is_action_just_pressed("toggle_mode"):
		toggle_switcher()
	#target_keyboard_position = Input.get_axis("move_forward", "move_backward")
	rotate_player_by_key(Vector2i(int(Input.is_action_just_pressed("camera_rotate_right")) - int(Input.is_action_just_pressed("camera_rotate_left")), 0))
	if !target_puppet_path.is_empty():
		if get_node_or_null(target_puppet_path) == null:
			Settings.error_handler("Cannot attach camera to the deer!")
		else:
			# Apply bonus to Y coordinate if current_camera_mode is third person
			if current_camera_mode == CameraMode.THIRD_PERSON:
				global_position = get_node(target_puppet_path).global_position + Vector3(0, 2.5, 0)
			else:
				global_position = get_node(target_puppet_path).global_position + Vector3(0, 3, 0)
	if !is_zero_approx(target_keyboard_position):
		interact("InputMove")

## Used from Godot Docs
func intersect() -> PhysicsIntersectRayResult3D:
	var space_state = get_world_3d().direct_space_state
	var mousepos = get_viewport().get_mouse_position()

	var origin = $Head/Camera3D.project_ray_origin(mousepos)
	var end = origin + $Head/Camera3D.project_ray_normal(mousepos) * RAY_LENGTH
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	
	var result: PhysicsIntersectRayResult3D = PhysicsIntersectRayResult3D.new()
	
	if space_state.intersect_ray_into(query, result):
		return result
	else:
		return null

## Used from Godot Docs
func intersect_shape(intersect_position: Vector3) -> PhysicsIntersectShapeResult3D:
	var space_state = get_world_3d().direct_space_state
	
	var shape_rid = PhysicsServer3D.sphere_shape_create()
	var radius = 3.0
	PhysicsServer3D.shape_set_data(shape_rid, radius)

	var params = PhysicsShapeQueryParameters3D.new()
	params.shape_rid = shape_rid
	params.transform = Transform3D(Basis(), intersect_position)
	params.collision_mask = 10
	
	var result: PhysicsIntersectShapeResult3D = PhysicsIntersectShapeResult3D.new()
	
	if space_state.intersect_shape_into(params, result):
		# Release the shape when done with physics queries.
		PhysicsServer3D.free_rid(shape_rid)
		return result
	else:
		# Release the shape when done with physics queries.
		PhysicsServer3D.free_rid(shape_rid)
		return null

## Main interacting function.
func interact(value: String) -> void:
	if get_node_or_null(target_puppet_path) == null:
		Settings.error_handler("Cannot attach camera to the deer!")
	elif !get_node(target_puppet_path).platform_moving:
		match value:
			"Point":
				var result: PhysicsIntersectRayResult3D = intersect()
				if result != null:
					# ray cast for moving
					if get_node_or_null(target_puppet_path) == null:
						Settings.error_handler("Cannot attach camera to the deer!")
					else:
						get_node(target_puppet_path).set_target_position(result.position)
			"Interact":
				var result: PhysicsIntersectRayResult3D = intersect()
				if result != null:
					# Shape cast for items
					var shape_result: PhysicsIntersectShapeResult3D = intersect_shape(result.position)
					if shape_result != null:
						if shape_result.get_intersection_count() > 0:
							for i in range(shape_result.get_intersection_count()):
								# Static interactable detected.
								if shape_result.get_collider(i) is InteractableStatic && shape_result.get_collider(i).global_position.distance_to(get_node(target_puppet_path).global_position) < 12.0:
									shape_result.get_collider(i).interact(get_node(target_puppet_path), result.position)
									#Use only one interactable
									break
								if shape_result.get_collider(i) is InteractableRigid && shape_result.get_collider(i).global_position.distance_to(get_node(target_puppet_path).global_position) < 12.0:
									shape_result.get_collider(i).interact(get_node(target_puppet_path))
									#Use only one interactable
									break
			"InputMove":
				if walk_timer == walk_cooldown:
					if get_node_or_null(target_puppet_path) == null:
						Settings.error_handler("Cannot attach camera to the deer!")
					else:
						get_node(target_puppet_path).set_target_position(get_node(target_puppet_path).global_position + $Waypoint.global_transform.basis.z * 2 * target_keyboard_position)
					walk_timer = 0
				else:
					walk_timer += 1
			"BodyMagic":
				for player in get_tree().get_nodes_in_group("Players"):
					if player is MovableNpc:
						if !player.is_multiplayer_authority():
							if get_node(target_puppet_path).global_position.distance_to(player.global_position) < 8.0:
								# Cast body magic
								get_node(target_puppet_path).rpc_id(int(player.name), "cast_ability", int(player.name), 1)
			"Build":
				var result: PhysicsIntersectRayResult3D = intersect()
				if result != null:
					if result.position.distance_to(get_node(target_puppet_path).global_position) < 32.0:
						get_tree().root.get_node("Main/Game/UI").building_position = result.position
						get_tree().root.get_node("Main/Game/UI/Build").show()

func rotate_player(event: InputEvent):
	# Yni: Necessary to fix annoying bug on Android, when if you rotate screen, player began to move.
	# https://kidscancode.org/godot_recipes/3.x/3d/camera_gimbal/index.html
	rotate_object_local(Vector3.UP, event.relative.x * Settings.setting_res.mouse_sensitivity * 0.05)
	var y_rotation = clamp(event.relative.y, -30, 30)
	$Head.rotate_object_local(Vector3.RIGHT, y_rotation * Settings.setting_res.mouse_sensitivity * 0.05)
	$Head.rotation_degrees.x = clamp($Head.rotation_degrees.x, -90, 0)
	$Waypoint.rotation = $Head.rotation
	#rotation.y -= event.relative.x * mouse_sensitivity * 0.05
	#rotation.x -= event.relative.y * mouse_sensitivity * 0.05
	#rotation_degrees.y = clamp(rotation_degrees.y, -90, 90)

func rotate_player_by_key(direction: Vector2i):
	var x_dir: float
	var y_dir: float
	match direction:
		Vector2i.UP:
			y_dir = 15
		Vector2i.DOWN:
			y_dir = -15
		Vector2i.LEFT:
			x_dir = -45
		Vector2i.RIGHT:
			x_dir = 45
	# Yni: Necessary to fix annoying bug on Android, when if you rotate screen, player began to move.
	# https://kidscancode.org/godot_recipes/3.x/3d/camera_gimbal/index.html
	rotate_object_local(Vector3.UP, deg_to_rad(x_dir))
	var y_rotation = clamp(y_dir, -30, 30)
	$Head.rotate_object_local(Vector3.RIGHT, deg_to_rad(y_rotation))
	$Head.rotation_degrees.x = clamp($Head.rotation_degrees.x, -90, 0)

## Automatic toggle camera mode.
func toggle_switcher():
	toggle_mode(current_camera_mode + 1 if current_camera_mode + 1 < CameraMode.SIZE else 1)

## Used when using fixed camera_mode to auto-toggle camera to camera_mode value.
## For example if CameraMode is THIRD_PERSON, camera will auto-toggled to that mode.
## Used from Hikkan.
func preset_toggle_onstart(val: CameraMode):
	call_deferred("toggle_mode", val)

## Toggle camera mode backend.
func toggle_mode(mode: int):
	if mode == 0 || mode >= CameraMode.SIZE:
		Console.print_error("Cannot specify incompatible mode", true)
	else:
		match mode:
			1:
				if camera_mode == CameraMode.UPPERLOOK || camera_mode == CameraMode.ALL:
					#$Head/SpringArm3D.collision_mask = 0
					#$Head/SpringArm3D.spring_length = 8.0
					transition = $Head/UpperLook.get_path()
					current_camera_mode = CameraMode.UPPERLOOK
				else:
					Console.print_error("camera_mode does not allow this mode", true)
			2:
				if camera_mode == CameraMode.THIRD_PERSON || camera_mode == CameraMode.ALL:
					#$Head/SpringArm3D.collision_mask = 1
					#$Head/SpringArm3D.spring_length = 2.0
					transition = $Head/ThirdPerson.get_path()
					current_camera_mode = CameraMode.THIRD_PERSON
				else:
					Console.print_error("camera_mode does not allow this mode", true)

#func _on_optimizator_body_entered(body: Node3D) -> void:
	#if body is MovableNpc:
		#body.optimizator_paused = false
#
#
#func _on_optimizator_body_exited(body: Node3D) -> void:
	#if body is MovableNpc:
		#body.optimizator_paused = true

func vocalize():
	if get_node_or_null(target_puppet_path) != null:
		get_node(target_puppet_path).rpc("vocalize")

func emote(emotion: MovableNpc.Emote):
	if get_node_or_null(target_puppet_path) != null:
		get_node(target_puppet_path).rpc("set_emote", emotion)

func get_player_abilities() -> float:
	if get_node_or_null(target_puppet_path) == null:
		return 0
	else:
		return get_node(target_puppet_path).mana

func get_player_emotions() -> MovableNpc.Emote:
	if get_node_or_null(target_puppet_path) == null:
		return MovableNpc.Emote.NONE
	else:
		return get_node(target_puppet_path).emote
