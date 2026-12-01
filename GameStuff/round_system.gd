extends Node

var best_of : int = 1
var wins_needed : int = 1

var team_1_score : int = 0:
	set(val):
		team_1_score=val
		score_updated.emit()
var team_2_score : int = 0:
	set(val):
		team_2_score=val
		score_updated.emit()
signal score_updated
var p1 : Dictionary = {
	"BALL": null,
	"PATH": "",
}
var p2 : Dictionary = {
	"BALL": null,
	"PATH": "",
}

var p3 : Dictionary = {
	"BALL": null,
	"PATH": "",
}
var p4 : Dictionary = {
	"BALL": null,
	"PATH": "",
}

var team1 : Array = [p1, p2]
var team2 : Array = [p3, p4]

var main : VSBase = null
var team_battle : bool = false
var raid_mode : bool = false


func _ready() -> void:
	await get_tree().physics_frame
	if Global.game_mode == Global.GAME_MODES.ONEVONE || Global.game_mode == Global.GAME_MODES.DUO:
		if get_tree().root.find_child("MainRaid", true, false): # RAID MODE
			raid_mode = true
			return
		EventManager.won.connect(check_score)
		EventManager.round_start.connect(setup_variables)

func setup_variables():
	for i in get_parent().get_children():
		if i is VSBase:
			main = i
			#print("Main Found")
			break
	if main != null:
		setup_players(main)
		set_rounds(main)
	
	CommunityArtShowcase.active = false
	
	print("BEST OF... ", best_of)
	print("CURRENT SCORE IS... ", team_1_score, " | ", team_2_score)

func setup_players(main_scene : VSBase):
	# CHECK GAME MODE
	if Global.game_mode == Global.GAME_MODES.ONEVONE:
		p1["BALL"] = main_scene.p1["BALL"]
		p1["PATH"] = main_scene.p1["BALL"].scene_file_path
		
		p2["BALL"] = main_scene.p2["BALL"]
		p2["PATH"] = main_scene.p2["BALL"].scene_file_path
	elif Global.game_mode == Global.GAME_MODES.DUO:
		team_battle = true
		# team 1
		p1["BALL"] = main_scene.p1a["BALL"]
		p1["PATH"] = main_scene.p1a["BALL"].scene_file_path
		if !main_scene.team1_is_solo():
			p2["BALL"] = main_scene.p1b["BALL"]
			p2["PATH"] = main_scene.p1b["BALL"].scene_file_path
		
		# team 2
		p3["BALL"] = main_scene.p2a["BALL"]
		p3["PATH"] = main_scene.p2a["BALL"].scene_file_path
		if !main_scene.team2_is_solo():
			p4["BALL"] = main_scene.p2b["BALL"]
			p4["PATH"] = main_scene.p2b["BALL"].scene_file_path

var checked : bool = false
func check_score():
	if checked:
		return
	checked = true
	# runs on the won signal
	var nodes = get_tree().get_nodes_in_group("Main")
	var winner = null
	for b in nodes:
		if team_battle:
			for chud in team1:
				if chud["BALL"] == b:
					winner = "TEAM1"
			for chud2 in team2:
				if chud2["BALL"] == b:
					winner = "TEAM2"
		else:
			if b == p1["BALL"]:
				winner = "TEAM1"
			elif b == p2["BALL"]:
				winner = "TEAM2"
	
	if winner == null:
		print("TIE | NO ONE GETS A POINT")
	elif winner == "TEAM1":
		print("PLAYER 1 / TEAM 1 | WINS")
		team_1_score += 1
	elif winner == "TEAM2":
		print("PLAYER 2 / TEAM 2 | WINS")
		team_2_score += 1

	CreditScroller.visible=win_con_met()
	await get_tree().create_timer(8).timeout
	if team_1_score == wins_needed:
		print("TEAM 1 WINS")
		#CommunityArtShowcase.art.texture = load("res://Assets/ArtShowcase.png")
		#CommunityArtShowcase.active = true
		#CommunityArtShowcase.display()
	elif team_2_score == wins_needed:
		print("TEAM 2 WINS")
		#CommunityArtShowcase.art.texture = load("res://Assets/ArtShowcase2.png")
		#CommunityArtShowcase.active = true
		#CommunityArtShowcase.display()
	else:
		
		print("NEITHER TEAM HAS WON YET... TRANSITIONING...")
		HitstopManager.clear_hitstop()
		HitstopManager.hitstopped=true
		EventManager.extra_lives.clear()
		EventManager.downed.clear()
		Transition.play_transition(true)
		await Transition.transitionFinished
		HitstopManager.clear_hitstop()
		HitstopManager.hitstopped=true
		get_tree().reload_current_scene()
		checked = false
		await get_tree().create_timer(0.2).timeout
		EventManager.round_set.emit()

func win_con_met():
	return team_1_score == wins_needed or team_2_score == wins_needed

func set_rounds(main_scene : VSBase):
	best_of = main_scene.best_of
	match best_of:
		1:
			wins_needed = 1
		2, 3:
			wins_needed = 2
		4, 5:
			wins_needed = 3
		6, 7: # fuck
			wins_needed = 4
		8, 9:
			wins_needed = 5
	if main.best_of > 9:
		wins_needed = 5
