extends BehaviourScript
# this is just to show what the differences between a boss and normal ball is

@onready var myself: BallBodyBase = $".."

@onready var spawn_animation: AnimationPlayer = $"../SpawnAnimation"
@onready var banner_animation = $"../BANNER/BannerAnimation"

# make sure the following signals and variable are named exactly this. but its okay if they dont have these
# raid mode is coded in a way that you can actually place normal ball characters into the boss res
# but if you want a special intro or a way to shake a camera be sure to use these.
signal intro_finished # lets the gamemode know when to start the round
signal banner_finished
signal shake_camera(amount : float) # shakes the camera
signal phase_2

@export var hasIntro : bool = true # the main raid gd checks to see if this variable exists and if it's true or not
# you can turn this off to skip the intro

var is_charging = false
var mid_charge = false
var active_takeover = false
var takeover_victim
var takeover_victim_team
var takeover_timer = 600
var sequence = 1
var crisis_mode = false

@onready var weapon_hitbox: Hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var weapon: Sprite2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"
@onready var takeover_hitbox: Hitbox = $"../TakeoverHitbox"
@onready var visuals: VisualBody = $"../Visuals"
@onready var takeover_progress: TextureProgressBar = $"../Visuals/RadialProgress/TakeoverProgress"
@onready var clash_bouncer: ClashBouncer = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer"
@onready var team_color: Sprite2D = $"../Visuals/TeamColor"
var purp_aggro = load("uid://bbgdckffq5hg")
@onready var spin_hitbox: Hitbox = $"../SpinHitbox"
@onready var slash_particle: GPUParticles2D = $"../SlashParticle"
@onready var slash_particle_2: GPUParticles2D = $"../SlashParticle2"
@onready var health_manager: HealthManager = $"../HealthManager"
const VIRA_BULLET = preload("res://Balls/Bosses/Vira/vira_bullet.tscn")
@onready var possession_audio: AudioStreamPlayer = $"../PossessionAudio"

@onready var vira_ears: Sprite2D = $"../Visuals/BunnyEars/ViraEars"
@onready var possession_ears: Sprite2D = $"../Visuals/BunnyEars/PossessionEars"

@onready var scythe_1: Node2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual"
@onready var scythe_2: Node2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual2"

@onready var point_1: Marker2D = $"../ProjectilePoints/Point1"
@onready var point_2: Marker2D = $"../ProjectilePoints/Point2"
@onready var point_3: Marker2D = $"../ProjectilePoints/Point3"
@onready var point_4: Marker2D = $"../ProjectilePoints/Point4"

@onready var portal_1: GPUParticles2D = $"../Portals/Portal1"
@onready var portal_2: GPUParticles2D = $"../Portals/Portal2"
@onready var portal_3: GPUParticles2D = $"../Portals/Portal3"
@onready var portal_4: GPUParticles2D = $"../Portals/Portal4"


func _ready():
	super()
	ball.team_setted.connect(raid_check, 4)
	$ChargeLooper.trigger.connect(attack_sequence)
	ball.bounce_wall.connect(wall_bounce)
	EventManager.died.connect(possess_check)
@onready var vira_spawn_animation = $"../VIRASpawnAnim/VIRASpawnAnim"

func raid_check(t_id):
	if Global.game_mode != 3 or (Global.game_mode == 3 and (!hasIntro or t_id == 1)): # to skip intro
		myself.visible = true

func start_intro(): # plays the animation
	print('intro playing')
	vira_spawn_animation.play('spawn_animation')
	await vira_spawn_animation.animation_finished
	intro_finished.emit() # waits for the animation to finish before beginning the round

func open_banner():
	banner_animation.play('banner_anim')
	await banner_animation.animation_finished
	banner_finished.emit()

func camera_shake(amount : float):
	shake_camera.emit(amount)

