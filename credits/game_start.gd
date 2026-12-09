extends Node3D

var world_scene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	world_scene = preload("res://scenes/World.tscn")
	Engine.max_fps = 60

func _on_timer_timeout() -> void:
	get_tree().change_scene_to_packed(world_scene)
