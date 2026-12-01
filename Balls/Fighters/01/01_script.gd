extends BehaviourScript

@onready var gun_rotater = $"../GunRotater"
@onready var lazer_collision = $"../GunRotater/LazerArea/CollisionShape2D"
@onready var lazer_area = $"../GunRotater/LazerArea"
@onready var looper: Node = $Looper
@onready var punch_looper: Node = $PunchLooper
@onready var target_marker = $"../TargetMarker"

var bullet_res = load("uid://ckxlawi3jm2r5")
var rot_lock = null
var active :bool = false
var charging :bool = false
var shooting: bool = false
var lazering :bool = false

var target_marked :bool = false

@export var base_width := 0.8
@export var amplitude := 0.08
@export var speed := 40.0

## Stats that are reset to when 01 finishes an action

@onready var base_velocity :float = 500.0
@onready var base_bounce_speed_boost :float = 400.0
@onready var base_rotation_rate :float = 3.75
@onready var base_bounce_spin_boost :float = 8.0

@onready var ball_description = $"../StatsUI/BallStatDisplay/Box/DescriptionBox/Description"
@onready var ball_name = $"../StatsUI/BallStatDisplay/Box/DescriptionBox/Name"
@onready var win_quote = $"../StatsUI/BallStatDisplay/WinSpeech/WinBubble/Description"

@onready var cannon_anim = $"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/TextureAnims".get_animation("cannon_takeout")
@onready var gun_anim = $"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/TextureAnims".get_animation("gun_takeout")

@onready var laser_outer_rect = $"../GunRotater/LazerArea/ColorRect2"
@onready var laser_inner_rect = $"../GunRotater/LazerArea/ColorRect2/ColorRect3"
@onready var laser_outer_texture = $"../GunRotater/LazerArea/ColorRect2/LaserEndOuter"
@onready var laser_inner_texture = $"../GunRotater/LazerArea/ColorRect2/LaserEndOuter/LaserEndInner"

var after_delay=0.4
var turn_str=2

func _ready():
	super()
	if ball.skin == "Halloween":
		$"../GunRotater/LazerArea/ColorRect2/ColorRect3".color = Color("FFFFFF")
		$"../GunRotater/LazerArea/ColorRect2/LaserEndOuter/LaserEndInner".self_modulate = Color("FFFFFF")
		$"../Visuals/Default/Lazering".locked_visual = true
		$"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/Cannon".light_mask = 0
		$"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/Cannon/TextureProgressBar".visible = false
		%Punch.texture = load("uid://cpskimwa27s7g")
		
		shoot_sound = "uid://t8b5rhyntipp"
		charge_sound = "uid://c1kcgte2e8x72"
		charge_hit_sound = "uid://cprs7o78jt50e"
		laser_charge_sound = "uid://cytaus7hn136i"
		lock_on_sound = "uid://cimjlh6xrvvsx"
		
		%Target.texture = load("uid://b0350rgpdctcf")
		%Target.angular_velocity_min = 0
		%Target.angular_velocity_max = 0
		
		var cannon_scale_track = cannon_anim.find_track("Cannon:scale", 0)
		var cannon_position_track = cannon_anim.find_track("Cannon:position", 0)
		
		cannon_anim.track_set_key_value(cannon_position_track, 1, Vector2(105, -6))
		cannon_anim.track_set_key_value(cannon_position_track, 2, Vector2(90, -6))
		cannon_anim.track_set_key_value(cannon_scale_track, 1, Vector2(0.68, 0.68))
		cannon_anim.track_set_key_value(cannon_scale_track, 2, Vector2(0.65, 0.65))
		
		var gun_scale_track = gun_anim.find_track("Gun:scale", 0)
		
		gun_anim.track_set_key_value(gun_scale_track, 1, Vector2(0.67,0.67))
		gun_visual.offset = Vector2(4, 40)
		
		ball.set_skin.emit()
		
	if ball.skin == "Filler":
		ball.skin = "Amber"
		ball.set_skin.emit()
	
	lazer_area.visible=false
	## When status affect is applied, connect to this function
	EventManager.status_effected.connect(status_lazer)
	## Shoot on timed trigger
	looper.trigger.connect(shoot)
	punch_looper.trigger.connect(dash_punch)
	
	if ball.skin == "Amber":
		win_quote.text = "\"Looks like I had this one covered, bro! Hehe!\""
		win_quote.modulate = Color("C9391E")
		ball_name.text = "AMBER THE MECHANIC"
		ball_description.text = "Charges in to mark targets. \nOccasionally fires a barrage from her blaster. \nAt full meter, she releases stored energy with a big laser."
		%Punch.texture = load("uid://e5fpvfytm0m6")
		
		gun_visual.offset = Vector2(-38, 0)
		cannon_visual.offset = Vector2(-112, -36)
		laser_outer_rect.color = Color("FFEE73")
		laser_outer_texture.self_modulate = Color("FFEE73")
		laser_inner_rect.color = Color("fffae8")
		laser_inner_texture.self_modulate = Color("fffaef")
		%BeamWave.color = Color("fffaef")
		%LaserChargeUp.color = Color(13.867, 1.706, 0.698)
		$"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/Cannon/TextureProgressBar".visible = false
		$"../LazerLoop".stream = load("uid://ddtuvnvie4hj6")
		
		shoot_sound = "uid://bi84lk3yn6qmr"
		charge_hit_sound = "uid://dlvffo5bps7ei"
		laser_charge_sound = "uid://6kcp56aa04sd"
		
		$"../StatsUI/BallStatDisplay/VsSplash/SPLASHART".name_sound = load("uid://0qfm3pdgweaw")
		$"../StatsUI/BallStatDisplay/VsSplash/SPLASHART".name_text = "Amber"
		
		charge_delay = 0.3
		after_delay=0.25
		$PunchLooper.set_delay(4)
		$Looper.set_delay(10)
		turn_str=0.7
		charge_velocity=1600
		dash_down_norm=120
		shot_count=4
		marked_count=6
		charge_aim_speed=0.2
		
	await EventManager.round_start
	get_base_stats()
	#if get_tree().current_scene.get_node("HanateBall") && ball.skin == "Amber":
		#win_quote.text = "\"Sorry about that! Could I treat you to dinner after this to make it up?\""

