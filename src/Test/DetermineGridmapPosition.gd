@tool
extends EditorScript


# Called when the script is executed (using File -> Run in Script Editor).
func _run() -> void:
	var test: Basis = Basis(Vector3.UP, 0)
	print(test.x, test.y, test.z) #0
	test = Basis(Vector3.UP, PI / 2)
	print(test.x, test.y, test.z) #22
	test = Basis(Vector3.UP, PI)
	print(test.x, test.y, test.z) #10
	test = Basis(Vector3.UP, PI + PI / 2)
	print(test.x, test.y, test.z) #16
