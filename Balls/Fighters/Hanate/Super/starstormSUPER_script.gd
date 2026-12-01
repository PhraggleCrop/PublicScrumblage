extends BehaviourScript

@onready var danger_zone = $"../ExplosionRadius"
@onready var hit_gain: Node = $HitGain

signal connected
var fb_dmg=2
var meter_gain :float = 6.5
func _ready():
	super()
	attack()
		
func attack():
	var rand_trail = str(randi_range(1,2))
	SoundQueue.play("res://Balls/Fighters/Hanate/Sounds/starstorm_trail_" + rand_trail + ".wav", 1.0, 0.35)
	$"../AreaCircle".emitting = true
	$"../AreaDotted".emitting = true
	
	await delay(0.7)
	var rand_explode = str(randi_range(1,4))
	SoundQueue.play("res://Balls/Fighters/Hanate/Sounds/starstorm_explode_" + rand_explode + ".wav", 1.0, 0.35)
	SoundQueue.play("res://Balls/Fighters/Hanate/Sounds/starstorm_land.wav", 1.3, 0.2)
	Global.quake_trigger.emit(0.8)
	
	$"../AreaCircle".visible = false
	$"../AreaDotted".visible = false
	
	check()
	
	await delay(1)
	
	ball.queue_free()

func check():
	var bodies = danger_zone.get_overlapping_bodies()
	bodies.erase(ball)
		#await get_tree().process_frame
	
	$"../Boom2".global_position=ball.global_position
	$"../Boom2/AnimationPlayer".play("Boom")
	%Burst.emitting = true
	
	
	for i in bodies:
		if !i is BallBodyBase:
			continue
		if i.team==ball.team:
			continue
		damage(i)
	return

func damage(victim):
	var dir = ball.global_position.direction_to(victim.global_position)
	
	var data_dict={"DAMAGE": 6,
				"ATTACKER":ball,
				"VICTIM":victim,
				"KNOCKBACK":60,
				"DIRECTION":dir,
				"CRIT_CHANCE":0.0,
				"CRIT_MULTIPLIER":1,
				"TYPE":["EXPLOSION"],
				"SFX":"",
				"ID":"STARSTORM",
				"HITSTOP_SCALE":0.8,
				"MISC":{}}
	EventManager.hit.emit(data_dict)
