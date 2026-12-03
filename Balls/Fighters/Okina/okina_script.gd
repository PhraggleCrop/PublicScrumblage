extends BehaviourScript
@onready var rotater:Rotater = $"../Rotater"
@onready var meter_manager = $"../MeterManager"
@onready var health_manager = $"../HealthManager"
const BALL_OKINA_PORTAL = preload("uid://11yjl8pj83i3")
@onready var scrape_sfx: Node = $ScrapeSfx
@onready var splashart: Control = $"../StatsUI/BallStatDisplay/VsSplash/SPLASHART"

var swingval :float= 9
var counter:float=0.0
var dmg:int=10
var self_knockbak_amount = 200
var knockbak_amount = 350
var boost_amount=0.8
var alive=true
var drain_counter=0.0
@onready var autogain: Node = $Autogain

func _ready():
	super()
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/SparkleFollow".visible=false
	sc = ball.stat_controller
	#health_manager.zero_health.connect(diecheck)
	await get_tree().physics_frame
	meter_manager.meter_full.connect(portal)
	meter_manager.meter=100
	scrape_sfx.trigger.connect(sfx_scrape)
	
	if ball.skin == "Filler":
		splashart.name_text = "Tiny Okina"
		sc.set_base_stat("Ball.ball_scale", 0.5)
		cooldown=30
		dmg=5
		autogain.gain_rate=12
		
	
	#update_sword()

@onready var summer_base: GPUParticles2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/BarnacleBase"

func sfx_scrape():
	if !ball.is_in_group("Super"):
		SoundQueue.play("res://Sounds/metallic-spark-fast-attack-hi-hats.wav",0.4+0.07*randf()+0.1*swing_scale(),0.1+0.3*swing_scale())
	
	if ball.skin=="Default":
		cpu_particles_2d.amount_ratio=swing_scale()*0.5+0.5
		cpu_particles_2d.emitting=true
	
	elif ball.skin=="Summer":
		summer_base.emitting=true
	
	rotater.set_a_velocity(sign(rotater.get_a_velocity())*max(1.4,abs(rotater.get_a_velocity())))

@onready var weapon_holder = $"../Rotater/WeaponHolder"
var cooldown:float=100.0

			
@onready var cd: TextureProgressBar = $"../StatsUI/BallStatDisplay/Box/BattleBar/CD"

func meter_scale():
	return (meter_manager.meter/float(meter_manager.max_meter))

@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"

func _physics_process(delta):
	var dmg_calc = max(1,int(dmg*pow(swing_scale(),1.2)))
	sc.set_base_stat("HitboxDamager.damage",dmg_calc)
	sc.set_base_stat("HitboxDamager.knockback",max(100,int(knockbak_amount*swing_scale())))
	sc.set_base_stat("HitboxDamager.self_knockback",max(25,int(self_knockbak_amount*swing_scale())))
	
	sc.set_base_stat("HitboxDamager.crit_chance",0.12*pow(swing_scale(),2))

	#sc.set_base_stat("ClashBouncer.projectile_deflecter",swing_scale()>10.75)
	sc.set_base_stat("ClashBouncer.ignore_clash",dmg_calc>1)
	weapon.modulate = lerp(Color.WHITE,Color.RED,swing_scale())
	
	if !ball.skin == "Filler":
		sc.set_base_stat("HitProcessor.immune",swing_scale()>0.7)
	
	if ball.freezed==true:
		return
	scrape_sfx.set_delay(0.5-0.42*pow(swing_scale(),0.2))
	
	
	swing_cd+=20*delta
	if swing_cd>=cooldown:
		swing()
		swing_cd=0
	cd.value=swing_cd

func swing():
	rotater.set_a_velocity(-sign(rotater.get_a_velocity())*(swingval))
	
	ball.set_velocity(ball.get_velocity().normalized()*(ball.get_velocity().length()+525))
	sc.set_base_stat("Ball.bounce_speed_boost",0.0)
	cd.value=swing_cd
	await delay(0.7)
	sc.set_base_stat("Ball.bounce_speed_boost",260)

@onready var cpu_particles_2d = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/SparkleBase"

var swing_cd:float=0.0

func portal():
	meter_manager.clear_meter()
	var thing= spawn_thing(BALL_OKINA_PORTAL)
	update_lists()
	thing.behaviour_script.okina=ball
	
	thing.set_velocity(Global.get_random_direction()*500)

func teleported():
	
	if !ball.skin == "Filler":
		sc.set_base_stat("HitProcessor.immune",true)
	
	swing()
	var dir = Global.dir_closest_ball(ball)
	if dir==Vector2(0,0):
		dir =Global.get_random_direction()
	ball.set_velocity(dir*ball.get_velocity().length())
	

func update_lists():
	for i in spawn_list:
		i.behaviour_script.portal_list=spawn_list
		
		

func swing_scale():
	#print(rotater.get_a_velocity())
	return min(1.0,abs(abs(rotater.get_a_velocity())-abs(rotater.rotation_rate))/swingval)
