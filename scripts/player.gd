class_name Player extends Control

## Emitted when the role for this player get assigned for the first time
signal role_assigned

## resource file for handling game state related things between different systems
const GAME_STATE_RES: GameStateRes = preload("uid://bavuvv0lduled")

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

func _ready() -> void:
	my_id = multiplayer.get_unique_id()
	# wait till the role is assigned if it's not assigned yet
	if role == -1:
		role = Global.main.player_datas[my_id][Global.PlayerDataType.ROLE]
	role_match_to_logic()

## Call specific Logic function for each role
func role_match_to_logic() -> void:
	match role:
		Global.Roles.VILLAGER:
			villager_night_logic()
		Global.Roles.WEREWOLF:
			werewolf_night_logic()
		Global.Roles.SEER:
			pass
		Global.Roles.DOCTOR:
			pass
		Global.Roles.TANNER:
			pass

## Logic code for villager role at night
func villager_night_logic() -> void:
	Global.synced_vars.on_player_ready(my_id)
	Global.main.current_game_scene.show_wait_screen()

## Logic code for werewolf role at night
func werewolf_night_logic() -> void:
	if GAME_STATE_RES.day_num == 0:
		Global.synced_vars.on_player_ready(my_id)
		Global.main.current_game_scene.show_wait_screen()
		return
	
	# get all ids of players who are allowed for eat vote
	var voting_allowed_ids: Array[int]
	for id in Global.main.player_datas.keys():
		if Global.main.player_datas[id][Global.PlayerDataType.ROLE] in eat_vote_allowed_roles:
			voting_allowed_ids.append(id)
	
	# display vote screen
	var vote_screen: VoteScreen = await SceneManager.load_scene("uid://b1v1nbrpjskxw")
	vote_screen.exception_roles = eat_vote_exception_roles
	add_child(vote_screen)
	vote_screen.vote_label.text = "Vote who to eat:"
	
	# wait till this player has voted and sync the vote for all players
	await vote_screen.voted
	voted_id = vote_screen.current_selected_id
	Global.synced_vars.voted.rpc_id(1, my_id, voted_id)
	MyTweener.fade_out(vote_screen, 0.5)
	vote_screen.visible = false
	vote_screen.queue_free()
	Global.main.current_game_scene.show_wait_screen()
	
	# wait till all allowed players have voted and get the final voting result
	var all_players_voted: bool = false
	while !all_players_voted:
		await get_tree().create_timer(0.05).timeout
		var skip_while_loop: bool = false
		for id in voting_allowed_ids:
			if !Global.synced_vars.voted_ids.has(id):
				skip_while_loop = true
				break
		if skip_while_loop:
			continue
		all_players_voted = true
	Global.synced_vars.all_players_voted.rpc_id(1)
	voted_id = -1
	Global.synced_vars.on_player_ready(my_id)
