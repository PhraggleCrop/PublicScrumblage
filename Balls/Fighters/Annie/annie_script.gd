extends BehaviourScript

##Annie Resources:
@onready var looper: Node = $Looper
@onready var looper_levi: Node = $LooperLevi
@onready var meter_manager: MeterManager = $"../MeterManager"
@onready var health_manager: HealthManager = $"../HealthManager"
@onready var winquote = $"../StatsUI/BallStatDisplay/WinSpeech/WinBubble/Description"

@export_category("<> Ball Current Version <>")
@export var version:String = "V" ## The current version of this ball.
@export var date:String = "MONTH/DAY/YEAR" ## The date of release for this version.
var levi_charges:int=1
var leviathan_level:int=1:
	set(val):
		leviathan_level=val
		%EchoCount.text = str(int(floor(leviathan_level)))
		
@onready var quote: Label = $"../StatsUI/BallStatDisplay/WinSpeech/WinBubble/Description"

## [READY FUNCTION] //////////////////////////////////////////////////////////
func _ready():
	super()
	leviathan_level=1
	check_the_fit()
	looper_levi.active = false
	sc = ball.stat_controller
	looper.trigger.connect(fire_ball)
	%MeterAutogain.meter_full.connect(summon_him_now)
	looper_levi.trigger.connect(here_he_comes)
	quote.add_special_quote("Christmas", "HongBall", "\"Dude, I can't believe you're the Knight.\"")

## [SUMMON MUSICAL NOTES] //////////////////////////////////////////////////////////

var note_resource = load("res://Balls/Fighters/Annie/NOTES/Note.tscn")

# List of sounds when firing musical note ///////////
var sound1 = "res://Balls/Fighters/Annie/SFX/aah.ogg"
var sound2 = "res://Balls/Fighters/Annie/SFX/freeball2.ogg"

var noteSoundList = [
	sound1,
	sound2,
]

# //////////////////////////////////////////////////
# Firing the musical note
func fire_ball():
	var rand_sound = noteSoundList.pick_random()
	var randf = randf_range(0.9, 1.0)
	
	if rand_sound == sound2:
		# freeball2.ogg was really loud so i made it quieter, thats what this code was for lol
		SoundQueue.play(rand_sound, randf, 0.5)
	else:
		SoundQueue.play(rand_sound, randf, 1.0)
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	var newf = spawn_thing(note_resource)
	
	newf.set_velocity(dir * 1050)
	ball.set_velocity(-dir*(ball.get_velocity().length()+100))
	

func echo_hit(value):
	meter_manager.gain_meter(7.5*value)
	
func fireball_2():
	var rand_sound2 = noteSoundList.pick_random()
	var randf2 = randf_range(0.9, 1.0)
		
	if rand_sound2 == sound2:
		SoundQueue.play(rand_sound2, randf2, 0.5)
	else:
		SoundQueue.play(rand_sound2, randf2, 1.0)
		
	var dir2 = Global.dir_closest_ball(ball)
	if dir2 == Vector2.ZERO:
		return
	var newf2 = spawn_thing(note_resource)
	# reduce the damage.
	var notes2 = newf2.get_node("NoteScript")
	newf2.set_velocity(dir2 * 1050)
	ball.set_velocity(-dir2*(ball.get_velocity().length()+100))

## [SUMMONING LEVIATHAN] //////////////////////////////////////////////////////////
var leviAnim = load("res://Balls/Fighters/Annie/LEVI/LeviathanSummon.tscn")

var summoned_him = false

var voice1 = "res://Balls/Fighters/Annie/SFX/summonLevi1.ogg"
var voice2 = "res://Balls/Fighters/Annie/SFX/summonLevi2.ogg"
var voice3 = "res://Balls/Fighters/Annie/SFX/summonLevi3.ogg"
var voice4 =  "res://Balls/Fighters/Annie/SFX/summonLevi4.ogg"

var voiceList = [
	voice1,
	voice2,
	voice3,
	voice4,
]


func summon_him_now():
	if !summoned_him and meter_manager.meter >= 100:
		# Summons Leviathan
		summoned_him = true
		var rand_voice = voiceList.pick_random()
		levi_charges = leviathan_level
		SoundQueue.play(rand_voice, 1.0, 1.3)
		EventManager.special_move(ball,null,"")
		
		await delay(0.1)
		
		var leviAnimThing = spawn_thing(leviAnim)
		var leviScript = leviAnimThing.get_node("leviScript")
		leviScript.animation.play("SUMMONING")
		
		print("Levi summoned.")
		await leviScript.animation.animation_finished
		looper_levi.active = true
		
		
## [LEVIATHAN ATTACKS] ///////////////////////////////////////////////////////////////
var leviathan = load("res://Balls/Fighters/Annie/LEVI/ball_Levi.tscn")

var randAngle
var randPoint

var point1 = Global.center
var point2 = Vector2(Global.center.x+300, Global.center.y)
var point3 = Vector2(Global.center.x-300, Global.center.y)

var pointList = [
	point1,
	point2,
	point3,
]

func here_he_comes():
	levi_charges-=1
	looper_levi.active = false
	print("Here he comes!")
	randAngle = randf_range(0.0,360.0)
	randPoint = pointList.pick_random()
	
	var levi = spawn_thing(leviathan)
	var leviScript = levi.get_node("LeviScript")
	
	levi.global_position = randPoint
	levi.global_rotation = randAngle
	
	leviScript.animation.play("attack")
	
	
	await leviScript.animation.animation_finished
	leviScript.delete()
	if (levi_charges<1):
		meter_manager.clear_meter()
		looper_levi.active = false
		summoned_him=false
		leviathan_level+=1
	else:
		looper_levi.active = true

var skin_mode

func check_the_fit():
	match Global.skin_mode:
		"OCWA":
			skin_mode = "OCWA"
			#print("yeah ts academy big dog")
			winquote.modulate = Color(0.507, 0.454, 0.776)
		"OCWO":
			winquote.text ="\"You were absolutely magnificent, Leviathan~!\""
			winquote.modulate = Color(0.342, 0.243, 0.677, 1.0)
		"Halloween":
			#included to avoid the default match option.
			pass
		_:
			skin_mode = "Default"