func attack_sequence():
	if active_takeover:
		return
	if health_manager.health <= health_manager.max_health / 2 and !crisis_mode:
		crisis_mode = true
		if sequence < 3:
			sequence = 3
		$"../Visuals/Default".set_visual("Phase2")
		$"../Visuals/Hurt".set_visual("Phase2")
		SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_WOKE.wav",1,0.7)
		%Phase2Eye1.emitting = true
		%Phase2Eye2.emitting = true
		EventManager.special_move(ball,null,"res://Balls/Bosses/Vira/viraSFX/VIRA_PHASE2.wav")
		await HitstopManager.resume
		phase_2.emit()
		await delay(0.5)
		reset_face()
		return
	if sequence == 1 or sequence == 3:
		spin_slash()
		sequence += 1
	elif sequence == 2 or sequence == 4:
		shoot_attack()
		sequence += 1
	else:
		takeover_charge()
	print(str(sequence))

func takeover_charge():
	$"../Visuals/Default".set_visual("Charging")
	if active_takeover:
		return
	is_charging = true
	no_weapon()
	SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_CHUCKLE.wav",1,0.7)
	sc.set_base_stat("HitProcessor.immune",true)
	sc.add_modifier("Mood.disabled",2,true,"Charging")
	sc.add_modifier("Ball.mass",2,9,"Charging")
	sc.add_modifier("Ball.bounce_speed_boost",1,0.0,"Charging")
	sc.add_modifier("Ball.velocity",1,0.1,"Buildup")
	sc.add_modifier("Ball.normalizer_speed_down",2,5,"Buildup")
	
	await delay(0.7)
	
	mid_charge = true
	SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_CHARGE.wav",1,0.7)
	ball.add_to_group("AntiGrapple")
	sc.remove_modifier("Buildup")
	sc.set_base_stat("Ball.ball_collide",false)
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(2500))
	sc.set_base_stat("TakeoverDash.active",true)

func wall_bounce(testVar):
	if mid_charge:
		end_charge()
	if active_takeover:
		var randomNumber = randf_range(0,1)
		if randomNumber <= 0.2:
			PopUpManager.emote_effect(ball,purp_aggro,117)
			var dir = Global.dir_closest_ball(ball)
			if dir == Vector2.ZERO:
				return
			takeover_victim.set_velocity(dir*(ball.get_velocity().length()+65))

func end_charge():
	if mid_charge:
		is_charging = false
		mid_charge = false
		yes_weapon()
		sc.set_base_stat("TakeoverDash.active",false)
		print("Done Charging")
		if !active_takeover:
			sc.set_base_stat("Ball.ball_collide",true)
			sc.set_base_stat("HitProcessor.immune",false)
			ball.remove_from_group("AntiGrapple")
			if crisis_mode:
				sequence = 5
			else:
				sequence = 3
			reset_face()
		else:
			if crisis_mode:
				sequence = 3
			else:
				sequence = 1
		sc.remove_modifier("Charging")

func spin_slash():
	$"../Visuals/Default".set_visual("Spinning")
	$"../Visuals/Hurt".set_visual("Spinning")
	var slash_cycle = 1
	if crisis_mode:
		slash_cycle = 2
	while slash_cycle > 0:
		no_weapon()
		sc.add_modifier("Ball.velocity",1,0.1,"Buildup")
		sc.add_modifier("Ball.normalizer_speed_down",2,5,"Buildup")
		SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_SPINSTART.wav",1,0.7)
		await delay(0.3)
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO:
			ball.set_velocity(Vector2(randi_range(-1,1), randi_range(-1,1)) * 1500)
		else:
			ball.set_velocity(dir*(1500))
		await delay(0.1)
		sc.set_base_stat("CounterSlash.active",true)
		SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_SPINATK.wav",1,0.7)
		if slash_cycle == 2:
			slash_particle_2.emitting = true
		else:
			slash_particle.emitting = true
		await delay(0.2)
		sc.set_base_stat("CounterSlash.active",false)
		sc.remove_modifier("Buildup")
		yes_weapon()
		slash_cycle -= 1
	reset_face()

