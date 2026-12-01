extends "res://Balls/Fighters/Hong/hong_script.gd"

func _ready():
	super()
	undrill()
	combo_tag = "res://Balls/Fighters/Hong/Super/Combo/super_combo.tscn"
	gain_scale=20
	install_sfx ="res://Balls/Fighters/Hong/Super/row.wav"
var drilled:bool=false
var drill_time:float=0.0

	
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	if victim.is_in_group("AntiInteract"):
		return
		
	if attacker==ball or spawn_list.has(attacker):
		if attacker.team!=ball.team:
			return
		if level>=5:
			dmg*=1.75
		
		if id=="DRILLDMG":
			var extra = pow(clampf(level-5,0,2.0)/2.0,1.3)
			StatusEffectManager.set_effect(ball,victim,"STUNNED",0.15+0.15*extra,{"SFXMUTE":true})
		else:
			StatusEffectManager.set_effect(ball,ball,combo_tag,dmg*gain_scale*victim.get_value_scale())
		if attacker.is_in_group("HongSpearBit"):
			attacker.queue_free()
		
	elif victim==ball:
		dmg*=2.25
		if level==5:
			dmg*=1.5
		elif level==6:
			dmg*=2
		elif level==7:
			dmg*=3.5
		var effects = StatusEffectManager.get_effects(ball)
		var eff = effects.get(combo_tag,null)
		if eff != null:
			eff.hurted(dmg)

@onready var health_manager: HealthManager = $"../HealthManager"

func drill_move():
	match level:
		5:
			sc.set_base_stat("DrillHolder.scale",1*Vector2(1,1))
			sc.set_base_stat("DrillHitboxDamager.damage",0.5)
			sc.set_base_stat("DrillHitboxDamager.hitstop_scale",0.25)
			drill_time+=0.7
		6:
			sc.set_base_stat("DrillHolder.scale",1.3*Vector2(1,1.15))
			sc.set_base_stat("DrillHitboxDamager.damage",0.75)
			sc.set_base_stat("DrillHitboxDamager.hitstop_scale",0.2)
			drill_time+=0.8
		7:
			sc.set_base_stat("DrillHolder.scale",1.65*Vector2(1,1.4))
			sc.set_base_stat("DrillHitboxDamager.damage",1)
			sc.set_base_stat("DrillHitboxDamager.hitstop_scale",0.1)
			drill_time+=1
	sc.set_base_stat("Ball.mass",1)
	%DrillRotater.visible=true
	%DrillRotater.global_rotation_degrees=360*randf()
	sc.set_base_stat("DrillHitbox.active",true)
	drilled=true
	SoundQueue.play("res://Balls/Fighters/Hong/Super/drill turn.wav",1,1.2)
	var dir = Global.closest_to_dir(ball,%DrillRotater.vec_dir(),ball.global_position,true)
	if dir==null:
		dir = %DrillRotater.vec_dir()
	else:
		dir = ball.global_position.direction_to(dir.global_position)
	%DrillRotater.rotation=dir.angle()
	ball.set_velocity(ball.get_velocity().length()*dir)

func undrill():
	
	sc.set_base_stat("Ball.mass",2)
	%DrillRotater.visible=false
	sc.remove_modifier("DRILLSPECIAL")
	sc.set_base_stat("DrillHitbox.active",false)
var level=0
func _physics_process(delta):
	super(delta)
	##Check if we are S and above
	var effects = StatusEffectManager.get_effects(ball)
	var eff = effects.get(combo_tag,null)
	if eff != null:
		level=eff.current_rank
	%Star.visible=level>=5
	$"../FireTrail".emitting=level>=5
	if level>=5:
		$"../StatsUI/BallStatDisplay/Box/BattleBar/Meterbar".tint_progress=Color("ea0042ff")
		$"../StatsUI/BallStatDisplay/Box/BattleBar/Meterbar".tint_under=Color("130c0e")
		if meter_manager.meter>=50 and drilled==false:
			drill_move()
	else:
		$"../StatsUI/BallStatDisplay/Box/BattleBar/Meterbar".tint_under=Color("fbf9e6")
		$"../StatsUI/BallStatDisplay/Box/BattleBar/Meterbar".tint_progress=Color("e8e599ff")
	if drill_time>0.0:
		drill_time=max(drill_time-delta,0)
		ball.add_velocity(%DrillRotater.vec_dir()*3500*delta)
		if drill_time==0.0:
			undrill()
	
func cycle_weapons():
	super()
	drilled=false