## Base stat getting in case they get modified
func get_base_stats() -> void:
	base_velocity = sc.get_stat("Ball.velocity")
	base_bounce_speed_boost = sc.get_stat("Ball.bounce_speed_boost")
	base_rotation_rate = sc.get_stat("GunRotater.rotation_rate")
	base_bounce_spin_boost = sc.get_stat("GunRotater.bounce_spin_boost")
	
## While we shoot lazer, if we are afflicted by status effects that disable our behaviour script
## Hide the lazer
func status_lazer(data):
	var victim = data["VICTIM"]
	var strength = data["STRENGTH"]
	if victim==ball:
		if strength != -1:
			if sc.get_stat("BehaviourScript.behaviour_active")==false:
				lazer_area.visible=false
				$"../GunRotater/BeamParticles".visible = false
				sc.set_base_stat("LazerHitbox.collision_disabled",true)
				lazer_loop.volume_db=-80
		else:
			if sc.get_stat("BehaviourScript.behaviour_active")==true:
				lazer_area.visible=lazering
				$"../GunRotater/BeamParticles".visible = lazering
				sc.set_base_stat("LazerHitbox.collision_disabled",!lazering)
				lazer_loop.volume_db=7

@onready var autogain: Node = $Autogain

@export_category("Laser Balancing")
## Time laser takes to charge up in seconds.
@export var laser_charge_time: float = 2.2

## Aim speed of the laser when it starts, decays over time. Multiplied by 1.25 when a target is applied.
@export var initial_laser_aim_speed: float = 60

var laser_charge_sound := "uid://cf55saiuqhqqk"

var withyourpowerscombined := "uid://cvnerctyjru6f"
var lendmeyourpower := "uid://cqkqi4a48x6ph"
var lastjarobot := "uid://bqt0doe4dfh77"

