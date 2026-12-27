class_name HoeHurtBox extends HurtBox

func _can_damage(a:Area2D) -> bool:
	return a is TillSpotHitBox
