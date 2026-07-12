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
		if Engine.is_editor_hint() and skip_btn != null:
			if !skipable:
				skip_btn.visible = false
				# also hide the control node under the skip btn
				skip_btn.get_parent().get_child(skip_btn.get_index() + 1).visible = false
			else:
				skip_btn.visible = true
				# also show the control node under the skip btn to balance space
				skip_btn.get_parent().get_child(skip_btn.get_index() + 1).visible = true
## exclude specific roles from this vote
@export var exception_roles: Array[Global.Roles]
## exclude specific id from this vote
@export var exception_id: int
## Show this player on the vote screen too
@export var show_self: bool = false
## The text for displaying above the vote screen
@export var vote_label_text: String = "":
	set(value):
		vote_label_text = value
		if vote_label == null: return
		if vote_label_text != "": vote_label.text = value

@export var vote_btn_text: String = "Vote":
	set(value):
		vote_btn_text = value
		if vote_btn == null: return
		vote_btn.text = value

var vote_label: Label
var scroll_container: ScrollContainer
var vertical_scroll_container: VBoxContainer
## Currently selected player id to vote (-1 if none is selected)
var current_selected_id: int = -1:
	set(value):
		current_selected_id = value
		if current_selected_id == -1:
			vote_btn.disabled = true
		else:
			vote_btn.disabled = false
var hbox_containers: Array[HBoxContainer]
var hori_player_count: int ## the number of players that will fit in select screen horizontally
var vote_btn: Button 
var skip_btn: Button
var clickable_player: ClickablePlayerCard

func _ready() -> void:
	vote_label = %VoteLabel
	scroll_container = %ScrollContainer
	vertical_scroll_container = %VScrollContainer
	vote_btn = %VoteBtn
	skip_btn = %SkipBtn
	visibility_changed.connect(on_visibility_changed)
	clickable_player = CLICKABLE_PLAYER.instantiate()
	if !skipable:
		skip_btn.visible = false
		# also hide the control node under the skip btn
		skip_btn.get_parent().get_child(skip_btn.get_index() + 1).visible = false
	else:
		skip_btn.visible = true
		# also show the control node under the skip btn to balance space
		skip_btn.get_parent().get_child(skip_btn.get_index() + 1).visible = true
	vote_btn.disabled = true
	vote_btn.text = vote_btn_text
	vote_btn.pressed.connect(on_vote_pressed)
	skip_btn.pressed.connect(on_skip_pressed)

## Display clickable player card for each player
func display_players() -> void:
	var radio_buttons: ButtonGroup = ButtonGroup.new()
	radio_buttons.allow_unpress = true
	var children := vertical_scroll_container.get_children()
	for child in children:
		child.queue_free()
	
	await get_tree().process_frame
	
	for id in Global.main.player_datas.keys():
		# If a player's role is one of the exception roles, don't display
		if Global.main.player_datas[id][Global.PlayerDataType.ROLE] in exception_roles:
			continue
		# Don't display this player's card if show self is false
		if id == multiplayer.get_unique_id() and !show_self:
			continue
		# If a player is the exception id, don't display
		if id == exception_id:
			continue
		# If a player's dead, don't add a player card for that player
		if !Global.main.player_datas[id][Global.PlayerDataType.ISALIVE]:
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
			player_selected.emit(-1)

func on_vote_pressed() -> void:
	voted.emit(current_selected_id)
	%SkipBtn.disabled = true
	%VoteBtn.disabled = true
	if current_selected_id != -1:
		print("voted ", Global.main.player_datas[current_selected_id][Global.PlayerDataType.NAME], ". ID: ", current_selected_id)
	MyTweener.fade_out(self, 0.5)

func on_skip_pressed() -> void:
	voted.emit(-1)
	%SkipBtn.disabled = true
	%VoteBtn.disabled = true
	MyTweener.fade_out(self, 0.5)

func on_visibility_changed() -> void:
	if visible:
		if vote_label_text != "": vote_label.text = vote_label_text
		MyTweener.bounce_in(self, 0.5)
		await get_tree().process_frame
		hori_player_count = int(scroll_container.size.x / clickable_player.custom_minimum_size.x)
		display_players()
