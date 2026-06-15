class_name GameStateRes extends Resource

## The number of days that has passed (day 0 being the first day)
## Day number changes after each night has passed
@export var day_num: int = 0
@export var is_day: bool = false

func reset() -> void:
	day_num = 0
	is_day = false
