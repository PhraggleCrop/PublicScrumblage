extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var hitbox_damager = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/HitboxDamager"
@onready var health_manager = $"../HealthManager"
@onready var hit_processor = $"../HitProcessor"

var jump_cooldown :float= 0.0
var jump_gain :float=35
var thruster_a_d:float=1.6
var thrust_cost=33
var crushed

@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"

func _ready():
	super()
	ball.revive.connect(uncrush)
	#rocket_loop.play()
	weapon_hitbox.hit_weapon.connect(clash_gain)
	#ball.bounce.connect(gain_windup)
	health_manager.damaged.connect(slow_down)
	health_manager.health_lost.connect(check_crush)
	
	#if ball.skin=="Summer":
		#$"../Visuals/Hurt".texture=load("res://Balls/Fighters/T7/t7hurt_summer.png")
		#$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon".texture=load("res://Balls/Fighters/T7/t7_fist_summer.png")
		#$"../Visuals/Default".texture=load("res://Balls/Fighters/T7/t7main_summer.png")
		#$"../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRect".visible=false
		#$"../StatsUI/BallStatDisplay/VsSplash/SPLASHART/SummerTextureRect".visible=true
		#$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/SummerWeapon".visible=true
		#$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon".visible=false
func check_crush(val):
	if ball.reviving :
		return
	if val<=crush_value:
		crush()
		
		
var crush_value=20
func slow_down(dmg):
	if dmg<=0:
		return
	if thrustering:
		meter_manager.lose_meter(max(dmg,1)*18)
	else:
		meter_manager.lose_meter(dmg*2.75)
	
	
func scale_val():
	return pow(min(1.0,float(meter_manager.meter)/float(100.0)),1.85)

func windup_scaling():
	#sc.set_base_stat("Ball.velocity",700+300.0*scale_val())
	sc.set_base_stat("Rotater.rotation_rate",4.3+11.7*scale_val())
	sc.set_base_stat("HitboxDamager.damage",round(2+6.0*scale_val()))
	
	sc.set_base_stat("ClashBouncer.cleave",meter_manager.meter==100.0)
	sc.set_base_stat("ClashBouncer.ignorable",meter_manager.meter==100.0)
	sc.set_base_stat("ClashBouncer.ignore_clash",meter_manager.meter==100.0)
		
		
	if meter_manager.meter==100.0:
		sc.set_base_stat("HitboxDamager.self_knockback",250)
		sc.set_base_stat("HitProcessor.damage_scale",0.5)
		sc.set_base_stat("ClashBouncer.cleave",true)
		if EventManager.round_ongoing:
			if ball.skin=="Default":
				cpu_particles_2d.emitting=true
				$"../ThrusterPivot/CPUParticles2D2".emitting=true
			elif ball.skin=="Summer":
				summer_particles.emitting=true
			elif ball.skin=="Halloween":
				summer_particles.emitting=true
		else:
			if ball.skin=="Default":
				cpu_particles_2d.emitting=false
				$"../ThrusterPivot/CPUParticles2D2".emitting=false
			elif ball.skin=="Summer":
				summer_particles.emitting=false
			elif ball.skin=="Halloween":
				summer_particles.emitting=false
	else:
		sc.set_base_stat("HitboxDamager.self_knockback",75)
		sc.set_base_stat("HitProcessor.damage_scale",1)
		sc.set_base_stat("ClashBouncer.cleave",false)
		if ball.skin=="Default":
			cpu_particles_2d.emitting=false
			$"../ThrusterPivot/CPUParticles2D2".emitting=false
		elif ball.skin=="Summer":
			summer_particles.emitting=false
		elif ball.skin=="Halloween":
				summer_particles.emitting=false
		
@onready var rocket_loop = $"../RocketLoop"
var gain_rate=15
var thrust_speed=40

var thrust_count=3


func stop_thrusters():
	thrustering=false
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	meter_manager.gain_meter(gain_rate*delta)
	
	windup_scaling()
	if crushed:
		meter_manager.gain_meter(70*delta)
	
	
	if meter_manager.meter<100.0:
		stop_thrusters()
		
	
	
	if thrustering:
		
		sc.set_base_stat("HitboxDamager.crit_chance",1)
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO:
			return
			
		$"../ThrusterPivot".rotation = dir.angle()
		ball.add_velocity(dir*thrust_speed)
		#if thruster_duration<=0.0:
			#$"../Rotater".aiming=false
	else:
		
		sc.set_base_stat("HitboxDamager.crit_chance",0.0)
	
	
	if meter_manager.is_full():
		jump()
	
	
var thrustering=false
func jump():
	if thrustering==true:
		return
	thrustering=true
	power_sound()
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
		
func power_sound():
	if can_sound==false:
		return
	can_sound=false
	if ball.skin=="Default":
		SoundQueue.play("res://Balls/Fighters/T7/sci-fi-siren_130bpm_F_major.wav")
	elif ball.skin=="Summer":
		SoundQueue.play("res://Balls/Fighters/T7/surf-rock-slide-lo-fi.wav")
	elif ball.skin=="Halloween":
		SoundQueue.play("res://Balls/Fighters/T7/Halloween/t7dash.wav")
	await delay(2.5)
	can_sound=true

var can_sound=true

var gain_punch=15
func hit_process(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var crit = data.get("CRIT",null)
	
	if victim.is_in_group("AntiInteract"):
		return
	if attacker==ball:
		if thrustering==false:
			meter_manager.gain_meter(gain_punch*victim.get_value_scale())
		else:
			meter_manager.lose_meter(100)
			
		if crit:
			if ball.skin=="Halloween":
				SoundQueue.play(["res://Balls/Fighters/T7/Halloween/jn_1.wav","res://Balls/Fighters/T7/Halloween/jn_2.wav","res://Balls/Fighters/T7/Halloween/jn_3.wav","res://Balls/Fighters/T7/Halloween/jn_4.wav"].pick_random())


@onready var cpu_particles_2d =$"../ThrusterPivot/CPUParticles2D"
@onready var summer_particles: CPUParticles2D = $"../ThrusterPivot/SummerParticles"

func clash_gain(area):
	var gain=7.5
	meter_manager.gain_meter(gain*area.ball.get_value_scale())

@onready var default: Node2D = $"../Visuals/Default"

func crush():
	if crushed:
		return
	match ball.skin:
		"Halloween":
			SoundQueue.play("res://Balls/Fighters/T7/Halloween/t7weensuper.wav",1,0.8)
		_:
			SoundQueue.play("res://Sounds/chiptune-fx-level-up_G_minor.wav",1,0.4)
	HitstopManager.set_histop(0.5)
	default.set_visual("Phos")
	crushed=true

func uncrush():
	default.set_visual("Default")
	crushed=false
