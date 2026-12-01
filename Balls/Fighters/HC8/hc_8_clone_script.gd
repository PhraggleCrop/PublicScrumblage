extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var cd = $"../CD"

var base_ball:BallBodyBase
@onready var wall = $"../Area2D"

signal lazer_toggle
var wave_pattern=0.0
var toggle=false:
	set(val):
		toggle=val
		ball.set_collision_layer_value(6,toggle)
		ball.set_collision_layer_value(7,toggle)
var toggle_timer=0.0
var clone_list=[]
var tick_count=0
func kd():
	meter_manager.meter=0
	gain_rate=0
	
func pu():
	gain_rate=12.5
	
func _ready():
	super()
	toggle=toggle
	deactivate()
	ball.add_to_group("AntiGrapple")
	creator_script.ball.knocked_down.connect(kd)
	creator_script.ball.revive.connect(pu)
	#meter_manager.set_meter(50)
	ball.data_transfer.connect(process_transfer)
	
	lazer_toggle.connect(wall.toggle)
	
	wall.toggle(toggle)
	ball.tree_exiting.connect(clear_clones)
	clone_list.append(wall)
	if ball.skin=="Halloween":
		$"../Area2D/Line2D".texture=load("res://Balls/Fighters/HC8/Halloween/tentacle.png")
		$"../Area2D/Line2D".texture_repeat=2
func set_base(_base_ball):
	base_ball=_base_ball
	wall.set_wall(ball,_base_ball)
	#wall.attacker=_base_ball
	
	
@onready var hit_processor: HitProcessor = $"../HitProcessor"

func process_transfer(data):
	if data.get("ID","")=="MAIN_HIT" and toggle==false:
		meter_manager.gain_meter(data["GAIN"])
		#print(data["GAIN"])
	
func hit_process(data):
	var victim = data["VICTIM"]
	var attacker = data["ATTACKER"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	
	if victim==ball and toggle:
		var multiplier=6.5
		meter_manager.lose_meter(dmg*multiplier)
	
	if attacker==ball:
		if victim.is_in_group("AntiInteract"):
			return
		if id == "HC8BEAM":
			tick_hit.emit(victim)
	
signal tick_hit
	
func activate():
	creator_script.health_manager.add_overhealth(5)
	if clone_list.size()==0:
		return
	
	if ball.skin=="Halloween":
		SoundQueue.play("res://Balls/Fighters/HC8/Halloween/Static.wav",1,0.7)
	
	else:
		SoundQueue.play("res://Sounds/ting_C_major.wav",1,0.7)
	toggle=true
	lazer_toggle.emit(toggle)
	sc.set_base_stat("HitProcessor.immune",false)

func deactivate():
	if clone_list.size()==0:
		return
	toggle=false
	lazer_toggle.emit(toggle)
	sc.set_base_stat("HitProcessor.immune",true)

func remove_clone(clone):
	clone_list.erase(clone)

func clear_clones():
	for i in clone_list:
		i.queue_free()

var gain_rate=12

func _physics_process(delta):
	if HitstopManager.hitstopped or !is_instance_valid(base_ball):
		return
	
	if !toggle:
		meter_manager.gain_meter(gain_rate*delta)
		if meter_manager.is_full():
			activate()
		
	else:
		
		var k_s=1500*delta
		var dir = ball.global_position.direction_to(base_ball.global_position)
		ball.add_velocity(k_s*-dir)
		base_ball.add_velocity(k_s*dir/2.0)
		meter_manager.lose_meter(15*delta) 
		if meter_manager.is_empty():
			deactivate()
	cd.value=meter_manager.meter
	
