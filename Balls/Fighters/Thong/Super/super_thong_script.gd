extends "res://Balls/Fighters/Thong/thong_script.gd"
const TCLOUD = preload("uid://ckavuqyopw0tv")

func _ready():
	super()
	%SpecialPosition.remote_path=NodePath()
	%DefaultPosition.remote_path=%BackHitbox.get_path()
	%CloudLooper.active=false
	%CloudLooper.trigger.connect(spawn_cloud)
	$KissLooper.trigger.connect(kiss_ability)

func kiss_check(b:BallBodyBase):
	return

var kissing=false
var last_kissed:int=0
func kiss_ability():
	if triggered or (Time.get_ticks_msec()-last_kissed)<700:
		return
	last_kissed=Time.get_ticks_msec()
	$"../Visuals/Default".set_visual("Kiss")
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".visible=false
	sc.set_base_stat("Hitbox.collision_disabled",true)
	sc.set_base_stat("BackHitbox.collision_disabled",true)
	kissing=true
	%KissPlayer.play("Kiss")
	await %KissPlayer.animation_finished
	$"../Visuals/Default".set_visual("Default")
	sc.set_base_stat("Hitbox.collision_disabled",false)
	sc.set_base_stat("BackHitbox.collision_disabled",false)
	kissing=false
	$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".visible=true
const KISSMARK = preload("uid://c5g2etepc17g7")

func kiss_launch():
	
	SoundQueue.play("res://Sounds/kiss-sfx.wav")
	for i in range(3):
		var newkiss= spawn_thing(KISSMARK)
		newkiss.set_velocity(650*Vector2.RIGHT.rotated(deg_to_rad(%KissRotater.rotation_degrees-30+20*i)).normalized())
	
		
		
func spawn_cloud():
	var c=spawn_thing(TCLOUD)
	c.set_velocity(Global.get_random_direction())

func charge():
	if kissing:
		return
	super()

func charge_start():
	super()
	%SpecialPosition.remote_path=%BackHitbox.get_path()
	%DefaultPosition.remote_path=NodePath()
	SoundQueue.play("res://Balls/Fighters/Thong/Super/cartoon-mixed-fx-thunder.wav")
	%CloudLooper.active=true
	%CloudPlayer.play("Spawn")
	sc.set_base_stat("BackHitboxDamager.crit_chance",1)
	
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critcheck = data["CRIT"]
	if attacker==ball:
		if data["ID"]=="Trident":
			var strength=2
			kiss_cd-=0.5
			if critcheck:
				strength=4
			StatusEffectManager.set_effect(ball,victim,"ELECTRO",strength)
		

func charge_end():
	super()
	sc.set_base_stat("BackHitboxDamager.crit_chance",0)
	%SpecialPosition.remote_path=NodePath()
	%DefaultPosition.remote_path=%BackHitbox.get_path()
	%Duo.visible=false
	%Single.visible=true
	sc.set_base_stat("BackHitbox.active",false)
	duo_active=false
	%DuoImager.active=false
	%SwitchAnim.play("RESET")
	%CloudLooper.active=false
	%CloudPlayer.play("Despawn")

var duo_active:bool=false
func _physics_process(delta):
	super(delta)
	if HitstopManager.hitstopped:
		return
	
	%CloudRide.rotation = lerp_angle(%CloudRide.rotation,ball.get_velocity().angle(),0.075)
	if duo_active==false:
		if meter_manager.meter>=50:
			duo_active=true
			%SwitchAnim.play("Switch")
			HitstopManager.set_histop(0.5)

func activate_hitbox():
	%DuoImager.active=true
	sc.set_base_stat("BackHitbox.active",true)
	SoundQueue.play("res://Sounds/shimmering-shine-sound-effect.wav",1,0.6)
