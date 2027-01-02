extends BehaviourScript
# this is just to show what the differences between a boss and normal ball is

@onready var catchan_ball: BallBodyBase = $".."

@onready var spawn_animation: AnimationPlayer = $"../SpawnAnimAssets/SpawnAnimation"
@onready var banner_animation = $"../BANNER/BannerAnimation"

# make sure the following signals and variable are named exactly this. but its okay if they dont have these
# raid mode is coded in a way that you can actually place normal ball characters into the boss res
# but if you want a special intro or a way to shake a camera be sure to use these.
signal intro_finished # lets the gamemode know when to start the round
signal banner_finished
signal shake_camera(amount : float) # shakes the camera

const CLAW = preload("uid://c18jdhsp43p4f")
@onready var charge_hitbox: Hitbox = $"../ChargeHitbox"
@onready var left_eye_mark: Marker2D = $"../EyeMarks/LeftEyeMark"
@onready var right_eye_mark: Marker2D = $"../EyeMarks/RightEyeMark"
@onready var left_eye: Line2D = $"../Eyetrail/LeftEye"
@onready var right_eye: Line2D = $"../Eyetrail/RightEye"
@onready var afterimager: Node = $Afterimager
@onready var chargeup_ring: GPUParticles2D = $"../ChargeupRing"
@onready var chargeup_ring_2: GPUParticles2D = $"../ChargeupRing2"
@onready var launchers: AnimationPlayer = $"../LAUNCHERS"

@onready var launch_l: Marker2D = $"../MissileMarker/LaunchL"
@onready var launch_r: Marker2D = $"../MissileMarker/LaunchR"
const CATCHAN_MISSILE = preload("uid://ckqacku653jlb")
@onready var health_manager: HealthManager = $"../HealthManager"

var last_claw
var is_charging
var mid_charge
var crisis_mode
var sequence = 1
var attacking = false
var charges

@export var hasIntro : bool = true # the main raid gd checks to see if this variable exists and if it's true or not
# you can turn this off to skip the intro

func _ready():
	super()
	$ClawLooper.trigger.connect(claw_loop)
	$AttackLooper.trigger.connect(attack_loop)
	health_manager.zero_health.connect(on_death)
	ball.bounce_wall.connect(wall_bounce)
	ball.team_setted.connect(raid_check, 4)
	# if anything is set to be invisible for your spawn animation MAKE SURE to set them to visible if the hasIntro is set to false
	# or if the gamemode is different. atm since raidmode just reuses teammode, you'll need to turn off hasIntro for 2v2

func raid_check(t_id):
	if Global.game_mode == 3 and (hasIntro and t_id == 2): # to skip intro
		$"../Visuals".visible = false

func start_intro(): # plays the animation
	print('intro playing')
	spawn_animation.play('spawn_animation')
	await spawn_animation.animation_finished
	intro_finished.emit() # waits for the animation to finish before beginning the round

func open_banner():
	banner_animation.play('banner_anim')
	await banner_animation.animation_finished
	banner_finished.emit()

func camera_shake(amount : float):
	shake_camera.emit(amount)

func claw_loop():
	var amount = 2
	if crisis_mode:
		amount = 3
	var check = false
	while amount >= 1:
		var cap_mode = false
		var randomNumber = randf_range(0,1)
		if randomNumber < 0.5:
			cap_mode = true
		spawn_claw(check,cap_mode)
		amount -= 1
		check = true
		await delay(0.2)
	#spawn_claw(true,cap_mode)


func spawn_claw(check_last,cap_mode):
	var grabber = spawn_thing(CLAW)
	if cap_mode:
		grabber.behaviour_script.capsule_mode_on_bitch()
	var pos_x = randi_range(70,1230)
	var y_level = randi_range(1,3)
	var pos_y
	if y_level == 1:
		pos_y = -200
	elif y_level == 2:
		pos_y = -500
	else:
		pos_y = -800
	if check_last:
		while (last_claw + 300) > pos_x and pos_x > (last_claw - 300):
			pos_x = randi_range(70,1230)
	last_claw = pos_x
	grabber.global_position = Vector2(pos_x,pos_y)

