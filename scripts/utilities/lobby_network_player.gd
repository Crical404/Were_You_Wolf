class_name PlayerCard extends Control

@export var name_label: Label

# NEXT: Implement some sort of profile system and show it accordingly

func _ready() -> void:
	while !Global.main.player_datas.has(name.to_int()):
		await get_tree().create_timer(0.1).timeout
	name_label.text = Global.main.player_datas[name.to_int()][Global.PlayerDataType.NAME]
