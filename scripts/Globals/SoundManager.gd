extends Node
# Singelton

func play_sfx(stream: AudioStream, volume_offset: float = 0.0):
	var asp = AudioStreamPlayer.new()
	asp.stream = stream
	asp.volume_db = volume_offset
	asp.bus = "SFX"
	add_child(asp)
	asp.play()
	asp.finished.connect(asp.queue_free)
