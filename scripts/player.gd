class_name Player extends Control

## Emitted when the role for this player get assigned for the first time
signal role_assigned

## resource file for handling game state related things between different systems
var game_state_res: GameStateRes = preload("uid://bavuvv0lduled")

@warning_ignore("int_as_enum_without_match")
## The role of this player (-1 if it's unassigned)
@export var role: Global.Roles = -1 as Global.Roles:
	set(value):
		if role == -1:
			role_assigned.emit()
		role = value
@export_group("Eat Vote")
## Roles that can't get voted for in werewolves's eat vote (eg. Werewolves can't vote other werewolves)
@export var eat_vote_exception_roles: Array[Global.Roles]
## Roles that are allowed to vote in werewolves' eat vote
@export var eat_vote_allowed_roles: Array[Global.Roles]

## Last voted id from this player
var voted_id: int = -1
## Id of this specific player
var my_id: int
## doctor's last healed player
var doctor_healed_id: int = -1

func _ready() -> void:
	my_id = multiplayer.get_unique_id()
	

func night_logic() -> void:
	# assign the role if it's not assigned yet
	if role == -1:
		role = Global.main.player_datas[my_id][Global.PlayerDataType.ROLE]
	role_match_to_night_logic()

## Day logic for all players(Called from the Day scene)
func day_logic() -> void:
	# wait till all allowed players have voted and get the final voting result
	var all_players_voted: bool = false
	while !all_players_voted:
		await get_tree().create_timer(0.05).timeout
		var skip_while_loop: bool = false
		for id in Global.main.player_datas.keys():
			if !Global.synced_vars.voted_ids.has(id) and Global.main.player_datas[id][Global.PlayerDataType.ISALIVE]:
				skip_while_loop = true
				break
		if skip_while_loop:
			continue
		all_players_voted = true
	Global.synced_vars.all_players_voted.rpc_id(1, false)
	voted_id = -1
	return

## Call specific Logic function for each role
func role_match_to_night_logic() -> void:
	# if not alive
	if !Global.main.player_datas[my_id][Global.PlayerDataType.ISALIVE]:
		villager_night_logic()
		return
	# if alive
	match role:
		Global.Roles.VILLAGER:
			villager_night_logic()
		Global.Roles.WEREWOLF:
			werewolf_night_logic()
		Global.Roles.SEER:
			seer_night_logic()
		Global.Roles.DOCTOR:
			doctor_night_logic()
		_:
			villager_night_logic()
# todo: Update this whenever new role is added


## Logic code for villager role at night
func villager_night_logic() -> void:
	Global.synced_vars.on_player_ready(my_id)
	Global.main.current_game_scene.show_wait_screen()

## Logic code for werewolf role at night
func werewolf_night_logic() -> void:
	if game_state_res.day_num == 0:
		Global.synced_vars.on_player_ready(my_id)
		Global.main.current_game_scene.show_wait_screen()
		return
	
	# get all ids of players who are allowed for eat vote
	var voting_allowed_ids: Array[int]
	for id in Global.main.player_datas.keys():
		if Global.main.player_datas[id][Global.PlayerDataType.ROLE] in eat_vote_allowed_roles and Global.main.player_datas[id][Global.PlayerDataType.ISALIVE]:
			voting_allowed_ids.append(id)
	
	# display vote screen
	var vote_screen: VoteScreen = await SceneManager.load_scene("uid://b1v1nbrpjskxw")
	vote_screen.exception_roles = eat_vote_exception_roles
	add_child(vote_screen)
	vote_screen.vote_label.text = "Vote who to eat:"
	vote_screen.visible = true
	
	# wait till this player has voted and sync the vote for all players
	voted_id = await vote_screen.voted
	Global.synced_vars.voted.rpc_id(1, my_id, voted_id)
	await MyTweener.fade_out(vote_screen, 0.5).finished
	vote_screen.visible = false
	vote_screen.queue_free()
	Global.main.current_game_scene.show_wait_screen()
	
	# wait till all allowed players have voted and get the final voting result
	var all_players_voted: bool = false
	while !all_players_voted:
		await get_tree().create_timer(0.05).timeout
		var skip_while_loop: bool = false
		for id in voting_allowed_ids:
			if !Global.synced_vars.voted_ids.has(id) and Global.main.player_datas[my_id][Global.PlayerDataType.ISALIVE]:
				skip_while_loop = true
				break
		if skip_while_loop:
			continue
		all_players_voted = true
	Global.synced_vars.all_players_voted.rpc_id(1)
	voted_id = -1
	await get_tree().create_timer(1).timeout
	Global.synced_vars.on_player_ready(my_id)


func doctor_night_logic() -> void:
	# display vote screen
	var vote_screen: VoteScreen = await SceneManager.load_scene("uid://b1v1nbrpjskxw")
	vote_screen.show_self = true
	if doctor_healed_id != -1:
		vote_screen.exception_id = doctor_healed_id
	add_child(vote_screen)
	vote_screen.vote_label.text = "Choose who to heal:"
	vote_screen.vote_btn_text = "Choose"
	vote_screen.visible = true
	
	# wait till this player has voted and sync the vote for all players
	voted_id = await vote_screen.voted
	Global.synced_vars.doctor_voted.rpc_id(1, voted_id)
	await MyTweener.bounce_out(vote_screen, 0.5).finished
	vote_screen.visible = false
	vote_screen.queue_free()
	doctor_healed_id = voted_id
	Global.main.current_game_scene.show_wait_screen()
	
	voted_id = -1
	await get_tree().create_timer(1).timeout
	Global.synced_vars.on_player_ready(my_id)


func seer_night_logic() -> void:
	# display vote screen
	var vote_screen: VoteScreen = await SceneManager.load_scene("uid://b1v1nbrpjskxw")
	vote_screen.show_self = false
	add_child(vote_screen)
	vote_screen.vote_label.text = "Choose who to see:"
	vote_screen.vote_btn_text = "Choose"
	vote_screen.visible = true
	
	# wait till this player has voted
	voted_id = await vote_screen.voted
	await MyTweener.bounce_out(vote_screen, 0.5).finished
	vote_screen.visible = false
	vote_screen.queue_free()
	Global.main.current_game_scene.show_wait_screen()
	
	# Show the information
	var info_screen: PlayerInfoScreen = await SceneManager.load_scene("uid://cp76as5bmf1ox")
	if Global.main.player_datas[voted_id][Global.PlayerDataType.TEAM] == Global.Team.VILLAGERS:
		info_screen.info_label.text = Global.main.player_datas[voted_id][Global.PlayerDataType.NAME] + " is on your team."
	else:
		info_screen.info_label.text = Global.main.player_datas[voted_id][Global.PlayerDataType.NAME] + " is NOT on your team."
	info_screen.players_to_show.append(voted_id)
	add_child(info_screen)
	info_screen.show_player_cards()
	await MyTweener.bounce_in(info_screen, 0.5).finished
	await get_tree().create_timer(2).timeout
	await MyTweener.bounce_out(info_screen, 0.5).finished
	info_screen.queue_free()
	
	voted_id = -1
	await get_tree().create_timer(1).timeout
	Global.synced_vars.on_player_ready(my_id)
