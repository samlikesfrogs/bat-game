class_name State_Attack extends State

var attacking: bool = false

@export var move_speed : float = 200.0
@onready var idle : State_Idle = $"../idle"
@onready var walk: State_Walk = $"../walk"
var shoot_buffer:bool = false
@export var shoot_buffer_timer:float=0.6
var standing:bool
var walking:bool
var direction:Vector2 = Vector2.ZERO

func Enter() -> void:

	if player.direction == Vector2.ZERO:
		player.updateAnim("attackstand")
		direction = player.cardinal_dir 
	else:
		player.updateAnim("attackwalk")
		direction = player.direction
	attacking = true
	
func Exit() -> void:
	pass
	
func Process(_delta:float)  -> State:
	player.velocity = direction * -move_speed
	if attacking == false:
		return idle
	elif attacking == true and Input.is_action_just_pressed("attack"):
		shoot_buffer=true
		get_tree().create_timer(shoot_buffer_timer).timeout.connect(on_shoot_buffer_timeout)
	if shoot_buffer:
		Enter()
		shoot_buffer=false
	return null
	
func Physics(_delta:float)  -> State:
	return null
	
func HandleInput(_event:InputEvent)  -> State:
	return null

func EndAttack()->void:
	attacking = false
	
func on_shoot_buffer_timeout()->void:
	shoot_buffer = false
