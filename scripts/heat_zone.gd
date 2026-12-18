extends Area3D

@export var heat_level := -1
@export var fog_color: Color
@export var ambient_light_color: Color

enum {NORTH = 90, SOUTH = -90, WEST = 180, EAST = 0}
@onready var door = [$"../DoorNorth", $"../DoorSouth", $"../DoorWest", $"../DoorEast"]
var this_room
@onready var primary_room = false
# NORTH/SOUTH/EAST/WEST, door_rotation, global_position, spawn_position, spawn_room

func _ready() -> void:
	if not this_room:
		this_room = $"../SaveStation".level_id

func _process(_delta: float) -> void:
	if Globals.player.state_dead:
		owner.set_process_mode(PROCESS_MODE_DISABLED)
		await get_tree().create_timer(1.0).timeout
		if Globals.player.state_dead:
			owner.visible = false


func _on_body_entered(body: Node3D) -> void:
	if not Globals.self_destruct:
		body.fog_counter = 0
		body.fog_color = fog_color
		body.ambient_color = ambient_light_color
	
	body.heat_level += heat_level
	body.current_level = this_room
	
	self.primary_room = true
	for child in Globals.world.get_children():
		if child.get_index() > 0 and not child.get_child(1).primary_room:
			child.set_process_mode(PROCESS_MODE_DISABLED)
			child.visible = false
	
	spawn_rooms()
	

func _on_body_exited(body: Node3D) -> void:
	self.primary_room = false
	body.heat_level -= heat_level

func spawn_rooms() -> void:
	for current in door:
		await get_tree().process_frame
		if is_instance_valid(current):
			var direction := Vector3.ZERO
			var opposite_door := "Door"
			match int(current.door_rotation):
				NORTH:
					if StationMap.rooms[this_room - 10] is PackedScene:
						current.spawn_room = this_room - 10
					else:
						current.spawn_room = this_room + 30
					direction = Vector3(1,0,0)
					opposite_door += "South"
				SOUTH:
					if StationMap.rooms[this_room + 10] is PackedScene:
						current.spawn_room = this_room + 10
					else:
						current.spawn_room = this_room - 30
					direction = Vector3(-1,0,0)
					opposite_door += "North"
				WEST:
					if StationMap.rooms[this_room - 1] is PackedScene:
						current.spawn_room = this_room - 1
					else:
						current.spawn_room = this_room + 2
					direction = Vector3(0,0,-1)
					opposite_door += "East"
				EAST:
					if StationMap.rooms[this_room + 1] is PackedScene:
						current.spawn_room = this_room + 1
					else:
						current.spawn_room = this_room - 2
					direction = Vector3(0,0,1)
					opposite_door += "West"
			
			var room_name = "Room" + str(current.spawn_room)
			var the_room = Globals.world.find_child(room_name)
			var entry_door: Node3D = the_room.find_child(opposite_door)
			current.spawn_position = owner.global_position
			current.spawn_position +=  current.position - entry_door.position
			the_room.position = current.spawn_position
			the_room.set_process_mode(PROCESS_MODE_INHERIT)
			the_room.visible = true
			#if is_instance_valid(StationMap.rooms[current.spawn_room]):
				#var instance = StationMap.rooms[current.spawn_room].instantiate()
				#var entry_door: Node3D = instance.find_child(opposite_door)
				#instance.get_child(1).this_room = current.spawn_room
				#
				#current.spawn_position = owner.global_position
				#current.spawn_position +=  current.position - entry_door.position
				#instance.position = current.spawn_position
				#Globals.world.add_child(instance)