var laser_va := [
	withyourpowerscombined,
	lendmeyourpower,
	lastjarobot
]
## Called when out lazer starts
## Disable out shoot trigger loop
## Set out active flag to true to indicate we are shooting
func lazer():
	if active:
		return
	punch_end()
	
	looper.active=false
	punch_looper.active = false
	active=true
	autogain.enabled=false
	
	## rot_lock is our target angle to aim before firing lazer
	$"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/Node2D/Count".visible=false
	cannon_toggle()
	punch_toggle(false)
	anims.play("RESET")
	anims.play("cannon_takeout")
	
	SoundQueue.play(laser_charge_sound, 1.0, 1.08)
	if ball.skin == "Halloween":
		var randomVA = laser_va.pick_random()
		SoundQueue.play(randomVA, 1.0, 0.95)
		MusicManager.pause_music()
		$"../LazerMusic".play()
		
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(gun_rotater.rotation)
	rot_lock = dir.angle()
	
	gun_rotater.rotate_to(rot_lock,laser_charge_time)
	
	sc.set_base_stat("GunRotater.rotation_rate",0)
	sc.set_base_stat("GunRotater.bounce_spin_boost",0.0)
	sc.set_base_stat("Ball.velocity",25)
	sc.set_base_stat("Mood.disabled",true)
	
	lazer_scale = 0.0
	
	$"../Visuals/Default".set_visual("Lazering")
	
	var speed_scale_twn := create_tween()
	var laser_charge_particle = %LaserChargeUp
	
	if ball.skin == "Halloween":
		laser_charge_particle = %LaserChargeUpAlt
		%PowerUp.active = true
		%AfterimagerCannon.active = true
		%LaserCharge.emitting = true
		var charge_scale_min_twn := create_tween()
		var charge_scale_max_twn := create_tween()
		
		%LaserCharge.scale_amount_min = 0.1
		%LaserCharge.scale_amount_max = 0.1
		charge_scale_min_twn.tween_property(%LaserCharge, "scale_amount_min", 0.5, 1.8)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
		
		charge_scale_min_twn.tween_property(%LaserCharge, "scale_amount_max", 0.5, 1.8)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	
	laser_charge_particle.emitting=true
	laser_charge_particle.speed_scale=1.5
	speed_scale_twn.tween_property(laser_charge_particle, "speed_scale", 8, 1.8)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	
	## Power up and wait delay before releasing lazer
	await delay(laser_charge_time)
	
	## Check if we can fire before enabling things
	if !Global.can_act(ball):
		lazer_end()
		return
	
	## Enable our collisions 
	Global.quake_trigger.emit(1.8)
	
	sc.set_base_stat("LazerHitbox.collision_disabled",false)
	laser_charge_particle.emitting = false
	$"../GunRotater/BeamParticles".visible = true
	%BeamBurst.restart()
	%BeamCircle.emitting = true
	%BeamLines.emitting = true
	%BeamWave.emitting = true
	
	if ball.skin == "Halloween":
		%PowerUp.active = false
		%Afterimager.active = true
		%LaserCharge.emitting = false
	
	$"../GunRotater".aim_method = "Linear"
	gun_rotater.aiming = true
	gun_rotater.aim_speed = initial_laser_aim_speed
	
	lazer_sound()
	
	lazering = true
	
	lazer_area.visible = true
	
	var tween := create_tween()
	
	tween.tween_property(self, "lazer_scale", 0.1, 0.15)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)

	tween.tween_property(self, "lazer_scale", 1.2, 0.08)\
		.set_trans(Tween.TRANS_EXPO)\
		.set_ease(Tween.EASE_OUT)

	tween.tween_property(self, "lazer_scale", 1.0, 0.05)
	await tween.finished
	ball.set_velocity((ball.get_velocity()-Vector2.RIGHT.rotated(gun_rotater.rotation)*500))
		
@onready var lazer_start = $"../LazerStart"
@onready var lazer_loop = $"../LazerLoop"

## Lazer sfx setip
func lazer_sound():
	lazer_start.play()
	lazer_loop.play()

