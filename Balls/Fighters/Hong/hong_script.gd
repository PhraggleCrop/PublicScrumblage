extends BehaviourScript
@onready var rotater = $"../Rotater"
@onready var rotater_2 = $"../Rotater2"
@onready var rotater_3 = $"../Rotater3"
var weapon_index=1
@onready var meter_manager = $"../MeterManager"
@onready var odachi = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Odachi"
@onready var odachi_active = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/OdachiActive"
const ROCK = preload("uid://ch5qgkujeyu5c")
@onready var wall_cast = $"../WallCast"
const HONG_SPEAR = preload("uid://c6rphkruglopp")
@onready var default: Node2D = $"../Visuals/Default"


func _ready():
	super()
	rotater_2.modulate.a = 0
	rotater_3.modulate.a = 0
	ball.data_transfer.connect(check_s)
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".hit_weapon.connect(clashed)
	$"../Rotater2/WeaponHolder/WeaponFlipper/WeaponHitbox".hit_weapon.connect(clashed)
	$"../Rotater3/WeaponHolder/WeaponFlipper/WeaponHitbox".hit_weapon.connect(clashed)
	
func update_skin():
	if ball.skin=="Summer":
		%RockSpawn.texture=load("res://Balls/Fighters/Hong/summer_Rock.png")
		%TFlash.texture=load("res://Balls/Fighters/Hong/hong_summer_assetts_2_1.png")
		%TFlash2.texture=load("res://Balls/Fighters/Hong/hong_summer_assetts_2_1.png")
	
	elif ball.skin == "Halloween":
		odachi.rotation_degrees = -113.9
		
		%Spear.rotation_degrees = 80.0
		%Spear.position = Vector2(121.907,-38.368)
		%Spear.scale = Vector2(-0.491,0.491)
		%Spear.flip_h = true
		
		%Kanobo.position = Vector2(59.323,-38.365)
		
		%RockSpawn.texture=load("res://Balls/Fighters/Hong/Halloween/mako_ball.png")
		%TFlash.texture=load("res://Balls/Fighters/Hong/Halloween/hong_halloween_ball_transform.png")
		%TFlash2.texture=load("res://Balls/Fighters/Hong/Halloween/hong_halloween_ball_transform.png")
	elif ball.skin == "Filler":
		%Spear.z_index -= 1
		# RockSpawn and TFlash are done via generic_cpu_swapper
		
var combo_tag="COMBO"

func clashed(area):
	StatusEffectManager.set_effect(ball,ball,combo_tag,10)
var install_sfx="res://Balls/Fighters/Hong/RADIO.mp3"
var life_liber_sfx ="res://Balls/Fighters/Hong/Halloween/LIFE FIBER SYNCHRONIZE!.mp3"
var vanity_sfx = "res://Balls/Fighters/Hong/Butcher/fillervanity.wav"
var knight_sfx = "res://Balls/Fighters/Hong/HONG_KNIGHT_THEORY/snd_knightroar.wav"

func check_s(data):
	if data.get("ID","")!="UPDATE_COMBO":
		return
	if !installed:
			if data.get("RANK",1)!=5:
				return
			if ball.skin == "Halloween":
				EventManager.special_move(ball,load("res://Balls/Fighters/Hong/Halloween/LIFE_FIBER_SYNCHRONIZE.png"),"res://Sounds/roblox-game-type-rocket-sound-fx_A#_minor.wav")
				SoundQueue.play(life_liber_sfx,1.0,1.5)
			elif ball.skin == "Filler":
				EventManager.special_move(ball,load("res://Balls/Fighters/Hong/Butcher/DAEMON_INSTALL.png"),"res://Sounds/roblox-game-type-rocket-sound-fx_A#_minor.wav")
				SoundQueue.play(vanity_sfx,1.0,1.0)
			elif ball.skin == "Christmas":
				EventManager.special_move(ball,load("res://Balls/Fighters/Hong/HONG_KNIGHT_THEORY/ALL YOUR THEORIES ARE WRONG.png"),"res://Sounds/roblox-game-type-rocket-sound-fx_A#_minor.wav")
				SoundQueue.play(knight_sfx,1.0,1.5)
			else:
				EventManager.special_move(ball,load("res://Balls/Fighters/Hong/DAEMON_INSTALL.png"),"res://Sounds/roblox-game-type-rocket-sound-fx_A#_minor.wav")
				SoundQueue.play(install_sfx,1.0,0.6)
			default.set_visual("Install")
			%TFlash2.emitting = true
			installed=true
	else:
		if data.get("RANK",1)<4:
			
			default.set_visual("Default")
			installed=false
		

var installed=false
	
var swaptimer = 100

