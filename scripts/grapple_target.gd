extends Node3D

@export var raycast: RayCast3D
@export var targeting_box: Node3D
@export var model_open: Node3D
@export var model_closed: Node3D
@export var collider: Node3D

var target_visible := false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	look_at(Globals.player.global_position)
	var distance_to_player = global_position.distance_to(Globals.player.global_position)
	
	if model_open and model_closed and Globals.unlock_grapple:
		if Globals.player.grapple_cast.is_colliding() and Globals.player.grapple_cast.get_collider(0) == collider:
			if not model_open.visible:
				$SFX.play()
				model_open.visible = true
				model_closed.visible = false
		else:
			if model_open.visible and not Globals.player.state_grappling:
				$SFX.play()
				model_open.visible = false
				model_closed.visible = true
	
	if raycast.is_colliding() and raycast.get_collider() == Globals.player:
		targeting_box.visible = true
		targeting_box.position.z = -distance_to_player + 1.1
		targeting_box.position.y = -Globals.player.reticle.position.y
		targeting_box.position.x = Globals.player.reticle.position.x
		if distance_to_player <= 36.2 and Globals.unlock_grapple:
			targeting_box.rotation_degrees.z = 0
		else:
			targeting_box.rotation_degrees.z = 45
		target_visible = true
	else:
		targeting_box.visible = false
		targeting_box.position = Vector3.ZERO
		target_visible = false
