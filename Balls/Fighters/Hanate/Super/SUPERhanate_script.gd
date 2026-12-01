extends "res://Balls/Fighters/Hanate/hanate_script.gd"

var charge_upgrade : bool = false
var laser_upgrade : bool = false
var starstorm_upgrade : bool = false
var cutter_upgrade : bool = false

var all_upgrades: bool = false
var upgrade_hits: int = 0

@onready var base_bounce_speed_boost: float = 470.0

func _ready():
	super()
	star_res = preload("res://Balls/Fighters/Hanate/Super/StarstormSUPER.tscn")
	shootPart_res = preload("res://Balls/Fighters/Hanate/Particles/StarStormShootSUPER.tscn")
	maxed = true
	actual_gain_rate = autogain.gain_rate
	
func get_base_stats():
	super()
	base_bounce_speed_boost = sc.get_stat("Ball.bounce_speed_boost")
	
func charge():
	if charge_upgrade: health_manager.add_overhealth(12)
	else: health_manager.add_overhealth(6)
	super()

func random_spell() -> void:
	if spell_rig < 0:
		random_atk = randi_range(0,3)
	else: random_atk = spell_rig
	#random_atk = 0
	#if random_atk == last_atk:
		#random_spell()
		#return
	if random_atk == 0:
		charge()
	elif random_atk == 1:
		lazer()
	elif random_atk == 2:
		starstorm()
	elif random_atk == 3:
		cutter()
	spell_rig = -1
	#last_atk = random_atk
	
func cutter() -> void:
	if active:
		return
	active = true
	
	%CutterStart.emitting = true
	sc.set_base_stat("ParryHitbox.active", true)
	sc.set_base_stat("ParryBouncer.disable", false)
	sc.set_base_stat("ParryBouncer.ignorable", false)
	sc.set_base_stat("Ball.velocity",200)
	sc.set_base_stat("Ball.normalizer_speed_down",120)
	sc.set_base_stat("Ball.bounce_speed_boost",0)
	
	autogain.enabled=true
	autogain.gain_rate = actual_gain_rate / 2
	meter_manager.set_meter(0)
	
	$"../Visuals/Default".set_visual("Casting")
	SoundQueue.play("uid://d4b8b76bl4avc",1.2, 0.7)
	
	await delay(0.4)
	
	sc.set_base_stat("HitProcessor.knockback_scale",0.01)
	%HanateShine.emitting = true
	SoundQueue.play("uid://du7q4whl7sh2k",1,0.8)
	
	await delay(0.1)
	
	if !Global.can_act(ball):
		cutter_end()
		return
	
	casting = true
	sc.set_base_stat("ParryHitbox.active", false)
	sc.set_base_stat("ParryBouncer.disable", true)
	sc.set_base_stat("ParryBouncer.ignorable", true)
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".active = false
	SoundQueue.play("uid://be7kgr5gnpj61",0.7,0.75)
	shoot_cutters()
	
	if cutter_upgrade:
		await delay(0.6)
		SoundQueue.play("uid://be7kgr5gnpj61",0.7,0.75)
		shoot_cutters()

	await delay(0.65)
	cutter_end()
	
var cutters_res = load("res://Balls/Fighters/Hanate/Super/CometCutter.tscn")

@onready var upgrade_arrows = %UpgradeArrows
@onready var sprinkles = %Sprinkle
@onready var spell_upgrade = %SpellUpgrade

func upgrade_particles(id):
	upgrade_arrows.restart()
	sprinkles.restart()
	spell_upgrade.texture = load("res://Balls/Fighters/Hanate/Super/Upgrade" + str(id) + ".png")
	spell_upgrade.restart()

