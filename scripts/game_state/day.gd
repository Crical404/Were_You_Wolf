class_name Day extends GameState

@export var vote_screen: VoteScreen
@export var dead_announce_screen: Control
@export var dead_announce_label: Label
@export var dead_player_card_container: HBoxContainer
@export var game_over_screen: Control
@export var game_over_label: Label
@export var game_over_message: Label
@export var day_screen: Control

var my_id: int

func _ready() -> void:
	Global.start_day.connect(start_day)
	my_id = multiplayer.get_unique_id()

func start_day() -> void:
	# Show day screen
	day_screen.visible = true
	await MyTweener.bounce_in(day_screen, 0.5).finished
	await get_tree().create_timer(1).timeout
	await MyTweener.bounce_out(day_screen, 0.5).finished
	day_screen.visible = false
	
	# Show dead players informations
	var dead_players: Array[int]
	for id in Global.main.player_datas.keys():
		if !Global.main.player_datas[id][Global.PlayerDataType.ISALIVE]:
			if !game_state_res.known_dead_players.has(id):
				dead_players.append(id)
				game_state_res.known_dead_players.append(id)
	if !dead_players.is_empty():
		var dead_names: Array[String]
		for id in dead_players:
			var player_card: PlayerCard = await SceneManager.load_scene("uid://0sgy4uiltiu7")
			player_card.name = str(id)
			dead_player_card_container.add_child(player_card)
			dead_names.append(Global.main.player_datas[id][Global.PlayerDataType.NAME])
		var final_names_string: String = Global.format_names_array(dead_names)
		dead_announce_label.text = final_names_string + " died last night."
		dead_announce_screen.visible = true
		await MyTweener.bounce_in(dead_announce_screen, 1).finished
		await get_tree().create_timer(2).timeout
		await MyTweener.bounce_out(dead_announce_screen, 1).finished
		dead_announce_screen.visible = false
	else:
		dead_announce_label.text = "No one died last night."
		dead_announce_screen.visible = true
		await MyTweener.bounce_in(dead_announce_screen, 1).finished
		await get_tree().create_timer(2).timeout
		await MyTweener.bounce_out(dead_announce_screen, 1).finished
		dead_announce_screen.visible = false
	
	# if game is over, do nothing else
	if Global.synced_vars.winning_team != Global.Team.NONE or !Global.synced_vars.winning_ids.is_empty():
		check_win_or_not()
		return
	
	# do nothing when dead
	if !Global.main.player_datas[my_id][Global.PlayerDataType.ISALIVE]:
		show_wait_screen()
		Global.synced_vars.on_player_ready(my_id)
		return
	
	# Voting logic
	# wait till this player has voted and sync the vote for all players
	vote_screen.visible = true
	Global.player.voted_id = await vote_screen.voted
	Global.synced_vars.voted.rpc_id(1, my_id, Global.player.voted_id)
	await MyTweener.fade_out(vote_screen, 0.5).finished
	vote_screen.visible = false
	vote_screen.queue_free()
	Global.main.current_game_scene.show_wait_screen()
	# wait till everyone voted
	await Global.player.day_logic()
	
	# display voting result
	await get_tree().create_timer(1).timeout
	var children := dead_player_card_container.get_children()
	for child in children:
		child.queue_free()
	await MyTweener.bounce_out(wait_screen, 0.5).finished
	wait_screen.visible = false
	if Global.synced_vars.final_voted_id == -1:
		dead_announce_label.text = "No one got voted out."
	else:
		if Global.main.player_datas[Global.synced_vars.final_voted_id][Global.PlayerDataType.ROLE] == Global.Roles.WEREWOLF:
			dead_announce_label.text = Global.main.player_datas[Global.synced_vars.final_voted_id][Global.PlayerDataType.NAME] + " was a werewolf."
		else:
			dead_announce_label.text = Global.main.player_datas[Global.synced_vars.final_voted_id][Global.PlayerDataType.NAME] + " was NOT a werewolf."
		var player_card: PlayerCard = await SceneManager.load_scene("uid://0sgy4uiltiu7")
		player_card.name = str(Global.synced_vars.final_voted_id)
		dead_player_card_container.add_child(player_card)
		game_state_res.known_dead_players.append(Global.synced_vars.final_voted_id)
	dead_announce_screen.visible = true
	await MyTweener.bounce_in(dead_announce_screen, 1).finished
	await get_tree().create_timer(2).timeout
	await MyTweener.bounce_out(dead_announce_screen, 1).finished
	dead_announce_screen.visible = false
	
	# Player is ready for next stage of the game
	await get_tree().create_timer(0.5).timeout
	Global.synced_vars.on_player_ready(my_id)

@rpc("any_peer", "call_local", "reliable", 5)
## Check if this player has won or not when the game is over
func check_win_or_not() -> void:
	var won: bool = Global.synced_vars.winning_ids.has(my_id)
	if Global.main.player_datas[my_id][Global.PlayerDataType.TEAM] == Global.synced_vars.winning_team:
		won = true
	show_game_over_screen(won)

## Runs when the game is over with 'won' as true if this player has won
func show_game_over_screen(won: bool) -> void:
	print("Game is over.")
	await MyTweener.bounce_out(wait_screen, 0.5).finished
	wait_screen.visible = false
	game_over_screen.visible = true
	MyTweener.bounce_in(game_over_screen, 0.5)
	if won:
		print(Global.main.player_datas[my_id][Global.PlayerDataType.NAME], " has won the game.")
		game_over_label.text = "You won!"
		if Global.main.player_datas[my_id][Global.PlayerDataType.TEAM] == Global.Team.VILLAGERS:
			game_over_message.text = Global.win_texts[Global.Roles.VILLAGER]
		elif Global.main.player_datas[my_id][Global.PlayerDataType.TEAM] == Global.Team.WEREWOLVES:
			game_over_message.text = Global.win_texts[Global.Roles.WEREWOLF]
		else:
			game_over_message.text = Global.win_texts[Global.main.player_datas[my_id][Global.PlayerDataType.ROLE]]
	else:
		game_over_label.text = "You lose."
		var winning_role: Global.Roles
		match Global.synced_vars.winning_team:
			Global.Team.VILLAGERS:
				winning_role = Global.Roles.VILLAGER
			Global.Team.WEREWOLVES:
				winning_role = Global.Roles.WEREWOLF
			_:
				if Global.synced_vars.winning_ids.is_empty(): return
				var winning_id: int = Global.synced_vars.winning_ids[0]
				winning_role = Global.main.player_datas[winning_id][Global.PlayerDataType.ROLE]
		game_over_message.text = Global.lose_texts[winning_role]
	
	# Return to lobby
	if !multiplayer.is_server(): 
		await get_tree().create_timer(4).timeout
		MyTweener.bounce_out(game_over_screen, 0.5)
		return
	# If server,
	await get_tree().create_timer(5).timeout
	await MyTweener.bounce_out(game_over_screen, 0.5).finished
	game_state_res.reset()
	Global.synced_vars.reset()
	for id in Global.main.player_datas.keys():
		var player_data := Global.main.player_datas[id]
		player_data[Global.PlayerDataType.ISALIVE] = true
		Global.main.player_datas[id] = player_data.duplicate_deep()
	Global.main.game_to_menu.rpc()
	