func shoot_attack():
	no_weapon()
	SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_BULLETSTATE.wav",1,0.7)
	$"../Visuals/Default".set_visual("Shooting")
	$"../Visuals/Hurt".set_visual("Shooting")
	portal_1.emitting = true
	portal_2.emitting = true
	portal_3.emitting = true
	portal_4.emitting = true
	sc.add_modifier("Ball.velocity",1,0.1,"Buildup")
	sc.add_modifier("Ball.normalizer_speed_down",2,5,"Buildup")
	await delay(0.4)
	var cycles
	var cycle_speed = 1
	if crisis_mode:
		cycles = 2
		cycle_speed = 2
	else:
		cycles = 1
	while cycles > 0:
		shoot(point_1.global_position)
		await delay(0.15/cycle_speed)
		shoot(point_2.global_position)
		await delay(0.3/cycle_speed)
		shoot(point_3.global_position)
		await delay(0.15/cycle_speed)
		shoot(point_4.global_position)
		await delay(0.3/cycle_speed)
		cycles -= 1
	await delay(0.2)
	sc.remove_modifier("Buildup")
	portal_1.emitting = false
	portal_2.emitting = false
	portal_3.emitting = false
	portal_4.emitting = false
	reset_face()
	yes_weapon()

func shoot(point_no):
	SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_BULLET.wav",1,0.7)
	var bullet = spawn_thing(VIRA_BULLET)
	var dir = Global.dir_closest_ball(bullet,Global.get_random_direction())
	bullet.set_velocity(dir*2000)
	bullet.global_position=point_no

func no_weapon():
	sc.set_base_stat("Hitbox.active",false)
	weapon.visible = false

func yes_weapon():
	sc.set_base_stat("Hitbox.active",true)
	weapon.visible = true

var shatter_amount=0
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var boxID = data["ID"]
	if attacker == ball and boxID == "Takeover" and victim.is_in_group("Main"):
		#if EventManager.team_check_dict[victim.team].size()>1:
		active_takeover = true
		StatusEffectManager.set_effect(ball,victim,"STUNNED",0.5)
		takeover(ball.team,victim.team,victim)
		end_charge()
		
	if victim==takeover_victim:
		shatter_amount+=data["NEGATED_DMG"]/2.0
		%ShatterBuildup.text=str(int(shatter_amount))
		
func possess_check():
	if active_takeover and takeover_victim:
		if EventManager.alive_count(takeover_victim_team) > 1:
			return
		else:
				
			takeover_victim.stat_controller.remove_modifier("VIRUS")
			no_weapon()
			%SelfSlash.emitting = true
			takeover_victim.set_team(takeover_victim_team)
			sc.set_base_stat("SelfDamageHitbox.active",true)
	return
	
func takeover(my_team,victim_team,victim_ball):
	EventManager.special_move(ball,null,"res://Balls/Bosses/Vira/viraSFX/VIRA_LAUGH1.wav")
	if crisis_mode:
		takeover_timer = 600
	
	else:
		takeover_timer = 600
	takeover_progress.visible = true
	team_color.visible = false
	sc.add_modifier("Mood.disabled",2,true,"Takeover")
	$"../Visuals/Default".set_visual("Virus")
	$"../Visuals/Hurt".set_visual("Virus")
	possession_audio.playing = true
	sc.set_base_stat("HitboxDamager.knockback",0)
	sc.set_base_stat("ClashBouncer.ignore_clash",true)
	sc.set_base_stat("ClashBouncer.cleave",true)
	sc.set_base_stat("Rotater.rotation_rate",9)
	vira_ears.visible = false
	possession_ears.visible = true
	scythe_1.visible = false
	scythe_2.visible = true
	sc.set_base_stat("Ball.ball_scale",victim_ball.ball_scale)
	print("My team: "+str(ball.team)+". Their team: "+str(victim_ball.team))
	shatter_amount=0
	%ShatterBuildup.text="0"
	takeover_victim = victim_ball
	takeover_victim_team = victim_team
	takeover_victim.defeated.connect(takeover_remove.bind(takeover_victim))
	
	if EventManager.alive_count(takeover_victim_team)>1:
		takeover_victim.set_team(my_team)
		takeover_victim.stat_controller.add_modifier("HitProcessor.knockback_scale",1,0.0,"VIRUS")
		takeover_victim.stat_controller.add_modifier("HitProcessor.crit_immune",2,true,"VIRUS")
		takeover_victim.stat_controller.add_modifier("HitProcessor.damage_scale",1,0,"VIRUS")
		takeover_victim.stat_controller.add_modifier("Ball.velocity",1,1.5,"VIRUS")
		takeover_victim.stat_controller.add_modifier("Mood.disabled",2,true,"VIRUS")
		sc.set_base_stat("SelfDamageHitbox.active",false)
	else:
		print("SINGLE")
		no_weapon()
		sc.set_base_stat("SelfDamageHitbox.active",true)
	
	ball.add_to_group("AntiGrapple")
	takeover_victim.add_to_group("AntiGrapple")
	ball.add_to_group("AntiStatus")
	takeover_victim.add_to_group("AntiStatus")


