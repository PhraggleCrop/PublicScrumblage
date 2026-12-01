extends "res://GameStuff/arena_shrinker.gd"

func arena_update(val):
	if val == 6:
		arena.set_size(1.0-shrink_amount)
	elif val == 3:
		arena.set_size(1.0-shrink_amount*2)
