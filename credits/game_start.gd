extends Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	ResourceLoader.load_threaded_request("res://scenes/World.tscn")
	Engine.max_fps = 60

func _on_timer_timeout() -> void:
	if $TextureRect.visible:
		$TextureRect.visible = false
		$Timer.start()
	elif $TextureRect2.visible:
		$Timer.set_wait_time(0.01)
		$TextureRect2.visible = false
		$Timer.start()
	elif ResourceLoader.THREAD_LOAD_LOADED:
		var world_scene = ResourceLoader.load_threaded_get("res://scenes/World.tscn")
		get_tree().change_scene_to_packed(world_scene)
	else:
		$Timer.start()
