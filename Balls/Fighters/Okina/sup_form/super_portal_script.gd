extends "res://Balls/Fighters/Okina/okina_portal_script.gd"

func teleport(thing):
	var valid_list= []
	#for i in portals_valid():
		#if i!=ball:
			#valid_list.append(i)
	#
	#var exit = valid_list.pick_random()
	var exit
	if thing == okina:
		for i in portals_valid():
			if i.name == "SoulOkinaBall":
				exit = i
				break
	else:
		for i in portals_valid():
			if i!=ball || i.name != "SoulOkinaBall":
				valid_list.append(i)
		exit = valid_list.pick_random()
	if exit==null:
		return
	if thing==okina:
		exit.behaviour_script.deactivate(0)
	else:
		exit.behaviour_script.deactivate(75)
	await get_tree().physics_frame
	thing.global_position=exit.global_position
	SoundQueue.play("res://Balls/Fighters/Okina/sup_form/SFX/portal_pass.wav",0.7,0.6)
	
func activate():
	super()
	$"../Visuals/Default/Stars".emitting = true

func deactivate_visual():
	super()
	$"../Visuals/Default/Stars".emitting = false
