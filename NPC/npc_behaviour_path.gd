@tool
class_name path extends NPCBehaviour

@export var walk_speed:float = 30.0

var patrol_path_locations:Array[PatrolPath]
var current_location_index:int = 0
var target:PatrolPath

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

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if npc.global_position.distance_to(target.target_pos) <2:
		start()
		
func start():
	if npc.do_behaviour==false or patrol_path_locations.size() <2:
		return
	npc.global_position=target.target_pos
	npc.state = "idle"
	npc.velocity = Vector2.ZERO
	npc.update_anim()
	
	var wait_time:float = target.wait_time
	current_location_index+=1
	if current_location_index >= patrol_path_locations.size():
		current_location_index = 0
	target=patrol_path_locations[current_location_index]
	await get_tree().create_timer(wait_time).timeout
	if npc.do_behaviour ==  false:
		return
		
	npc.state = "walk"
	var _dir = npc.global_position.direction_to(target.target_pos)
	npc.direction = _dir
	npc.velocity = walk_speed * _dir
	npc.update_direction(target.target_pos)
	npc.update_anim()
