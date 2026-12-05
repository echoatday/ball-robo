extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func _on_timer_timeout() -> void:
	get_tree().change_scene_to_file("res://scenes/World.tscn")
