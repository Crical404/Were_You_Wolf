extends Node

## Emitted when the player leave and go back to menu
@warning_ignore("unused_signal")
signal back_to_menu

## Emitted when a server is found by the player
@warning_ignore("unused_signal")
signal server_found(name: String, address: String)

## Emitted when the new name is submitted
@warning_ignore("unused_signal")
signal new_name_submitted(new_name: String)

## Emitted when a player hosted to show it's ip address for manual connection
@warning_ignore("unused_signal")
signal host_ip_address(address: String)

## Emitted when the game has started
@warning_ignore("unused_signal")
signal game_started

#region Game-related Signals
## Emitted when the player is done doing actions and ready to go to the next stage of the game
@warning_ignore("unused_signal")
signal player_ready(id: int)

## Emitted when the dead player is comfirmed to start the day
@warning_ignore("unused_signal")
signal start_day
#endregion

## Player data types to sync across all players
enum PlayerDataType{
	NAME,
	PROFILE,
	ROLE
}

# todo: add more unique roles
## Roles for each player
enum Roles{
	VILLAGER,
	WEREWOLF,
	SEER,
	DOCTOR,
	TANNER
}

## Main node of the game
var main: Main
## Globally synchronized variables (host is the authority for syncing)
var synced_vars: SyncedVars
