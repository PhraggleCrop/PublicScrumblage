extends BehaviourScript
signal connected

@onready var visuals = $"../Visuals"

@onready var default = $"../Visuals/Default/Default"
@onready var team_color = $"../Visuals/TeamColor"

@onready var charge = $"../Charge"


var hydra_image = preload("uid://cij4hf6nxr3yr")

var dl_dmg : int = 3
var meter_gain : float = 5.0

var bounceTimer : float = 2.0

var install : bool = false

var bounce_tick : bool = true
var bounce_tick_controller = false:
	get:
		return bounce_tick
	set(value):
		bounce_tick = value
		#print(value) 
		#critController.emit(value) # emits when aggromode is true

var turning : bool = false
var aiming : bool = false
var can_bounce : bool = false

func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
	await delay(0.1)
	can_bounce = true
	dmg_set()

var bounce_count = 3

func bounced():
	if !can_bounce:
		return
	if bounce_count <= 0:
		ball.set_wall_collide(false)
		return
	if !turning:
		bounce_count -= 1
	
	turning = true
	sc.add_modifier("Ball.velocity", 2, 0.0, "AIMING")
	ball.set_velocity(ball.get_velocity().normalized())
	# turn to aim
	default.active = false
	team_color.active = false
	aiming = true
	await delay(1.0)
	charge.play()
	default.active = true
	team_color.active = true
	sc.remove_modifier("AIMING")
	aiming = false
	ball.set_velocity(Vector2.from_angle(visuals.rotation) * 1500)
	turning = false

	if bounce_count <= 0:
		ball.set_wall_collide(false)

func _physics_process(delta):
	if ball.freezed:
		return
	if HitstopManager.hitstopped:
		return

	if aiming:
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT.rotated(visuals.rotation)
		visuals.rotation = lerp_angle(visuals.rotation, dir.angle(), 0.05)

func aim(duration: float):
	var start_angle = ball.rotation
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(ball.rotation)
	dir = Vector2.RIGHT.rotated(dir.angle())
	var tween = create_tween()
	tween.tween_method(
		func(t):
			if !is_instance_valid(ball):
				return
			ball.rotation = lerp_angle(start_angle, dir.angle(), t),
		0.0,
		1.0,
		duration
	)
	await tween.finished
	return

func dmg_set():
	dl_dmg = randf_range(1.0, 8.0)
	if install:
		dl_dmg = 8
	sc.set_base_stat("HitboxDamager.damage", dl_dmg/2.0)
	
func hit_process(data):
	
	if (!is_instance_valid(ball)):
		return
	dmg_set()
	
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	if victim.is_in_group("AntiInteract"):
		return
	if attacker == ball:
		StatusEffectManager.set_effect(ball,victim,"CHILLED", dl_dmg)
		connected.emit(meter_gain*victim.get_value_scale(), victim)

func delete():
	ball.queue_free()
