extends Node3D

@export var sky_material := Material

var old_position: Vector3
var old_rotation: Vector3

func _ready() -> void:
	if Globals.player is Node3D:
		old_position = Globals.player.camera.global_position
		old_rotation = Globals.player.camera.global_rotation_degrees

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var new_position = Globals.player.camera.global_position
	var pos_difference = old_position - new_position
	var new_rotation = Globals.player.camera.global_rotation_degrees
	
	sky_material.uv1_offset += Vector3(pos_difference.z,pos_difference.x,pos_difference.y) * -0.1
	
	old_position = new_position
	old_rotation = new_rotation
