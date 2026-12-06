extends Area3D


func _on_body_entered(body: Node3D) -> void:
	if Globals.self_destruct:
		Globals.player.died.emit()
		await get_tree().create_timer(0.5).timeout
		get_tree().change_scene_to_file("res://credits/GameEnd.tscn")
