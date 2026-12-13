class_name TreeHitBox extends HitBox

func TakeDamage(hurt_box:HurtBox)-> void:
	Damaged.emit(hurt_box)
