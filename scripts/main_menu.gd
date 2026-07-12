class_name Menu extends Node

const NETWORK_PLAYER: PackedScene = preload("uid://0sgy4uiltiu7")

@export var vertical_scroll_container: VBoxContainer
@export var lobby_scroll_container: ScrollContainer
@export var menu_layer: CanvasLayer
@export var lobby_layer: CanvasLayer
@export var game_settings_layer: HBoxContainer
@export var serverlist_layer: CanvasLayer
@export var host_ip_address_label: Label
@export var spawner: BasicSpawner
@export var serverlist_tab_container: TabContainer
@export var play_btn: Button
@export var game_settings_btn: TextureButton
@export var game_settings_back_btn: Button

var hbox_containers: Array[HBoxContainer]
var hori_player_count: int ## the number of players that will fit in lobby horizontally

func _ready() -> void:
	lobby_scroll_container.child_entered_tree.connect(on_player_entered)
	lobby_scroll_container.child_exiting_tree.connect(on_player_exited)
	Global.host_ip_address.connect(set_host_ip)
	game_settings_btn.pressed.connect(game_settings_toggle)
	game_settings_back_btn.pressed.connect(game_settings_toggle)
	var network_player := NETWORK_PLAYER.instantiate()
	lobby_layer.visible = true
	await get_tree().process_frame
	hori_player_count = int(lobby_scroll_container.size.x / network_player.custom_minimum_size.x)
	print("Horizontal_player_count", lobby_scroll_container.size.x, " / ", network_player.custom_minimum_size.x, " = ", hori_player_count)
	lobby_layer.visible = false
	Global.main.player_count_changed.connect(on_player_count_changed)

func game_settings_toggle() -> void:
	game_settings_layer.visible = !game_settings_layer.visible

## if player count is less than 4, don't let the game start
func on_player_count_changed(count: int) -> void:
	if count < 4:
		play_btn.disabled = true
		game_settings_btn.disabled = true
	else:
		play_btn.disabled = false
		game_settings_btn.disabled = false

## Runs when player entered the container tree by multiplayer spawner
func on_player_entered(player: Control) -> void:
	print(player.name, " has entered")
	
	if !hbox_containers.is_empty() and hbox_containers.back().get_children().size() < hori_player_count:
		var new_player: PlayerCard = NETWORK_PLAYER.instantiate()
		new_player.custom_minimum_size.x = lobby_scroll_container.size.x / hori_player_count
		new_player.name = player.name
		hbox_containers.back().add_child(new_player)
	else:
		var new_hbox: HBoxContainer = HBoxContainer.new()
		vertical_scroll_container.add_child(new_hbox)
		hbox_containers.append(new_hbox)
		var new_player: PlayerCard = NETWORK_PLAYER.instantiate()
		new_player.custom_minimum_size.x = lobby_scroll_container.size.x / hori_player_count
		new_player.name = player.name
		new_hbox.add_child(new_player)

## Runs when player exited the container tree by multiplayer spawner
func on_player_exited(node: Node) -> void:
	var children := lobby_scroll_container.get_children()
	for container in hbox_containers:
		container.queue_free()
	hbox_containers.clear()
	for child in children:
		if child != node and child.get_class() == "Control":
			on_player_entered(child)

func _on_play_btn_pressed() -> void:
	if !is_multiplayer_authority(): return
	Global.main.menu_to_game.rpc()

## Toggle between menu and lobby
func lobby_menu_toggle() -> void:
	menu_layer.visible = !menu_layer.visible
	lobby_layer.visible = !lobby_layer.visible

## Toggle between menu and serverlist
func serverlist_menu_toggle() -> void:
	menu_layer.visible = !menu_layer.visible
	serverlist_layer.visible = !serverlist_layer.visible
	if OS.has_feature("web"):
		serverlist_tab_container.current_tab = 1
		serverlist_tab_container.set_tab_disabled(0, true)

func serverlist_to_lobby() -> void:
	serverlist_layer.visible = false
	lobby_layer.visible = true

func _on_line_edit_text_changed(new_text: String) -> void:
	NetworkHandler.server_name = new_text
	Global.new_name_submitted.emit(new_text)

func set_host_ip(address: String) -> void:
	host_ip_address_label.text = address

func _on_show_hide_btn_toggled(toggled_on: bool) -> void:
	host_ip_address_label.visible = toggled_on

# todo: make a custom node that will make it's parent button to have feedback animations