func attack_loop():
	if attacking:
		return
	if sequence == 1:
		if crisis_mode:
			charges = 2
		else:
			charges = 1
		charge()
		sequence = 2
	else:
		missile_launch()
		sequence = 1


func charge():
	attacking = true
	if crisis_mode:
		if charges == 2:
			speak("charge")
	else:
		speak("charge")
	$"../Visuals/Default".set_visual("Attack")
	$"../Visuals/Hurt".set_visual("Attack")
	if crisis_mode:
		eyetrails("attack")
	is_charging = true
	#SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_CHUCKLE.wav",1,0.7)
	sc.set_base_stat("HitProcessor.immune",true)
	ball.add_to_group("AntiGrapple")
	sc.add_modifier("Mood.disabled",2,true,"Charging")
	sc.add_modifier("Ball.bounce_speed_boost",1,0.0,"Charging")
	sc.add_modifier("Ball.velocity",1,0.1,"Buildup")
	sc.add_modifier("Ball.normalizer_speed_down",2,5,"Buildup")
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_CHARGESTART.wav",1,0.5)
	if charges == 2:
		chargeup_ring_2.emitting = true
	else:
		chargeup_ring.emitting = true
	await delay(0.7)
	
	$"../Visuals/Default".set_visual("Charge")
	$"../Visuals/Hurt".set_visual("Charge")
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_CHARGE.wav",1,0.5)
	#afterimager.active = true
	eyetrails("charge")
	mid_charge = true
	#SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_CHARGE.wav",1,0.7)
	sc.remove_modifier("Buildup")
	sc.set_base_stat("Ball.ball_collide",false)
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(2500))
	charge_hitbox.active = true

func wall_bounce(testVar):
	if mid_charge:
		end_charge()

func end_charge():
	if mid_charge:
		charges -= 1
		is_charging = false
		mid_charge = false
		#afterimager.active = false
		charge_hitbox.active = false
		print("Done Charging")
		sc.set_base_stat("Ball.ball_collide",true)
		sc.set_base_stat("HitProcessor.immune",false)
		ball.remove_from_group("AntiGrapple")
		reset_face()
		if crisis_mode:
			eyetrails("idle")
		else:
			eyetrails("off")
		sc.remove_modifier("Charging")
		attacking = false
		if charges > 0:
			await delay(0.2)
			charge()

func missile_launch():
	attacking = true
	ball.add_to_group("AntiGrapple")
	$"../Visuals/Default".set_visual("Charge")
	$"../Visuals/Hurt".set_visual("Charge")
	$"../ContactDamager".enabled = false
	if crisis_mode:
		eyetrails("charge")
	sc.add_modifier("Mood.disabled",2,true,"Buildup")
	sc.add_modifier("Ball.bounce_speed_boost",1,0.0,"Buildup")
	sc.add_modifier("Ball.velocity",1,0.1,"Buildup")
	sc.add_modifier("Ball.normalizer_speed_down",2,5,"Buildup")
	#sc.add_modifier("HitProcessor.damage_scale",2,0.5,"Buildup")
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_GUNEQUIP.wav",1,0.7)
	launchers.play("deploy")
	
	await launchers.animation_finished
	speak("missile")
	launchers.play("idle")
	$"../Visuals/Default".set_visual("Attack")
	$"../Visuals/Hurt".set_visual("Attack")
	if crisis_mode:
		eyetrails("attack")
	var launches = 8
	if crisis_mode:
		launches = 16
	await delay(0.2)
	var direction = Global.dir_closest_ball(ball)
	print(str(direction))
	print(str(direction.length())+" "+str(direction.angle()))
	while launches > 1:
		shoot("left",direction,0.3)
		await delay(0.05)
		shoot("leftn't",direction,0.3)
		await delay(0.05)
		launches -= 1
	
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_GUNUNEQUIP.wav",1,0.9)
	launchers.play("undeploy")
	await launchers.animation_finished
	sc.remove_modifier("Buildup")
	reset_face()
	$"../ContactDamager".enabled = true
	if crisis_mode:
		eyetrails("idle")
	else:
		eyetrails("off")
	attacking = false
	ball.remove_from_group("AntiGrapple")

