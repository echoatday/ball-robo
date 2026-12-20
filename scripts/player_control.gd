extends CharacterBody3D

signal died

@export var camera: Node3D
@export var camera_gimbal: Node3D
@export var cockpit: Node3D
@export var collider: Node3D
@export var stuck_area_shape: Node3D
@export var sphere: Node3D
@export var bounce_sphere: Node3D
@export_category("UI")
@export var entire_ui: Node3D
@export var reticle: Node3D
@export var reticle_pilot: Node3D
@export var dummy_reticle: Node3D
@export var dummy_reticle2: Node3D
@export var box_display: Node3D
@export var dead_text: Node3D
@export var pilot_cast: Node3D
@export_category("Grappling")
@export var grapple_cable: Node3D
@export var grapple_cast: Node3D
@export var spin_cast: Node3D
@export_category("Instruments")
@export var pilot_rig: Node3D
@export var seat: Node3D
@export var cockpit_light: Light3D
@export var estop_button: Node3D
@export var estop_button_body: Node3D
@export_category("Timers")
@export var disable_movement_timer: Timer
@export var regrab_timer: Timer
@export var coyote_timer: Timer
@export var lever_timer: Timer
@export_category("Reference")
@export var email_reference: Node3D

const SPEED = 8
const ACCEL = 1.1
const BOOST_SPEED = 6
const JUMP_VELOCITY = 4
const LOOK_SPEED = 0.0002
const MARGIN = 160
const GRAPPLE_SPEED = 20
const GRAPPLE_LIMIT = 0.85

var current_level := 0
var state_looking := true
var state_rolling := false
var state_grappling := false
var state_spinning := false
var state_floating := false
var state_underwater := false
var state_bouncing := false
var state_boosting := false
var state_downboosting := false
var state_dead := false
var state_stuck := false
var can_boost := true
var can_jump := true
var can_grapple := true
var can_spin := true
var target_visible := false
var grappling_lever := false
var current_speed = SPEED
var current_accel = ACCEL
var spin_velocity := Vector3.ZERO
var spin_speed = 0
var current_wall_normal
var previous_wall_normal

var sliding = false
var bounce_collision

var max_energy := 300
var energy := 200
var energy_recharge := 1
var max_heat := 1000
var heat := 0
var heat_level := 0 # range should be -1 to 1. -1 is fine, 0 is hot, 1 is dangerous

var energy_cost := {
	"small": 50,
	"large": 100,
}
var energy_checkout := 0

var spin_strength = energy_cost.large/6

var grapple_hook_position := Vector3.ZERO
var grapple_ready := false

var spawn_position: Vector3

var fog_counter := 0
var fog_color: Color
var ambient_color: Color

func _ready() -> void:
	Globals.world = get_tree().current_scene
	Globals.player = self
	state_dead = true

	for child in Globals.world.get_children():
		if child.get_index() > 0:
			child.set_process_mode(PROCESS_MODE_DISABLED)
			child.visible = false

func _process(_delta: float) -> void:
	if fog_counter < 120:
		var new_fog_color = camera.camera_environment.get_fog_light_color().lerp(fog_color, 0.001*(fog_counter/2))
		var new_ambient_color = camera.camera_environment.get_ambient_light_color().lerp(ambient_color, 0.001*(fog_counter/2))
		camera.camera_environment.set_fog_light_color(new_fog_color)
		camera.camera_environment.set_ambient_light_color(new_ambient_color)
		fog_counter += 1
	elif fog_counter == 120:
		camera.camera_environment.set_fog_light_color(fog_color)
		camera.camera_environment.set_ambient_light_color(ambient_color)
		fog_counter += 1
	
	# all my camera movement taken out of physics_process
	#cockpit.basis = basis
	#cockpit.position = position
	
	if state_stuck:
		heat += 100
		
		if not $StuckArea.has_overlapping_bodies():
			state_stuck = false
	
	if state_looking:
		pilot_cast.set_enabled(false)
		camera.rotation = Vector3.ZERO # Camera Movement
		camera_gimbal.rotation = Vector3.ZERO # Camera Movement
	else:
		pilot_cast.set_enabled(true)
		camera_gimbal.rotate_y(left_aim_amount * 0.002) # Camera Movement
		camera.rotate_x(up_aim_amount * 0.002) # Camera Movement

