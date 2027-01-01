class_name State_Idle extends State

@onready var walk : State_Walk = $"../walk"
@onready var attack:State = $"../attack"
@onready var stun:State = $"../stun"
@onready var dash: StateDash = $"../dash"
@onready var axe: StateAxe = $"../axe"
@onready var pickaxe: StatePickaxe = $"../pickaxe"
@onready var hoe: Node = $"../hoe"

func Enter() -> void:
	player.updateAnim("idle")
	
func Exit() -> void:
	pass
	
func Process(_delta:float)  -> State:
	if player.direction != Vector2.ZERO:
		return walk
	player.velocity = Vector2.ZERO
	return null
	
func Physics(_delta:float)  -> State:
	return null
	
func HandleInput(_event:InputEvent)  -> State:
	if player.direction != Vector2.ZERO:
		return walk
	if not PlayerManager.waiting:
		if _event.is_action_pressed("attack"):
				if player.can_plant:
					InventoryManager.seeds_only = true
					player.inventory_ui.setup_inventory()
					return null
				elif get_tree().current_scene.scene_file_path=="res://rooms/room_scenes/room_town.tscn" or get_tree().current_scene.scene_file_path=="res://rooms/room_scenes/room_general_store.tscn" or DifferentName.get_node("toolbar/toolbar2/HFlowContainer/gun").button_pressed == false:
					if DifferentName.get_node("toolbar/toolbar2/HFlowContainer/axe").button_pressed == true:
						return axe
					if DifferentName.get_node("toolbar/toolbar2/HFlowContainer/pickaxe").button_pressed == true:
						return pickaxe
					if DifferentName.get_node("toolbar/toolbar2/HFlowContainer/hoe").button_pressed == true:
						return hoe
				else:
					if player.ammo > 0 and player.fire_timer<=0.0:
						return attack
		elif _event.is_action_pressed("dash"):
			return dash
		if _event.is_action_pressed("interact"):
			PlayerManager.interact_pressed.emit()
	return null

func _on_player_player_damaged(_hurt_box:HurtBox) -> void:
	state_machine.ChangeState(stun)
