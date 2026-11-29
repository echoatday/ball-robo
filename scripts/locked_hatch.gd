extends Node3D

@export var speed = 4.0
@export var start_pos = 0

@export var ui_text: Node3D
@export var ui_all: Node3D
@export var raycast: RayCast3D

@onready var path1 = $Hatch1/PathFollow3D
@onready var path2 = $Hatch2/PathFollow3D

var opening := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	path1.progress_ratio = start_pos
	path2.progress_ratio = start_pos


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if opening and path1.progress_ratio < 0.95:
		path1.progress += speed * delta
	elif not opening and path1.progress_ratio > 0.05:
		path1.progress -= speed * delta
	elif not opening:
		path1.progress_ratio = start_pos
	
	if opening and path2.progress_ratio < 0.95:
		path2.progress += speed * delta
	elif not opening and path2.progress_ratio > 0.05:
		path2.progress -= speed * delta
	elif not opening:
		path2.progress_ratio = start_pos
	
	ui_all.look_at(Globals.player.global_position)
	var distance_to_player = ui_all.global_position.distance_to(Globals.player.global_position)
	if raycast.is_colliding() and raycast.get_collider() == Globals.player:
		ui_text.visible = true
		ui_text.position.z = -distance_to_player + 1.1
		ui_text.position.y = -Globals.player.reticle.position.y
		ui_text.position.x = Globals.player.reticle.position.x
	else:
		ui_text.visible = false
		ui_text.position = Vector3.ZERO
	
	if opening:
		ui_text.text = "⚬"
	elif Globals.unlock_hatch:
		ui_text.text = "○"
	else:
		ui_text.text = "×"


func _on_area_3d_body_entered(_body: Node3D) -> void:
	if Globals.unlock_hatch:
		$SFX.play()
		opening = true


func _on_area_3d_body_exited(_body: Node3D) -> void:
	if Globals.unlock_hatch:
		$SFX.play()
		opening = false
