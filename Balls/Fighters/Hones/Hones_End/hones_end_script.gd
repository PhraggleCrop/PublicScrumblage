extends "res://Balls/Fighters/Hones/hones_script.gd"
# orb
@onready var orb_ui = $"../StatsUI/BallStatDisplay/Box/BattleBar/Orb"

# selected dragon
@onready var dragon_ui = $"../StatsUI/BallStatDisplay/Box/BattleBar/Dragon"
@onready var dragon_cast = $"../StatsUI/BallStatDisplay/Box/BattleBar/Dragon/DragonCast"

# HONES END
@onready var aura = $"../Visuals/Aura"
@onready var flame_sigil = $"../FlameSigil"

var chaos_install : bool = false
# DRAGONS
var selected_dragon : int = 1
signal casted_super(dragon_name : String)
signal activated_orb

const DRAGON_LIGHTNING = preload("uid://drmjxyg4txx2p")
const SERPANT_FLAME = preload("uid://c3l5k5cg4lr3e")
const FROZEN_HYDRA = preload("uid://dsfp8pqttwsgv")

# 1 - DRAGON LIGHTNING || 2 - SERPANT FLAME || 3 - FROZEN HYDRA
var spell_pool : Dictionary = {
	'1': DRAGON_LIGHTNING,
	'2': SERPANT_FLAME,
	'3': FROZEN_HYDRA
}

var dragon_sounds : Dictionary = {
	'1': {
		"CAST": preload("res://Balls/Fighters/Hones/Hones_End/SFX/superCast.ogg"),
		"FIRE": preload("res://Balls/Fighters/Hones/Hones_End/SFX/superFire.ogg")
	},
	'2': {
		"CAST": preload("res://Balls/Fighters/Hones/Hones_End/SFX/flameCast.ogg"),
		"FIRE": preload("res://Balls/Fighters/Hones/Hones_End/SFX/flameFire.ogg")
	},
	'3': {
		"CAST": preload("res://Balls/Fighters/Hones/Hones_End/SFX/hydraCast.ogg"),
		"FIRE": preload("res://Balls/Fighters/Hones/Hones_End/SFX/hydraCast.wav")
	},
}

# SWITCHES
var fired_lightning : bool = false
var fired_flame : bool = false
var fired_water : bool = false

func _ready():
	super()
	#clear_when_dragons_exist=false
	description.text =  "\"Sorry pal. Face something you can handle next time.\""
	$"../Visuals/ShadowAfterImage".texture = preload("uid://bv5n0c3kdbeen")
	casted_super.connect(activate_orb)
	activated_orb.connect(install_check)
	await delay(0.1)
	warpCheckTimer.start()

func hit_process(data:Dictionary):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	var crit = data["CRIT"]
	if !attacker == ball or victim.is_in_group("AntiInteract"):
		return
	
	if attacker == ball:
		if !isCastingSuper:
			#if selected_dragon >= 3:
				#selected_dragon = 1
			#else:
				#selected_dragon += 1
			##if crit: # if we crit switch to a dragon we haven't fired
			if !fired_lightning && selected_dragon != 1:
				selected_dragon = 1
			elif !fired_flame && selected_dragon != 2:
				selected_dragon = 2
			elif !fired_water && selected_dragon != 3:
				selected_dragon = 3
					
		dragon_ui.change_dragon(selected_dragon)

	if aggroMode: # if aggromode is on, turn it off after refunding meter
		meter_manager.gain_meter(60 * victim.get_value_scale())
		aggroModeController = false

func install_check():
	if chaos_install: #if we've already installed, return
		return
	
	if fired_flame && fired_lightning && fired_water:
		# install
		aura.emitting = true
		#meter_autogain.gain_rate = 9
		SoundQueue.play("res://Balls/Fighters/Hones/Hones_End/SFX/chaos_install.wav", 1.0, 0.7)
		EventManager.special_move(ball, null, "uid://w01rpevbuv7i")
		chaos_install = true
		clear_when_dragons_exist=false
		%MeterAutogain.gain_rate=20
		orb_ui.chaos_mode()
		# enable sigil particles
		$"../Look/Marker2D/sigilA/SigilParticlesA".emitting = true
		$"../Look/Marker2D/sigilB/SigilParticlesB".emitting = true
		$"../FlameSigil/Sprite2D/FlameParticles".emitting = true

