class_name Night extends GameState

@export var role_reveal: Control
@export var intro_label: Label ## Label for intro text
@export var role_label: Label
@export var description: Label

var player: Player
var my_id: int

func _ready() -> void:
	my_id = multiplayer.get_unique_id()
	set_multiplayer_authority(my_id)
	
	if GAME_STATE_RES.day_num == 0:
		edit_text()
		player = await SceneManager.load_scene("uid://3cfiqu1qp800")
		await reveal_role()
		Global.main.add_child(player)

func reveal_role() -> void:
	role_reveal.get_child(0).visible = true
	await MyTweener.fade_in(role_reveal.get_child(0), 1.5).finished
	await get_tree().create_timer(1).timeout
	await MyTweener.fade_out(role_reveal.get_child(0), 1.5).finished
	role_reveal.get_child(0).visible = false
	role_reveal.get_child(1).visible = true
	await MyTweener.fade_in(role_reveal.get_child(1), 1.5).finished
	await get_tree().create_timer(3).timeout
	await MyTweener.fade_out(role_reveal.get_child(1), 1.5).finished
	role_reveal.get_child(1).visible = false
	return

func edit_text() -> void:
	match Global.main.player_datas[my_id][Global.PlayerDataType.ROLE]:
		Global.Roles.VILLAGER:
			intro_label.text = tr("VILLAGER_INTRO")
			role_label.text = "Villager"
			description.text = tr("VILLAGER_DESCRIPTION")
		Global.Roles.WEREWOLF:
			intro_label.text = tr("WEREWOLF_INTRO")
			role_label.text = "Werewolf"
			description.text = tr("WEREWOLF_DESCRIPTION")
		Global.Roles.SEER:
			intro_label.text = "You are a Seer"
			role_label.text = "Seer"
			description.text = "You can see the role of one player each night.\n\nYou win when all the werewolves got voted out during day time."
