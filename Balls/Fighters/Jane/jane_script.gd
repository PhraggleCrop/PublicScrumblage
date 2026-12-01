extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var sneaky = $"../Sneaky"
var stab_gain=20
var stealthed=false
var stealthed_mod=0.0
var invisistab=0.0
signal stealth_activated
signal stealth_ended
signal special_crit
func _ready():
	super()
	meter_manager.meter_empty.connect(stealth_end)
	EventManager.status_effected.connect(status)
	if ball.skin == "Halloween":
		%B1.visible = true
		%B2.visible = true
		ball.pre_defeated.connect(janejanejaaane)

## While we shoot lazer, if we are afflicted by status effects that disable our behaviour script
## Hide the lazer
func status(data):
	var victim = data["VICTIM"]
	var strength = data["STRENGTH"]
	if victim==ball:
		stealth_check()

func stealth_activate():
	if stealthed==false:
		sc.set_base_stat("ClashBouncer.ignore_clash",true)
		sc.set_base_stat("ClashBouncer.ignorable",true)
		SoundQueue.play("res://Balls/Fighters/Jane/Spy_cloak.wav",1,0.5)
		ball.add_to_group("Invisible")
		stealthed_mod=0.0
		stealthed=true
		sc.set_base_stat("Ball.dodge_rate",1)
		sc.set_base_stat("Ball.velocity",960)
		sc.set_base_stat("HitboxDamager.crit_chance",1.0)
		stealth_activated.emit()
		
		sneaky.aggress=true
		sc.set_base_stat("Mood.trigger_chance",0.25)
		if ball.skin == "Halloween":
			%Box.visible = true
		elif ball.skin == "Christmas":
			%SmissmasBox.visible = true

var unstealth_delay=0.5
func stealth_end():
	if stealthed==true:
		if ball.skin == "Halloween":
			%Box.visible = false
			%BoxUnstealth.emitting = true
			SoundQueue.play("res://Balls/Fighters/Jane/Halloween/metal gear solid alert.mp3", 1,0.7)
			var parent = ball.get_parent()
			var victim
			
			for child in parent.get_children():
				if child is BallBodyBase:
					if child.is_in_group("Main") and child.team != ball.team:
						for mood in child.get_children():
							if mood is Mood:
								PopUpManager.emote_effect(child, load("res://Balls/Fighters/Jane/Halloween/jane_halloween_alert.png"), mood.effect_offset*1.2)
		elif ball.skin == "Christmas":
			%SmissmasBox.visible = false
			%SmissmasBoxUnstealth.emitting = true
			SoundQueue.play("res://Balls/Fighters/Jane/Christmas/HOHOHO MERRY CHRISTMAS.wav", 1,1.3)
		else:
			SoundQueue.play("res://Balls/Fighters/Jane/Spy_uncloak.wav",1,0.5)
		stealthed=false
		sc.set_base_stat("ClashBouncer.ignore_clash",false)
		sc.set_base_stat("ClashBouncer.ignorable",false)
		sc.set_base_stat("Ball.velocity",700)
		sc.set_base_stat("HitboxDamager.crit_chance",0.0)
		
		await STimer.delay(unstealth_delay)
		stealth_ended.emit()
		sc.set_base_stat("Ball.dodge_rate",0.0)
		ball.remove_from_group("Invisible")
		
		sneaky.aggress=false
		sc.set_base_stat("Mood.trigger_chance",0.2)
	

@onready var cd: TextureProgressBar = $"../StatsUI/BallStatDisplay/Box/BattleBar/CD"
@onready var looper: Node = $Looper

func _physics_process(delta):
	cd.value=clampf(looper.timer/looper.target_time,0.0,1.0)*100
	if HitstopManager.hitstopped:
		return
	if stealthed:
		meter_manager.lose_meter(50*delta)
	else:
		meter_manager.gain_meter(17.5*delta) 
	if meter_manager.is_full():
		stealth_activate()
	stealth_check()

var skin_blacklist = [
	"Default",
	"Summer"
]

func stealth_check():
	if ball.dodge_rate==1.0:
		for i in skin_blacklist:
			if ball.skin == i:
				ball.set_modulate(Color("ffffff7e"))
				break
	else:
		ball.set_modulate(Color("ffffffff"))
		
const JANE_SAPPER = preload("uid://d2p6udvyv7elk")

func sapper():
	var sapper = spawn_thing(JANE_SAPPER)
	sapper.set_velocity(Global.get_random_direction()*650)

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim=data["VICTIM"]
	var critted = data["CRIT"]
	var id = data["ID"]
	
	
	if attacker!=ball:
		return
	
	if victim.is_in_group("AntiInteract"):
		return
	
	if stealthed:
		if critted:
			meter_manager.clear_meter()
			special_crit.emit(victim)
	else:
		if id=="KNIFE":
			meter_manager.gain_meter(stab_gain*victim.get_value_scale())

func janejanejaaane():
	SoundQueue.play("res://Balls/Fighters/Jane/Halloween/jane_death_scream.mp3",1,1.0)
