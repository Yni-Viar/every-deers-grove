extends CharacterBody3D
class_name MovableNpc
## Mostly made by Yni, licensed under MIT license.
## ------------------------------------------
## Contains third-party code from Godot demos. 
## Copyright (c) 2014-present Godot Engine contributors.
## Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.
## Licensed under MIT License.
## ------------------------------------------
## Interactable NPC. Best optimized for Humanizer - Makehuman addon for Godot.

## State machine
enum State {
	IDLE,
	WALKING,
	RUNNING,
	SPRINTING,
	SLEEPING
}

enum Emote {
	NONE,
	NOD,
	REAR, 
	KICK
}

enum Abilities {
	NONE = 0,
	MAGIC_BODY = 1
}

## Mob to spawn
@export var mob_res: String:
	set(val):
		mob_res = val
		if get_node_or_null("PlayerModels/PlayerModel") != null && mob_res != null:
			if !mob_res.is_empty():
				for child in get_node("PlayerModels/PlayerModel").get_children():
					child.queue_free()
				for i in range(-1, 2):
					for j in range(-1, 2):
						var prefab: Node3D = load(mob_res).instantiate()
						get_node("PlayerModels/PlayerModel").add_child(prefab)
						prefab.position = Vector3(1024.0 * i, 0.0, 1024.0 * j)
## Outfit to apply
@export var mob_pelt: String:
	set(val):
		mob_pelt = val
		if get_node_or_null("PlayerModels/PlayerModel") != null && mob_pelt != null:
			if get_node("PlayerModels/PlayerModel").get_child_count() > 0:
				for child in get_node("PlayerModels/PlayerModel").get_children():
					if child is CustomDeerScript:
						child.key = mob_pelt
				if get_tree().root.get_node("Main/Game").players_list.has(int(name)):
					get_tree().root.get_node("Main/Game").players_list[int(name)]["pelt"] = mob_pelt

@export var mana: float = 0.0:
	set(val):
		if val <= get_tree().root.get_node("Main").MANA_LIMIT:
			mana = val
			if get_node_or_null("PlayerModels/PlayerModel") != null && mana != null:
				if get_node("PlayerModels/PlayerModel").get_child_count() > 0:
					for child in get_node("PlayerModels/PlayerModel").get_children():
						if child is CustomDeerScript:
							child.eye_emission = mana / get_tree().root.get_node("Main").MANA_LIMIT * 2
			if get_tree().root.get_node_or_null("Main/Game/UI/ScrollContainer/HBoxContainer") != null && is_multiplayer_authority():
				get_tree().root.get_node("Main/Game/UI/ScrollContainer/HBoxContainer/Magic").disabled = false
			get_tree().root.get_node("Main/Game").rpc_id(1, "save_mana_preferences")
## Speed
@export var character_speed: float = 4.0
## Path to the skeleton. Used for LookAt IK function.
#@export var skeleton_path: NodePath
## Can the character speak
#@export var can_talk: bool = false

## Move sounds toggle
@export var move_sounds_enabled: bool = false
## Walk sounds
@export var footstep_sounds: Array[String]
## Sprint sounds
@export var sprint_sounds: Array[String]

## Dialogues.
## The structure of the array:
## [[path_to_the_dialogue, dialogue_name], ...]
## E.g. [["res://Dialogues/dlg_test.tres", "dlg_test"]]
#@export var dialogues: Array[Array]
## State machine
@export var state: State = State.SLEEPING:
	set(val):
		state = val
		if get_node_or_null("PlayerModels/PlayerModel") != null:
			if get_node("PlayerModels/PlayerModel").get_child_count() > 0:
				for child in get_node("PlayerModels/PlayerModel").get_children():
					# Procedural animation if deer
					if child is CustomDeerScript:
						child.current_state = state
					# Just switch it!
					elif child is BaseMobScript:
						child.set_state(state)

@export var emote: Emote = Emote.NONE:
	set(val):
		emote = val
		if get_node_or_null("PlayerModels/PlayerModel") != null:
			if get_node("PlayerModels/PlayerModel").get_child_count() > 0:
				for child in get_node("PlayerModels/PlayerModel").get_children():
					# Procedural animation if deer
					if child is CustomDeerScript:
						child.current_emote = emote
		if get_tree().root.get_node_or_null("Main/Game/UI/ScrollContainer/HBoxContainer") != null && is_multiplayer_authority():
			get_tree().root.get_node("Main/Game/UI/ScrollContainer/HBoxContainer/EmoteNod").disabled = true if emote != Emote.NONE else false
			get_tree().root.get_node("Main/Game/UI/ScrollContainer/HBoxContainer/EmoteRear").disabled = true if emote != Emote.NONE else false
			get_tree().root.get_node("Main/Game/UI/ScrollContainer/HBoxContainer/EmoteKick").disabled = true if emote != Emote.NONE else false

