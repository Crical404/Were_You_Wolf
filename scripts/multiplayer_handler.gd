extends Node

const SERVER_ADVERT_SCENE: PackedScene = preload("uid://dq3q6dccjelvb")

@export var advert_container: VBoxContainer
@export var manual_ip_line_edit: LineEdit

var menu: Menu
var server_addresses_adverts: Dictionary[String, ServerAdvert]

func _ready() -> void:
	menu = get_parent()
	Global.server_found.connect(on_server_found)
	multiplayer.peer_disconnected.connect(on_peer_disconnected)
	multiplayer.server_disconnected.connect(on_server_disconnected)

## Runs when host button is pressed to host a server
func _on_host_pressed() -> void:
	if NetworkHandler.start_server() != OK:
		return
	menu.lobby_menu_toggle()
	await get_tree().create_timer(0.5).timeout
	multiplayer.peer_connected.emit(1)

## Runs when join button is pressed to create a client and join a server
func _on_join_pressed() -> void:
	server_addresses_adverts.clear()
	if NetworkHandler.prepare_client() != OK:
		return
	menu.serverlist_menu_toggle()

## Runs when a peer found a host to show in server list
func on_server_found(server_name: String, address: String) -> void:
	if address == "": return
	if server_addresses_adverts.has(address):
		server_addresses_adverts[address].last_broadcasted_ago = 0.0
		return
	
	var server_advert: ServerAdvert = SERVER_ADVERT_SCENE.instantiate()
	server_addresses_adverts[address] = server_advert
	
	server_advert.button.text = server_name
	server_advert.ip_address = address
	server_advert.button.pressed.connect(connect_server.bind(server_advert))
	server_advert.server_timeout.connect(on_server_timeout)
	advert_container.add_child(server_advert)

## Runs when a peer chose a server to connect
func connect_server(server_advert: ServerAdvert) -> Error:
	var error: Error = NetworkHandler.start_client(server_advert.ip_address)
	if error != OK:
		printerr("Can't connect to server.")
		return error
	menu.serverlist_to_lobby()
	server_addresses_adverts.clear()
	return OK

## Runs when a peer click join in manual tab
func _on_manual_join() -> void:
	var error: Error = NetworkHandler.start_client(manual_ip_line_edit.text)
	if error != OK:
		printerr("Can't connect to server.")
		return
	menu.serverlist_to_lobby()

func on_server_timeout(advert: ServerAdvert) -> void:
	var address := advert.ip_address
	server_addresses_adverts.erase(address)
	advert.queue_free()

func _on_server_list_back_btn_pressed() -> void:
	NetworkHandler.stop_searching_server()
	
	var new_main := await SceneManager.load_scene("uid://beq23gdiey83n")
	get_tree().change_scene_to_node(new_main)

func _on_lobby_back_btn_pressed() -> void:
	if multiplayer.is_server():
		NetworkHandler.stop_broadcasting()
	
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	
	var new_main := await SceneManager.load_scene("uid://beq23gdiey83n")
	get_tree().change_scene_to_node(new_main)

func on_peer_disconnected(id: int) -> void:
	if !multiplayer.is_server(): return
	var leaving_player_node := menu.lobby_scroll_container.get_node(str(id))
	leaving_player_node.queue_free()
	Global.main.player_datas.erase(id)

func on_server_disconnected() -> void:
	_on_lobby_back_btn_pressed()
