extends BehaviourScript
@onready var health_manager = $"../HealthManager"
var counter=0.0
var wait_time=2.25
@onready var odachi_area:Area2D = $"../Rotater/OdachiSwing"
@onready var rotater = $"../Rotater2"
@onready var slam_swing = $"../Rotater/SlamSwing"
@onready var drill_cut = $"../Rotater2/WeaponHolder/WeaponFlipper/DrillCut"
@onready var spear_swing = $"../Rotater/SpearSwing"

var slam_resource = load("res://Balls/Fighters/Hong/slam_spawner.tscn")
var weapon_index = 1

var drill_damage
var kanobo_damage
var odachi_damage
var spear_damage
var spear_min_dist=400
@onready var meter_manager = $"../MeterManager"

func _ready():
	health_manager.damaged.connect(hurted)
	drill_damage=$HongTool.drill_damage
	kanobo_damage=$HongTool.kanobo_damage
	odachi_damage=$HongTool.odachi_damage
	spear_damage=$HongTool.spear_damage
	super()
	meter_manager.meter_full.connect(install_meter)
	success()


func hurted(dmg):
	var effects = StatusEffectManager.get_effects(ball)
	var eff = effects.get("COMBO",null)
	if eff!=null:
		eff.hurted(dmg)
	
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	var meter_scale = victim.get_value_scale()
	var type = data["TYPE"]
	var ratio=7.0
	
	var big_gain=50
	var drill_gain=20
	var hit_gain=20
	
	var big_meter_gain=7
	var mid_meter_gain=3
	
	if victim.is_in_group("AntiInteract"):
		return
		
				
	if attacker==ball:
		if type.has("WEAPON"):
			if id=="ODACHI":
				StatusEffectManager.set_effect(ball,ball,"COMBO",big_gain*meter_scale)
				meter_manager.gain_meter((big_meter_gain*meter_scale)*bonus_calc())
			
			elif id=="SLAM":
				StatusEffectManager.set_effect(ball,ball,"COMBO",big_gain*meter_scale)
				meter_manager.gain_meter((big_meter_gain*meter_scale)*bonus_calc())
			elif id=="SPEAR":
				StatusEffectManager.set_effect(ball,ball,"COMBO",big_gain*meter_scale)
				meter_manager.gain_meter((big_meter_gain*meter_scale)*bonus_calc())
			elif id=="DRILL":
				StatusEffectManager.set_effect(ball,ball,"COMBO",drill_gain*meter_scale)
			else:
				StatusEffectManager.set_effect(ball,ball,"COMBO",hit_gain*meter_scale)
				meter_manager.gain_meter((mid_meter_gain*meter_scale)*bonus_calc())
		

var rand_add:float=0.0

func tta_scale() ->float:
	return (counter/wait_time)
	
	
func _physics_process(delta):
	if ball.freezed:
		return
	if drilling:
		var dir = Vector2.RIGHT.rotated(rotater.rotation)
		ball.add_velocity(dir*35)
		drill_tick(delta)
	
	
	#counter+=delta+(delta*(bonus_crit()*1.5))
	counter+=delta
	
	update_visuals()
	
	if install:
		counter+=delta*1
		meter_manager.lose_meter(20*delta)
		if meter_manager.meter<=0.0:
			install=false
			sc.remove_modifier("HONGINSTALL")
			
			sc.set_base_stat("Mood.trigger_chance",0.2)
			ball.modulate=(Color(1.0, 1.0, 1.0, 1.0))
			$"../Rotater".rotation_rate/=2.5
		
	if counter>wait_time:
		match weapon_index:
			1:
				odachi_swing()
			2:
				ground_slam()
			3:
				spear_attack()
		counter=0.0
	
func update_visuals():
	var val = min(1,max(0.0,tta_scale()-0.5)/0.5)
	$"../Rotater/WeaponVisuals".modulate.a=pow(val,2.5)
	
	
	#if !install:
		#return
	#install_counter+=delta
	#if install_counter>5:
		#install_counter=0.0
		#drill_move()
		
var install_counter=0.0
var install=false
var drilling=false
var drill_check=false
var drill_list={}

