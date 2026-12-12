class_name StatePickaxe extends State
@export var next_state:State 
var _animation_finished:bool
@onready var idle: State_Idle = $"../idle"
@onready var hurt_box: CollisionShape2D = $"../../PickaxeHurtBox/CollisionShape2D"


func Enter() -> void:
	hurt_box.disabled=false
	player.updateAnim("axe")
	_animation_finished = false
	match player.cardinal_dir:
		Vector2.UP:
			hurt_box.position = Vector2(-27.0, -2.0)
		Vector2.DOWN:
			hurt_box.position = Vector2(-6.0, 5.0)
		Vector2.LEFT:
			hurt_box.position = Vector2(-10.0, 11.0)
		Vector2.RIGHT:
			hurt_box.position = Vector2(-10.0, -11.0)

func Exit() -> void:
	hurt_box.disabled=true
	pass
	
func Process(_delta:float)  -> State:
	if _animation_finished == true:
		return idle
	return null


func _on_player_sprite_animation_finished() -> void:
	_animation_finished=true