func castSuper():
	if isCastingSuper:
		return
	dragon_cast.emitting = true
	var fired = false
	canWarp = false
	isCastingSuper = true
	var closestBody = Global.closest_ball(ball)
	
	# check what dragon we'll cast | if frost/lightning do the normal super, if flame, spawn it
	var dragon_element : String = ""
	var dragon_sound_data = dragon_sounds[str(selected_dragon)]
	super_cast.stream = dragon_sound_data["CAST"]
	super_fire.stream = dragon_sound_data["FIRE"]

	super_cast.play()
	meter_manager.clear_meter()
	if selected_dragon == 1 || selected_dragon == 3:
		var tween = get_tree().create_tween()
		var target : Vector2
		
		if selected_dragon == 3:
			dragon_element = "Water"
			sigil_a.modulate = Color("3d87ff")
			sigil_b.modulate = Color("3d87ff")
			tween.tween_property(sigil_a, 'modulate', Color(0.43, 0.591, 1.0, 1.0), 1.0)
			tween.parallel().tween_property(sigil_b, 'modulate', Color(0.43, 0.591, 1.0, 1.0), 1.0)
		else:
			dragon_element = "Lightning"
			sigil_a.modulate = Color("ffffffff")
			sigil_b.modulate = Color("ffffffff")
			tween.tween_property(sigil_a, 'modulate', Color(1.0, 1.0, 1.0, 1.0), 1.0)
			tween.parallel().tween_property(sigil_b, 'modulate', Color(1.0, 1.0, 1.0, 1.0), 1.0)
		tween.parallel().tween_property(sigil_a, 'scale:y', 2.0, 1.0)
		tween.parallel().tween_property(sigil_b, 'scale:y', 3.0, 1.0)
		await delay(1.0)
		if fired == false:
			await delay(1.0)
			sigil_a.modulate = Color(1.0, 1.0, 1.0, 0.0)
			sigil_a.scale.y = 0.0
			sigil_b.modulate = Color(1.0, 1.0, 1.0, 0.0)
			sigil_b.scale.y = 0.0
			shoot()
			
			var guardDir = Global.dir_closest_ball(ball,rotater.vec_dir())
			if guardDir == Vector2.ZERO:
				guardDir = Vector2.RIGHT.rotated(rotater.rotation)
			else:
				if is_instance_valid(closestBody):
					target = closestBody.global_position
				else:
					target = Vector2.ZERO

			var dir = (target - ball.global_position).normalized()
			ball.set_velocity(-dir * (ball.get_velocity().length()))
			canWarp = true
			isCastingSuper = false
			fired = true
	else: # flame serpant
		dragon_element = "Fire"
		flame_sigil.global_position = Global.center
		
		var flameSigilTween = create_tween()
		flameSigilTween.tween_property(flame_sigil, "modulate", Color(18.892, 0.0, 0.0), 1.0)
		flameSigilTween.parallel().tween_property(flame_sigil, "scale", Vector2(1.0, 1.0), 1.0)
		flameSigilTween.parallel().tween_property(flame_sigil, "rotation", TAU, 1.0)
		
		await delay(2)
		super_fire.play()
		
		var newd = spawn_thing(spell_pool[str(selected_dragon)])
		var dl = newd.get_node("dragonScript")
		dl.connected.connect(dragonHit.bind(newd))
		newd.global_position = Global.center
		canWarp = true
		isCastingSuper = false
		fired = true
		
		var endFlameSigilTween = create_tween()
		endFlameSigilTween.tween_property(flame_sigil, "modulate", Color("00000000"), 1.0)
		flame_sigil.scale = Vector2(0, 0)
		flame_sigil.rotation = 0
	casted_super.emit(dragon_element)
	dragon_cast.emitting = false

func shoot():
	super_fire.play()
	var dir = Vector2.RIGHT.rotated(look.global_rotation)
	var newd = spawn_thing(spell_pool[str(selected_dragon)])
	var dl = newd.get_node("dragonScript")
	if chaos_install:
		dl.install = true
	dl.connected.connect(dragonHit.bind(newd))
	newd.set_velocity(dir * 1500)
	newd.global_position = $"../Look/Marker2D".global_position

var gain_amount : float = 3.0
func activate_orb(dragon_name : String): # switch dragon spells whenever casting one so hones isn't stuck casting the same one
	if selected_dragon >= 3:
		selected_dragon = 1
	else:
		selected_dragon += 1
	dragon_ui.change_dragon(selected_dragon)
	if fired_flame && fired_lightning && fired_water:
		return
	match dragon_name:
		"Lightning":
			if !fired_lightning:
				meter_autogain.gain_rate += gain_amount
				SoundQueue.play("res://Balls/Fighters/Hones/Hones_End/SFX/orbActivate.wav", randf_range(0.8, 1.1), 0.6)
				orb_ui.activate_orb(dragon_name)
				fired_lightning = true
		"Fire":
			if !fired_flame:
				meter_autogain.gain_rate += gain_amount
				SoundQueue.play("res://Balls/Fighters/Hones/Hones_End/SFX/orbActivate.wav", randf_range(0.6, 0.8), 0.6)
				orb_ui.activate_orb(dragon_name)
				fired_flame = true
		"Water":
			if !fired_water:
				meter_autogain.gain_rate += gain_amount
				SoundQueue.play("res://Balls/Fighters/Hones/Hones_End/SFX/orbActivate.wav", randf_range(0.8, 1.1), 0.6)
				orb_ui.activate_orb(dragon_name)
				fired_water = true
	activated_orb.emit()
