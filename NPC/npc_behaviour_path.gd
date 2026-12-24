@tool
class_name path extends NPCBehaviour

@export var walk_speed:float = 30.0

@onready var timer: Timer = $Timer

var patrol_path_locations:Array[PatrolPath]
var current_location_index:int = 0
var target:PatrolPath
var has_started:bool
var last_phase:String=""
var direction:Vector2

func _ready() -> void:
	gather_patrol_path_locations()
	if Engine.is_editor_hint():
		child_entered_tree.connect(gather_patrol_path_locations)
		child_order_changed.connect(gather_patrol_path_locations)
		return
	super()
	if patrol_path_locations.size() == 0:
		process_mode=Node.PROCESS_MODE_DISABLED
		return
	target= patrol_path_locations[0]
	
func gather_patrol_path_locations(_node:Node = null):
	patrol_path_locations = []
	for child in get_children():
		if child is PatrolPath:
			patrol_path_locations.append(child)

	if Engine.is_editor_hint():
		if patrol_path_locations.size() >0:
			for i in patrol_path_locations.size():
				var p = patrol_path_locations[i] as PatrolPath
				if not p.transform_changed.is_connected(gather_patrol_path_locations):
					p.transform_changed.connect(gather_patrol_path_locations)
				p.update_label(str(i))
				
				var next:PatrolPath
				if i<patrol_path_locations.size()-1:
					next = patrol_path_locations[i+1]
				else:
					next = patrol_path_locations[0]
				p.update_line(next.position)
				
func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if npc.global_position.distance_to(target.target_pos) <2:
		idle_phase()
		
func start():
	if npc.do_behaviour==false or patrol_path_locations.size() <2:
		return
	if has_started==true:
		if timer.time_left==0:
			path_phase()
		return
	has_started=true	
	idle_phase()
	

func idle_phase():
	npc.global_position=target.target_pos
	npc.state = "idle"
	npc.velocity = Vector2.ZERO
	npc.update_anim()
	
	var wait_time:float = target.wait_time
	current_location_index+=1
	if current_location_index >= patrol_path_locations.size():
		current_location_index = 0
	target=patrol_path_locations[current_location_index]
	if wait_time>0:
		timer.start(wait_time)
		await timer.timeout
	if npc.do_behaviour ==  false:
		return
	path_phase()
	
func path_phase():
	npc.state = "walk"
	direction = npc.global_position.direction_to(target.target_pos)
	npc.direction = direction
	npc.velocity = walk_speed * direction
	npc.update_direction(target.target_pos)
	npc.update_anim()
