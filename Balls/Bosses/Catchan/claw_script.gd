extends BehaviourScript
@onready var ascend_face: Sprite2D = $"../Visuals/Face/Ascend"
@onready var descend_face: Sprite2D = $"../Visuals/Face/Descend"
@onready var grabbed_face: Sprite2D = $"../Visuals/Face/Grabbed"
@onready var slamming_face: Sprite2D = $"../Visuals/Face/Slamming"
@onready var stopped_face: Sprite2D = $"../Visuals/Face/Stopped"

@onready var neutral: Node2D = $"../Visuals/Claw/Neutral"
@onready var closed: Node2D = $"../Visuals/Claw/Closed"
@onready var opened: Node2D = $"../Visuals/Claw/Opened"

@onready var afterimager: Node = $Afterimager

@onready var movement: AnimationPlayer = $"../Movement"
@onready var visuals: VisualBody = $"../Visuals"
@onready var grab_position: Marker2D = $"../Visuals/GrabPosition"

@onready var capsule_node: Node2D = $"../Visuals/Capsule"
@onready var capsule: Sprite2D = $"../Visuals/Capsule/Capsule"
@onready var capsule_gib_1: GPUParticles2D = $"../Visuals/Capsule/Gibs/capsuleGib1"
@onready var capsule_gib_2: GPUParticles2D = $"../Visuals/Capsule/Gibs/capsuleGib2"


var grabbed
var active_hitbox = false
var grab_guy
var grapple_status = null
var cancelable_window = false
var hit_able = false
var capsule_mode = false
var just_hit = false

signal connected
func _ready():
	super()
	descend()
	capsule_node.visible = false

func capsule_mode_on_bitch():
	capsule_mode = true
	capsule_node.visible = true
	capsule_node.rotation = randf_range(0,360)

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim=data["VICTIM"]
	if attacker==ball and active_hitbox and !grabbed and !capsule_mode:
		if !victim.is_in_group("AntiGrapple") and !victim.is_in_group("AntiInteract"):
			grapple_start()
			grapple_status = StatusEffectManager.set_effect(ball,victim,"GRAPPLED",1,{"GRAPPLER":ball})
			victim.add_to_group("Invisible")
			grab_guy = victim
	if victim == ball and hit_able and attacker != grab_guy:
		just_hit = true
		print("ow")
		grapple_interrupt()
		if cancelable_window:
			grapple_interrupt()


func delete():
	ball.queue_free()

func descend():
	movement.play("Decend")
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_CLAWDOWN.wav",1,0.4)
	#print("decending")
	await movement.animation_finished
	active_hitbox = true
	movement.play("idle")
	if capsule_mode == true:
		capsule_function()
		return
	await delay(2)
	if grabbed:
		return
	if just_hit:
		return
	ascend()

func capsule_function():
	await delay(0.7)
	if just_hit:
		return
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/pop.wav",1,0.4)
	capsule.visible = false
	capsule_gib_1.emitting = true
	capsule_gib_2.emitting = true
	give_prize()
	set_claw("opened")
	await delay(0.7)
	ascend()

const FIREBALL = preload("uid://d331qnf2pl7b6")
const BOWLING = preload("uid://c3qmmmbwp52be")
const CONE = preload("uid://3fsjxhwuyvve")
const PAPLING = preload("uid://bgn5xccv5trxv")
const ICE_BOMB = preload("uid://dl63u52w76dd1")
const JANE_SAPPER = preload("uid://d2p6udvyv7elk")
const ROCK = preload("uid://ch5qgkujeyu5c")

var item_pool = [FIREBALL,BOWLING,CONE,PAPLING,ICE_BOMB,JANE_SAPPER,ROCK]

func give_prize():
	var to_spawn = item_pool.pick_random()
	var prize = creator_script.spawn_thing(to_spawn)
	if to_spawn == PAPLING:
		prize.get_node("HealthManager").max_health=(25)
		prize.get_node("HealthManager").update_health(25)
	elif to_spawn == BOWLING or to_spawn == CONE:
		prize.get_node("ContactDamager").contact_damage=5
		if to_spawn == CONE:
			prize.get_node("Visuals").get_node("HealthLabel").text=str(5)
			prize.get_node("HealthManager").health=5
			prize.get_node("HealthManager").max_health=5
		else:
			prize.get_node("Visuals").get_node("StrLabel").text=str(5)
	prize.global_position = $"../Visuals/Gachapon".global_position

