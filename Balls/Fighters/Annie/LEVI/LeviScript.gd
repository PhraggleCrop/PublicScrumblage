extends BehaviourScript

@onready var animation = $"../AnimationPlayer"
@onready var levi = $"../LeviHitbox/Sprite2D"
@onready var audio = $"../AudioStreamPlayer"
func _ready():
	super()
	randomizePitch()
	check_the_fit()

func delete():
	ball.queue_free()
	
func hit_process(data:Dictionary):
	var attacker = data["ATTACKER"]
	if attacker == ball:
		SoundQueue.play("res://Sounds/recording-hit-metal.wav", 0.9, 0.2)
		StatusEffectManager.set_effect(ball.creator_ball,data["VICTIM"],"STUNNED",1)

func check_the_fit():
	match ball.skin:
		"OCWA":
			audio.stream = load("res://Balls/Fighters/Annie/SFX/truckkunSummoned.ogg")

func randomizePitch():
	var pitchChange = randf_range(0.9, 1.0)
	audio.pitch_scale = pitchChange

var paused = false
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		if $"../AnimationPlayer".is_playing():
			$"../AnimationPlayer".pause()
			paused = true
	else:
		if paused:
			$"../AnimationPlayer".play()
			paused = false
