class_name HurtBox extends Area2D
@export var damage:int

func _ready() -> void:
	area_entered.connect(AreaEntered)

func _process(_delta: float) -> void:
	pass
	
func AreaEntered(a:Area2D)->void:
	if _can_damage(a):
		a.TakeDamage(self)
	
func _can_damage(a:Area2D)->bool:
	return a is HitBox
