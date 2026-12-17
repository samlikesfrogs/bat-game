@tool
class_name InventoryItem extends CharacterBody2D
@export var item_type:String
@export var item_name:String
@export var item_texture:Texture
@export var item_function:String
@export var heal_amount:int = 1
var item_scene:PackedScene = preload("res://inventory/inventory_item.tscn")
@onready var sprite: Sprite2D = $Sprite2D
var player_in_range = false

func _ready() -> void:
	if not Engine.is_editor_hint():
		sprite.texture = item_texture

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		sprite.texture = item_texture
	if player_in_range:
		pickup_item()
		
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var collision_info = move_and_collide(velocity*delta)
	if collision_info: 
		velocity = velocity.bounce(collision_info.get_normal())
	velocity -= velocity*delta*4
		
func pickup_item():
	await get_tree().create_timer(0.15).timeout
	if item_type == "healing":
		if PlayerManager.player and PlayerManager.player.has_method("update_hp"):
			PlayerManager.player.update_hp(int(item_function))
		self.queue_free()
		return 
	var item = {
		"quantity":1,
		"type":item_type,
		"name":item_name,
		"function":item_function,
		"texture":item_texture,
		"scene":item_scene,
		}
	InventoryManager.add_item(item)
	self.queue_free()
		
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		player_in_range = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is Player:
		player_in_range = false

func set_item_data(data):
	item_type = data["type"]
	item_name = data["name"]
	item_function = data["function"]
	item_texture = data["texture"]
	
func instance_item(type, _name, function, texture):
	item_type = type
	item_name = _name
	item_function = function
	item_texture = texture