func takeover_remove(tv):
	if tv==takeover_victim:
		end_takeover()
		takeover_victim=null
		


func _physics_process(_delta):
	var scale_val=pow(1.0-health_manager.health_scale(),2)
	
	%GlitchEffect.material.set_shader_parameter("shake_power",scale_val*0.025)
	%GlitchEffect.material.set_shader_parameter("shake_rate",scale_val)
	%GlitchEffect.material.set_shader_parameter("shake_color_rate",scale_val*0.175)
	%GlitchEffect.material.set_shader_parameter("radius",scale_val*0.5)
	
	var decrease_rate:float=1.0
	if active_takeover and takeover_victim!=null:
		if EventManager.alive_count(takeover_victim_team)<=1:
			decrease_rate=5.0
			
		ball.global_position = takeover_victim.global_position
		takeover_progress.value = takeover_timer
		
		if HitstopManager.hitstopped == false:
			if !takeover_victim.is_in_group("IsGrappling"):
				takeover_timer -= 60 * _delta * decrease_rate
				
			%SelfSlash.emitting = %SelfDamage.active==true
	if takeover_timer <= 0 and active_takeover:
		end_takeover()

func end_takeover():
	print("Takeover Ended")
	SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_POSSESSEND.wav",1,0.7)
	reset_face()
	takeover_victim.set_team(takeover_victim_team)
	team_color.visible = true
	active_takeover = false
	takeover_progress.visible = false
	possession_audio.playing = false
	no_weapon()
	sc.set_base_stat("ClashBouncer.cleave",true)
	sc.set_base_stat("ClashBouncer.ignore_clash",false)
	sc.set_base_stat("Rotater.rotation_rate",3.5)
	sc.set_base_stat("HitboxDamager.knockback",100)
	vira_ears.visible = true
	possession_ears.visible = false
	scythe_1.visible = true
	scythe_2.visible = false
	sc.set_base_stat("Ball.ball_scale",1.2)
	sc.set_base_stat("Ball.ball_collide",true)
	sc.set_base_stat("HitProcessor.immune",false)
	sc.remove_modifier("Takeover")
	##takeover_victim.stat_controller.set_base_stat("HitProcessor.immune",false)
	takeover_victim.stat_controller.remove_modifier("VIRUS")
	ball.remove_from_group("AntiGrapple")
	ball.remove_from_group("AntiStatus")
	takeover_victim.remove_from_group("AntiStatus")
	takeover_victim.remove_from_group("AntiGrapple")
	StatusEffectManager.set_effect(ball,takeover_victim,"STUNNED",2)
	if shatter_amount>0:
		StatusEffectManager.set_effect(ball,takeover_victim,"SHATTER",shatter_amount)
	%SelfSlash.emitting = false
	sc.set_base_stat("SelfDamageHitbox.active",false)
	await delay(1)
	
	yes_weapon()

func reset_face():
	if crisis_mode:
		$"../Visuals/Default".set_visual("P2Default")
		$"../Visuals/Hurt".set_visual("P2Default")
	else:
		$"../Visuals/Default".set_visual("Default")
		$"../Visuals/Hurt".set_visual("Hurt")
