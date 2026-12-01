extends Area3D

@export var heat_level := -1
@export var fog_color: Color
@export var ambient_light_color: Color

enum {NORTH = 90, SOUTH = -90, WEST = 180, EAST = 0}
@onready var world = get_tree().current_scene
@onready var door = [$"../DoorNorth", $"../DoorSouth", $"../DoorWest", $"../DoorEast"]
var this_room
@onready var primary_room = false
# NORTH/SOUTH/EAST/WEST, door_rotation, global_position, spawn_position, spawn_room

func _ready() -> void:
	if not this_room:
		this_room = $"../SaveStation".level_id

func _process(_delta: float) -> void:
	if Globals.player.state_dead:
		await get_tree().create_timer(1.0).timeout
		owner.queue_free()


func _on_body_entered(body: Node3D) -> void:
	if not Globals.self_destruct:
		body.fog_counter = 0
		body.fog_color = fog_color
		body.ambient_color = ambient_light_color
	
	body.heat_level += heat_level
	body.current_level = this_room
	
	self.primary_room = true
	for child in world.get_children():
		await get_tree().process_frame
		if "primary_room" in child.get_child(1) and not child.get_child(1).primary_room:
			child.queue_free()
	
	get_tree().paused = true
	await spawn_rooms()
	get_tree().paused = false
	

func _on_body_exited(body: Node3D) -> void:
	self.primary_room = false
	body.heat_level -= heat_level

func spawn_rooms() -> void:
	for current in door:
		#await get_tree().process_frame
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
			
			if is_instance_valid(StationMap.rooms[current.spawn_room]):
				var instance = StationMap.rooms[current.spawn_room].instantiate()
				var entry_door = instance.find_child(opposite_door)
				instance.get_child(1).this_room = current.spawn_room
				
				current.spawn_position = owner.global_position
				current.spawn_position +=  current.position - entry_door.position
				world.add_child(instance)
				#await get_tree().node_added
				instance.global_position = current.spawn_position
