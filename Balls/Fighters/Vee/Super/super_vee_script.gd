extends "res://Balls/Fighters/Vee/vee_script.gd"

@onready var hair_light1: PointLight2D = $"../Visuals/Default/Default/HairLight"
@onready var hair_light2: PointLight2D = $"../Visuals/Default/Grapple/HairLight"
@onready var hair_light3: PointLight2D = $"../Visuals/Default/Counter/HairLight"
@onready var hair_light4: PointLight2D = $"../Visuals/Hurt/Hurt/HairLight"

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return

	if drinking:
		meter_manager.gain_meter(20*delta)
		
func _ready():
	super()
	remove_fist()
	gain_meter_multiplier=1.35
	min_grapple_damage=10
	dmg_bonus_amount=25
	
func _process(delta: float) -> void:
	%Silly.trigger_chance=0.2*meter_manager.scale_value()+0.2
	$"../GPUParticles2D".amount_ratio=meter_manager.scale_value()/2.0+0.5
	hair_light1.energy=pow(meter_manager.scale_value(),2)*0.5
	hair_light2.energy=pow(meter_manager.scale_value(),2)*0.5
	hair_light3.energy=pow(meter_manager.scale_value(),2)*0.5
	hair_light4.energy=pow(meter_manager.scale_value(),2)*0.5

var drinking=false
func counter():
	if !Global.can_act(ball) or countering or grappling:
		return
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(ball.get_velocity().length()))
	SoundQueue.play("res://Balls/Fighters/Vee/Super/opening-a-can-of-beer.wav")
	SoundQueue.play("res://Balls/Fighters/Vee/Super/drink.wav")
	sc.add_modifier("HitProcessor.crit_immune",2,true,"VeeCounter")
	sc.add_modifier("Ball.velocity",1,0.65,"VeeCounter")
	countering=true
	drinking=true
	%CounterDrink.visible=true
	%CounterArm.visible=false
	%DottedLines.visible=true
	default.set_visual("Counter")
	sc.set_base_stat("HitProcessor.damage_scale",0.01)
	await delay(0.6)
	uncounter()
	
func alt_counter():
	if !Global.can_act(ball) or countering or grappling:
		return
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(ball.get_velocity().length()))
	
	sc.add_modifier("HitProcessor.crit_immune",2,true,"VeeCounter")
	sc.add_modifier("Ball.velocity",1,0.65,"VeeCounter")
	countering=true
	drinking=false
	%CounterDrink.visible=false
	%CounterArm.visible=true
	%DottedLines.visible=true
	default.set_visual("Grapple")
	sc.set_base_stat("HitProcessor.damage_scale",0.01)
	await delay(0.6)
	uncounter()
	

func uncounter():
	if countering==true:
		sc.remove_modifier("VeeCounter")
		sc.set_base_stat("HitProcessor.damage_scale",1)
		%DottedLines.visible=false
		default.set_visual("Default")
		countering=false
		if grappling==null and drinking==true:
			complete_drink()
			
			
func complete_drink():
	
	if %Rotater2.visible==false:
		%Rotater2.set_a_velocity(sign(%Rotater2.get_a_velocity()))
		sc.set_base_stat("FistHitbox.active",false)
		%FlameFistPlayer.play("SpawnFist")
		await %FlameFistPlayer.animation_finished
		if %Rotater2.visible==true:
			sc.set_base_stat("FistHitbox.active",true)
	
	drinking=false

func remove_fist():
	sc.set_base_stat("FistHitbox.active",false)
	%FlameFistPlayer.play("RESET")
	
func grapple(victim):
	super(victim)
	remove_fist()
	
func hit_process(data):
	super(data)
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	var type = data["TYPE"]
	
	if id=="Fist" and attacker==ball and grappling==null:
		StatusEffectManager.set_effect(ball,victim,"BURNING",6)
		remove_fist()
		alt_counter()
