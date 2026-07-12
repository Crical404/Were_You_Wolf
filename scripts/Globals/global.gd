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

## Emitted when a player joined the lobby
@warning_ignore("unused_signal")
signal player_joined_lobby(id: int)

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
	ROLE,
	TEAM,
	ISALIVE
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
# todo: Update this whenever adding new role

## Teams for each player (some roles don't have team like Tanner)
enum Team{
	NONE,
	VILLAGERS,
	WEREWOLVES
}

## Main node of the game
var main: Main
## Player node for this local player
var player: Player
## Globally synchronized variables (host is the authority for syncing)
var synced_vars: SyncedVars

# todo: Update these whenever new indepandent role is added
## Messages shown when you wins
var win_texts: Dictionary[Global.Roles, String] = {
	Global.Roles.VILLAGER: "All the werewolves are gone.",
	Global.Roles.WEREWOLF: "Did you really ate all the villagers?",
	Global.Roles.TANNER: "You finally got kicked out. You fool them so well."
	}
## Messages shown when you are lost and Global.Roles wins
var lose_texts: Dictionary[Global.Roles, String] = {
	Global.Roles.VILLAGER: "The village is now ruled by villagers.",
	Global.Roles.WEREWOLF: "You got eaten by a werewolf. At least, you tasted good.",
	Global.Roles.TANNER: "The village can't survive without a tanner. You got fooled."
}

## Return team from role
func get_team_from_role(role: Roles) -> Team:
	match role:
		Roles.VILLAGER, Roles.SEER, Roles.DOCTOR:
			return Team.VILLAGERS
		Roles.WEREWOLF:
			return Team.WEREWOLVES
		_:
			return Team.NONE
# todo: Update this func whenever new roles are added


## Format an array of names into grammartically correct sentence string
func format_names_array(names: Array[String]) -> String:
	var count = names.size()
	match count:
		0:
			return ""
		1:
			return names[0]
		2:
			return str(names[0], " and ", names[1])
		_:
			# For 3 or more names:
			# Get all elements except the last one
			var initial_elements = names.slice(0, count - 1)
			var comma_separated = ", ".join(initial_elements)
			return str(comma_separated, " and ", names[count - 1])
