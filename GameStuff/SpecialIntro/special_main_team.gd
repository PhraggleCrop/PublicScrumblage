extends "res://GameStuff/main_team.gd"

@onready var c_intro = $CUSTOM_INTRO/CustomIntroAnimation
@export var intro_quotes:Array[String] = [
	"When the word of law falls, pick it up and hold it higher.",
	"You will be prosecuted to the full extent of the jam.",
	"The world is full of obvious things.",
	"Even the sky ain't the limit.",
	"Believe in Victory.",
	"The Wheel of Fate is turning.",
	"Let your desire for victory take you beyond your limits.",
	"Burn everything. Until there is nothing but white ash.",
	"The brighter they shine, the darker the shadow grows.",
	"Instead of reflecting upon themselves, they blamed the beasts.",
	"hey guys i said i would be back later",
	"i bet 20 bucks on this match",
	"Two souls clash, while a third doomscrolls from beyond."
]

func _ready():
	quotes.resize(2)
	VERSUS = load("res://Sounds/TeamAudio/versus.wav")
	TTS_WINS = load("res://Sounds/TeamAudio/wins.wav")
	await loop_pause()
	Global.game_mode = Global.GAME_MODES.DUO
	EventManager.round_time = 123

	Global.team_fight = true

	$VS.visible = true
	
	EventManager.won.connect(winner_display)

	setup_players()
	setup_stats()

	var arts = get_tree().get_nodes_in_group("SplashArt")
	setup_splash_arts(arts)
	setup_quotes()
	setup_names(arts)
	if RoundSystem.best_of>1 and RoundSystem.team_1_score>0 or RoundSystem.team_2_score>0:
		$VS/Left.global_position  += Vector2(-offsetter, 0)
		$VS/Right.global_position += Vector2(offsetter,  0)
		
		%CUSTOM_INTRO.queue_free()
		EventManager.start_music()
		MusicManager.play_all_layers(1.5)
		await get_tree().create_timer(1.6).timeout
	else:
		await custom_intro(arts)
		await get_out()
		%AnimationPlayer.play("move")
	EventManager.start_round()

func setup_names(arts):
	super(arts)
	if team1_is_solo():
		$CUSTOM_INTRO/SplashName1.text = arts[0].name_text.to_upper()
	else:
		$CUSTOM_INTRO/SplashName1.text = team1_name.to_upper()

	var t2_offset = 1 if team1_is_solo() else 2
	if team2_is_solo():
		$CUSTOM_INTRO/SplashName2.text = arts[t2_offset].name_text.to_upper()
	else:
		$CUSTOM_INTRO/SplashName2.text = team2_name.to_upper()

func intro_sequence():
	#await get_tree().create_timer(0.2).timeout

	Global.quake_trigger.emit(1.8)
	#if Global.skin_mode=="Halloween":
		#SoundQueue.play("res://Sounds/spook_into.wav")
		#$Special/AnimationPlayer.play("IntroSpooky")
	#else:
		#SoundQueue.play("res://Sounds/SSBINTRO.mp3", 0.76, 0.6)

	await get_tree().create_timer(1.16).timeout

	await sound_names()
	#await slide_sequence()

