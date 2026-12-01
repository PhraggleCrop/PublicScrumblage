extends BehaviourScript
var str
var bb=load("res://Balls/Fighters/Phil/BleachBath.tscn")
func _ready():
	super()
	
	await delay(1.2)
	spawn_field()
	ball.queue_free()
	
func spawn_field():
	if creator_script:
		var bath = bb.instantiate()
		bath.str=str
		bath.global_position=ball.global_position
		bath.team=ball.team
		bath.ball=creator_script.ball
		
		ball.get_parent().add_child(bath)