func drill_move():
	drilling=true
	
	sc.add_modifier("HitProcessor.immune",2,true,"HONGDRILL")
	sc.add_modifier("Rotater.rotation_rate",1,0.25,"HONGDRILL")
	rotater.set_a_velocity(rotater.get_a_velocity()/5.0)
	rotater.rotation=Global.dir_closest_ball(ball).angle()
	drill_check=false
	drill_cut.visible=true
	var dir = Vector2.RIGHT.rotated(rotater.rotation)
	sc.set_base_stat("Ball.linear_velocity",ball.get_velocity().length()*dir)
	ball.add_velocity(dir*505)
	await delay(0.65)
	drilling=false
	drill_check=false
	drill_cut.visible=false
	sc.remove_modifier("HONGDRILL")

func drill_tick(delta):
	var new_list={}
	for i in drill_list.keys():
		drill_list[i] -=delta
		if drill_list[i]>0.0:
			new_list[i]=drill_list[i] 
	drill_list=new_list
			
	var areas = drill_cut.get_overlapping_bodies()
	var data_dict={"DAMAGE":int(drill_damage*bonus_calc()),
		"ATTACKER":ball,
		"KNOCKBACK":120,
		"DIRECTION":Vector2.RIGHT.rotated(rotater.rotation),
		"CRIT_CHANCE":bonus_crit(),
		"CRIT_MULTIPLIER":1.5,
		"TYPE":["WEAPON"],
		"ID":"DRILL",
		"HITSTOP_SCALE":0.1}
	var hit=false
	for body in areas:
		if !(body is BallBodyBase):
			continue
		if body.team!=ball.team and !drill_list.keys().has(body):
			drill_list[body]=0.15
			hit=true
			var data_dict_clone = data_dict.duplicate()
			data_dict_clone["VICTIM"]=body
			EventManager.hit.emit(data_dict_clone)

func install_meter():
	if install==true:
		return
	install=true
	$"../Rotater".rotation_rate*=2.5
	sc.add_modifier("Ball.velocity",0,200,"HONGINSTALL")
	sc.set_base_stat("Mood.trigger_chance",0.4)
	ball.modulate=(Color(0.423, 0.423, 0.423, 1.0))
	
	await delay(0.5)
	#drill_move()

func spear_attack():
	
	SoundQueue.play("res://Sounds/wind-slash-sfx_A.wav",1,0.8)
	spear_swing.visible=true
	await delay(0.1)
	var areas = spear_swing.get_overlapping_bodies()
	var hit =spear_hit(areas)
	
	
	await delay(0.2)
	spear_swing.visible=false

func odachi_swing():
	SoundQueue.play("res://Sounds/sword-blade-slash-fx.wav")
	odachi_area.visible=true
	await delay(0.1)
	var areas = odachi_area.get_overlapping_bodies()
	var hit =o_swing(areas)
	
	
	await delay(0.2)
	odachi_area.visible=false

func slam(areas):
	var data_dict={"DAMAGE":int(kanobo_damage*bonus_calc()),
		"ATTACKER":ball,
		"KNOCKBACK":220,
		"CRIT_CHANCE":bonus_crit(),
		"CRIT_MULTIPLIER":1.5,
		"TYPE":["WEAPON"],
		"ID":"SLAM",
		"SFX":"res://Sounds/sword-hit-fx_B_minor.wav",
		"HITSTOP_SCALE":0.35}
	var hit=false
	for body in areas:
		if !(body is BallBodyBase):
			continue
		if body.team!=ball.team:
			hit=true
			var data_dict_clone = data_dict.duplicate()
			data_dict_clone["VICTIM"]=body
			data_dict_clone["DIRECTION"] = ball.global_position.direction_to(body.global_position)
			EventManager.hit.emit(data_dict_clone)
		
	return hit

func ground_slam():
	
	SoundQueue.play("res://Sounds/barrel-explosion_D_minor.wav")
	slam_swing.visible=true
	await delay(0.1)
	var areas = slam_swing.get_overlapping_bodies()
	var hit = slam(areas)
	#
	#var new_slam=slam_resource.instantiate()
	#ball.get_parent().add_child(new_slam)
	#new_slam.global_position=ball.global_position
	#new_slam.dir = Vector2.RIGHT.rotated($"../Rotater".rotation)
	#new_slam.ball=ball
	
	await delay(0.2)
	slam_swing.visible=false
	
	
	

