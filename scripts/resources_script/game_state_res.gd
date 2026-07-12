class_name GameStateRes extends Resource

## The number of days that has passed (day 0 being the first day)
## Day number changes after each night has passed
@export var day_num: int = 0
## If it is currently day or night
@export var is_day: bool = false
## Ids of dead players (but only after it has been announced dead in the morning or voted out in the morning)
@export var known_dead_players: Array[int]

## Reset all the per game related vars
func reset() -> void:
	day_num = 0
	is_day = false
	known_dead_players.clear()
