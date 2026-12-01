extends BehaviourScript
signal connected

@onready var hitbox_damager: HitboxDamager = $"../Visuals/BulletHitbox/HitboxDamager"
@onready var rotater = $"../Rotater"

const BODY_SEGMENT = preload("uid://bd2ntjcf2i28v")

var dl_dmg : int = 3
var meter_gain : float = 5.0
var speed : float = 300

var bounceTimer : float = 2.0

var install : bool = false
var turning : bool = true

var bounce_tick : bool = true
var bounce_tick_controller = false:
	get:
		return bounce_tick
	set(value):
		bounce_tick = value
		#print(value) 
		#critController.emit(value) # emits when aggromode is true

var segment_amount : int = 4
var segment_array : Array = []

func _ready():
	super()
	
	await delay(0.1)
	dmg_set()
	for i in range(segment_amount):
		# spawn body segment
		await get_tree().physics_frame
		SoundQueue.play("res://Balls/Fighters/Hones/Hones_End/dragons/flame/segment_spawn.ogg", 1.0, 0.5)
		var newSegment = BODY_SEGMENT.instantiate()
		newSegment.set_up_ball(ball)
		segment_array.append(newSegment)
		newSegment.z_index = -2
		if i == 0:
			newSegment.target = ball
		else:
			newSegment.target = segment_array[i - 1]
		if i == segment_amount - 1:
			newSegment.tail = true
		add_child(newSegment)
		await delay(0.5)
	turning = false
	await delay(2)
	delete()


func dmg_set():
	dl_dmg = randf_range(1.0, 8.0)
	if install:
		dl_dmg = 8
		
func _physics_process(delta):
	if turning:
		var dir = Vector2.RIGHT.rotated(rotater.rotation)
		ball.set_velocity(speed * dir)
		speed += 10
	for i in segment_array:
		i.move_segment()

func hit_process(data):
	dmg_set()

	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	if victim.is_in_group("AntiInteract"):
		return
	if attacker == ball && id == "HONES_SERPENT":
		#print(attacker)
		StatusEffectManager.set_effect(ball,victim,"BURNING", dl_dmg, {"SOURCE":attacker})
		connected.emit(meter_gain*victim.get_value_scale(), victim)


func delete():
	ball.queue_free()