var special1
var special1b
var special2
var special2b
func custom_intro(arts):
	for i in arts[0].get_children():
		if i is TextureRect:
			if i.get_child(0):
				if i.get_child(0).name == "SpecialVS":
					for j in i.get_child(0).get_children():
						if j.name == "DefaultFormRect":
							special1 = true
							%TEXTURE1.texture = j.texture
							%SUPER1.texture = j.texture
							%SUPERTEXT1.visible = true
							break
	if !team1_is_solo():
		for i in arts[1].get_children():
			if i is TextureRect:
				if i.get_child(0):
					if i.get_child(0).name == "SpecialVS":
						for j in i.get_child(0).get_children():
							if j.name == "DefaultFormRect":
								special1b = true
								%TEXTURE1B.texture = j.texture
								%SUPER1B.texture = j.texture
								break
	var t2_offset = 1 if team1_is_solo() else 2
	for i in arts[t2_offset].get_children():
		if i is TextureRect:
			if i.get_child(0):
				if i.get_child(0).name == "SpecialVS":
					for j in i.get_child(0).get_children():
						if j.name == "DefaultFormRect":
							special2 = true
							%TEXTURE2.texture = j.texture
							%SUPER2.texture = j.texture
							%SUPERTEXT2.visible = true
							break
	if !team2_is_solo():
		for i in arts[t2_offset+1].get_children():
			if i is TextureRect:
				if i.get_child(0):
					if i.get_child(0).name == "SpecialVS":
						for j in i.get_child(0).get_children():
							if j.name == "DefaultFormRect":
								special2b = true
								%TEXTURE2B.texture = j.texture
								%SUPER2B.texture = j.texture
								break
	if !special1:
		var found1 = false
		for i in arts[0].splasharts.keys():
			if arts[0].splasharts[i].visible and arts[0].splasharts[i] != arts[0].splasharts["Default"]:
				%TEXTURE1.texture = arts[0].splasharts[i].texture
				%SLOT1.material.shader = null
				found1 = true
				break
		if !found1:
			%TEXTURE1.texture = arts[0].splasharts["Default"].texture
			if arts[0].splasharts["Default"].visible and !special1:
				%SLOT1.material.shader = null
	
	if !team1_is_solo():
		if !special1b:
			var found1b = false
			for i in arts[1].splasharts.keys():
				if arts[1].splasharts[i].visible and arts[1].splasharts[i] != arts[1].splasharts["Default"]:
					%TEXTURE1B.texture = arts[1].splasharts[i].texture
					%SLOT1.material.shader = null
					found1b = true
					break
			if !found1b:
				%TEXTURE1B.texture = arts[1].splasharts["Default"].texture
				#print("bleh")
				if arts[1].splasharts["Default"].visible and !special1:
					%SLOT1.material.shader = null
	else:
		%TEXTURE1B.texture = null
		%TEXTURE1.global_position.y +=100
		%SUPER1.global_position.y +=100
	
	if !special2:
		var found2 = false
		for i in arts[t2_offset].splasharts.keys():
			if arts[t2_offset].splasharts[i].visible and arts[t2_offset].splasharts[i] != arts[t2_offset].splasharts["Default"]:
				%TEXTURE2.texture = arts[t2_offset].splasharts[i].texture
				%SLOT2.material.shader = null
				found2 = true
				break
		if !found2:
			%TEXTURE2.texture = arts[t2_offset].splasharts["Default"].texture
			if arts[t2_offset].splasharts["Default"].visible and !special2:
				%SLOT2.material.shader = null
	
	if !team2_is_solo():
		if !special2b:
			var found2b = false
			for i in arts[t2_offset+1].splasharts.keys():
				if arts[t2_offset+1].splasharts[i].visible and arts[t2_offset+1].splasharts[i] != arts[t2_offset+1].splasharts["Default"]:
					%TEXTURE2B.texture = arts[t2_offset+1].splasharts[i].texture
					%SLOT2.material.shader = null
					found2b = true
					break
			if !found2b:
				%TEXTURE2B.texture = arts[t2_offset+1].splasharts["Default"].texture
				#print("bleh2")
				if arts[t2_offset+1].splasharts["Default"].visible and !special2:
					%SLOT2.material.shader = null
	else:
		%TEXTURE2B.texture = null
		%TEXTURE2.global_position.y +=150
		%SUPER2B.global_position.y +=150
	intro_quote_picker()
	
	c_intro.play("INTRO")
	await c_intro.animation_finished

