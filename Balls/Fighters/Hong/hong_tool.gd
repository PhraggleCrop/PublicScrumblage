@tool
extends Node

@export var c_rank=1
@export var c_multiplier:float
@export var c_crit_rate:float
@export_category("Damage_Values")
@export var c_drill_damage:float
@export var c_kanobo_damage:float
@export var c_odachi_damage:float
@export var c_spear_damage:float

@export_category("Damage")
@export var drill_damage=2
@export var kanobo_damage=4
@export var odachi_damage=4
@export var spear_damage=4



func bonus_calc(rank):
	var bonus_damage=1.0
	
	bonus_damage += 2.3 * pow(rank/5.0,2)
	return((bonus_damage))

func bonus_crit(rank):
	var crit_base=0.0
	crit_base += 0.5 * pow(rank/5.0,3)
	return((crit_base))

func _process(delta):
	c_multiplier=bonus_calc(c_rank)
	c_crit_rate=bonus_crit(c_rank)
	c_drill_damage=drill_damage*c_multiplier
	c_kanobo_damage=kanobo_damage*c_multiplier
	c_odachi_damage=odachi_damage*c_multiplier
	c_spear_damage = spear_damage*c_multiplier
