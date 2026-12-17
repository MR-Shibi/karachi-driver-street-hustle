extends Node3D

func _ready():
	var label = Label.new()
	label.text = "Mind The Van   /   Karachi"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(label)
	print("Mind The Van startup OK")
