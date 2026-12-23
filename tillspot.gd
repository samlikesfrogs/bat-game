extends Sprite2D
@onready var _hit_box: HitBox = $HitBox
var hp := 1
@export var spawnable_items:Array = [{"type":"wood", "name":"small log", "function":"", "texture":preload("res://aart/decorations/log.png")}]
var dead:bool = false
var _direction:Vector2

func _ready() -> void:
	_hit_box.Damaged.connect(_take_damage)

func _take_damage(hurt_box:HurtBox):
	#audio_stream_player_2d.play()
	hp -= hurt_box.damage
	if hp <= 0:
		$HitBox.set_deferred("disabled", true)
		var tween := create_tween()
		tween.tween_property($".", "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.2)
		drop_rand_items(1)
		await tween.finished
		tween.finished.connect($".".queue_free)

func drop_rand_items(count):
	var dropped = 0
	while dropped < count:
		drop_item(spawnable_items[randi()% spawnable_items.size()], Vector2(self.global_position.x, self.global_position.y-2))
		dropped += 1
		
func drop_item(data, drop_pos):
	var item_instance = preload("res://inventory/inventory_item.tscn").instantiate()
	item_instance.instance_item(data["type"], data["name"], data["function"], data["texture"])
	self.get_parent().call_deferred("add_child", item_instance)
	item_instance.global_position = drop_pos
	item_instance.velocity = (_direction * -20).rotated(randf_range(-0.8,0.8))*randf_range(0.9, 1.2)
