extends Node
# Global Class for networking

#region Game Connection Constants
const IP_ADDRESS: String = "localhost"
const PORT: int = 4912 ## Game port
#endregion

#region Host Broadcasting Constant
const BROADCAST_PORT: int = 4907 ## Broadcast port to advertise the server
#endregion

#region Game Connection Variables
var peer: WebSocketMultiplayerPeer
#endregion

#region Host Brocasting Variables
var host_in_lobby: bool = false ## To check if the host is in lobby before advertising the server
var udp_packet_peer: PacketPeerUDP = PacketPeerUDP.new()
var broadcast_timer: float = 0.0
var server_name: String = "player"
#endregion

#region Server Searching Variables
var search_for_server: bool = false
#endregion

func _process(delta) -> void:
	if search_for_server and udp_packet_peer.get_available_packet_count() > 0:
		var server_ip: String = udp_packet_peer.get_packet_ip()
		var _server_name: String = udp_packet_peer.get_packet().get_string_from_utf8()
		
		print("Found server: ", _server_name, " at IP: ", server_ip)
		Global.server_found.emit(_server_name, server_ip)
	
	if !host_in_lobby or !multiplayer.is_server(): return
	# Below is server-only code and only runs when the host is in lobby
	broadcast_timer += delta
	if broadcast_timer >= 0.5: # advertise twice per second
		broadcast_timer = 0.0
		var data := server_name
		udp_packet_peer.put_packet(data.to_utf8_buffer())

func start_server() -> Error:
	peer = WebSocketMultiplayerPeer.new()
	var error := peer.create_server(PORT)
	if error != OK:
		return error
	multiplayer.multiplayer_peer = peer
	prepare_host()
	return OK

func prepare_host() -> Error:
	udp_packet_peer.set_broadcast_enabled(true)
	
	var broadcast_ip: String = get_local_ip()
	if broadcast_ip == "": return Error.ERR_CANT_CONNECT
	var temp := broadcast_ip.split(".", true)
	temp.remove_at(temp.size()-1)
	broadcast_ip = ".".join(temp) + ".255"
	
	udp_packet_peer.set_dest_address(broadcast_ip, BROADCAST_PORT)
	host_in_lobby = true
	Global.game_started.connect(on_game_started)
	Global.host_ip_address.emit(get_local_ip())
	return OK

func start_client(ip_address: String) -> Error:
	peer = WebSocketMultiplayerPeer.new()
	#var error: Error = peer.create_client(ip_address, PORT) #for ENet
	var target_url: String = "ws://" + ip_address + ":" + str(PORT)
	var error: Error = peer.create_client(target_url)
	if error != OK:
		return error
	multiplayer.multiplayer_peer = peer
	udp_packet_peer.close()
	search_for_server = false
	return OK

func prepare_client() -> Error:
	var error := udp_packet_peer.bind(BROADCAST_PORT)
	if error != OK:
		printerr("Error binding to port")
		if OS.has_feature("web"):
			search_for_server = false
			return OK
		return error
	search_for_server = true
	return OK

## to get a ralevent IP address (return "" if no addresses is found)
func get_local_ip() -> String:
	var addresses := IP.get_local_addresses()
	for ip in addresses:
		# We want to skip '127.0.0.1' (localhost) and IPv6 addresses (containing ':')
		if ip.contains(":") or ip == "127.0.0.1":
			continue
		
		# Common LAN/Hotspot prefixes: 192.168.x.x, 10.x.x.x, 172.x.x.x
		if ip.begins_with("192.168.") or ip.begins_with("10.") or ip.begins_with("172."):
			return ip
			
	return ""

## To stop broadcasting when the game starts
func on_game_started() -> void:
	stop_broadcasting()

## To stop broadcasting
func stop_broadcasting() -> void:
	host_in_lobby = false
	Global.game_started.disconnect(on_game_started)
	udp_packet_peer.close()

## To stop searching for server 
func stop_searching_server() -> void:
	search_for_server = false
	udp_packet_peer.close()