func _physics_process(delta: float) -> void:
	
	transform = transform.orthonormalized()
	
	# Add the gravity.
	if not state_floating and not is_on_floor():
		velocity += get_gravity() * delta
	elif not is_on_floor():
		velocity += get_gravity() * 0.8 * delta

	# Get the input direction and handle the movement/deceleration.
	var input_dir: Vector2
	if not state_dead and disable_movement_timer.is_stopped():
		input_dir = Input.get_vector("left", "right", "forward", "back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if is_on_floor() and not sliding:
		velocity = velocity.move_toward(Vector3(direction.x*current_speed,velocity.y,direction.z*current_speed), current_accel)
	else:
		var hoz_speed = Vector2(velocity.x,velocity.z).length()
		if not direction:
			pass
		elif (direction*current_speed).length() >= hoz_speed:
			velocity = velocity.move_toward(Vector3(direction.x*current_speed,velocity.y,direction.z*current_speed), current_accel)
		elif (direction*current_speed).length() < hoz_speed:
			velocity = velocity.move_toward(Vector3(direction.x*hoz_speed,velocity.y,direction.z*hoz_speed), current_accel/2)
	
	# --- ROLLING ---
	if state_rolling:
		state_grappling = false
		collider.shape.radius = 0.4
		stuck_area_shape.shape.radius = 0.3
		if !state_floating:
			current_speed = SPEED * 1.5
			current_accel = ACCEL / 4
		else:
			current_speed = SPEED
			current_accel = ACCEL / 6
	else:
		state_bouncing = false
		state_spinning = false
		collider.shape.radius = 0.9
		stuck_area_shape.shape.radius = 0.8
		bounce_sphere.visible = false
		if !state_floating:
			current_speed = SPEED
			current_accel = ACCEL
		else:
			current_speed = SPEED * 0.6
			current_accel = ACCEL / 2
	
	# --- SPINNING ---
	var spin_direction = (spin_cast.global_position - global_position).normalized()
	if state_spinning:
		current_speed = SPEED * 0.9
		spin_speed = move_toward(spin_speed, spin_strength, 0.6)
		spin_velocity = spin_direction*spin_speed
	else:
		spin_speed = 0
		spin_velocity = Vector3.ZERO
	
	
	# --- GRAPPLING ---
	
	# Hold grapple
	var grapple_direction = (grapple_hook_position - position).normalized()
	var grapple_idle_direction = (spin_cast.global_position - position).normalized()
	var cable_material = grapple_cable.get_child(0).material
	if Input.is_action_pressed("fire") and state_grappling:
		var grapple_velocity = ((grapple_hook_position - position) - grapple_direction) * 1.3
		if not grappling_lever:
			velocity = velocity.move_toward(grapple_velocity, current_accel*1.5)
			if grapple_velocity.length() < SPEED * 0.8:
				state_grappling = false
			else:
				cable_material.set_albedo(Color(maxf(0.7-(grapple_velocity.length()*0.01),0.4),0.4,0.4))
		else:
			if lever_timer.is_stopped():
				state_grappling = false
				grappling_lever = false
			else:
				cable_material.set_albedo(Color(maxf(0.4-(lever_timer.time_left*0.1),0.4),0.4,0.4))
	else:
		cable_material.set_albedo(Color(0.4,0.4,0.4))
		state_grappling = false
		grappling_lever = false

	if not grapple_cast.is_colliding():
		grapple_ready = false
	elif not state_dead:
		if grapple_cast.get_collider(0).owner.target_visible == true:
			if "lever" in grapple_cast.get_collider(0).owner:
				grappling_lever = true
			elif "pickup_type" in grapple_cast.get_collider(0).owner:
				grappling_lever = true
			grapple_ready = true
			can_grapple = true
	
	# Grapple cable
	if state_grappling:
		grapple_cable.visible = true
		grapple_cable.look_at(grapple_hook_position)
		grapple_cable.scale.z = (grapple_hook_position - grapple_cable.transform.origin).length()*8
	else:
		grapple_cable.visible = false
	
	# Stat management
	energy -= energy_checkout
	energy_checkout = 0
	
	cockpit_light.light_color = Color(heat*0.0005,0.1,0.5-(heat*0.0005))
	
	if heat > max_heat:
		died.emit()
		state_dead = true
	
	if energy < 0:
		heat += -energy*2
	elif energy < max_energy:
		energy += energy_recharge
	
	if state_grappling:
		energy_checkout += 1
	if state_spinning:
		energy_checkout += 1
	if state_bouncing:
		energy_checkout += 2

	if Globals.unlock_heat:
		heat += floor(heat_level / 2.0)
	else:
		heat += heat_level
	
	heat = clamp(heat, 0, max_heat+111)
	energy = clamp(energy, 0, max_energy)
	
	# --- ACTIONS ---
	if state_rolling:
		can_jump = false
		if is_on_floor():
			can_spin = true
			if can_boost == false:
				can_boost = true
	elif not coyote_timer.is_stopped() or state_grappling:
		if not current_wall_normal:
			can_boost = true
		can_jump = true
		can_spin = true
	else:
		can_jump = false
	
	if Input.is_action_just_released("boost"):
		state_boosting = false
	
	if state_dead:
		camera.camera_environment.set_ambient_light_color(Color(0.5,0.5,0.5))
		camera.camera_environment.set_fog_light_color(Color(0.2,0.2,0.2))
		
		heat = max_heat
		energy = 0
		velocity = Vector3.ZERO
		state_looking = false
		can_jump = false
		can_boost = false
		can_spin = false
		can_grapple = false
		state_floating = false
		dead_text.visible = true
		if Input.is_action_just_pressed("fire") and pilot_cast.get_collider() == estop_button_body:
			sphere.reset_screen()
			global_transform = await Globals.load_game()
			seat.rotation = Vector3.ZERO
			sphere.rotation_degrees = global_rotation_degrees
			reticle.position = Vector3(0,0,-0.2)
			reticle.position.z = abs(reticle.position.x/3)-0.09
			reticle.rotation_degrees = Vector3(0,-180,0)
			stuck_area_shape.shape.radius = 0
			state_dead = false
			heat = 0
			energy = max_energy
			can_grapple = true
			dead_text.visible = false
	elif Input.is_action_just_pressed("fire") and pilot_cast.get_collider() == estop_button_body:
		died.emit()
		state_dead = true
	elif Input.is_action_just_pressed("emergency"):
		died.emit()
		state_dead = true
		
	if not regrab_timer.is_stopped():
		coyote_timer.stop()
	
	if Input.is_action_just_pressed("jump") and can_jump and Globals.unlock_jump:
		regrab_timer.start()
		energy_checkout += energy_cost.small
		velocity.y = JUMP_VELOCITY
		if not is_on_floor():
			if current_wall_normal:
				if current_wall_normal == previous_wall_normal:
					velocity.y -= 3
				previous_wall_normal = current_wall_normal
				disable_movement_timer.start()
				velocity.x += current_wall_normal.x * BOOST_SPEED * 1.6
				velocity.z += current_wall_normal.z * BOOST_SPEED * 1.6
				velocity.y -= abs(current_wall_normal.y * BOOST_SPEED)
				state_grappling = false
		can_jump = false
	
	if is_on_floor() or state_grappling:
		current_wall_normal = null
		previous_wall_normal = null
	
	if Input.is_action_pressed("jump") and not is_on_floor() and not state_rolling:
		if not regrab_timer.is_stopped():
			velocity.y += 0.7
			energy_checkout += 2

	
	if Input.is_action_just_pressed("roll") and Globals.unlock_roll:
		if is_on_floor() or state_grappling:
			velocity.y = JUMP_VELOCITY/2
			state_grappling = false
		state_rolling = not state_rolling
		energy_checkout += energy_cost.small / 2
		floor_stop_on_slope = not floor_stop_on_slope
		floor_constant_speed = not floor_constant_speed
		
	if not state_rolling:

		if Input.is_action_just_pressed("boost") and input_dir != Vector2.ZERO and can_boost and Globals.unlock_lateralboost:
			regrab_timer.start()
			velocity.y = JUMP_VELOCITY/2
			velocity += direction * (BOOST_SPEED/2)
			energy_checkout += energy_cost.large
			can_boost = false
			state_grappling = false
			state_boosting = true
			
		if Input.is_action_pressed("boost") and not regrab_timer.is_stopped():
			velocity += direction * 0.5
			energy_checkout += 2
		
		if Input.is_action_just_pressed("fire") and grapple_ready and Globals.unlock_grapple:
			if Globals.holding_item == 0 or "pickup_type" in grapple_cast.get_collider(0).owner:
				grapple_hook_position = grapple_cast.get_collider(0).global_position
				energy_checkout += energy_cost.small
				state_grappling = true
				if grappling_lever:
					lever_timer.start()
					if "pickup_type" in grapple_cast.get_collider(0).owner:
						var pickup_target = grapple_cast.get_collider(0).owner
						print(Globals.pickup_locations[pickup_target.pickup_location])
						Globals.pickup_locations[pickup_target.pickup_location] = Globals.holding_item
						Globals.holding_item = pickup_target.pickup_type
						if Globals.holding_item == 2:
							# brain get
							Globals.self_destruct = true
							fog_counter = 100
							ambient_color = Color(0.7, 0.1, 0.1)
							fog_color = Color(0.4, 0.1, 0.1)
					elif "lever" in grapple_cast.get_collider(0).owner and Globals.holding_item == 0:
						Globals.pipenetwork_state = not Globals.pipenetwork_state
	else:
		if Input.is_action_just_pressed("boost") and not is_on_floor() and can_boost and Globals.unlock_downboost:
			if velocity.y > -12:
				velocity.y = -BOOST_SPEED * 2
			else:
				velocity.y += -BOOST_SPEED
			state_downboosting = true
			energy_checkout += energy_cost.large
			can_boost = false
			state_boosting = true
		if Input.is_action_pressed("jump") and not is_on_floor() and not is_on_wall() and not is_on_ceiling() and Globals.unlock_bounce:
			bounce_sphere.visible = true
			state_bouncing = true
		else:
			bounce_sphere.visible = false
			state_bouncing = false
		
		if Input.is_action_just_pressed("fire") and can_spin and Globals.unlock_spin:
			state_spinning = true
		if Input.is_action_just_released("fire") and can_spin and Globals.unlock_spin:
			energy_checkout += spin_velocity.length()*4
			velocity = spin_velocity
			state_spinning = false
			can_spin = false
			can_boost = true
	
	if state_downboosting and velocity.y > -BOOST_SPEED:
			state_downboosting = false
	
	aim()
	if state_bouncing and state_rolling and not is_on_floor():
		bounce_collision = move_and_collide(velocity * delta)
		if bounce_collision:
			can_spin = true
			can_boost = true
			velocity = (velocity.bounce(bounce_collision.get_normal()) * 0.95)
	else:
		bounce_collision = null
		if not state_rolling:
			if is_on_floor() and not sliding and Globals.unlock_jump:
				coyote_timer.start()
			elif is_on_wall() and not sliding and Globals.unlock_walljump:
				coyote_timer.start()
				current_wall_normal = get_wall_normal()
		move_and_slide()
				

var up_aim_amount := 0
var left_aim_amount := 0

# Aiming system
func aim() -> void:
	var cursor_location = get_viewport().get_mouse_position()
	var screen_center_hori = get_viewport().size.x/2
	var screen_center_verti = get_viewport().size.y/2
	#var ui_edge_x = get_viewport().size.x/1
	#var ui_edge_y = get_viewport().size.y/1
	
	if state_looking:
		dummy_reticle.visible = true
		dummy_reticle2.visible = true
		
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		#Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN) #<-- final version
		var speed = int(Globals.mouse_sensitivity * 10)
		if Input.is_action_pressed("lookup"):
			up_aim_amount += speed
		elif up_aim_amount > 0:
			up_aim_amount -= speed
		
		if Input.is_action_pressed("lookdown"):
			up_aim_amount -= speed
		elif up_aim_amount < 0:
			up_aim_amount += speed
		
		if Input.is_action_pressed("lookleft"):
			left_aim_amount += speed
		elif left_aim_amount > 0:
			left_aim_amount -= speed
		
		if Input.is_action_pressed("lookright"):
			left_aim_amount -= speed
		elif left_aim_amount < 0:
			left_aim_amount += speed
		
		left_aim_amount = clamp(left_aim_amount, -get_viewport().size.x/2, get_viewport().size.x/2)
		up_aim_amount = clamp(up_aim_amount, -get_viewport().size.y/2, get_viewport().size.y/2)
		cursor_location.x -= left_aim_amount
		cursor_location.y -= up_aim_amount
		cursor_location.x = clamp(cursor_location.x, 50.0, get_viewport().size.x-50.0)
		cursor_location.y = clamp(cursor_location.y, 50.0, get_viewport().size.y-50.0)
		pilot_rig.look_at(camera.project_position((cursor_location/9)+Vector2(get_viewport().size/2.25),10))
		#reticle handling
		reticle.global_position = camera.project_position(cursor_location,2)
		reticle.position.z = abs(reticle.position.x/3)-0.09
		reticle.look_at(camera.global_position)
		reticle.rotation.z = 0
	else:
		var speed = clampi(Globals.mouse_sensitivity * 2,1,10)
		if Input.is_action_pressed("lookup"):
			up_aim_amount += speed
		elif up_aim_amount > 0:
			up_aim_amount -= speed
		
		if Input.is_action_pressed("lookdown"):
			up_aim_amount -= speed
		elif up_aim_amount < 0:
			up_aim_amount += speed
		
		if Input.is_action_pressed("lookleft"):
			left_aim_amount += speed
		elif left_aim_amount > 0:
			left_aim_amount -= speed
		
		if Input.is_action_pressed("lookright"):
			left_aim_amount -= speed
		elif left_aim_amount < 0:
			left_aim_amount += speed
		
		up_aim_amount = clamp(up_aim_amount, -speed*6, speed*6)
		left_aim_amount = clamp(left_aim_amount, -speed*6, speed*6)
		
		dummy_reticle.visible = false
		dummy_reticle2.visible = false
		state_grappling = false
		state_spinning = false
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	
	# Mouse turning control
	if Input.is_action_just_pressed("look") and not state_dead:
		up_aim_amount = 0
		left_aim_amount = 0
		if abs(pilot_cast.global_rotation.x - spin_cast.global_rotation.x) < 0.25 and abs(pilot_cast.global_rotation.y - spin_cast.global_rotation.y) < 0.25:
			state_looking = not state_looking
	if state_looking and not state_grappling:
		var cursor_distance_from_center_x = screen_center_hori - cursor_location.x
		var cursor_distance_from_center_y = screen_center_verti - cursor_location.y
		rotate_y(cursor_distance_from_center_x * LOOK_SPEED)
		seat.rotate_x(cursor_distance_from_center_y * LOOK_SPEED)
		
		seat.rotation.x = clamp(seat.rotation.x, -0.9, 0.9)
		

func _unhandled_input(event):
	if not state_looking and event is InputEventMouseMotion:
		camera_gimbal.rotate_y(-event.relative.x * 0.002)
		camera.rotate_x(-event.relative.y * 0.002)


func _on_stuck_area_body_entered(_body: Node3D) -> void:
	if Globals.unlock_roll and not state_rolling:
		state_rolling = true
		heat += 20
	elif not state_dead:
		state_stuck = true
