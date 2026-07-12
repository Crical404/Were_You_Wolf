class_name RoleCount extends HBoxContainer

signal role_count_changed(value: int)

@export var role: Global.Roles
@export var plus_btn: Button
@export var minus_btn: Button
@export var count_label: Label

var current_count: int = 0:
	set(value):
		current_count = value
		if current_count <= 0:
			current_count = 0
			minus_btn.disabled = true
		elif role != Global.Roles.VILLAGER:
			minus_btn.disabled = false
		count_label.text = str(current_count)
		role_count_changed.emit(current_count)

func _ready() -> void:
	plus_btn.pressed.connect(on_plus_btn)
	minus_btn.pressed.connect(on_minus_btn)
	await get_tree().process_frame
	Global.main.role_count_nodes.append(self)
	Global.main.role_count_nodes = Global.main.role_count_nodes # to run setter func
	current_count = Global.main.roles_count[role]

func on_plus_btn() -> void:
	current_count += 1

func on_minus_btn() -> void:
	current_count -= 1

# todo: add new node whenever adding new role
