extends "res://Balls/Fighters/Somnia/somnia_script.gd"
const SOMNI_IMP = preload("uid://bqj473641s0io")

var imp_count=1


func _ready():
	super()
	seek_strength=0.05
	sleep_gain=1
	form_speed=780
	form_rr=8
	sleep_amount=2
	
func gain_sleep(value):
	imp_count+=value
	sleep_text()
const SOMNI_POOF = preload("uid://cgo4d7cvd3ok3")

func hit_process(data:Dictionary):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	
	if spawn_list.has(attacker):
		StatusEffectManager.set_effect(ball,victim,"SLEEPING",0.7)
		ParticleSpawner._spawn_particle_effect(SOMNI_POOF,attacker.global_position)
		SoundQueue.play("res://Balls/Fighters/Somnia/sup_form/shh.wav")
		attacker.queue_free()
	return

func flash():
	SoundQueue.play("res://Sounds/synthwave-pack-music-box-synth_C_minor.wav",0.85,0.6)
	SoundQueue.play("res://Balls/Fighters/Somnia/sup_form/sigilkore-laugh_138bpm_A#_minor.wav")
	for i in range(imp_count):
		spawn_thing(SOMNI_IMP)
		
	
	slept.clear()
	point_light_2d.energy=2
	var tween = create_tween()
	tween.tween_property(point_light_2d,"energy",0.6,0.5)
	flashing=0.3
	sleep_strength=sleep_val()
	sleep_text()
	


func sleep_text():
	%LV.text="IMP COUNT: "+str(floor(imp_count))
