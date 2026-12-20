extends Node3D


func _on_visibility_changed() -> void:
	if visible:
		for child in get_children():
			if "collision" in child:
				child.collision.set_collision_layer_value(4,true)
			if "sfxin_collision" in child:
				child.sfxin_collision.set_collision_layer_value(4,true)
			if "sfxout_collision" in child:
				child.sfxout_collision.set_collision_layer_value(4,true)
			if "music_collision" in child:
				child.music_collision.set_collision_layer_value(4,true)
	else:
		for child in get_children():
			if "collision" in child:
				child.collision.set_collision_layer_value(4,false)
			if "sfxin_collision" in child:
				child.sfxin_collision.set_collision_layer_value(4,false)
			if "sfxout_collision" in child:
				child.sfxout_collision.set_collision_layer_value(4,false)
			if "music_collision" in child:
				child.music_collision.set_collision_layer_value(4,false)
