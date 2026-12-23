extends CharacterBody2D
class_name Player

@onready var inventory_ui: CanvasLayer = $inventory_ui
@onready var hit_box: PlayerHitBox = $HitBox
@onready var state_machine : PlayerStateMachine = $PlayerStateMachine
@onready var player_sprite: AnimatedSprite2D = $PlayerSprite

#health stuff
@export var hp: int = 12
@export var max_hp: int = 12
#shooting stuff
@export var max_ammo:int = 3
@export var cooldown_per:Array[float]=[ 1.3, 1.1, 0.9]
@export var fire_rate_cooldown:float = 0.15
#planting stuff
@export var prompt_label:Label

var inventory_ui_visible:bool = false
#direction stuff
var last_angle: float = PI/2
var cardinal_dir: Vector2 = Vector2.DOWN
var direction: Vector2 = Vector2.ZERO
#shooting stuff
var invulnerable:bool=false
var recharge_timer:float=0.0
var fire_timer:float = 0.0
var ammo:int
#planting stuff
var tilled_layer:TileMapLayer
var floor_layer:TileMapLayer
var path_layer:TileMapLayer
var current_cell:Vector2i=Vector2i(-9999,-9999)
var can_plant:bool = false
var plant_label_visible:bool:
	get:
		return $PlantPrompt.visible

const DIR_4 = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]

signal shoot
signal inventory_opened 
signal player_damaged(hurt_box:HurtBox)
signal shots_fired(current_ammo, max_ammo, progress)
signal direction_changed(new_direction)

var connected_joypads

func _ready():
	$AxeHurtBox/CollisionShape2D.disabled=true
	$PickaxeHurtBox/CollisionShape2D.disabled=true
	ammo = max_ammo
	shots_fired.emit(ammo,max_ammo, 1.0)
	update_hp(99)
	hit_box.Damaged.connect(_take_damage)
	PlayerManager.player = self
	state_machine.Initialize(self)
	player_sprite.flip_h = false
	if prompt_label:
		prompt_label.hide()
	RoomManager.room_load_end.connect(get_layers)
	await get_tree().process_frame
	$HoeHurtBox/CollisionShape2D2.disabled=true
	
func get_layers():
	if not self.is_inside_tree():
		await SaveManager.game_loaded
	tilled_layer=get_tree().get_first_node_in_group("tilled_layer")
	floor_layer=get_tree().get_first_node_in_group("base")
	path_layer=get_tree().get_first_node_in_group("path_layer")
	
func _process(delta):
	direction = Input.get_vector("left", "right", "up", "down")
	if fire_timer > 0.0:
		fire_timer -= delta
	if ammo < max_ammo:
		recharge_timer-= delta
		var total_time = cooldown_per[ammo]
		var progress = 1.0 - (recharge_timer/total_time)
		shots_fired.emit(ammo, max_ammo, progress) #for ui later....
		if recharge_timer<=0.0:
			ammo+=1
			if ammo < max_ammo:
				recharge_timer = cooldown_per[ammo]
			else:
				shots_fired.emit(ammo, max_ammo, 1.0)
	if Input.is_action_just_pressed("inventory"):
		InventoryManager.seeds_only = false
		inventory_opened.emit()
			
func attack():
	ammo -=1
	fire_timer=fire_rate_cooldown
	recharge_timer=cooldown_per[ammo]
	shots_fired.emit(ammo, max_ammo, 0.0)
	shoot.emit(position, cardinal_dir)
	
func _physics_process(_delta):
	if tilled_layer:
		var cell: Vector2i = tilled_layer.local_to_map(tilled_layer.to_local(global_position))
		if cell != current_cell:
			current_cell = cell
			_update_prompt()
	move_and_slide()

func _update_prompt():
	var is_occupied:bool = RoomManager.is_cell_planted(current_cell)
	can_plant = (tilled_layer.get_cell_source_id(current_cell) != -1 and tilled_layer != null) and not is_occupied and get_tree().current_scene.scene_file_path == "res://rooms/room scenes/room_farm.tscn" 
	if can_plant:
		prompt_label.text = "Press %s to plant" %_get_key_for_os("attack")
		prompt_label.show()
	else:
		if prompt_label:
			prompt_label.hide()

func _get_key_for_os(action:StringName) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode !=0 else event.keycode)
	return action.capitalize()

func get_current_tile_pos() -> Vector2:
	return tilled_layer.to_global(tilled_layer.map_to_local(current_cell))

func setDirection() -> bool:
	if direction == Vector2.ZERO:
		return false
		
	var current_angle = direction.angle()
	if PlayerManager.using_controller:
		if cardinal_dir != Vector2.ZERO and abs(angle_difference(current_angle, last_angle)) < 0.05:
			return false
	
	var direction_id:int=int(round(
		(direction).angle()
		/TAU*DIR_4.size()
	))
	var new_dir = DIR_4[direction_id]
	
	if new_dir == cardinal_dir:
		return false
		
	cardinal_dir = new_dir
	last_angle = current_angle
	player_sprite.flip_h = true if cardinal_dir == Vector2.RIGHT else false
	player_sprite.offset.x = 3 if cardinal_dir == Vector2.RIGHT else 0
	direction_changed.emit(cardinal_dir)
	return true

func AnimDirection() -> String:
	if cardinal_dir == Vector2.DOWN:
		return "down"
	elif cardinal_dir == Vector2.UP:
		return "up"
	else:
		return "side"
		
func updateAnim(state:String):
	player_sprite.play (state + "_" + AnimDirection())

func _take_damage(hurt_box:HurtBox) -> void:
	if invulnerable == true:
		return
	if hp>0:
		update_hp(-hurt_box.damage)
		player_damaged.emit(hurt_box)
	else:
		pass
		
func update_hp(delta:int):
	hp=clampi(hp+delta, 0, max_hp)
	DifferentName.update_hp(hp, max_hp)
	
func make_invulnerable( _duration) -> void:
	invulnerable = true
	$HitBox/CollisionShape2D.set_deferred("disabled", true)
	var tween := player_sprite.create_tween().set_loops(3)
	tween.tween_callback(player_sprite.hide)
	tween.tween_interval(0.1)
	tween.tween_callback(player_sprite.show)
	tween.tween_interval(0.1)
	await get_tree().create_timer(_duration).timeout
	
	invulnerable = false
	$HitBox/CollisionShape2D.set_deferred("disabled", false)

func revive_player():
	update_hp(99)
	state_machine.ChangeState($PlayerStateMachine/idle)	
