extends AnimationPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	HitstopManager.set_stop.connect(stopngo)

func stopngo(yesno):
	if !yesno:
		process_mode=Node.PROCESS_MODE_INHERIT
	else:
		process_mode=Node.PROCESS_MODE_DISABLED
