class_name Night extends GameState

@export var role_reveal: Control
@export var intro_label: Label ## Label for intro text
@export var role_label: Label
@export var description: Label
@export var night_screen: Control

var player: Player
var my_id: int

func _ready() -> void:
	my_id = multiplayer.get_unique_id()
	set_multiplayer_authority(my_id)
	
	# Show night screen
	night_screen.visible = true
	await MyTweener.bounce_in(night_screen, 0.5).finished
	await get_tree().create_timer(1).timeout
	await MyTweener.bounce_out(night_screen, 0.5).finished
	night_screen.visible = false
	
	if game_state_res.day_num == 0:
		edit_text()
		player = await SceneManager.load_scene("uid://3cfiqu1qp800")
		Global.player = player
		await reveal_role()
		Global.main.add_child(player)
	
	Global.player.night_logic()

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
			description.text = "Each night, you can see if a player is on your team or not.\n\nYou win when all the werewolves got voted out during day time."
		Global.Roles.DOCTOR:
			intro_label.text = "You are a Doctor"
			role_label.text = "Doctor"
			description.text = "You can heal one player including yourself each night but can't heal the same player for 2 nights.\n\nYou win when all the werewolves got voted out during day time."
		Global.Roles.TANNER:
			intro_label.text = "You are a Tanner"
			role_label.text = "Tanner"
			description.text = "You hate your job so much that you wanna kicked out of the village.\n\nYou only win when you got voted out during day time."

# todo: Update this whenever adding new role
