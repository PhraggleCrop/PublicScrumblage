extends VSBase

#@export var global_skin = "Default"

func _ready():
	await loop_pause()
	Global.game_mode=Global.GAME_MODES.ONEVONE
	$VS.visible = true
	$Winner.visible = false
	
	EventManager.won.connect(winner_display)
	
	setup_players()
	setup_stats()
	await get_tree().process_frame
	var arts = get_tree().get_nodes_in_group("SplashArt")
	setup_splash_arts(arts)
	setup_names(arts)
	setup_quotes()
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
	
		delete_intro_assets(arts)
		
		%AnimationPlayer.play("move")
	EventManager.start_round()
	
	
	EventManager.start_round()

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
var special1
var special2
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
	for i in arts[1].get_children():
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
			if arts[0].splasharts["Default"].visible:
				%SLOT1.material.shader = null
	
	if !special2:
		var found2 = false
		for i in arts[1].splasharts.keys():
			if arts[1].splasharts[i].visible and arts[1].splasharts[i] != arts[1].splasharts["Default"]:
				%TEXTURE2.texture = arts[1].splasharts[i].texture
				%SLOT2.material.shader = null
				found2 = true
				break
		if !found2:
			%TEXTURE2.texture = arts[1].splasharts["Default"].texture
			if arts[1].splasharts["Default"].visible and !special2:
				%SLOT2.material.shader = null
	
	intro_quote_picker(arts)
	
	c_intro.play("INTRO")
	await c_intro.animation_finished

func intro_sequence():
	Global.quake_trigger.emit(1.8)
	var arts = get_tree().get_nodes_in_group("SplashArt")
	
	await get_tree().create_timer(0.9).timeout
	
	if arts[0].alignment_chart:
		arts[0].alignment_chart.visual_effect()
	if arts[1].alignment_chart:
		arts[1].alignment_chart.visual_effect()

	await get_tree().create_timer(0.26).timeout
		
	if arts.size() >= 2:
		p1["SFX_NAME"] = arts[0].name_sound
		p2["SFX_NAME"] = arts[1].name_sound
		await sound_names()

func alignment_get_out():
	var arts = get_tree().get_nodes_in_group("SplashArt")
	
	var tween = get_tree().create_tween()
	tween.tween_interval(0.3)
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_parallel()
	tween.tween_property(arts[0].alignment_chart, "global_position", %ACMarker.global_position, 0.3)
	tween.tween_property(arts[1].alignment_chart, "global_position", %ACMarker2.global_position, 0.3)
	
func splash_art_intro():
	var eyes = get_tree().get_nodes_in_group("EyeGlow")
	for i in eyes:
		i.visible = true
		
	var arts = get_tree().get_nodes_in_group("SplashArt")
	for art in arts:
		art.scale += Vector2(0.4,0.4)
		art.global_position.y += 200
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
	tween.tween_property(arts[0], "global_position", $VS/VsSpawn1.global_position, 0.5)
	tween.tween_property(arts[0], "modulate", Color(0.509, 0.509, 0.509, 1.0), 1.5)
	tween.tween_property($VS/Left/FlameLeft/ColorRect, "color", Color(0.0, 0.0, 0.0, 0.804), 2)
	tween.tween_property(arts[1], "global_position", $VS/VsSpawn2.global_position, 0.5)
	tween.tween_property(arts[1], "modulate", Color(0.509, 0.509, 0.509, 1.0), 1.5)
	tween.tween_property($VS/Right/FlameRight/ColorRect, "color", Color(0.0, 0.0, 0.0, 0.804), 2)
	

func get_out():
	slide_out_and_back($VS/Left, $VS/Left.global_position + Vector2(-offsetter, 0))
	slide_out_and_back($VS/Right, $VS/Right.global_position + Vector2(offsetter, 0))
	

	sliding = true
	SoundQueue.play("res://Sounds/short-riser_125bpm.wav", 0.8, 0.8)

	await get_tree().create_timer(0.55).timeout
	sliding = false
	EventManager.start_music()

	await get_tree().create_timer(1.65).timeout

func setup_names(arts):
	super(arts)
	$CUSTOM_INTRO/SplashName1.text = arts[0].name_text.to_upper()
	$CUSTOM_INTRO/SplashName2.text = arts[1].name_text.to_upper()

func delete_intro_assets(arts):
	$VS/Left/FlameLeft/ColorRect.queue_free()
	$VS/Right/FlameRight/ColorRect.queue_free()
	$VS/Left/FlameLeftAdditional.queue_free()
	$VS/Right/FlameRightAdditional.queue_free()
	
	$VS/Left/SplashName.visible = true
	$VS/Right/SplashName.visible = true
		
	for art in arts:
		art.scale -= Vector2(0.4,0.4)
		art.modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	var eyes = get_tree().get_nodes_in_group("EyeGlow")
	for i in eyes:
		i.queue_free()
	
func intro_quote_picker(arts):
	## i've added an 'extended_splashart.gd' script that addes the intro_quote variable
	## as an exportable one, check it out if you want your character to say something
	## in the intro lol
	if "intro_quote" in arts[0] and arts[0].use_intro_quote:
		%Quote1.text = arts[0].intro_quote
	else:
		var random = randi_range(0,intro_quotes.size()-1)
		%Quote1.text = intro_quotes[random]
		intro_quotes.remove_at(random)
	
	if "intro_quote" in arts[1] and arts[1].use_intro_quote:
		%Quote2.text = arts[1].intro_quote
	else:
		var random = randi_range(0,intro_quotes.size()-1)
		%Quote2.text = intro_quotes[random]

func special_encounter():
	var tween = get_tree().create_tween()
	tween.tween_interval(0.5)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_parallel()
	if special1:
		tween.tween_property(%SUPER1, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.5)
	if special2:
		tween.tween_property(%SUPER2, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.5)
