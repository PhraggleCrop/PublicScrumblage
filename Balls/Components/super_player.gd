extends AnimationPlayer

##In your setup, add a white color rect into a clipper vers of your vs art

func _ready() -> void:
	play("SuperIntro")

func play_sound():
	SoundQueue.play("res://Sounds/Transforms.wav", 1.0, 1.2)