## Applies height bugfix
@export var apply_height_bugfix: bool = false
## How much the height of character will be decreased
@export var height_bugfix_amount: float = -0.04
## Is the character on moving platform (a workaround, since without this the NPC flies away)
@export var platform_moving: bool = false

## Elk sounds
const elk_sounds: Array[String] = [
	"res://Sounds/Cry/Elk/250189__hyperionn__elk-2_ccby4.ogg",
	"res://Sounds/Cry/Elk/263489__lwdickens__elk1_cc0.ogg"
]

#var deer_sounds: Array[String] = ["res://Sounds/Cry/Deer/194927__soundmary__deer_ccby4.ogg"]

var navigation_initialized: bool = false

## Just for optimization purposes
## E.g. wandering will be disabled, if npc is not visible
var visible_on_screen: bool = false

var underwater: bool = false

## Interval between re-calling target follow (only when they follow)
var follow_update_timer: float = 1.0
## A workaround, where NPC cannot cross by NavigationLink, when something with navigation will move.
var prev_offset: PackedVector3Array = [Vector3.ONE, Vector3.ONE]
## A check for bugfix height only once.
var height_bugfix_applied: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var walk_sounds = $WalkSounds as AudioStreamPlayer3D
# Begin Godot Demo code (MIT License)
#@onready var anim = $AnimationTree as AnimationTree
@onready var _nav_agent := $NavigationAgent3D as NavigationAgent3D

## YNI VIAR!!! THIS IS MUST-HAVE TO MULTIPLAYER, or your player won't be authenticated...
func _enter_tree():
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	#if anim != null:
		#anim.active = false
		#anim.advance_expression_base_node = get_path()
		#anim.active = true
	
	if is_local_authority():
		get_tree().root.get_node("Main/Game/StaticPlayer").target_puppet_path = get_path()
		NavigationServer3D.map_changed.connect(on_map_updated)
	
	
	state = State.IDLE
	

func is_local_authority() -> bool:
	return $PlayerSync.get_multiplayer_authority() == multiplayer.get_unique_id()

func _physics_process(delta: float) -> void:
	if is_local_authority():
		wrap_player_around()
		# Stop when platform is moving
		if platform_moving:
			state = State.IDLE
			if !is_on_floor():
				velocity += get_gravity() * delta
			move_and_slide()
			return
		
		if _nav_agent.is_navigation_finished():
			if state != State.IDLE:
				# Strange bug fix (where NPC was always had standing animation (even when moving))
				if global_position.distance_to(_nav_agent.get_final_position()) <= 1:
					state = State.IDLE
			return
		
			
		
		var next_position := _nav_agent.get_next_path_position()
		var offset := next_position - global_position
		if !offset.is_equal_approx(prev_offset[1]) && !offset.is_equal_approx(prev_offset[0]):
			global_position = global_position.move_toward(next_position, delta * character_speed)
			look_at(global_position + Vector3(offset.x, 0, offset.z), Vector3.UP)
		else:
			state = State.IDLE
		
		prev_offset[1] = prev_offset[0]
		prev_offset[0] = offset

func set_target_position(target_position: Vector3, hold: bool = false) -> void:
	if is_local_authority():
		if global_position.distance_to(target_position) > 12.0:
			character_speed = 22.5
		else:
			character_speed = lerp(4.0, 22.5, global_position.distance_to(target_position) / 12.0)
		_nav_agent.set_target_position(target_position)
		# Change state
		if character_speed > 20:
			state = State.SPRINTING
		elif character_speed > 10:
			state = State.RUNNING
		else:
			state = State.WALKING
	if apply_height_bugfix && !height_bugfix_applied:
		$Armature.position.y = height_bugfix_amount

# End Godot Demo code (MIT License)

## MUST be called by moving platform when starts or ends moving.
func on_moving_platform(start: bool):
	platform_moving = start

## Make footstep sounds audible to all.
func play_footstep_sound(sprinting: bool):
	if move_sounds_enabled:
		if sprinting:
			if sprint_sounds.size() == 0:
				walk_sounds.stream = load(footstep_sounds[rng.randi_range(0, footstep_sounds.size() - 1)])
			else:
				walk_sounds.stream = load(sprint_sounds[rng.randi_range(0, sprint_sounds.size() - 1)])
			walk_sounds.play()
		else:
			walk_sounds.stream = load(footstep_sounds[rng.randi_range(0, footstep_sounds.size() - 1)])
			walk_sounds.play()

