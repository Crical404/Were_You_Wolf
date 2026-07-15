class_name Main extends Node

signal player_count_changed(value: int)

## The resource between different systems for handling game state
var game_state_res: GameStateRes = preload("uid://bavuvv0lduled")

## The dictionary of player Id currently playing and their data
@export var player_datas: Dictionary[int, Dictionary]
@export var game_container: Node

## the game scene that is running currently (this is menu when the game hasn't started)
var current_game_scene: GameState
## The name of this player
var player_name: String = "player"
## The player data dictionary to assign it to player datas (eg. Global.PlayerDataType.NAME: "name")
var player_data: Dictionary[Global.PlayerDataType, Variant]
## Number of players currently in game (update along with player_datas)
var player_count: int = 1:
	set(value):
		player_count = value
		player_count_changed.emit(player_count)

## The array of RoleCounts to calculate roles
var role_count_nodes: Array[RoleCount]:
	set(value):
		role_count_nodes = value
		role_count_nodes.back().role_count_changed.connect(on_role_count_changed.bind(role_count_nodes.back().role))
## The selected roles for this specific game to assign the players randomly
var roles_in_this_game: Array[Global.Roles]
## The numbers of roles with Role as keys and number as values
var roles_count: Dictionary[Global.Roles, int]

func _ready() -> void:
	# todo: make setting for prefered language
	TranslationServer.set_locale("en")
	Global.main = self
	player_datas.clear()
	current_game_scene = null
	multiplayer.peer_connected.connect(on_peer_connected)
	multiplayer.connected_to_server.connect(on_connected_to_server)
	Global.new_name_submitted.connect(name_set)
	Global.player_ready.connect(on_player_ready)
	initialize_roles_count()

## Prepare roles_count dictionary
func initialize_roles_count() -> void:
	roles_count[Global.Roles.VILLAGER] = 0
	roles_count[Global.Roles.WEREWOLF] = 0
	roles_count[Global.Roles.DOCTOR] = 0
	roles_count[Global.Roles.TANNER] = 0
	roles_count[Global.Roles.SEER] = 0
# todo: add new initializer for every new role

## Runs on server when new peer is connected to sync player ids for all clients
func on_peer_connected(id: int) -> void:
	if (!multiplayer.is_server()): return
	# Only server will run the code below
	if (id == 1):
		player_data.clear()
		player_data[Global.PlayerDataType.NAME] = player_name
		player_data[Global.PlayerDataType.ISALIVE] = true
		player_datas[id] = player_data.duplicate_deep()

## Runs on clients when connected to server to sync player ids for all clients
func on_connected_to_server() -> void:
	player_data.clear()
	player_data[Global.PlayerDataType.NAME] = player_name
	player_data[Global.PlayerDataType.ISALIVE] = true
	sync_player_datas.rpc_id(1, multiplayer.get_unique_id(), player_data.duplicate_deep())

## Sync player ids for all clients by calling from peers to server
@rpc("any_peer", "call_local", "reliable", 1)
func sync_player_datas(id: int, data: Dictionary[Global.PlayerDataType, Variant]) -> void:
	if !multiplayer.is_server(): return
	# Only server will run the code below
	player_datas[id] = data.duplicate_deep()
	player_count += 1
	if player_count == 4:
		initial_roles_count()
	elif player_count > 4:
		for role_count_node in role_count_nodes:
			if role_count_node.role == Global.Roles.VILLAGER:
				role_count_node.current_count += 1

## Runs when the player set their name with line edit
func name_set(new_name: String) -> void:
	player_name = new_name
	#todo: save the name between sessions and display it in the line edit

