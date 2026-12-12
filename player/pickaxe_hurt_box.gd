class_name PickaxeHurtBox extends HurtBox

func _can_damage(a:Area2D) -> bool:
	return a is RockHitBox
