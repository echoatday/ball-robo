extends Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	
	var final_time := Globals.savetime
	var time_ms: int = final_time%1000
	var time_s: int = (final_time/1000) % 60
	var time_m: int = ((final_time/1000) / 60) % 60
	var time_h: int = ((final_time/1000) / 60) / 60
	var time_text = str(time_h).pad_zeros(2) +":"+ str(time_m).pad_zeros(2) +":"+ str(time_s).pad_zeros(2) +":"+ str(time_ms).pad_zeros(3)
	
	var completion: int = completion_calculation()
	var good_ending := false
	if Globals.pickup_locations == [0,1,0] and Globals.holding_item == 2:
		completion += 13
	
	$Label.text += "\n\n" + "MISSION END" + "\n\n"
	$Label.text += "Completion: " + str(completion) + "%\n\n"
	$Label.text += "Time: " + time_text
	
	if completion == 100:
		$Label2.text = "Thank you, Isabella.\n\n"
	else:
		$Label2.text += "Dear Ms. Morales,\n\n"
		$Label2.text += "Thank you."

func _on_timer_timeout() -> void:
	$TextureRect.set_visible(false)

func _unhandled_input(event):
	if $Timer.is_stopped():
		if event is not InputEventMouseMotion and event is not InputEventJoypadMotion:
			get_tree().change_scene_to_file("res://scenes/World.tscn")

func completion_calculation():
	var completion: int = 0
	if Globals.unlock_door:
		completion += 3
	if Globals.unlock_hatch:
		completion += 3
	if Globals.unlock_sheet:
		completion += 3
	if Globals.unlock_iris:
		completion += 3
	if Globals.unlock_vault:
		completion += 3
	if Globals.unlock_roll:
		completion += 3
	if Globals.unlock_jump:
		completion += 3
	if Globals.unlock_walljump:
		completion += 3
	if Globals.unlock_lateralboost:
		completion += 3
	if Globals.unlock_downboost:
		completion += 3
	if Globals.unlock_bounce:
		completion += 3
	if Globals.unlock_grapple:
		completion += 3
	if Globals.unlock_spin:
		completion += 3
	if Globals.unlock_waterproofing:
		completion += 3
	if Globals.map_mc:
		completion += 3
	if Globals.map_ps:
		completion += 3
	if Globals.map_pn:
		completion += 3
	if Globals.map_oh:
		completion += 3
	if Globals.map_rm:
		completion += 3
	if Globals.map_wm:
		completion += 3
	if Globals.map_h:
		completion += 3
	if Globals.map_bf:
		completion += 3
	if Globals.map_cs:
		completion += 3
	if Globals.map_cd:
		completion += 3
	if Globals.map_fw:
		completion += 3
	if Globals.map_eb:
		completion += 3
	if Globals.unlock_energy_1:
		completion += 3
	if Globals.unlock_energy_2:
		completion += 3
	if Globals.unlock_heat:
		completion += 3
	return completion
