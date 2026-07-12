class_name ServerAdvert extends VBoxContainer

signal server_timeout(advert: ServerAdvert)

@export var button: Button
## If it's not being broadcasted for this amount of secs, this advert gets queue freed
@export var timeout_timer: float = 3.0

var ip_address: String
var last_broadcasted_ago: float = 0.0

func _process(delta: float) -> void:
	last_broadcasted_ago += delta
	if last_broadcasted_ago >= timeout_timer:
		server_timeout.emit(self)
