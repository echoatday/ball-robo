extends Label3D

var spawn_time := 0
var display_time := 0

# -> Time.get_ticks_msec (milliseconds)
# Get ticks at load for baseline
# mstime is ticks - baseline + savetime
# in save_game() and death, savetime += mstime
# display hours secs ms on hud from this in _process

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var current_time := Time.get_ticks_msec()
	
	if owner.state_dead:
		spawn_time = current_time
	else:
		display_time = current_time - spawn_time + Globals.savetime
	
	var time_ms: int = display_time%1000
	var time_s: int = (display_time/1000) % 60
	var time_m: int = ((display_time/1000) / 60) % 60
	var time_h: int = ((display_time/1000) / 60) / 60
	
	text = str(time_h).pad_zeros(2) +":"+ str(time_m).pad_zeros(2) +":"+ str(time_s).pad_zeros(2) +":"+ str(time_ms).pad_zeros(3)


func _on_player_died() -> void:
	Globals.savetime = display_time
	Globals.save_game()
