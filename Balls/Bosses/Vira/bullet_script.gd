extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
func hit_process(data:Dictionary):
	return
	if data["ATTACKER"]==ball:
		ball.destruction()
