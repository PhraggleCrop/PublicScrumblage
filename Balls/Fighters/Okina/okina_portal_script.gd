extends BehaviourScript
var okina:BallBodyBase=null
var portal_list:Array
var enabled=false
@onready var meter_manager: MeterManager = $"../MeterManager"
@onready var portal_area: Area2D = $"../PortalArea"


func _ready():
	super()
	if !ball.is_in_group("Super"):
		if ball.skin == "Filler":
			sc.set_base_stat("Ball.ball_scale", 0.5)
		elif ball.skin == "Halloween":
			$"../Visuals/Default/Default".texture = load("res://Balls/Fighters/Okina/Halloween/halloweenOkina_portal_2.png")
			$"../Visuals/Default/Default/SimpleRotate".enabled=false
	meter_manager.meter_full.connect(activate)
	meter_manager.meter=98
@onready var cd: TextureProgressBar = $"../Visuals/CD"

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	cd.value=100-meter_manager.meter
	if enabled==false:
		return
	var bodies=portal_area.get_overlapping_bodies()
	for i in bodies:
		if (! (i is BallBodyBase)) or i.is_in_group("AntiPortal"):
			continue
		if i.team!=okina.team:
			continue
		if i==okina:
			deactivate(0)
		else:
			deactivate(75)
		teleport(i)
		update_portals()
		if i==okina:
			okina.behaviour_script.teleported()

func teleport(thing):
	var valid_list= []
	for i in portals_valid():
		if i!=ball:
			valid_list.append(i)
	
	var exit = valid_list.pick_random()
	if exit==null:
		return
	if thing==okina:
		exit.behaviour_script.deactivate(0)
	else:
		exit.behaviour_script.deactivate(75)
	await get_tree().physics_frame
	thing.global_position=exit.global_position
	SoundQueue.play("res://Sounds/video-game-fx-shot-portal-crossing-4.wav",0.7,0.6)
	

func update_portals():
	var enable_check=portals_valid().size()>1
	for i in portal_list:
		if enable_check and i.behaviour_script.full:
			i.behaviour_script.activate()
		else:
			i.behaviour_script.deactivate_visual()
	
var full:bool=false
func activate():
	full=meter_manager.meter==100
	if !full or enabled or portals_valid().size()<=1:
		return
	enabled=true
	if ball.skin == "Halloween" and !ball.is_in_group("Super"):
		$"../Visuals/Default/Default".texture = load("res://Balls/Fighters/Okina/Halloween/halloweenOkina_portal_4.png")
	else:
		$"../Visuals/Default/Default/SimpleRotate".enabled=true
	
func portals_valid():
	var portals=[]
	for i in portal_list:
		if i.behaviour_script.full==true and i.enabled:
			portals.append(i)
	return portals



func deactivate(value):
	meter_manager.meter=value
	full=meter_manager.meter==100
	
	enabled=false
	deactivate_visual()
	
func deactivate_visual():
	
	full=meter_manager.meter==100
	enabled=false
	if ball.skin == "Halloween" and !ball.is_in_group("Super"):
		$"../Visuals/Default/Default".texture = load("res://Balls/Fighters/Okina/Halloween/halloweenOkina_portal_2.png")
	else:
		$"../Visuals/Default/Default/SimpleRotate".enabled=false
