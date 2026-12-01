extends BehaviourScript
@onready var icon = $"../Icon"

func _ready():
	super()


func phil_is_thinking(res):
	if !is_instance_valid(icon):
		return
	icon.visible=true
	icon.texture=res
	
func phil_is_done():
	if !is_instance_valid(icon):
		return
	icon.visible=false

func hit_process(data):
	if !is_instance_valid(icon):
		return
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critcheck = data["CRIT"]
	var id = data["ID"]
	if attacker==ball and id == "Contact":
		StatusEffectManager.set_effect(ball,victim,"ELECTRO",2)
