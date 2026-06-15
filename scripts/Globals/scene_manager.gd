extends Node

signal load_finished(success: bool, id: int)
signal load_progress(progress_percent: float, id: int)

var _scene_paths: Array[String]
var progresses: Array[Array] = []
var _loaded_scene_by_id: Dictionary[int, Node]

func _ready():
	set_process(false)
	load_finished.connect(on_load_finished)

## Load new scene in the background
func load_scene(scene_path: String) -> Node:
	_scene_paths.append(scene_path)
	var id: int = _scene_paths.find(scene_path)
	progresses.append([])
	# Start loading the scene in the background
	var error: Error = ResourceLoader.load_threaded_request(_scene_paths.back())
	if error:
		printerr("Error starting load for path: " + scene_path)
		return null
	else: 
		set_process(true)
	
	while !_loaded_scene_by_id.has(id):
		await load_finished
	var loaded_scene := _loaded_scene_by_id[id]
	_loaded_scene_by_id.erase(id)
	return loaded_scene

func _process(_delta):
	# Check the loading status
	for i in range(_scene_paths.size() -1, -1, -1):
		var status := ResourceLoader.load_threaded_get_status(_scene_paths[i], progresses[i])
		
		match status:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				# Emit progress signal with calculated percentage (progress[0] is a value from 0.0 to 1.0)
				var progress_percent: float = progresses[i][0] * 100.0
				load_progress.emit(progress_percent, i)
				
			ResourceLoader.THREAD_LOAD_LOADED:
				# Loading finished, instantiate the scene
				load_finished.emit(true, i)
				progresses.remove_at(i)
				
			ResourceLoader.THREAD_LOAD_FAILED:
				load_finished.emit(false, i)
				progresses.remove_at(i)

func on_load_finished(success: bool, id: int) -> void:
	if success:
		_loaded_scene_by_id[id] = ResourceLoader.load_threaded_get(_scene_paths[id]).instantiate()
		_scene_paths.remove_at(id)
	else:
		printerr("Loading failed!")
		_scene_paths.remove_at(id)
	if _scene_paths.is_empty():
		set_process(false) # Stop polling