func get_out():
	await get_tree().create_timer(0.25).timeout
	slide_out_and_back($VS/Left, $VS/Left.global_position + Vector2(-offsetter, 0))
	slide_out_and_back($VS/Right, $VS/Right.global_position + Vector2(offsetter, 0))
	

	sliding = true
	SoundQueue.play("res://Sounds/short-riser_125bpm.wav", 0.8, 0.8)

	await get_tree().create_timer(0.55).timeout
	sliding = false
	EventManager.start_music()
	await get_tree().create_timer(1.65).timeout
	delete_intro_assets()

func intro_quote_picker():
	var random = randi_range(0,intro_quotes.size()-1)
	%Quote1.text = intro_quotes[random]
	intro_quotes.remove_at(random)
	
	random = randi_range(0,intro_quotes.size()-1)
	%Quote2.text = intro_quotes[random]
	
func splash_art_intro():
	var eyes = get_tree().get_nodes_in_group("EyeGlow")
	for i in eyes:
		i.visible = true
	
	var arts = get_tree().get_nodes_in_group("SplashArt")
	var t2_offset = 1 if team1_is_solo() else 2
	for art in arts:
		art.scale += Vector2(0.6,0.6)
		#art.global_position.y += 200
		art.modulate = Color(0.0, 0.0, 0.0)
	$VS/Left/FlameLeft/ColorRect.color = Color(1.0, 1.0, 1.0)
	$VS/Right/FlameRight/ColorRect.color = Color(1.0, 1.0, 1.0)
	$VS/Left/SplashName.visible = false
	$VS/Right/SplashName.visible = false
	
	Global.quake_trigger.emit(1.8)
	$VS/Left/FlameLeft/CPUParticles2D.emitting = true
	$VS/Right/FlameRight/CPUParticles2D.emitting = true
	var tween = get_tree().create_tween()
	tween.tween_interval(0.5)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_parallel()
	tween.tween_property(arts[0], "scale", Vector2(1,1), 0.5)
	tween.tween_property(arts[0], "modulate", Color(0.509, 0.509, 0.509, 1.0), 1.5)
	tween.tween_property(arts[1], "scale", Vector2(1,1), 0.5)
	tween.tween_property(arts[1], "modulate", Color(0.509, 0.509, 0.509, 1.0), 1.5)
	tween.tween_property(arts[t2_offset], "scale", Vector2(1,1), 0.5)
	tween.tween_property(arts[t2_offset], "modulate", Color(0.509, 0.509, 0.509, 1.0), 1.5)
	if !team2_is_solo():
		tween.tween_property(arts[t2_offset+1], "scale", Vector2(1,1), 0.5)
		tween.tween_property(arts[t2_offset+1], "modulate", Color(0.509, 0.509, 0.509, 1.0), 1.5)
	tween.tween_property($VS/Left/FlameLeft/ColorRect, "color", Color(0.0, 0.0, 0.0, 0.804), 2)
	tween.tween_property($VS/Right/FlameRight/ColorRect, "color", Color(0.0, 0.0, 0.0, 0.804), 2)

func delete_intro_assets():
	var arts = get_tree().get_nodes_in_group("SplashArt")
	$VS/Left/FlameLeft/ColorRect.queue_free()
	$VS/Right/FlameRight/ColorRect.queue_free()
	$VS/Left/FlameLeftAdditional.queue_free()
	$VS/Right/FlameRightAdditional.queue_free()
	
	$VS/Left/SplashName.visible = true
	$VS/Right/SplashName.visible = true
		
	for art in arts:
		#art.scale -= Vector2(0.4,0.4)
		art.modulate = Color(1.0, 1.0, 1.0, 1.0)
		
	var eyes = get_tree().get_nodes_in_group("EyeGlow")
	for i in eyes:
		i.queue_free()

func special_encounter():
	var tween = get_tree().create_tween()
	tween.tween_interval(0.5)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_parallel()
	if special1:
		tween.tween_property(%SUPER1, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.5)
	if special1b:
		tween.tween_property(%SUPER1B, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.5)
	if special2:
		tween.tween_property(%SUPER2, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.5)
	if special2b:
		tween.tween_property(%SUPER2B, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.5)