func _on_optimizator_screen_entered() -> void:
	visible_on_screen = true


func _on_optimizator_screen_exited() -> void:
	visible_on_screen = false

func on_map_updated(map: RID):
	navigation_initialized = true
	NavigationServer3D.map_changed.disconnect(on_map_updated)

## Cast magic
@rpc("any_peer", "call_local")
func cast_ability(id: int, ability: Abilities) -> void:
	match ability:
		Abilities.MAGIC_BODY:
			if mana < 1:
				return
			if get_tree().root.get_node_or_null("Main/Game/Players/" + str(id) + "/PlayerModels/PlayerModel") != null && get_node_or_null("PlayerModels/PlayerModel") != null:
				if get_tree().root.get_node_or_null("Main/Game/Players/" + str(id) + "/PlayerModels/PlayerModel").get_child_count() > 0 && get_node("PlayerModels/PlayerModel").get_child_count() > 0:
					# Wait for the first animation
					rpc("cast_ability_effect", id, ability)
					await get_tree().create_timer(1.0).timeout
					# Getting opponent's outfits
					var available_outfits: Array[String] = get_tree().root.get_node("Main/Game/Players/" + str(id) + "/PlayerModels/PlayerModel").get_child(0).custom_body_materials.keys()
					#Cast it!
					get_tree().root.get_node("Main/Game/Players/" + str(id)).mob_pelt = available_outfits[rng.randi_range(0, available_outfits.size() - 1)]
					rpc_id(multiplayer.get_remote_sender_id(), "set_mana", mana - 1.0)

@rpc("any_peer", "call_local")
func cast_ability_effect(id: int, ability: Abilities) -> void:
	match ability:
		Abilities.MAGIC_BODY:
			# First animation
			for my_child in get_node("PlayerModels/PlayerModel").get_children():
				if my_child is CustomDeerScript:
					my_child.set_custom_state("MagicSpell")
			await get_tree().create_timer(1.0).timeout
			for other_child in get_tree().root.get_node("Main/Game/Players/" + str(id) + "/PlayerModels/PlayerModel").get_children():
				if other_child is CustomDeerScript:
					other_child.set_custom_state("MagicSpell")

func wrap_player_around() -> void:
	if global_position.x > 512.0:
		global_position.x -= 1024.0
	elif global_position.x < -512.0:
		global_position.x += 1024.0
	if global_position.y < -12.0 && !underwater:
		$InteractSound.stream = load("res://Sounds/Generic/9508__petenice__splash.ogg")
		$InteractSound.play()
		underwater = true
	elif global_position.y > -12.0 && underwater:
		underwater = false
	if global_position.z > 512.0:
		global_position.z -= 1024.0
	elif global_position.z < -512.0:
		global_position.z += 1024.0

@rpc("any_peer", "call_local")
func vocalize() -> void:
	match mob_res:
		"res://Mobs/MobPrefabs/Elk_m.tscn":
			$InteractSound.stream = load("res://Sounds/Cry/Deer/194927__soundmary__deer_ccby4.ogg")
			$InteractSound.play()
		"res://Mobs/MobPrefabs/Doe_m.tscn":
			# This sound swap is by design
			$InteractSound.stream = load(elk_sounds[rng.randi_range(0, elk_sounds.size() - 1)])
			$InteractSound.play()

@rpc("any_peer", "call_local")
func clear_magic() -> void:
	mob_pelt = "default"

@rpc("any_peer", "call_local")
func set_emote(emotion: Emote) -> void:
	emote = emotion

@rpc("any_peer", "call_local")
func set_mana(mana_amount: float) -> void:
	mana = mana_amount

@rpc("any_peer", "call_local")
func try_building(pos: Vector3i, rot_y: float, item_id: int) -> void:
	if mana < 3.5:
		return
	get_tree().root.get_node("Main/Game/BuildingController").rpc("creation", pos, rot_y, item_id)
	rpc_id(multiplayer.get_remote_sender_id(), "set_mana", mana - 3.5)

@rpc("any_peer", "call_local")
func try_destructing(pos: Vector3i) -> void:
	if mana < 2.5:
		return
	get_tree().root.get_node("Main/Game/BuildingController").rpc("destruction", pos)
	rpc_id(multiplayer.get_remote_sender_id(), "set_mana", mana - 2.5)

@rpc("any_peer", "call_local")
func become_human_for_little() -> void:
	var prev_mob_res: String = mob_res
	mob_res = "res://Mobs/MobPrefabs/StylizedWoman_OWN/woman.tscn"
	await get_tree().create_timer(60.0).timeout
	mob_res = prev_mob_res
