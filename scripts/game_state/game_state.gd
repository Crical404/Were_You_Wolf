class_name GameState extends Node

## Emitted when the game has finished
@warning_ignore("unused_signal")
signal state_finished
## Emitted when the game state has changed
@warning_ignore("unused_signal")
signal state_changed

## resource file for handling game state related things between different systems
var game_state_res: GameStateRes = preload("uid://bavuvv0lduled")

@export var wait_screen: Control

## Runs when the player has done doing actions to show wait screen
func show_wait_screen() -> void:
	wait_screen.visible = true
	MyTweener.bounce_in(wait_screen, 0.5)
