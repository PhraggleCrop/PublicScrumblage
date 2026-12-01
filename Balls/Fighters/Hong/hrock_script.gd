extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var weapon_hitbox = $"../WeaponHitbox"
signal connected

func _ready():
	super()
	if ball.skin=="Summer":
		%TFlash.texture=load("res://Balls/Fighters/Hong/summer_Rock.png")
		%RockExplode.texture=load("res://Balls/Fighters/Hong/summer_Rock.png")
	if ball.skin == "Halloween":
		%TFlash.texture=load("res://Balls/Fighters/Hong/Halloween/mako_ball.png")
		%RockExplode.texture=load("")
	await get_tree().create_timer(0.1).timeout
	ball.bounce_wall.connect(bounced.unbind(1))
	ball.set_collision_layer_value(3,true)
	sc.set_base_stat("Hitbox.active",true)
	
var bounce_count=3
var rocktimer = 0
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		delete()
		
func _physics_process(delta):
	
	if rocktimer == 0:
		%TFlash.emitting = true
	rocktimer += 1
	
	if !HitstopManager.hitstopped:
		if is_instance_valid(%RockSprite):
			%RockSprite.rotation_degrees += 10
func hit_process(data):
	if ball.visible==false:
		return
	var fireball_meter:float=50
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	
	if attacker==ball:
		StatusEffectManager.set_effect(ball,victim,"STUNNED",1)
		delete()
		
@onready var danger_zone: Hitbox = $"../DangerZone"
@onready var animation_player: AnimationPlayer = $"../Boom/AnimationPlayer"
@onready var boom: Node2D = $"../Boom"


func delete():
	if $"../WeaponHitbox".visible==false:
		return
	SoundQueue.play("res://Assets/deltarune explosion.mp3",1,0.6)
	ball.set_collision_layer_value(3,false)
	sc.set_base_stat("Hitbox.active",false)
	danger_zone.detect_tick()
	animation_player.play("Boom")
	%RockExplode.emitting = true
	boom.global_position=ball.global_position
	$"../WeaponHitbox".visible=false
	await animation_player.animation_finished
	
	
	#await get_tree().create_timer(1.0).timeout
	ball.queue_free()
