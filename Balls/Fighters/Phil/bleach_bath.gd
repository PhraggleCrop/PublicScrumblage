extends Area2D
var team
var timer:float=0.0
var str=1
var ball:BallBodyBase

func _ready():
	if ball.skin=="Summer":
		$Sprite2D.modulate=Color("ffffff8d")
	var val = get_scale_value(str)
	scale=Vector2(val,val)
	await STimer.delay(4.0)
	queue_free()

func get_scale_value(stacks:int) -> float:
	var base = 0.75
	var growth_per_stack = 0.075
	var soft_cap = 8

	var linear_stacks = min(stacks, soft_cap)
	var extra_stacks = max(stacks - soft_cap, 0)

	var val = base + growth_per_stack * linear_stacks
	val += growth_per_stack * sqrt(extra_stacks)
	return val

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	timer+=delta
	if timer>0.15:
		timer=0.0
		heal()

func heal():
	var bodies = get_overlapping_bodies()
	for i in bodies:
		if !i is BallBodyBase:
			continue
		if i.team == team:
			if i.is_in_group("Main"):
				StatusEffectManager.set_effect(ball,i,"HEALING",0.4)
		else:
			StatusEffectManager.set_effect(ball,i,"TOXIC",0.4)
