class_name SyncedVars extends MultiplayerSynchronizer

## Dictionary with voters' ids as keys and voted players' ids as value (-1 if skipped)
## (could be for anything from kill vote to villagers' vote) 
## (clear it after the voting is complete)
@export var voted_ids: Dictionary[int, int]
## Final id of the player who got voted (-1 if it's skipped or tie)
@export var final_voted_id: int = -1
## Voted id of the doctor who will get healed
@export var doctor_voted_id: int = -1
## Ids of players who are done doing actions and waiting for next stage of the game
@export var ready_players: Array[int]:
	set(value):
		ready_players = value
		if !value.is_empty():
			Global.player_ready.emit(value.back())
## Team that has won
@export var winning_team: Global.Team = Global.Team.NONE
## Ids of the players who has won if they don't have team or their team did not win
@export var winning_ids: Array[int]

var voting_result_calculated: bool = false

func reset() -> void:
	winning_team = Global.Team.NONE
	winning_ids.clear()
	final_voted_id = -1
	voted_ids.clear()
	voting_result_calculated = false

func _ready() -> void:
	set_multiplayer_authority(1)
	Global.synced_vars = self

## Runs when any player is voted to sync the vote for all player using synchronizer
@rpc("any_peer", "call_local", "reliable", 8)
func voted(voter_id: int, voted_id: int) -> void:
	if !multiplayer.is_server(): return
	voted_ids[voter_id] = voted_id

## Runs when the voting is complete to calculate final voted id
## and clear the voted_ids for all player using synchronizer
@rpc("any_peer", "call_local", "reliable", 8)
func all_players_voted(random_on_equal: bool = true) -> void:
	if !multiplayer.is_server(): return
	# Continue only if voting result is not calculated yet
	if voting_result_calculated: return
	
	voting_result_calculated = true
	final_voted_id = -1
	var result_ids: Array[int] = voted_ids.values()
	var most_voted_ids: Array[int]
	var highest_count: int = 0
	
	var possible_votes: Array[int] = Global.main.player_datas.keys()
	possible_votes.append(-1)
	for id in possible_votes:
		var count := result_ids.count(id)
		if count > highest_count:
			highest_count = count
			most_voted_ids.clear()
			most_voted_ids.append(id)
		elif count == highest_count:
			most_voted_ids.append(id)
	
	if most_voted_ids.size() > 1 and random_on_equal:
		var random_key: int = randi_range(0, most_voted_ids.size() - 1)
		final_voted_id = most_voted_ids[random_key]
	elif most_voted_ids.size() > 1:
		final_voted_id = -1
	else: final_voted_id = most_voted_ids[0]
	
	await get_tree().create_timer(1.5).timeout
	voted_ids.clear()
	voting_result_calculated = false

func on_player_ready(id: int) -> void:
	if ready_players.has(id):
		return
	update_ready_players.rpc_id(1, id)

@rpc("any_peer", "call_local", "reliable", 7)
func update_ready_players(id: int) -> void:
	if !multiplayer.is_server(): return
	var temp := ready_players
	temp.append(id)
	ready_players = temp

@rpc("any_peer", "call_local", "reliable", 9)
func doctor_voted(voted_id: int) -> void:
	if !multiplayer.is_server(): return
	doctor_voted_id = voted_id