## To go to lobby menu from the game
@rpc("authority", "call_local", "reliable", 2)
func game_to_menu() -> void:
	role_count_nodes.clear()
	var menu: Menu = await SceneManager.load_scene("uid://d4tmtowq44od")
	game_container.add_child(menu)
	await get_tree().process_frame
	menu.lobby_menu_toggle()
	
	if multiplayer.is_server():
		current_game_scene.queue_free()
		current_game_scene = null
		NetworkHandler.prepare_host()
		await get_tree().create_timer(0.5).timeout
		for player in player_datas.keys():
			Global.player_joined_lobby.emit(player)

## To go to game from the lobby (called when play btn is pressed from main_menu script)
@rpc("authority", "call_local", "reliable", 2)
func menu_to_game() -> void:
	if !multiplayer.is_server():
		game_state_res.reset()
		var c_nodes := game_container.get_children()
		for node in c_nodes:
			if node is Menu:
				node.queue_free()
				break
		return
	
	randomize_roles()
	game_state_res.reset()
	current_game_scene = await SceneManager.load_scene("uid://chqqd7u8uj125")
	Global.game_started.emit()
	var nodes := game_container.get_children()
	for node in nodes:
		if node is Menu:
			node.queue_free()
			break
	game_container.add_child(current_game_scene)

func _on_game_container_child_entered_tree(node: Node) -> void:
	if node is GameState:
		current_game_scene = node

## Assign a random role for each player in the game
func randomize_roles() -> void:
	if !multiplayer.is_server(): return
	
	# Prepare roles_in_this_game 6
	roles_in_this_game.clear()
	for role in roles_count.keys():
		for i in range(roles_count[role]):
			roles_in_this_game.append(role)
	
	var all_players_ids: Array[int] = player_datas.keys()
	var roles := roles_in_this_game
	
	while roles.size() < all_players_ids.size():
		roles.append(Global.Roles.VILLAGER)
	# choose a random player for each role in the array
	for role in roles:
		var rand: int = randi_range(0, all_players_ids.size()-1)
		var id: int = all_players_ids.pop_at(rand)
		player_data = player_datas[id]
		player_data[Global.PlayerDataType.ROLE] = role
		player_data[Global.PlayerDataType.TEAM] = Global.get_team_from_role(role)
		print(player_data)
		player_datas[id] = player_data.duplicate_deep()
		player_data.clear()

## To check if all players are ready, if so, change the game state
func on_player_ready(_id: int) -> void:
	if !multiplayer.is_server(): return
	for id in player_datas.keys():
		if !Global.synced_vars.ready_players.has(id):
			return
	# The code below only runs when all players are ready
	Global.synced_vars.ready_players.clear()
	var prev: GameState = current_game_scene
	if prev is Night:
		current_game_scene = await SceneManager.load_scene("uid://bb06wwbp0536r")
		add_one_day_num.rpc()
		update_is_day.rpc(true)
		end_game_check_and_processing(true)
	elif prev is Day:
		if end_game_check_and_processing(false):
			await get_tree().create_timer(0.5).timeout
			prev.check_win_or_not.rpc()
			return
		update_is_day.rpc(false)
		current_game_scene = await SceneManager.load_scene("uid://chqqd7u8uj125")
	game_container.add_child(current_game_scene)
	prev.queue_free()
	if game_state_res.is_day:
		emit_start_day_signal.rpc()

## Check if there's any dead player before starting day return true if the game ended
func end_game_check_and_processing(is_day: bool) -> bool:
	if !multiplayer.is_server(): return false
	var dead_id := Global.synced_vars.final_voted_id
	# Kill the person who voted out (give a win if they're Tanner and got voted out)
	if dead_id != -1 and (dead_id != Global.synced_vars.doctor_voted_id or !is_day):
		player_datas[dead_id][Global.PlayerDataType.ISALIVE] = false
		# Tanner only wins when he got voted out by villagers i.e. processed before night
		if !is_day and player_datas[dead_id][Global.PlayerDataType.ROLE] == Global.Roles.TANNER:
			var temp := Global.synced_vars.winning_ids
			temp.append(dead_id)
			Global.synced_vars.winning_ids = temp
			return true
	# check endgame by checking if werewolves or villagers won
	var _werewolves_count: int = 0
	var _villagers_count: int = 0
	for id in player_datas.keys():
		if !player_datas[id][Global.PlayerDataType.ISALIVE]: pass
		elif player_datas[id][Global.PlayerDataType.TEAM] == Global.Team.WEREWOLVES:
			_werewolves_count += 1
		elif player_datas[id][Global.PlayerDataType.TEAM] != Global.Team.WEREWOLVES:
			_villagers_count += 1
	# check win condition
	if _werewolves_count == 0:
		Global.synced_vars.winning_team = Global.Team.VILLAGERS
		return true
	elif _werewolves_count >= _villagers_count:
		Global.synced_vars.winning_team = Global.Team.WEREWOLVES
		return true
	return false