## Function when lazer ends.
## Disables evernthing
func lazer_end():
	
	$"../GunRotater".aim_method = "Lerp"
	anims.play("fist_takeout")
	%BeamLines.emitting = false
	%BeamCircle.emitting = false
	%BeamWave.emitting = false
	
	SoundQueue.play("uid://b75byflmy75h2", 1.0, 0.7)
	%SmokeL.restart()
	%SmokeR.restart()
	
	if ball.skin == "Halloween":
		%Afterimager.active = false
		%AfterimagerCannon.active = false
		$"../LazerMusic".stop()
		MusicManager.resume_music()
		
	punch_toggle(true)
	cannon_toggle()
	$"../GunRotater/BeamParticles".visible = false
	
	autogain.enabled = true
	looper.active = true
	punch_looper.active = true
	sc.set_base_stat("LazerHitbox.collision_disabled",true)
	$"../LazerLoop".stop()
	rot_lock = null
	$"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/Node2D/Count".visible = true
	gun_rotater.aiming = false
	gun_rotater.locked = false
	lazering = false
	$"../Visuals/Default".set_visual("Default")
	lazer_collision.disabled = true
	var retract_tween := create_tween()
	sc.set_base_stat("GunRotater.rotation_rate",base_rotation_rate)
	sc.set_base_stat("GunRotater.bounce_spin_boost",base_bounce_spin_boost)
	sc.set_base_stat("Ball.velocity",base_velocity)
	sc.set_base_stat("Mood.disabled",false)
	
	retract_tween.tween_property(self, "lazer_scale", 0.01, 0.05)\
		.set_trans(Tween.TRANS_EXPO)\
		.set_ease(Tween.EASE_IN)
	await retract_tween.finished
	
	lazer_area.scale.y = 0.01
	lazer_area.visible = false
	active=false

var lazer_scale = 0.0
@onready var meter_manager = $"../MeterManager"

var lazer_tick = 0.0

## How much shooting the laser depletes the meter every second.
@export var laser_depletion : float = 20

@onready var lazering_sprite = $"../Visuals/Default/Lazering/Overlay"

func _physics_process(delta):
	if ball.skin == "Halloween":
		var hue = fmod(Time.get_ticks_msec() / 300.0 * 0.25, 1.0)
		lazering_sprite.modulate = Color.from_hsv(hue, 1.0, 1.0)
		$"../GunRotater/LazerArea/ColorRect2".color = Color.from_hsv(hue, 1.0, 1.0)
		$"../GunRotater/LazerArea/ColorRect2/LaserEndOuter".self_modulate = Color.from_hsv(hue, 1.0, 1.0)
		%BeamWave.color = Color.from_hsv(hue, 1.0, 1.0)
		%LaserChargeUpAlt.color = Color.from_hsv(hue, 1.0, 1.0)
		%LaserCharge.color = Color.from_hsv(hue, 1.0, 1.0)
		
	if HitstopManager.hitstopped:
		return
	
	## If sequence is active dynamically calculate visual for lazer
	if active:
		var t := Time.get_ticks_msec() / 1000.0
		var width = base_width + sin(t * speed) * amplitude
		width = width * lazer_scale
		lazer_area.scale.y=width
		lazer_tick+=delta
		
		## If lazer beam is firing, lose meter and adjust the aiming strength of rotater.
		## rotater.aim_speed is not tracked by stat_controller so we adjust directly
		if lazering:
			meter_manager.lose_meter(laser_depletion*delta)
			
			gun_rotater.aim_speed=lerpf(gun_rotater.aim_speed,8.5,0.3*delta)
			if meter_manager.meter<=0:
				lazer_end()
	else:
		## While not shooting lazer, check if meter is full to trigger lazer
		if meter_manager.meter == meter_manager.max_meter and !lazering and !charging and !shooting and rot_lock == null:
			lazer()
	
	## If we are shooting lazer, add velocity pushback on ball opposite to direction
	## Of the rotater
	if lazering:
		var dir = -gun_rotater.vec_dir()
		ball.add_velocity(dir*650*delta)
	
	if charging:
		var target_ball = Global.closest_to_dir(ball,ball.get_velocity().normalized(),ball.global_position)
		if target_ball:
			var current_dir = ball.get_velocity().normalized()
			var desired_dir = (target_ball.global_position - ball.global_position).normalized()
			
			var current_angle = current_dir.angle()
			var desired_angle = desired_dir.angle()
			var new_angle = lerp_angle(current_angle, desired_angle, turn_str * delta)
			
			var new_dir = Vector2.RIGHT.rotated(new_angle)
			ball.set_velocity(new_dir * ball.get_velocity().length())
			
			var val = ball.get_velocity().angle()
			
			gun_rotater.rotation = lerp_angle(gun_rotater.rotation, val, 0.8)
	
	# Aiming override when theres a marked target
	if shooting and target_marked:
		var target_dir = ball.global_position.direction_to(target_marker.global_position)
		gun_rotater.rotation = lerp_angle(gun_rotater.rotation, target_dir.angle(), gun_rotater.aim_speed)
	
