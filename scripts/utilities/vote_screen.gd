@tool
class_name VoteScreen extends HBoxContainer

## Emitted when a player is selected with their id as an argument (id is -1 when none is selected)
signal player_selected(id: int)
## Emitted when the player voted (id is the id of the player who got voted or -1 if skipped)
signal voted(id: int)

const CLICKABLE_PLAYER: PackedScene = preload("uid://m43n5av5ox1r")

## If this vote is skippable without voting anyone
@export var skipable: bool = true:
	set(value):
		skipable = value
		if Engine.is_editor_hint():
			if !skipable:
				%SkipBtn.visible = false
				# also hide the control node under the skip btn
				%SkipBtn.get_parent().get_child(skip_btn.get_index() + 1).visible = false
			else:
				skip_btn.visible = true
				# also show the control node under the skip btn to balance space
				skip_btn.get_parent().get_child(skip_btn.get_index() + 1).visible = true
## exclude specific roles from this vote
@export var exception_roles: Array[Global.Roles]

var vote_label: Label
var scroll_container: ScrollContainer
var vertical_scroll_container: VBoxContainer
## Currently selected player id to vote (-1 if none is selected)
var current_selected_id: int = -1
var hbox_containers: Array[HBoxContainer]
var hori_player_count: int ## the number of players that will fit in select screen horizontally
var vote_btn: Button 
var skip_btn: Button

func _ready() -> void:
	vote_label = %VoteLabel
	scroll_container = %ScrollContainer
	vertical_scroll_container = %VScrollContainer
	vote_btn = %VoteBtn
	skip_btn = %SkipBtn
	var clickable_player: ClickablePlayerCard = CLICKABLE_PLAYER.instantiate()
	if !skipable:
		skip_btn.visible = false
		# also hide the control node under the skip btn
		skip_btn.get_parent().get_child(skip_btn.get_index() + 1).visible = false
	else:
		skip_btn.visible = true
		# also show the control node under the skip btn to balance space
		skip_btn.get_parent().get_child(skip_btn.get_index() + 1).visible = true
	vote_btn.pressed.connect(on_vote_pressed)
	skip_btn.pressed.connect(on_skip_pressed)
	MyTweener.fade_in(self, 1)
	await get_tree().process_frame
	hori_player_count = int(scroll_container.size.x / clickable_player.custom_minimum_size.x)
	display_players()

## Display clickable player card for each player
func display_players() -> void:
	var radio_buttons: ButtonGroup = ButtonGroup.new()
	radio_buttons.allow_unpress = true
	
	for id in Global.main.player_datas.keys():
		# If a player's role is one of the exception roles or self, don't add a player card for that player
		if Global.main.player_datas[id][Global.PlayerDataType.ROLE] in exception_roles or id == multiplayer.get_unique_id():
			continue
		
		# If last HBoxContainer has no space left for another player card, add new HBoxContainer
		if hbox_containers.is_empty() or hbox_containers.back().get_children().size() >= hori_player_count:
			var new_hbox: HBoxContainer = HBoxContainer.new()
			vertical_scroll_container.add_child(new_hbox)
			hbox_containers.append(new_hbox)
		
		# Add player card to the last HBoxContainer
		var new_player: ClickablePlayerCard = CLICKABLE_PLAYER.instantiate()
		new_player.custom_minimum_size.x = scroll_container.size.x / hori_player_count
		new_player.name = str(id)
		new_player.button.button_group = radio_buttons
		new_player.button.toggled.connect(on_player_toggled.bind(id))
		hbox_containers.back().add_child(new_player)

## When a clickable player card is toggled
func on_player_toggled(button_state: bool, id: int) -> void:
	if button_state == true:
		current_selected_id = id
		player_selected.emit(current_selected_id)
		print("selected ", Global.main.player_datas[current_selected_id][Global.PlayerDataType.NAME], ". ID: ", current_selected_id)
	else:
		if current_selected_id == id:
			current_selected_id = -1
			player_selected.emit()

func on_vote_pressed() -> void:
	voted.emit(current_selected_id)
	%SkipBtn.disabled = true
	%VoteBtn.disabled = true
	if current_selected_id != -1:
		print("voted ", Global.main.player_datas[current_selected_id][Global.PlayerDataType.NAME], ". ID: ", current_selected_id)

func on_skip_pressed() -> void:
	voted.emit(-1)
	%SkipBtn.disabled = true
	%VoteBtn.disabled = true
