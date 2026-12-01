extends BehaviourScript
var timer = 300
const EXPLOSION = preload("uid://burvjv6xk0kah")
var done = false

func _ready():
	super()

func _physics_process(_delta):
	timer -= 60*_delta
	var timer_display:int = max(ceil(timer/60),0)
	$"../Timer".text = str(timer_display)
	if timer <= 0:
		delete()

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim=data["VICTIM"]
	var id = data["ID"]
	if attacker==ball:
		if id=="IceBomb":
			StatusEffectManager.set_effect(ball,victim,"CHILLED",10)
		else:
			StatusEffectManager.set_effect(ball,victim,"CHILLED",5)

func delete():
	if done:
		return
	done = true
	spawn_thing(EXPLOSION,true,false)
	$"../Hitbox".active = true
	$"../Hitbox2".active = true
	await delay(0.1)
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_EXPLODE.wav",1,0.7)
	ball.queue_free()