func ascend():
	hit_able = false
	if !just_hit:
		set_face("ascend")
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_CLAWUP.wav",1,0.4)
	active_hitbox = false
	movement.play("Ascend")
	await movement.animation_finished
	#print("deleting")
	if grapple_status != null:
		grapple_status.clear_grapple()
		grab_guy.remove_from_group("Invisible")
	delete()

func grapple_start():
	hit_able = true
	cancelable_window = true
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_CLAWFUNNY.wav",1,0.4)
	set_claw("closed")
	grabbed = true
	active_hitbox = false
	set_face("grabbed")
	var steps = 0
	while steps < 70 and !just_hit:
		ball.global_position.y -= 5
		steps += 1
		await delay(0.01)
	if just_hit:
		return
	grapple_slam()

func grapple_slam():
	hit_able = false
	cancelable_window = false
	afterimager.active = true
	SoundQueue.play("res://Balls/Bosses/Catchan/catchanSFX/CATCH_CLAWDOWN2.wav",1,0.4)
	var speed = 0
	set_face("slamming")
	while ball.global_position.y < -100:
		ball.global_position.y += speed
		speed += 1
		await delay(0.01)
	grabbed = false
	if grapple_status != null:
		grapple_status.clear_grapple()
		grab_guy.remove_from_group("Invisible")
	var data_dict={"DAMAGE":12,
		"ATTACKER":ball,
		"VICTIM":grab_guy,
		"KNOCKBACK":0.0,
		"DIRECTION":Vector2(0.0,0.0),
		"DIR_STRENGTH":0.0,
		"SELF_KNOCKBACK":0.0,
		"CRIT_CHANCE":100,
		"CRIT_MULTIPLIER":1.0,
		"TYPE":[],
		"ID":"ClawSlam",
		"SFX":"null",
		"MUTE":false,
		"HITSTOP_SCALE":1.0}
	EventManager.hit.emit(data_dict)
	await HitstopManager.resume
	set_face("ascend")
	set_claw("opened")
	afterimager.active = false
	await delay(0.1)
	ascend()

func grapple_interrupt():
	SoundQueue.play("res://Sounds/hard-metal-clang-sfx_70bpm_G_major.wav",1,0.7)
	PopUpManager.pop_text("INTERRUPTED!",$"../Hurtbox/MovingBox".global_position)
	ball.add_to_group("AntiInteract")
	set_claw("opened")
	set_face("stopped")
	grabbed = false
	hit_able = false
	if grapple_status != null:
		grapple_status.clear_grapple()
		grab_guy.remove_from_group("Invisible")
	movement.play("Hurt")
	await movement.animation_finished
	ascend()

func _physics_process(_delta):
	if grabbed == true:
		if !is_instance_valid(grab_guy):
			return
		grab_guy.global_position = grab_position.global_position
	if hit_able:
		$"../Hurtbox".active = true
	else:
		$"../Hurtbox".active = false


func set_claw(claw):
	if claw == "neutral":
		neutral.visible = true
		opened.visible = false
		closed.visible = false
	elif claw == "opened":
		neutral.visible = false
		opened.visible = true
		closed.visible = false
	elif claw == "closed":
		neutral.visible = false
		opened.visible = false
		closed.visible = true
	else:
		print(str(claw)+"IS NOT A VALID STATE")

func set_face(face):
	if face == "ascend":
		ascend_face.visible = true
		descend_face.visible = false
		grabbed_face.visible = false
		slamming_face.visible = false
		stopped_face.visible = false
	elif face == "descend":
		ascend_face.visible = false
		descend_face.visible = true
		grabbed_face.visible = false
		slamming_face.visible = false
		stopped_face.visible = false
	elif face == "grabbed":
		ascend_face.visible = false
		descend_face.visible = false
		grabbed_face.visible = true
		slamming_face.visible = false
		stopped_face.visible = false
	elif face == "slamming":
		ascend_face.visible = false
		descend_face.visible = false
		grabbed_face.visible = false
		slamming_face.visible = true
		stopped_face.visible = false
	elif face == "stopped":
		ascend_face.visible = false
		descend_face.visible = false
		grabbed_face.visible = false
		slamming_face.visible = false
		stopped_face.visible = true
	else:
		print(str(face)+"ISN'T A REAL FACE DUMBASS")
