class_name State_Walk extends State

@export var move_speed : float = 200.0
@onready var idle : State_Idle = $"../idle"
@onready var attack:State = $"../attack"
@onready var sfx_walk: AudioStreamPlayer2D = $sfx_walk
var anim_name = "walk"
var i:int=0
@onready var dash: StateDash = $"../dash"

func Enter() -> void:
	player.updateAnim("walk")
	if player.setDirection():
		player.updateAnim("walk")
	pass
	
func Exit() -> void:
	pass
	
func Process(_delta:float)  -> State:
	if state_machine.current_state == State_Attack:
		return
	if player.direction == Vector2.ZERO:
		return idle
	player.velocity = player.direction * move_speed	
	if player.setDirection():
		player.updateAnim("walk")
	return null
	
	
func HandleInput(_event:InputEvent)  -> State:
	if not PlayerManager.waiting:
		if _event.is_action_pressed("attack"):
			print(get_tree().current_scene.scene_file_path=="res://rooms/room_scenes/room_town.tscn", "vs ", get_tree().current_scene.scene_file_path)
			if get_tree().current_scene.scene_file_path=="res://rooms/room scenes/room_town.tscn" or DifferentName.get_node("toolbar/toolbar2/HFlowContainer/gun").button_pressed == false:
				return null
			else:
				if player.ammo > 0 and player.fire_timer<=0.0:
					print("not waiting...")
					return attack
		elif _event.is_action_pressed("dash"):
			return dash
		if _event.is_action_pressed("interact"):
			PlayerManager.interact_pressed.emit()
	return null

#this right here is absolute bullshit

func _on_player_sprite_frame_changed() -> void:
	if player:
		if $"../../PlayerSprite".animation == anim_name + "_" + player.AnimDirection():
			if i%3==0 or i == 1:
				sfx_walk.play()
			i+=1

func _on_player_sprite_animation_changed() -> void:
	if $"../../PlayerSprite".animation == anim_name + "_" + PlayerManager.player.AnimDirection():
		if i%3==0 or i == 1:
			sfx_walk.play()
		i+=1
