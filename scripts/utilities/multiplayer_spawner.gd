class_name BasicSpawner extends MultiplayerSpawner

## The player scene to spawn
@export var network_player: PackedScene
## If the spawner is in game or not to connect necessary signals accordingly
@export var in_game: bool = true
## Spawn players while the game is being prepared
@export var spawn_on_prepared: bool = true

func _ready() -> void:
	if in_game:
		Global.game_being_prepared.connect(on_game_prepared, ConnectFlags.CONNECT_ONE_SHOT)
	else:
		multiplayer.peer_connected.connect(spawn_player)
		Global.player_joined_lobby.connect(spawn_player)

func spawn_player(id: int) -> void:
	if !multiplayer.is_server(): return
	# Only server(host) will run the code below
	var player: Node = network_player.instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	get_node(spawn_path).call_deferred("add_child", player)

func on_game_prepared() -> void:
	if !multiplayer.is_server(): return
	await get_tree().create_timer(Global.main.in_between_game_res.preparation_duration * 0.5).timeout
	if spawn_on_prepared:
		var player_ids: Array[int] = Global.main.player_datas.keys()
		for id in player_ids:
			spawn_player(id)
