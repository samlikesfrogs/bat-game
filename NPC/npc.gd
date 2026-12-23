@tool
class_name NPC extends CharacterBody2D

signal do_behaviour_enabled

var state:String="idle"
var direction:Vector2=Vector2.DOWN
var direction_name:String = "down"
var do_behaviour:bool = true

@export var npc_resource:Resource

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	setup_npc()
	if Engine.is_editor_hint():
		return
	gather_interactables()
	do_behaviour_enabled.emit()
	pass
	
func _physics_process(_delta: float) -> void:
	move_and_slide()

func gather_interactables():
	for child in get_children():
		if child is DialogueInteract:
			child.player_interacted.connect(on_player_interacted)
			child.finished.connect(on_interaction_finished)
	
func on_player_interacted():
	update_direction(PlayerManager.player.global_position)
	state = "idle"
	velocity = Vector2.ZERO
	update_anim()
	do_behaviour=false
	
func on_interaction_finished():
	state = "idle"
	update_anim()
	do_behaviour=true
	do_behaviour_enabled.emit()
			
func update_anim():
	animation.play(state + "_" + direction_name)
	
func update_direction (target_pos:Vector2):
	direction = global_position.direction_to(target_pos)
	update_dir_name()
	if direction_name == "side" and direction.x <0:
		sprite.flip_h = true
	else: 
		sprite.flip_h = false
	
func update_dir_name():
	var threshold: float = 0.45
	if direction.y < -threshold:
		direction_name = "up"
	elif direction.y > threshold:
		direction_name = "down"
	elif direction.x > threshold or direction.x < -threshold:
		direction_name = "side"		
		
func setup_npc():
	if npc_resource:
		sprite.texture = npc_resource.sprite