func shoot(position,aggro_dir,spread):
	var dir = Vector2.from_angle(aggro_dir.angle() + (randf_range((spread*-1),spread)))
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_MISSILELAUNCH.wav",1,0.5)
	var missile = spawn_thing(CATCHAN_MISSILE)
	if position == "left":
		missile.global_position=launch_l.global_position
	else:
		missile.global_position=launch_r.global_position
	#var dir = Global.dir_closest_ball(missile)
	missile.set_velocity(dir*850)

func _physics_process(_delta):
	if health_manager.health <= health_manager.max_health / 2 and !crisis_mode and !attacking:
		crisis_mode = true
		$"../Visuals/Default".set_visual("Attack")
		$"../Visuals/Hurt".set_visual("Attack")
		eyetrails("attack")
		MusicManager.stop_music()
		EventManager.special_move(ball,null,"res://Balls/Bosses/Catchan/catchanSFX/voice/THIS ENDS NOW.ogg")
		await HitstopManager.resume
		reset_face()
		eyetrails("idle")
		await delay(0.5)
		
		MusicManager.play_music(load("res://Balls/Bosses/Catchan/ThisEndsNOW!!!!.mp3"),0)
		return

func hit_process(data):
	var id=data["ID"]
	var victim=data["VICTIM"]
	#if id == "ClawSlam":
	#	speak("slam")
	#if victim.team != ball.team:
	#	var victimHP = victim.find_child("HealthManager")
	#	if victimHP.health < 1:
	#		speak("slam")

func speak(voiceline):
	var ran = randi_range(1,2)
	if voiceline == "charge":
		if !crisis_mode:
			if ran == 1:
				SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/voice/HAH.ogg",1,0.7)
			else:
				SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/voice/EUGH.ogg",1,0.7)
		else:
			if ran == 1:
				SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/voice/FALL WHERE YOU STAND.ogg",1,0.7)
			else:
				SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/voice/ILL END YOU.ogg",1,0.7)
	elif voiceline == "missile":
		if !crisis_mode:
			if ran == 1:
				SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/voice/HAH.ogg",1,0.7)
			else:
				SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/voice/EUGH.ogg",1,0.7)
		else:
			SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/voice/DIE.ogg",1,0.7)
	elif voiceline == "slam":
		SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/voice/PATHETIC.ogg",1,0.5)

func on_death():
	EventManager.lock_health.emit()
	MusicManager.stop_music()
	eyetrails("off")
	ball.add_to_group("AntiInteract")
	$"../Visuals/Default".set_visual("Death")
	$"../Visuals/Hurt".set_visual("Phase2")
	EventManager.special_move(ball,null,"null")
	sc.add_modifier("BehaviourScript.behaviour_active",2,false,"DOWNED")
	sc.add_modifier("Mood.disabled",2,true,"Buildup")
	sc.add_modifier("Ball.bounce_speed_boost",1,0.0,"Buildup")
	sc.add_modifier("Ball.velocity",1,0.1,"Buildup")
	sc.add_modifier("Ball.normalizer_speed_down",2,5,"Buildup")
	$"../OnDeath/AnimationPlayer".play("death")
	await $"../OnDeath/AnimationPlayer".animation_finished
	EventManager.process_death(ball)

func reset_face():
	if crisis_mode:
		$"../Visuals/Default".set_visual("Phase2")
		$"../Visuals/Hurt".set_visual("Phase2")
	else:
		$"../Visuals/Default".set_visual("Default")
		$"../Visuals/Hurt".set_visual("Hurt")

func eyetrails(setting):
	var last_setting
	if setting == "off":
		left_eye_mark.visible = false
		right_eye_mark.visible = false
	else: 
		left_eye_mark.visible = true
		right_eye_mark.visible = true
		
	if setting == "last":
		setting = last_setting
	if setting == "idle":
		left_eye_mark.position.y = 6
		right_eye_mark.position.y = 6
		last_setting = "idle"
	elif setting == "charge":
		left_eye_mark.position.y = 11
		right_eye_mark.position.y = 11
		last_setting = "charge"
	elif setting == "attack":
		left_eye_mark.position.y = -12
		right_eye_mark.position.y = -12
		last_setting = "attack"
	else:
		if setting != "off":
			print("INVALID EYE SETTING")
