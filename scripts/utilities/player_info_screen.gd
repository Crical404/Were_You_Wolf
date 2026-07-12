class_name PlayerInfoScreen extends Control

@export var info_label: Label
@export var player_card_container: HBoxContainer
## Ids of players who will be shown as player cards
@export var players_to_show: Array[int]:
	set(value):
		players_to_show = value
		var children := player_card_container.get_children()
		for child in children:
			child.queue_free()
		for player in players_to_show:
			var player_card: PlayerCard = await SceneManager.load_scene("uid://0sgy4uiltiu7")
			player_card.name = str(player)

## Show the player cards for each player in players_to_show (update the var first)
func show_player_cards() -> void:
	var children := player_card_container.get_children()
	for child in children:
		child.queue_free()
	for player in players_to_show:
		var player_card: PlayerCard = await SceneManager.load_scene("uid://0sgy4uiltiu7")
		player_card.name = str(player)
