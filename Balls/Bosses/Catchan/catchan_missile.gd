extends BehaviourScript
@onready var blinky: AnimationPlayer = $"../Blinky"
const EXPLOSION = preload("uid://bhf0q3go46t3j")

signal connected
func _ready():
	super()
	blinky.play("blink")
	await delay(1)
	delete()

		
func hit_process(data):
	var attacker=data["ATTACKER"]
	if attacker==ball:
		print("attacked")
		delete()

func delete():
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_EXPLODE.wav",1,0.3)
	var explode = spawn_thing(EXPLOSION,true,false)
	explode.scale = Vector2(0.5,0.5)
	ball.queue_free()

func _physics_process(_delta):
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.add_velocity(dir*30)
