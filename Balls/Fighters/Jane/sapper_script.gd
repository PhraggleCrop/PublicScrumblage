extends BehaviourScript

var attached:BallBodyBase

func _ready():
	super()
	$"../Sapbox".hit_ball.connect(trap)
	$"../GPUParticles2D".emitting=false
	
var delaay_tick = 0.2

func trap(victim):
	if !victim.is_in_group("Main"):
		return
	if victim.team==ball.team:
		return
	
	if victim.is_in_group("AntiInteract"):
		return
	
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("Ball.collision_disabled",true)
	ball.z_index=1
	attached = victim
	attached.tree_exiting.connect(func del():queue_free())
	$"../GPUParticles2D".emitting=false
	
	await delay(delaay_tick)
	if !is_instance_valid(victim):
		ball.queue_free()
		return
	StatusEffectManager.set_effect(ball.creator_ball,victim,"ELECTRO",1)
	await delay(delaay_tick)
	if !is_instance_valid(victim):
		ball.queue_free()
		return
	StatusEffectManager.set_effect(ball.creator_ball,victim,"ELECTRO",1)
	await delay(delaay_tick)
	if !is_instance_valid(victim):
		ball.queue_free()
		return
	StatusEffectManager.set_effect(ball.creator_ball,victim,"ELECTRO",1)
	await delay(delaay_tick)
	if !is_instance_valid(victim):
		ball.queue_free()
		return
	StatusEffectManager.set_effect(ball.creator_ball,victim,"ELECTRO",1)
	await delay(delaay_tick)
	if !is_instance_valid(victim):
		ball.queue_free()
		return
	StatusEffectManager.set_effect(ball.creator_ball,victim,"ELECTRO",1)
	
	await delay(2.6)
	ball.queue_free()

var planted=false

func _physics_process(delta: float) -> void:
		
	if attached!=null:
		ball.global_position = attached.global_position
		return
	
	if planted:
		return
	if ball.get_velocity().length()<=10:
		planted=true
		ball.set_collision_layer_value(3,false)
		
		await delay(1)
		$"../GPUParticles2D".emitting=true
		await delay(0.15)
		sc.set_base_stat("Hitbox.active",true)
		
	
	
	
	
	return
