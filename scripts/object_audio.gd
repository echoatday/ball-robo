extends Node3D

@onready var audio_trigger := $AudioTrigger

var rotator_number: int = 0
var big_rotator_number: int = 0
var conveyer_number: int = 0
var fan_number: int = 0
var piston_number: int = 0

var fan_processing = false
var piston_processing = false

var current_fan: Node3D
var current_pistons: Array

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if fan_processing:
		if not $BigFan.playing:
			if current_fan.constant:
				$BigFan.play()
			elif current_fan.startingstopping:
				$BigFan.play()
		else:
			if current_fan.active and is_equal_approx($BigFan.pitch_scale, 0.75):
				$BigFan.pitch_scale = 1
			elif current_fan.startingstopping and is_equal_approx($BigFan.pitch_scale, 1):
				$BigFan.pitch_scale = 0.75
			if not current_fan.startingstopping and not current_fan.active:
				$BigFan.stop()
	
	if piston_processing:
		var none_moving := true
		for piston in current_pistons:
			if piston.timer.get_time_left() < 0.05:
				none_moving = false
				if not piston.timer.is_stopped():
					$MovingPistonLoop.play()
			elif piston.timer.get_time_left() > 0.9 and not $MovingPistonImpulse.playing:
				$MovingPistonImpulse.play()
		
		if none_moving:
			$MovingPistonLoop.stop()


func _on_audio_trigger_area_entered(area: Area3D) -> void:
	match area.name:
		"FurnaceSoundArea":
			if big_rotator_number == 0:
				$FurnaceRotator.play()
			big_rotator_number += 1
		"RotatorSoundArea":
			$RotatorMedium.pitch_scale = clampf(0.8 + (area.owner.speed * 0.01), 0.8, 1.2)
			if rotator_number == 0:
				$RotatorMedium.play()
			rotator_number += 1
		"ConveyerSoundArea":
			if conveyer_number == 0:
				$ConveyerBelt.play()
			conveyer_number += 1
		"FanSoundArea":
			if fan_number == 0:
				fan_processing = true
				current_fan = area.owner
			fan_number += 1
		"PistonSoundArea":
			if current_pistons.is_empty():
				piston_processing = true
			current_pistons.push_back(area.owner)


func _on_audio_trigger_area_exited(area: Area3D) -> void:
	match area.name:
		"FurnaceSoundArea":
			big_rotator_number -= 1
			if big_rotator_number == 0:
				$FurnaceRotator.stop()
		"RotatorSoundArea":
			rotator_number -= 1
			if rotator_number == 0:
				$RotatorMedium.stop()
		"ConveyerSoundArea":
			conveyer_number -= 1
			if conveyer_number == 0:
				$ConveyerBelt.stop()
		"FanSoundArea":
			fan_number -= 1
			if fan_number == 0:
				$BigFan.stop()
				fan_processing = false
		"PistonSoundArea":
			current_pistons.erase(area.owner)
			if current_pistons.is_empty():
				$MovingPistonLoop.stop()
				piston_processing = false
