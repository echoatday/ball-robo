extends MeshInstance3D

@export var notification_text := Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Globals.new_email.connect(_on_new_email)
	Globals.loading.connect(_on_game_load)


func _on_new_email() -> void:
	for i in 9:
		if i == 0:
			$glow.visible = true
			notification_text.visible = true
		elif i == 8:
			$glow.visible = false
			notification_text.visible = false
		$glow/glow_bright.visible = not $glow/glow_bright.visible
		await get_tree().create_timer(0.5).timeout
		

func _on_game_load() -> void:
	await get_tree().create_timer(0.1).timeout
	$glow.visible = false
	notification_text.visible = false
