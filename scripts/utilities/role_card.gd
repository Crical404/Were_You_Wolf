@tool
class_name RoleCard extends Control

@export var name_label: Label
@export var label_text: String:
	set(value):
		label_text = value
		if name_label:
			name_label.text = value

func _ready() -> void:
	name_label.text = label_text
