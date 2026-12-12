class_name TreeHitBox extends HitBox

func _ready() -> void:
	pass
	
func _process(_delta: float) -> void:
	pass
	
func TakeDamage(hurt_box:HurtBox)-> void:
	print("damaged emitted")
	Damaged.emit(hurt_box)
