extends RichTextLabel

const ATTRIBUTION: String = """Every deer's grove
---

A multiplayer deer game.

---

Made by Yni Viar
Licensed under GPLv3

---

Fish doe skin is a derivative work (and a commission)
upon Vixie/xx art.
(c) Yni Viar, Vixie/xx
Licensed under CC-BY-SA 4.0

---

Third-party components

---

Godot Engine
(c) Godot Engine contributors
Licensed under MIT License

---

Camera Gimbal
(c) kidscancode
Licensed under MIT License

---

Parts of an island generation
(c) GDQuest
Licensed under MIT License

---

Foliage shader
(c) Godot Docs contributors
Licensed under CC-BY 3.0

---

Elk and doe 3D models
(c) WildMesh 3D
(https://sketchfab.com/WildMesh_3D)
Licensed under CC-BY-4.0
Elk model was modified by Yni.

---

Deer sound by soundmary
One of the elk sounds by hyperionn
Licensed under CC-BY 4.0

---

Godot low-end foliage shader
Copyright (c) 2022 FaRu85
Licensed under MIT License

---

Godot free-camera mode
Copyright 2020 Adam Viola
Licensed under MIT License

---
"""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	text = ATTRIBUTION


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
