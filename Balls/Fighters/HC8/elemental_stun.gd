extends Node
@onready var hc_8_script = $".."
@export var type:String="STUN"
func _ready():
	hc_8_script.tick_hit.connect(tick_process)

func tick_process(body):
	match type:
		"STUN":
			StatusEffectManager.set_effect(hc_8_script.ball,body,"ELECTRO",0.5)
		
		"BURN":
			StatusEffectManager.set_effect(hc_8_script.ball,body,"BURNING",0.75,{"SOURCE":hc_8_script.ball})
		
		"FREEZE":
			StatusEffectManager.set_effect(hc_8_script.ball,body,"CHILLED",0.75)
		
		"HEAL":
			StatusEffectManager.set_effect(hc_8_script.ball,hc_8_script.base_ball,"HEALING",0.5)
