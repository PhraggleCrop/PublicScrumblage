extends "res://Balls/Fighters/Kordell/kordell_script.gd"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	EventManager.dodge_event.connect(dodge_check)

func update_scale():
	sc.set_base_stat("Ball.velocity", 900.0 + 4750.0 * pow(scale_val(), 3))
	sc.set_base_stat("Ball.mass", 1 - 0.99 * pow(scale_val(), 1.4))
	var dodge_val=base_dodge+max_dodge * pow(scale_val(),1.4)
	sc.set_base_stat("Ball.dodge_rate",dodge_val)
	sc.set_base_stat("Ball.normalizer_speed_up",40 + 1000* pow(scale_val(), 2))
	
func dodge_check(attacker,dodger):
	if dodger==ball:
		SoundQueue.play("res://Balls/Fighters/Kordell/Super/explosion.wav",1,0.85)
	
		%Dodge.play("Dodge")
		%Dodge.seek(0)
		%Shockwave.restart()
		%Shockwave.emitting=true
		%DangerZone.detect_tick()

func _process(delta):
	var dur = 0.25 + 0.35* pow(scale_val(), 2)
	%AfterImagerSB.duration = dur
	%AfterImagerSB.shrink_scale = 0.7 - 0.7* pow(scale_val(), 2)
	%AfterImagerSB.delay = 0.04-0.04* pow(scale_val(), 1.5)
	%AfterImagerSB.starting_a = 0.4 + 0.6* pow(scale_val(), 2)
	
	var amt = 1+6*pow(meter_manager.scale_value(),2.5)
	%DescName.offset_transform_position = Global.get_random_direction()*amt

func hit_process(data):
	super(data)
	if data["ATTACKER"] != ball:
		return
	
	if data["ID"] != "Shockwave":
		return
	
	var victim = data["VICTIM"]
	if victim.team == ball.team:
		return
	if victim.is_in_group("AntiInteract"):
		return
		
	StatusEffectManager.set_effect(ball,victim,"INSTASHOCK",1)
	StatusEffectManager.set_effect(ball,victim,"ELECTRO",1)
	update_scale()
	
	
	