@rpc("authority", "call_local", "reliable", 3)
func emit_start_day_signal() -> void:
	await get_tree().create_timer(1).timeout
	Global.start_day.emit()

@rpc("authority", "call_local", "reliable", 8)
func add_one_day_num() -> void:
	game_state_res.day_num += 1

@rpc("authority", "call_local", "reliable", 8)
func update_is_day(day: bool) -> void:
	game_state_res.is_day = day

# Update roles_count and disable/enable count buttons
func on_role_count_changed(value: int, role: Global.Roles) -> void:
	match role:
		Global.Roles.VILLAGER:
			roles_count[Global.Roles.VILLAGER] = value
		Global.Roles.WEREWOLF:
			roles_count[Global.Roles.WEREWOLF] = value
			var half : int = ceili(float(player_count) / 2.0)
			if (value + 1) >= half:
				for role_count_node in role_count_nodes:
					if role_count_node.role == Global.Roles.WEREWOLF:
						role_count_node.plus_btn.disabled = true
			else:
				for role_count_node in role_count_nodes:
					if role_count_node.role == Global.Roles.WEREWOLF:
						role_count_node.plus_btn.disabled = false
		Global.Roles.DOCTOR:
			roles_count[Global.Roles.DOCTOR] = value
		Global.Roles.TANNER:
			roles_count[Global.Roles.TANNER] = value
		Global.Roles.SEER:
			roles_count[Global.Roles.SEER] = value
	# todo: Update this whenever new role is added
	
	# Check if the roles count and players count is same, if not adjest villagers count
	var current_roles_count: int = 0
	for count in roles_count.values():
		current_roles_count += count
	while player_count < current_roles_count:
		roles_count[Global.Roles.VILLAGER] -= 1
		current_roles_count -= 1
	while player_count > current_roles_count:
		roles_count[Global.Roles.VILLAGER] += 1
		current_roles_count += 1
	
	for role_count_node in role_count_nodes:
		if role_count_node.role == Global.Roles.VILLAGER:
			if role_count_node.current_count == roles_count[Global.Roles.VILLAGER]:
				break
			role_count_node.current_count = roles_count[Global.Roles.VILLAGER]
	
	# Check if the villagers count is 0, then disable plus btn of all other roles
	if roles_count[Global.Roles.VILLAGER] <= 0:
		roles_count[Global.Roles.VILLAGER] = 0
		for role_count_node in role_count_nodes:
			role_count_node.plus_btn.disabled = true
	else:
		var half : int = ceili(float(player_count) / 2.0)
		for role_count_node in role_count_nodes:
			if role_count_node.role != Global.Roles.WEREWOLF and role_count_node.role != Global.Roles.VILLAGER:
				role_count_node.plus_btn.disabled = false
			elif (roles_count[Global.Roles.WEREWOLF] + 1) < half and role_count_node.role != Global.Roles.VILLAGER:
				role_count_node.plus_btn.disabled = false

## initial role count for 4 players
func initial_roles_count() -> void:
	for role_count_node in role_count_nodes:
		if role_count_node.role == Global.Roles.WEREWOLF:
			role_count_node.current_count = 1