func success():
	$"../Rotater".rotation_rate*=-1
		#
	#weapon_index+=1
	#if weapon_index>3:
		#weapon_index=1
	var new_index=weapon_index
	while new_index==weapon_index:
		new_index=randi_range(1,3)
	weapon_index=new_index
	match weapon_index:
		1:
			$"../Visuals/Weapons/Odachi".visible=true
			$"../Visuals/Weapons/Kanobo".visible=false
			$"../Visuals/Weapons/Spear".visible=false
			
			$"../Rotater/WeaponVisuals/Circle".visible=false
			$"../Rotater/WeaponVisuals/Slash".visible=true
			$"../Rotater/WeaponVisuals/Donut".visible=false
		2:
			$"../Visuals/Weapons/Odachi".visible=false
			$"../Visuals/Weapons/Kanobo".visible=true
			$"../Visuals/Weapons/Spear".visible=false
			
			$"../Rotater/WeaponVisuals/Circle".visible=true
			$"../Rotater/WeaponVisuals/Slash".visible=false
			$"../Rotater/WeaponVisuals/Donut".visible=false
		3:
			$"../Visuals/Weapons/Odachi".visible=false
			$"../Visuals/Weapons/Kanobo".visible=false
			$"../Visuals/Weapons/Spear".visible=true
			
			$"../Rotater/WeaponVisuals/Circle".visible=false
			$"../Rotater/WeaponVisuals/Slash".visible=false
			$"../Rotater/WeaponVisuals/Donut".visible=true

func check_s_tier():
	var effects = StatusEffectManager.get_effects(ball)
	var eff = effects.get("COMBO",null)
	if eff != null:
		return (eff.current_rank==5)
	return false
	
	
func bonus_calc():
	var effects = StatusEffectManager.get_effects(ball)
	var eff = effects.get("COMBO",null)
	if eff != null:
		return($HongTool.bonus_calc(eff.current_rank))
	return(1.0)

func bonus_crit():
	var effects = StatusEffectManager.get_effects(ball)
	var eff = effects.get("COMBO",null)
	if eff != null:
		return($HongTool.bonus_crit(eff.current_rank))
	return 0.065
	

func o_swing(areas):
	var data_dict={"DAMAGE":int(odachi_damage*bonus_calc()),
		"ATTACKER":ball,
		"KNOCKBACK":250,
		"DIRECTION":Vector2.RIGHT.rotated($"../Rotater".rotation),
		"CRIT_CHANCE":bonus_crit(),
		"CRIT_MULTIPLIER":1.5,
		"TYPE":["WEAPON"],
		"ID":"ODACHI",
		"SFX":"res://Sounds/sword-hit-fx_B_minor.wav",
		"HITSTOP_SCALE":0.35}
	var hit=false
	for body in areas:
		if !(body is BallBodyBase):
			continue
		if body.team!=ball.team:
			hit=true
			var data_dict_clone = data_dict.duplicate()
			data_dict_clone["VICTIM"]=body
			EventManager.hit.emit(data_dict_clone)
	return hit
	

func spear_hit(areas):
	var data_dict={"DAMAGE":int(odachi_damage*bonus_calc()),
		"ATTACKER":ball,
		"KNOCKBACK":450,
		"DIRECTION":Vector2.RIGHT.rotated($"../Rotater".rotation),
		"CRIT_CHANCE":bonus_crit(),
		"CRIT_MULTIPLIER":1.5,
		"TYPE":["WEAPON"],
		"ID":"SPEAR",
		"SFX":"res://Sounds/sword-hit-fx_B_minor.wav",
		"HITSTOP_SCALE":0.35}
	var hit=false
	for body in areas:
		if !(body is BallBodyBase):
			continue
		if body.team!=ball.team:
			hit=true
			var data_dict_clone = data_dict.duplicate()
			data_dict_clone["VICTIM"]=body
			EventManager.hit.emit(data_dict_clone)
	return hit
	#sc.add_modifier("Ball.velocity",1,0.1,"HongMove")
	#sc.add_modifier("Rotater.angular_velocity",1,0.1,"HongMove")
	#rotater.set_a_velocity(rotater.get_a_velocity()*0.1)
	#ball.set_velocity(ball.get_velocity()/3.0)
	#
	#await delay(0.3)
	#sc.remove_modifier("HongMove")
