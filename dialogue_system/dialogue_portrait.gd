class_name DialoguePortrait extends Sprite2D

@onready var voice_sfx: AudioStreamPlayer = $"../../voice_sfx"

var blink:bool = false: set = set_blink
var open_mouth:bool = false:set = set_open_mouth
var mouth_open_frames:int = 0
var audio_pitch:float = 1.0

func _ready() -> void:
	DialogueManager.letter_added.connect(check_mouth_open)
	
func set_blink(value:bool):
	blink=value
	
func set_open_mouth(value:bool):
	if open_mouth != value:
		open_mouth=value
		update_portrait()
	
func check_mouth_open(letter:String):
	if "aeiouy".contains(letter):
		open_mouth = true
		mouth_open_frames += 3
		voice_sfx.pitch_scale=randf_range(audio_pitch*0.96, audio_pitch*1.04)
		voice_sfx.bus = "SFX"
		voice_sfx.play()
	elif ".,?!".contains(letter):
		voice_sfx.pitch_scale=audio_pitch-0.1
		voice_sfx.play()
		mouth_open_frames = 0
	if mouth_open_frames >0:
		mouth_open_frames -=1
	if mouth_open_frames==0:
		if open_mouth==true:
			open_mouth=false
			voice_sfx.pitch_scale=randf_range(audio_pitch-0.02, audio_pitch+0.00)
			voice_sfx.play()

func update_portrait():
	if open_mouth==true:
		frame = 1
	else:
		frame = 0	
