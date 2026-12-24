@tool
class_name wander extends NPCBehaviour

const DIRECTIONS = [ Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT ]

@export var wander_range:int = 2: set = set_wander_range
@export var wander_speed:float = 30.0
@export var wander_duration:float = 1.0
@export var idle_duration:float = 1.0

var og_pos:Vector2

func _ready() -> void:
	if Engine.is_editor_hint():
		if $CollisionShape2D.shape:
			$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
			set_wander_range(wander_range)
		return
	super()
	$CollisionShape2D.queue_free()
	og_pos = npc.global_position
	
func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if abs(global_position.distance_to(og_pos)) > wander_range*16.0:
		npc.velocity *= -1
		npc.direction *= -1
		npc.update_direction(global_position *npc.direction)

func start():
	if npc.do_behaviour == false:
		return
	npc.state = "idle"
	npc.velocity = Vector2.ZERO
	npc.update_anim()
	await get_tree().create_timer(randf_range(0.5*idle_duration, 2*idle_duration)).timeout
	if npc.do_behaviour==false:
		return
	npc.state = "walk"
	var _dir:Vector2 = DIRECTIONS[randi_range(0,3)]
	npc.direction=_dir
	npc.velocity = wander_speed * _dir
	npc.update_direction(global_position*_dir)
	npc.update_anim()
	await get_tree().create_timer(randf_range(0.5*wander_duration, 2*wander_duration)).timeout
	if npc.do_behaviour == false:
		return
	start()
		
func set_wander_range(value:int):
	wander_range = value
	$CollisionShape2D.shape.radius = value*16.0
	