## If bullet connects, gain meter
func bullet_connect(amt:float,bullet):
	if active:
		return
	if bullet.team == ball.team:
		meter_manager.gain_meter(amt)

@onready var anims = $"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/TextureAnims"

var imfalling := "uid://c0pldmw2fhstm"
var goodbye := "uid://1ib7mnx5sjvp"

var death_va := [
	imfalling,
	goodbye
]

var charge_hit_sound := "uid://dxoubdkkskm7n"
var lock_on_sound := "uid://dw4d5mbf4okl5"

## Sets all the tag stuff here
func hit_process(data:Dictionary):
	var attacker = data["ATTACKER"]
	var dmg = data["DAMAGE"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	
	if victim.is_in_group("AntiInteract"):
		return
	
	## Tag stuff
	if attacker == ball:
		if id == "01MarkATK":
			if !victim.is_in_group("Main"):
				%Punch.restart()
			if victim.is_in_group("Main"): 
				StatusEffectManager.set_effect(ball,victim,"STUNNED",0.2,{"SFXMUTE":true})
				SoundQueue.play(charge_hit_sound, 1.0, 0.9)
				Global.quake_trigger.emit(1.2)
				
				punch_visual.visible = false
				mark_hitbox.visible = false
				sc.set_base_stat("MarkHitbox.active", false)
				HitstopManager.set_histop(0.5)
				%Punch.restart()
				
				await %Punch.finished
				
				target_marker.apply_tag(victim)
				target_marked = true
				SoundQueue.play(lock_on_sound, 1.0, 2.2)
				%Target.restart()
				var particle_scale = victim.stat_controller.get_stat("Ball.ball_scale")
				%Target.scale = Vector2(particle_scale, particle_scale)
	
	if victim == ball:
		if dmg >= %HealthManager.health:
			if ball.skin=="Halloween":
				var randomVA = death_va.pick_random()
				await get_tree().create_timer(0.2).timeout
				SoundQueue.play(randomVA)
		if data["TYPE"].has("STATUS_EFFECT"):
			return
		if charging:
			punch_end()
		#if windup_charge:
			#windup_charge=false
			#punch_end()
@export_category("Dash Punch Balancing")
## Adjustment speed before charge starts.
@export var charge_aim_speed :float = 0.1

## Velocity at which 01 is launched at during the charge.
@export var charge_velocity :float = 1800

## Amount of time in seconds before 01 dashes.
@export var charge_delay = 0.65

var windup_charge=false

var charge_sound := "uid://dd752262hjef6"

var jarona1 := "uid://hpcquxukbjwd"
var jarona2 := "uid://c3funtvqbiba0"
var jarona3 := "uid://coyqhu45o1c88"
var jarona4 := "uid://k4w11kukcgki"

var jaronaVO := [
	jarona1,
	jarona2,
	jarona3,
	jarona4	
]

var dash_down_norm = 90

## Punch that tags the enemy if it lands
func dash_punch():
	#%HealthManager.add_armor(1)
	looper.active = false
	windup_charge=true
	punch_hitbox.visible = false
	$"../Visuals/Default".set_visual("Punch")
	anims.play("RESET")
	anims.play("wind_up")
	sc.set_base_stat("PunchHitbox.active", false)
	SoundQueue.play("uid://bg24cjw0rcvu3", 1.0, 0.8)
	
	var dir = Global.dir_closest_ball(ball,gun_rotater.vec_dir())
	rot_lock = dir.angle()
	var diff = wrapf(rot_lock - gun_rotater.rotation, -PI, PI)
	if sign(sc.get_stat("GunRotater.angular_velocity"))!=sign(diff):
		gun_rotater.flipper()
	
	gun_rotater.aiming = true
	gun_rotater.aim_speed = charge_aim_speed
	sc.set_base_stat("Mood.disabled", true)
	sc.set_base_stat("Ball.velocity",50.0)
	sc.set_base_stat("Ball.bounce_speed_boost",0.0)
	sc.set_base_stat("Ball.normalizer_speed_down", dash_down_norm)
	sc.set_base_stat("GunRotater.rotation_rate",0.01)
	sc.set_base_stat("GunRotater.bounce_spin_boost",0.0)
	
	await delay(charge_delay)
	
	if ball.skin == "Halloween":
		var random_voice = jaronaVO.pick_random()
		SoundQueue.play(random_voice)
	
	if windup_charge==false:
		return
	charging = true
	windup_charge=false
	
	%DashBurst.restart()
	%BootFlame2.restart()
	%BootFlame1.restart()
	%BootTrail2.emitting = true
	%BootTrail1.emitting = true
	
	gun_rotater.aiming = false
	gun_rotater.locked = true
	SoundQueue.play(charge_sound, 1.0, 0.8)
	
	var charge = gun_rotater.vec_dir()
	ball.set_velocity(charge*(charge_velocity))
	mark_toggle(true)
	
	await delay(after_delay)
	if !target_marked: mark_toggle(false)
	punch_end()

@export_category("Bullet Balancing")
## Amount of bullets shot per volley.
@export var shot_count :int = 3

## Volley count against marked target.
@export var marked_count:int = 5

## Aim speed when a target is applied.
@export var shooting_aim_speed :float = 0.2

## Time between bullets in a volley in seconds.
@export var shoot_delay :float = 0.15

## Time between bullets in a volley in seconds.
@export var marked_delay :float = 0.1

var grunt1 := "uid://dhd5jfp3ggkfo"
var grunt2 := "uid://cwwtu2djliuir"

var trymyflavor := "uid://vkecg4x5h2yp"
var takethat := "uid://b8aqgk2dhmuas"
var nonono := "uid://pvlpdbmt7r7l"
var predictablecreature := "uid://bojhgx2ref5ol"
var itsmyjarobot := "uid://bdpk4ujvaek55"
var glue := "uid://cvml4jshcadb5"

var hw_01_grunts := [
	grunt1,
	grunt2,
]

var marked_vas := [
	trymyflavor,
	takethat,
	nonono,
	predictablecreature,
	itsmyjarobot,
	glue
]

## Script for shooting bullets and aiming
func shoot():
	
	punch_looper.active = false
	anims.play("RESET")
	anims.play("gun_takeout")
	punch_toggle(false)
	gun_toggle(true)
	shooting = true
	var dir = Global.dir_closest_ball(ball,gun_rotater.vec_dir())
	rot_lock = dir.angle()
	var diff = wrapf(rot_lock - gun_rotater.rotation, -PI, PI)
	if sign(sc.get_stat("GunRotater.angular_velocity"))!=sign(diff):
		gun_rotater.flipper()
		
	gun_rotater.rotate_to(rot_lock,0.07)
	
	gun_rotater.locked = true
	
	gun_rotater.aim_speed = shooting_aim_speed
	sc.set_base_stat("GunRotater.rotation_rate",0.01)
	sc.set_base_stat("GunRotater.bounce_spin_boost",0.0)
	
	await delay(0.07)
	
	if !Global.can_act(ball):
		shoot_end()
		return
			
	var shoot_amounts = shot_count
	var delay = shoot_delay
	
	if target_marked:
		var randomVA = marked_vas.pick_random()
		if ball.skin == "Halloween": SoundQueue.play(randomVA, 1.0, 0.75)
		shoot_amounts=marked_count
		delay = marked_delay
	else:
		var randomVA = hw_01_grunts.pick_random()
		if ball.skin == "Halloween": SoundQueue.play(randomVA, 1.0, 0.7)
	
	for i in range(shoot_amounts):
		shoot_bullet()
		await delay(delay)
		if !Global.can_act(ball):
			shoot_end()
			return
	shoot_end()
		
func shoot_end():
	shooting = false
	
	$PunchLooper.active=true
	gun_rotater.locked = false
	anims.play("fist_takeout")
	punch_toggle(true)
	gun_toggle(false)
	sc.set_base_stat("GunRotater.locked",false)
	rot_lock=null
	target_marked = false
	target_marker.remove_tag()
	sc.set_base_stat("Mood.disabled", false)
	sc.set_base_stat("GunRotater.rotation_rate",base_rotation_rate)
	sc.set_base_stat("GunRotater.bounce_spin_boost",base_bounce_spin_boost)

func punch_end():
	looper.active = true
	sc.set_base_stat("Ball.normalizer_speed_down", 20.0)
	charging = false
	$Looper.active=true
	%BootTrail2.emitting = false
	%BootTrail1.emitting = false
	$"../Visuals/Default".set_visual("Default")
	punch_visual.visible = true
	punch_hitbox.visible = true
	mark_hitbox.visible=false
	sc.set_base_stat("MarkHitbox.active", false)
	anims.play("fist_takeout")
	sc.set_base_stat("PunchHitbox.active", true)
	sc.set_base_stat("GunRotater.locked",false)
	rot_lock = null
	gun_rotater.aiming = false
	gun_rotater.locked = false
	sc.set_base_stat("Mood.disabled", false)
	sc.set_base_stat("Ball.velocity",base_velocity)
	sc.set_base_stat("Ball.bounce_speed_boost",base_bounce_speed_boost)
	sc.set_base_stat("GunRotater.rotation_rate",base_rotation_rate)
	sc.set_base_stat("GunRotater.bounce_spin_boost",base_bounce_spin_boost)

@onready var gun_visual = $"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/Gun"
@onready var cannon_visual = $"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/Cannon"
@onready var punch_visual = $"../GunRotater/WeaponHolder/WeaponFlipper/WeaponVisual/Fist"

@onready var punch_hitbox = $"../GunRotater/WeaponHolder/WeaponFlipper/PunchHitbox"
@onready var mark_hitbox = $"../GunRotater/WeaponHolder/WeaponFlipper/MarkHitbox"
@onready var gun_hitbox = $"../GunRotater/WeaponHolder/WeaponFlipper/GunHitbox"
@onready var cannon_hitbox = $"../GunRotater/WeaponHolder/WeaponFlipper/CannonHitbox"

var bullet_start_speed=1600
var focused_bullet_speed=2000

var shoot_sound := "uid://bi8vri2w0jcvq"

## Spawns bullet
func shoot_bullet():
	$PunchLooper.active=false
	SoundQueue.play(shoot_sound,1,0.6)
	var dir =Vector2.RIGHT.rotated(gun_rotater.rotation)
	var b_vel=bullet_start_speed
	if target_marked:
		b_vel=focused_bullet_speed
		
	var newb = spawn_thing(bullet_res)
	newb.set_velocity(dir*b_vel)
	newb.global_position= $"../GunRotater/BulletSpawn".global_position
	
	var script=newb.get_node("BulletScript")
	script.connected.connect(bullet_connect.bind(newb))
	

## Toggle punch hitbox and visibility
func punch_toggle(true_false):
	punch_visual.visible = true_false
	punch_hitbox.visible = true_false
	sc.set_base_stat("PunchHitbox.active", true_false)

## Toggle charge hitbox and visibility
func mark_toggle(truefalse):
	mark_hitbox.visible = truefalse
	sc.set_base_stat("MarkHitbox.active", truefalse)

## Toggle gun hitbox and visibility
func gun_toggle(truefalse):
	gun_visual.visible = truefalse
	#gun_hitbox.visible = !gun_hitbox.visible
	#sc.set_base_stat("GunHitbox.active", !sc.get_stat("GunHitbox.active"))

## Toggle cannon hitbox and visibility
func cannon_toggle():
	cannon_visual.visible = !cannon_visual.visible
	cannon_hitbox.visible = !cannon_hitbox.visible
	sc.set_base_stat("CannonHitbox.active", !sc.get_stat("CannonHitbox.active"))
