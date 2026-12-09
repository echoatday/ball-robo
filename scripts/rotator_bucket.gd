extends Node3D

@export var speed := 6


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	$AnimatableBody3D.rotate_y(speed * 0.001)
	if not $SFX.playing:
		var distance_to_player = global_position.distance_to(Globals.player.global_position)
		if distance_to_player < 20:
			$SFX.play()