#func spear_special():
	#set_spear(0.3)
	#set_spear(0.15)
	#set_spear(0.0)
	#set_spear(-0.15)
	#set_spear(-0.3)

func set_spear(angle_offset):
	wall_cast.global_position=ball.global_position
	wall_cast.target_position= Vector2.RIGHT.rotated(rotater_2.rotation_degrees+angle_offset)*2000
	wall_cast.force_raycast_update()
	var coll_point=wall_cast.get_collision_point()
	if coll_point:
		var new_spear = spawn_thing(HONG_SPEAR)
		
		spear_lifetime(new_spear)
		new_spear.global_position=coll_point
		var norm=wall_cast.get_collision_normal()
		
		new_spear.get_node("WeaponHitbox").rotation_degrees=rad_to_deg(norm.angle())
	
var spawnables=[]

func spear_lifetime(spear):
	await delay(4.0)
	if !is_instance_valid(spear):
		return
	spear.stat_controller.set_base_stat(".collision_disabled",true)
	var t = create_tween()
	t.tween_property(spear,"modulate:a",0.0,1.0)
	await t.finished
	
	if !is_instance_valid(spear):
		return
	spear.queue_free()


func rock_throw():
	var dir = Vector2.RIGHT.rotated(rotater.rotation)
	var newf = spawn_thing(ROCK)

	newf.set_velocity(dir*850)
	newf.global_position=$"../Rotater3/WeaponHolder/WeaponFlipper/WeaponHitbox".global_position
	
	ball.set_velocity(-dir*800)

var sparkle_list = [
	"res://Balls/Fighters/Hong/Halloween/kill la kill sparkle 2.ogg",
	"res://Balls/Fighters/Hong/Halloween/kill la kill sparkle.ogg"
]

func cycle_weapons():
	
	meter_manager.clear_meter()
	var r_value
	if rotater.visible:
		r_value=rotater.rotation
		
	elif rotater_2.visible:
		r_value=rotater_2.rotation
		
	elif rotater_3.visible:
		r_value=rotater_3.rotation
		
	rotater.rotation=r_value
	rotater_2.rotation=r_value
	rotater_3.rotation=r_value
	
	
	var new_val=randi_range(1,3)
	while new_val==weapon_index:
		new_val=randi_range(1,3)
	swaptimer = 0
	if ball.skin == "Halloween":
		SoundQueue.play(sparkle_list.pick_random(),0.0,0.6)
	else:
		SoundQueue.play("res://Balls/Fighters/Hong/Swap.wav",0.0,0.6)
	%TFlash.emitting = true
	$"../CPUParticles2D".emitting=true
	weapon_index=new_val
	match weapon_index:
		1:
			sc.set_base_stat("Hitbox.collision_disabled",false)
			sc.set_base_stat("Hitbox2.collision_disabled",true)
			sc.set_base_stat("Hitbox5.collision_disabled",true)
			sc.set_base_stat("Hitbox3.collision_disabled",true)
			ODACHI_SPECIAL()
		2:
			sc.set_base_stat("Hitbox.collision_disabled",true)
			sc.set_base_stat("Hitbox2.collision_disabled",false)
			sc.set_base_stat("Hitbox5.collision_disabled",false)
			sc.set_base_stat("Hitbox3.collision_disabled",true)
		3:
			%RockSpawn.emitting = true
			sc.set_base_stat("Hitbox.collision_disabled",true)
			sc.set_base_stat("Hitbox2.collision_disabled",true)
			sc.set_base_stat("Hitbox5.collision_disabled",true)
			sc.set_base_stat("Hitbox3.collision_disabled",false)

var odachi_swing_speed=27
var odachi_timer:float=0.0
func ODACHI_SPECIAL():
	if odachi_active.visible:
		return
	SoundQueue.play("res://Sounds/wind-slash-sfx_A.wav",0.0,0.7)
	rotater.set_a_velocity(rotater.spin_dir*odachi_swing_speed)
	odachi.visible=false
	odachi_active.visible=true
	sc.add_modifier("HitProcessor.knockback_scale",2,0.0,"ODACHISPECIAL")
	sc.add_modifier("HitboxDamager.hitstop_scale",2,0.7,"ODACHISPECIAL")
	sc.add_modifier("Ball.velocity",1,0.4,"ODACHISPECIAL")
	sc.add_modifier("ClashBouncer.ignore_clash",2,true,"ODACHISPECIAL")
	sc.set_base_stat("HitboxDamager.damage",3)
	
	sc.add_modifier("HitboxDamager.knockback",2,0,"ODACHISPECIAL")
	sc.add_modifier("Rotater.normalizer_rate",2,1.7,"ODACHISPECIAL")
	sc.add_modifier("HitboxDamager.self_knockback",2,0.0,"ODACHISPECIAL")
	sc.add_modifier("Mood.disabled",2,true,"ODACHISPECIAL")
	sc.add_modifier("Ball.mass",2,9,"ODACHISPECIAL")
	odachi_timer=1
	after_imager.active=true
	var dir = Global.dir_closest_ball(ball)
	if dir==Vector2(0,0):
		dir = Vector2.RIGHT.rotated(rotater.rotation)

	ball.set_velocity(dir*1400)

