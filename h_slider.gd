extends HSlider

@onready var texture_progress_bar: TextureProgressBar = self.get_parent()

func _ready() -> void:
	await $"../../../../../..".settings_loaded
	texture_progress_bar.min_value=min_value
	texture_progress_bar.max_value=max_value
	texture_progress_bar.value = value
	texture_progress_bar.step = step
	value_changed.connect(func(new_val:float): texture_progress_bar.value = new_val)
