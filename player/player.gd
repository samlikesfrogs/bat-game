extends CharacterBody2D
class_name Player

@onready var inventory_ui: CanvasLayer = $inventory_ui
@onready var hit_box: HitBox = $HitBox
@onready var state_machine : PlayerStateMachine = $PlayerStateMachine
@onready var player_sprite: AnimatedSprite2D = $PlayerSprite

@export var hp: int = 12
@export var max_hp: int = 12
@export var max_ammo:int = 3
@export var cooldown_per:Array[float]=[ 1.9, 1.3, 0.9]
@export var fire_rate_cooldown:float = 0.15

var inventory_ui_visible:bool = false
var last_angle: float = PI/2
var cardinal_dir: Vector2 = Vector2.DOWN
var direction: Vector2 = Vector2.ZERO
var invulnerable:bool=false
var recharge_timer:float=0.0
var fire_timer:float = 0.0
var ammo:int

const DIR_4 = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]

signal shoot
signal inventory_opened 
signal player_damaged(hurt_box:HurtBox)
signal shots_fired(current_ammo, max_ammo, progress)

var connected_joypads

func _ready():
	ammo = max_ammo
	update_hp(99)
	hit_box.Damaged.connect(_take_damage)
	PlayerManager.player = self
	state_machine.Initialize(self)
	player_sprite.flip_h = false
	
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
		inventory_opened.emit()
			
func attack():
	var was_full = (ammo==max_ammo)
	ammo -=1
	fire_timer=fire_rate_cooldown
	if was_full:
		recharge_timer=cooldown_per[ammo]
	else:
		var old_max = cooldown_per[ammo+1]if (ammo+1)<max_ammo else cooldown_per[ammo]
		var current_progress = 1.0 - (recharge_timer/old_max)if old_max>0 else 0.0
		recharge_timer=cooldown_per[ammo]*(1.0-current_progress)
		
	print("Ammo: ", ammo, " | Timer: ", recharge_timer)
	shots_fired.emit(ammo, max_ammo, 0.0)
	shoot.emit(position, cardinal_dir)
	
func _physics_process(_delta):
	move_and_slide()
	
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
	
func _on_player_sprite_animation_finished() -> void:
	#can_shoot = true
	pass

func _take_damage(hurt_box:HurtBox) -> void:
	if invulnerable == true:
		return
	if hp>0:
		update_hp(-hurt_box.damage)
		player_damaged.emit(hurt_box)
	else:
		pass
		#player_destroyed.emit(hurt_box)	
		
func update_hp(delta:int):
	hp=clampi(hp+delta, 0, max_hp)
	DifferentName.update_hp(hp, max_hp)
	
func make_invulnerable( _duration) -> void:
	invulnerable = true
	$HitBox/CollisionShape2D.set_deferred("disabled", true)
	
	await get_tree().create_timer(_duration).timeout
	
	invulnerable = false
	$HitBox/CollisionShape2D.set_deferred("disabled", false)

func revive_player():
	update_hp(99)
	state_machine.ChangeState($PlayerStateMachine/idle)	
