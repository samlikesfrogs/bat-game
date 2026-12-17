class_name EnemyStateDestroy extends EnemyState

@export var anim_name:String="die"
@export var knockback_speed:float = 50.0
@onready var gpu_particles_2d: GPUParticles2D = $"../../GPUParticles2D"
var _animation_finished:bool=false
var _direction : Vector2
@onready var sfx_enemy_die: AudioStreamPlayer2D = $sfx_enemy_die
@onready var sfx_enemy_hurt: AudioStreamPlayer2D = $"../stun/sfx_enemy_hurt"
@export var enemy_drop_rate: int = randi_range(1, 3)
var _damage_position:Vector2

func init() -> void:
	pass

func enter()-> void:
	sfx_enemy_hurt.play()
	gpu_particles_2d.emitting = true
	_direction = (enemy.global_position).direction_to(_damage_position)
	gpu_particles_2d.rotation = PlayerManager.player.cardinal_dir.angle()
	gpu_particles_2d.restart()
	enemy.setDirection(_direction)
	enemy.velocity=_direction * -knockback_speed
	enemy.updateAnim(anim_name)
	$"../../HurtBox/CollisionShape2D".set_deferred("disabled", true)
	Engine.time_scale=0
	await get_tree().create_timer(0.1, true, false, true).timeout
	Engine.time_scale=1
	enemy.velocity = Vector2.ZERO
	enemy.invulnerable = true
	await get_tree().create_timer(0.4).timeout
	sfx_enemy_die.play()
	
func exit()->void:
	pass
	
func process(_delta:float)->EnemyState:
	$"../../HurtBox/CollisionShape2D".set_deferred("disabled", true)
	return null
	
func physics(_delta:float)->EnemyState:
	return null

func _process(_delta: float) -> void:
	pass

func _on_animated_sprite_2d_animation_finished() -> void:
	_animation_finished = true

func _on_enemy_enemy_destroyed(hurt_box: HurtBox) -> void:
	_damage_position = hurt_box.global_position
	state_machine.ChangeState(self)
	await get_tree().create_timer(2).timeout
	if _animation_finished:
		var tween := create_tween()
		tween.tween_property(enemy.sprite, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.5)
		tween.finished.connect(enemy.sprite.queue_free)
		drop_rand_items(enemy_drop_rate)
		enemy.queue_free()
		
func drop_rand_items(count):
	var dropped := 0
	var health_count := 0
	while dropped < count:
		var valid_items:= enemy.spawnable_items
		if PlayerManager.player.max_hp - PlayerManager.player.hp <=0 or health_count >= PlayerManager.player.max_hp - PlayerManager.player.hp:
			valid_items=enemy.spawnable_items.filter(func(item): return item["type"] != "healing")
		var chosen_item:Dictionary = pick_by_weight(valid_items)
		if chosen_item["type"] == "healing":
			@warning_ignore("narrowing_conversion") health_count+=float(chosen_item["function"])/4
		drop_item(chosen_item, enemy.global_position)
		dropped += 1
		
func pick_by_weight(items:Array) -> Dictionary:
	var total_weight := 0
	for item in items:
		total_weight+= item.get("weight", 1)
	var roll:= randi_range(0, total_weight -1)
	var current_sum := 0	
	for item in items:
		current_sum+= item.get("weight", 1)
		if roll < current_sum:
			return item
	
	return items[0]
		
func drop_item(data, position):
	var item_instance = preload("res://inventory/inventory_item.tscn").instantiate()
	item_instance.instance_item(data["type"], data["name"], data["function"], data["texture"])
	enemy.get_parent().call_deferred("add_child", item_instance)
	item_instance.global_position = position
	item_instance.velocity = (_direction * -knockback_speed).rotated(randf_range(-0.8,0.8))*randf_range(0.9, 1.2)