@onready var after_imager: Node = $AfterImager

var gain_scale=15
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	
	if victim.is_in_group("AntiInteract"):
		return
		
	if attacker==ball or spawn_list.has(attacker):
		if attacker.team!=ball.team:
			return
			
		StatusEffectManager.set_effect(ball,ball,combo_tag,dmg*gain_scale*victim.get_value_scale())
		
		if attacker.is_in_group("HongSpearBit"):
			attacker.queue_free()
		
	if victim==ball:
		dmg*=2.25
		var effects = StatusEffectManager.get_effects(ball)
		var eff = effects.get(combo_tag,null)
		if eff != null:
			eff.hurted(dmg)



var odachiout = 0
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	swaptimer += 1
	
	match weapon_index:
		1:
			rotater.modulate.a = 1.0
			if swaptimer < 10:
				rotater.scale = Vector2(0.5 + swaptimer/10.0,0.5 + swaptimer/10.0)
			else:
				rotater.scale.x = max(1, rotater.scale.x - 0.01)
				rotater.scale.y = max(1, rotater.scale.x - 0.01)
			if rotater_2.modulate.a > 0:
				rotater_2.modulate.a = max(0,(10 - swaptimer)/10.0)
			if rotater_3.modulate.a > 0:
				rotater_3.modulate.a = max(0,(10 - swaptimer)/10.0)
		2:
			rotater_2.modulate.a = 1.0
			if swaptimer < 30 && swaptimer% 5 == 0:
				%sfxSubActive.playing = true
				set_spear(-0.3 + swaptimer/50.0)
			if swaptimer < 10:
				rotater_2.scale = Vector2(0.5 + swaptimer/10.0,0.5 + swaptimer/10.0)
			else:
				rotater_2.scale.x = max(1, rotater.scale.x - 0.01)
				rotater_2.scale.y = max(1, rotater.scale.x - 0.01)
			if rotater.modulate.a > 0:
				rotater.modulate.a = max(0,(10 - swaptimer)/10.0)
			if rotater_3.modulate.a > 0:
				rotater_3.modulate.a = max(0,(10 - swaptimer)/10.0)
		3:
			rotater_3.modulate.a = 1.0
			if %RockSpawn.emitting == false && swaptimer < 120:
				swaptimer = 120
				rock_throw()
				%sfxSubActive.playing = true
			if swaptimer < 10:
				rotater_3.scale = Vector2(0.5 + swaptimer/10.0,0.5 + swaptimer/10.0)
			else:
				rotater_3.scale.x = max(1, rotater.scale.x - 0.01)
				rotater_3.scale.y = max(1, rotater.scale.x - 0.01)
			if rotater_2.modulate.a > 0:
				rotater_2.modulate.a = max(0,(10 - swaptimer)/10.0)
			if rotater.modulate.a > 0:
				rotater.modulate.a = max(0,(10 - swaptimer)/10.0)
	var effects = StatusEffectManager.get_effects(ball)
	var eff = effects.get(combo_tag,null)
	var gain = 1.0/5.0
	if eff != null:
		gain=clamp(eff.current_rank,0,5)/5.0
	gain=pow(gain,2.5)
	gain=gain*33+4
	meter_manager.gain_meter(gain*delta)
	
	if odachi_timer>0.0:
		odachiout = -20
		sc.set_base_stat("Hitbox.tick_wait",lerpf(0.2,0.1,clampf(1.0-odachi_timer/1.0,0.0,1.0)))
		odachi_timer-=delta
		%OdachiUnsheathed.visible = true
		%OdachiIdle.visible = false
		if odachi_timer<=0.0:
			odachi.visible=true
			odachi_active.visible=false
			sc.remove_modifier("ODACHISPECIAL")
			
			after_imager.active=false
		sc.set_base_stat("HitboxDamager.damage",3)
	else:
		sc.set_base_stat("HitboxDamager.damage",2)
		odachiout += 1
		if %OdachiUnsheathed.visible == true:
			swaptimer = 2
			%sfxSubActive.playing = true
			%TFlash3.emitting = true
		%OdachiUnsheathed.visible = false
		%OdachiIdle.visible = !(weapon_index == 1)
		
	
	if odachi_timer>0.0:
		return
	if meter_manager.is_full() && odachiout > 0:
		cycle_weapons()