func shoot_cutters():
	for i in range(4):
		var newb = spawn_thing(cutters_res)
		var dir = Global.dir_closest_ball(ball,rotater.vec_dir())
	
		newb.global_position = ball.global_position
		newb.behaviour_script.hit_gain.meter_manager = meter_manager
	
		if cutter_upgrade: newb.behaviour_script.size_increase()
		
		if i == 0:
			newb.behaviour_script.rotater.rotate_to(0.75, 0.0)
		if i == 1:
			newb.behaviour_script.rotater.rotate_to(-0.75, 0.0)
			newb.behaviour_script.reverse()
		if i == 2:
			newb.behaviour_script.rotater.rotate_to(2, 0.0)
		if i == 3:
			newb.behaviour_script.rotater.rotate_to(-2, 0.0)
			newb.behaviour_script.reverse()
			
		newb.set_velocity(Vector2.ZERO)
	
func cutter_end() -> void:
	$"../Visuals/Default".set_visual("Default")
	active = false
	casting = false
	autogain.gain_rate = actual_gain_rate
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".active = true
	sc.set_base_stat("Ball.velocity",base_velocity)
	sc.set_base_stat("Ball.bounce_speed_boost",base_bounce_speed_boost)
	sc.set_base_stat("Ball.normalizer_speed_down",20)
	sc.set_base_stat("Ball.normalizer_speed_up",150)
	sc.set_base_stat("HitProcessor.knockback_scale",1.0)
	await delay(0.5)

	sc.set_base_stat("Ball.normalizer_speed_up",20)

func lazer():
	super()
	
func lazer_sound():
	if laser_upgrade: Global.quake_trigger.emit(1.8)
	SoundQueue.play("uid://cku5keh4epjx2", 1, 0.8)
	lazer_start.play()
	await lazer_start.finished
	if lazering:
		lazer_loop.play()

func lazer_end():
	super()
	lazer_start.stop()

## Weapon hits needed to upgrade a spell
@export var upgrade_hit_count : int = 3

func scale(meter_scale: float) -> void:
	meter_gain(meter_scale)
	
	SoundQueue.play("uid://djkl8sbadet4j",randf_range(1.14, 1.22),0.2)
	%EnergyGather.emitting = true
	%GatherShine.emitting = true
	
	partial_scale_hits = 0
	# Gain meter when hitting an opponent
	
	if upgrade_hits < (upgrade_hit_count * 4):
		upgrade_hits += 1
		scale_label.text = str(upgrade_hits)
		autogain.gain_rate += 0.75
		actual_gain_rate += 0.75
	
	if upgrade_hits % upgrade_hit_count == 0 and !all_upgrades:
		upgrade_spell()
	
	if upgrade_hits >= (upgrade_hit_count * 4):
		all_upgrades = true
		scale_label.modulate = Color("4affffff")
	
	if initial_team != ball.team:
		return

var spell_rig : int = -1

func upgrade_spell():
	var random = randi_range(1,4)
	
	SoundQueue.play("res://Sounds/power-up_F_major.wav", 1.25 if upgrade_hits == (upgrade_hit_count * 4) else 1.0, 1.2)
	
	if random == 1:
		if charge_upgrade:
			upgrade_spell()
			return
		else:
			%Upgrade1.modulate = Color.WHITE
			charge_upgrade = true
			charge_base_damage = 20
			charge_timer = 1.6
			$"../ExplosionRadius/CollisionShape2D".shape.radius = 320.0
			%DashBurst.scale_amount_min = 1.4
			%DashBurst.scale_amount_max = 1.4
	if random == 2:
		if laser_upgrade:
			upgrade_spell()
			return
		else:
			%Upgrade2.modulate = Color.WHITE
			laser_upgrade = true
			base_width = 1.9
			lazer_duration = 2.1
			lazer_area.tick_wait = 0.07
			%BeamCircle.scale_amount_min += 0.2
			%BeamCircle.scale_amount_max += 0.2
	if random == 3:
		if starstorm_upgrade:
			upgrade_spell()
			return
		else:
			%Upgrade3.modulate = Color.WHITE
			starstorm_upgrade = true
			star_count = 8
			shoot_delay = 0.15
	if random == 4:
		if cutter_upgrade:
			upgrade_spell()
			return
		else:
			%Upgrade4.modulate = Color.WHITE
			cutter_upgrade = true
	print("Spell upgrade: " + str(random))
	spell_rig = random - 1
	upgrade_particles(random)
	%StarParticles.emitting = true
	return
