class_name Main extends Node

## The resource between different systems for handling game state
var game_state_res: GameStateRes = preload("uid://bavuvv0lduled")

## The dictionary of player Id currently playing and their data
@export var player_datas: Dictionary[int, Dictionary]
@export var game_container: Node
## The selected roles for this specific game to assign the players randomly
@export var roles_in_this_game: Array[Global.Roles]

## the game scene that is running currently (this is menu when the game hasn't started)
var current_game_scene: GameState
## The name of this player
var player_name: String = "player"
## The player data dictionary to assign it to player datas (eg. Global.PlayerDataType.NAME: "name")
var player_data: Dictionary[Global.PlayerDataType, Variant]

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

## Runs on server when new peer is connected to sync player ids for all clients
func on_peer_connected(id: int) -> void:
	if (!multiplayer.is_server()): return
	# Only server will run the code below
	if (id == 1):
		player_data.clear()
		player_data[Global.PlayerDataType.NAME] = player_name
		player_datas[id] = player_data

## Runs on clients when connected to server to sync player ids for all clients
func on_connected_to_server() -> void:
	player_data.clear()
	player_data[Global.PlayerDataType.NAME] = player_name
	sync_player_datas.rpc_id(1, multiplayer.get_unique_id(), player_data)

## Sync player ids for all clients by calling from peers to server
@rpc("any_peer", "call_local", "reliable", 1)
func sync_player_datas(id: int, data: Dictionary[Global.PlayerDataType, Variant]) -> void:
	if !multiplayer.is_server(): return
	# Only server will run the code below
	player_datas[id] = data

## Runs when the player set their name with line edit
func name_set(new_name: String) -> void:
	player_name = new_name

## To go to lobby menu from the game
@rpc("authority", "call_local", "reliable", 2)
func game_to_menu() -> void:
	var menu: Menu = await SceneManager.load_scene("uid://d4tmtowq44od")
	game_container.add_child(menu)
	menu.lobby_menu_toggle()
	current_game_scene.queue_free()
	current_game_scene = null

## To go to game from the lobby (called when play btn is pressed from main_menu script)
@rpc("authority", "call_local", "reliable", 2)
func menu_to_game() -> void:
	if !multiplayer.is_server(): 
		var c_nodes := game_container.get_children()
		for node in c_nodes:
			if node is Menu:
				node.queue_free()
				break
		return
	randomize_roles()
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
	var prev: GameState = current_game_scene
	if prev is Night:
		current_game_scene = await SceneManager.load_scene("uid://bb06wwbp0536r")
		game_state_res.day_num += 1
		check_dead_player()
	elif prev is Day:
		current_game_scene = await SceneManager.load_scene("uid://chqqd7u8uj125")
	game_container.add_child(current_game_scene)
	prev.queue_free()

## Check if there's any dead player before starting day
func check_dead_player() -> void:
	if !multiplayer.is_server(): return
	
	# NEXT: check if there's any dead player before starting day
