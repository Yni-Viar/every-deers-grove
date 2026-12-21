extends Node3D
class_name BuildingController

var is_loading: bool = true
@export var used_cells: Dictionary[Transform3D, int] = {}:
	set(val):
		used_cells = val

@rpc("any_peer", "call_local")
func sync_properties(cells: Dictionary[Transform3D, int]) -> void:
	replicate(cells)

# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
#	pass
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass

@rpc("any_peer", "call_local")
func replicate(cells: Dictionary[Transform3D, int]) -> void:
	for cell in cells:
		creation(cell.origin, cell.basis.get_euler().y, cells[cell])
	is_loading = false

@rpc("any_peer", "call_local")
func creation(pos: Vector3i, rot_y: float, item_id: int) -> void:
	used_cells[Transform3D(Basis(Vector3.UP, rot_y), pos)] = item_id
	if is_zero_approx(rot_y): #0 degrees
		$GridMap.set_cell_item(pos, item_id, 0)
	elif is_equal_approx(rot_y, PI / 2): #90 degrees
		$GridMap.set_cell_item(pos, item_id, 22)
	elif is_equal_approx(rot_y, PI): #180 degrees
		$GridMap.set_cell_item(pos, item_id, 10)
	elif is_equal_approx(rot_y, PI + PI / 2): #270 degrees
		$GridMap.set_cell_item(pos, item_id, 16)
	if multiplayer.is_server() && !is_loading:
		# Eternity effect - it eats all buildings after 12 hours
		await get_tree().create_timer(43200.0).timeout
		rpc("destruction", pos)

@rpc("any_peer", "call_local")
func destruction(pos: Vector3i):
	for cell in used_cells:
		if transform.origin.is_equal_approx(pos):
			used_cells.erase(cell)
			$GridMap.set_cell_item(pos, -1)


func _on_multiplayer_synchronizer_delta_synchronized() -> void:
	pass # Replace with function body.
