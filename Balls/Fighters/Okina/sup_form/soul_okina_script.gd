extends BehaviourScript
@onready var rotater:Rotater = $"../Rotater"
@onready var meter_manager = $"../MeterManager"
#@onready var health_manager = $"../HealthManager"
@onready var scrape_sfx: Node = $ScrapeSfx
@onready var default_2: Sprite2D = $"../Visuals/Default/Default2"
@onready var weapon_2: Sprite2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon2"

var swingval :float= 9
var counter:float=0.0
var dmg:int=8
var self_knockbak_amount = 200
var knockbak_amount = 350
var boost_amount=0.8
var alive=true
var drain_counter=0.0
@onready var autogain: Node = $Autogain

# portal stuff
@onready var portal_area: Area2D = $"../PortalArea"

var okina:BallBodyBase=null
var portal_list:Array
var enabled = false
var full:bool=false

func _ready():
	super()
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/SparkleFollow".visible=false
	sc = ball.stat_controller
	#health_manager.zero_health.connect(diecheck)
	meter_manager.meter_full.connect(activate)
	await get_tree().physics_frame
	scrape_sfx.trigger.connect(sfx_scrape)
	$"../Visuals/Warp".emitting = true
	#update_sword()

@onready var summer_base: GPUParticles2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/BarnacleBase"

func sfx_scrape():
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/ScrapeSparkles".restart()
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/ScrapeSparkles".emitting = true
	SoundQueue.play("res://Balls/Fighters/Okina/sup_form/SFX/zwei_click.ogg",0.4+0.07*randf()+0.1*swing_scale(),0.1+0.3*swing_scale())
	
	if ball.skin=="Default":
		cpu_particles_2d.amount_ratio=swing_scale()*0.5+0.5
		cpu_particles_2d.emitting=true
	
	elif ball.skin=="Summer":
		summer_base.emitting=true
	
	rotater.set_a_velocity(sign(rotater.get_a_velocity())*max(1.4,abs(rotater.get_a_velocity())))

@onready var weapon_holder = $"../Rotater/WeaponHolder"
@onready var cd: TextureProgressBar = $"../Visuals/CD"
@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"

func _physics_process(delta):
	var dmg_calc = max(1,int(dmg*pow(swing_scale(),1.2)))
	sc.set_base_stat("HitboxDamager.damage",dmg_calc * 0.5)
	sc.set_base_stat("HitboxDamager.knockback",max(100,int(knockbak_amount*swing_scale())))
	sc.set_base_stat("HitboxDamager.self_knockback",max(25,int(self_knockbak_amount*swing_scale())))
	
	sc.set_base_stat("HitboxDamager.crit_chance",0.12*pow(swing_scale(),2))
	#weapon_2.modulate.a = swing_scale()
	#default_2.modulate.a = swing_scale()
	#sc.set_base_stat("ClashBouncer.projectile_deflecter",swing_scale()>10.75)
	sc.set_base_stat("ClashBouncer.ignore_clash",dmg_calc>1)
	weapon.modulate = lerp(Color.WHITE,Color.RED,swing_scale())
	
	
	sc.set_base_stat("HitProcessor.immune",swing_scale()>0.7)
	
	if ball.freezed==true:
		return
	scrape_sfx.set_delay(0.5-0.42*pow(swing_scale(),0.2))
	
	cd.value=100-%MeterManager.scale_value()*100
	
	# teleport
	if enabled==false:
		return
	var bodies=portal_area.get_overlapping_bodies()
	for i in bodies:
		if (! (i is BallBodyBase)) or i.is_in_group("AntiPortal") or i == ball:
			continue
		if i.team!=okina.team:
			continue
		update_portals()
		teleport(i)
		if i==okina:
			okina.behaviour_script.teleported()

func swing():
	rotater.set_a_velocity(-sign(rotater.get_a_velocity())*(swingval))
	weapon_2.modulate.a = 1.0
	default_2.modulate.a = 1.0
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Stars1".emitting = true
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Stars2".emitting = true
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/AfterImage/AnimationPlayer".play("RESET")
	await $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/AfterImage/AnimationPlayer".animation_finished
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/AfterImage/AnimationPlayer".play("smear")
	#ball.set_velocity(ball.get_velocity().normalized()*(ball.get_velocity().length()+525))
	sc.set_base_stat("Ball.bounce_speed_boost",0.0)
	await delay(0.7)
	sc.set_base_stat("Ball.bounce_speed_boost",260)
	
	await delay(0.8)
	var star_fade_tween : Tween
	if star_fade_tween:
		star_fade_tween.kill()
	star_fade_tween = create_tween()
	star_fade_tween.tween_property(weapon_2, "modulate:a", 0.0, 1.0).set_trans(Tween.TRANS_CUBIC)
	star_fade_tween.parallel().tween_property(default_2, "modulate:a", 0.0, 1.0)

@onready var cpu_particles_2d = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/SparkleBase"


func teleported():
	sc.set_base_stat("HitProcessor.immune",true)
	
	swing()
	#var dir = Global.dir_closest_ball(ball)
	#if dir==Vector2(0,0):
		#dir =Global.get_random_direction()
	#ball.set_velocity(dir*ball.get_velocity().length())

func swing_scale():
	#print(rotater.get_a_velocity())
	return min(1.0,abs(abs(rotater.get_a_velocity())-abs(rotater.rotation_rate))/swingval)

func teleport(thing):
	if !meter_manager.is_full():
		return
	var valid_list= []
	for i in portal_list:
		if i!=ball:
			valid_list.append(i)
	
	if valid_list.size() == 0:
		return
	
	var exit = valid_list.pick_random()
	if exit==null:
		return
	if thing==okina:
		exit.behaviour_script.deactivate(0)
		deactivate(0)
	else:
		exit.behaviour_script.deactivate(75)
		deactivate(75)
	await get_tree().physics_frame
	thing.global_position=exit.global_position
	SoundQueue.play("res://Sounds/video-game-fx-shot-portal-crossing-4.wav",0.7,0.6)

func activate():
	full=meter_manager.meter==100
	if !full or enabled or portals_valid().size()<=1:
		return
	enabled=true

func update_portals():
	var enable_check=portals_valid().size()>1
	for i in portal_list:
		if enable_check and i.behaviour_script.full:
			i.behaviour_script.activate()
		else:
			i.behaviour_script.deactivate_visual()

func portals_valid():
	var portals=[]
	for i in portal_list:
		if i.behaviour_script.full==true and i.enabled:
			portals.append(i)
	return portals

func deactivate(value):
	meter_manager.meter=value
	full=meter_manager.meter==100
	enabled=false

func deactivate_visual():
	pass


func take_dmg(data):
	var attacker = data["ATTACKER"]
	var dmg = data["DAMAGE"]
	var knockback = data["KNOCKBACK"]
	var dir = data["DIRECTION"]
	
	var data_dict={"DAMAGE": dmg,
				"ATTACKER":attacker,
				"VICTIM": ball,
				"KNOCKBACK": knockback,
				"DIRECTION": dir,
				"TYPE": data["TYPE"],
				"SFX":"",
				"ID":""}
	EventManager.hit.emit(data_dict)
