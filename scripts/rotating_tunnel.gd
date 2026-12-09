extends Node3D

@export var tunnel: AnimatableBody3D
@export var fan: AnimatableBody3D
@export var grate: AnimatableBody3D
@export var speed := 6
@export var grate_on := true
@export var fan_on := true

@onready var rotate_speed = speed * -0.001

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$SFX.pitch_scale = clampf(0.8 + (speed * 0.01), 0.8, 1.2)
	if not fan_on:
		fan.queue_free()
	if not grate_on:
		grate.queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	tunnel.rotate_x(rotate_speed)
	if fan_on:
		fan.rotate_x(rotate_speed)
	if grate_on:
		grate.rotate_x(rotate_speed)
	
	if not $SFX.playing:
		var distance_to_player = global_position.distance_to(Globals.player.global_position)
		if distance_to_player < 20:
			$SFX.play()
