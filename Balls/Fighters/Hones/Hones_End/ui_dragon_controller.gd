extends Control

@onready var dragons = $DRAGONS
@onready var dragon_cast = $DragonCast

func change_dragon(selected_dragon : int):
	match selected_dragon:
		1:
			dragons.set_visual("Lightning")
			dragon_cast.color = Color("6effb9")
		2:
			dragons.set_visual("Flame")
			dragon_cast.color = Color("ff6e6eff")
		3:
			dragons.set_visual("Hydra")
			dragon_cast.color = Color("0084c8ff")
