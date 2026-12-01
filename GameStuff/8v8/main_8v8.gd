extends VSBase

@export_category("Team 1")
@export var team1_name: String = "Team Red"
var team1_audio : String
@export var ball1a_res: Resource 
@export var ball1b_res: Resource
@export var ball1c_res: Resource
@export var ball1d_res: Resource
@export var ball1e_res: Resource
@export var ball1f_res: Resource
@export var ball1g_res: Resource
@export var ball1h_res: Resource

@export_category("Team 2")
@export var team2_name: String = "Team Blue"
var team2_audio : String
@export var ball2a_res: Resource 
@export var ball2b_res: Resource
@export var ball2c_res: Resource
@export var ball2d_res: Resource
@export var ball2e_res: Resource
@export var ball2f_res: Resource
@export var ball2g_res: Resource
@export var ball2h_res: Resource

var p1a: Dictionary = {}
var p1b: Dictionary = {}
var p1c: Dictionary = {}
var p1d: Dictionary = {}
var p1e: Dictionary = {}
var p1f: Dictionary = {}
var p1g: Dictionary = {}
var p1h: Dictionary = {}

var p2a: Dictionary = {}
var p2b: Dictionary = {}
var p2c: Dictionary = {}
var p2d: Dictionary = {}
var p2e: Dictionary = {}
var p2f: Dictionary = {}
var p2g: Dictionary = {}
var p2h: Dictionary = {}

var team_duration = 0.7

const TEAM = preload("uid://cwx5gfoly55ad")
const AND = preload("uid://csfd6l238pnnv")
const _10V_10 = preload("uid://caal25l3bwxj")

@onready var bstat : Array = [
	%BStatMarker, %BStatMarker2, %BStatMarker3, %BStatMarker4, %BStatMarker5, %BStatMarker6, %BStatMarker7, %BStatMarker8, %BStatMarker9, %BStatMarker10, %BStatMarker11, %BStatMarker12, %BStatMarker13, %BStatMarker14, %BStatMarker15, %BStatMarker16
]

@onready var spawnpos_1a = $Spawnpos1a
@onready var spawnpos_1b = $Spawnpos1b
@onready var spawnpos_1c = $Spawnpos1c
@onready var spawnpos_1d = $Spawnpos1d
@onready var spawnpos_1e = $Spawnpos1e
@onready var spawnpos_1f = $Spawnpos1f
@onready var spawnpos_1g = $Spawnpos1g
@onready var spawnpos_1h = $Spawnpos1h

@onready var spawnpos_2a = $Spawnpos2a
@onready var spawnpos_2b = $Spawnpos2b
@onready var spawnpos_2c = $Spawnpos2c
@onready var spawnpos_2d = $Spawnpos2d
@onready var spawnpos_2e = $Spawnpos2e
@onready var spawnpos_2f = $Spawnpos2f
@onready var spawnpos_2g = $Spawnpos2g
@onready var spawnpos_2h = $Spawnpos2h

const WIN_BUBBLE_TEAM = preload("uid://bg42ux7vs0uyj")

@onready var vs_spawns_1: Array = [
	$VS/VsSpawn1a, $VS/VsSpawn1b, $VS/VsSpawn1c, $VS/VsSpawn1d,
	$VS/VsSpawn1e, $VS/VsSpawn1f, $VS/VsSpawn1g, $VS/VsSpawn1h,
]

@onready var vs_spawns_2: Array = [
	$VS/VsSpawn2a, $VS/VsSpawn2b, $VS/VsSpawn2c, $VS/VsSpawn2d,
	$VS/VsSpawn2e, $VS/VsSpawn2f, $VS/VsSpawn2g, $VS/VsSpawn2h,
]

# Returns true if a team has only one character
func team1_is_solo() -> bool:
	return ball1a_res != null and ball1b_res == null

func team2_is_solo() -> bool:
	return ball2a_res != null and ball2b_res == null


func _ready():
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

	await intro_sequence()
	EventManager.start_round()
	for i in get_tree().get_nodes_in_group("Main"):
		i.get_node("StatController").set_base_stat("HitProcessor.hitstop_scale", 0.0)


func setup_players():
	if ball1a_res:
		var b = ball1a_res.instantiate()
		b.global_position = spawnpos_1a.global_position
		add_child(b)
		b.set_team(1)
		p1a["BALL"] = b
		if !ball1b_res:
			b.global_position =(spawnpos_1a.global_position+spawnpos_1b.global_position)/2.0

	if ball1b_res:
		var b = ball1b_res.instantiate()
		b.global_position = spawnpos_1b.global_position
		add_child(b)
		b.set_team(1)
		p1b["BALL"] = b
		if !ball1a_res:
			b.global_position =(spawnpos_1a.global_position+spawnpos_1b.global_position)/2.0

	if ball2a_res:
		var b = ball2a_res.instantiate()
		b.global_position = spawnpos_2a.global_position
		add_child(b)
		b.set_team(2)
		p2a["BALL"] = b
		if !ball2b_res:
			b.global_position =(spawnpos_2a.global_position+spawnpos_2b.global_position)/2.0

	if ball1c_res:
		var b = ball1c_res.instantiate()
		b.global_position = spawnpos_1c.global_position
		add_child(b)
		b.set_team(1)
		p1c["BALL"] = b
		if !ball1d_res:
			b.global_position = (spawnpos_1c.global_position + spawnpos_1d.global_position) / 2.0

	if ball1d_res:
		var b = ball1d_res.instantiate()
		b.global_position = spawnpos_1d.global_position
		add_child(b)
		b.set_team(1)
		p1d["BALL"] = b
		if !ball1c_res:
			b.global_position = (spawnpos_1c.global_position + spawnpos_1d.global_position) / 2.0

	if ball1e_res:
		var b = ball1e_res.instantiate()
		b.global_position = spawnpos_1e.global_position
		add_child(b)
		b.set_team(1)
		p1e["BALL"] = b
		if !ball1f_res:
			b.global_position = (spawnpos_1e.global_position + spawnpos_1f.global_position) / 2.0

	if ball1f_res:
		var b = ball1f_res.instantiate()
		b.global_position = spawnpos_1f.global_position
		add_child(b)
		b.set_team(1)
		p1f["BALL"] = b
		if !ball1e_res:
			b.global_position = (spawnpos_1e.global_position + spawnpos_1f.global_position) / 2.0

	if ball1g_res:
		var b = ball1g_res.instantiate()
		b.global_position = spawnpos_1g.global_position
		add_child(b)
		b.set_team(1)
		p1g["BALL"] = b
		if !ball1h_res:
			b.global_position = (spawnpos_1g.global_position + spawnpos_1h.global_position) / 2.0

	if ball1h_res:
		var b = ball1h_res.instantiate()
		b.global_position = spawnpos_1h.global_position
		add_child(b)
		b.set_team(1)
		p1h["BALL"] = b
		if !ball1g_res:
			b.global_position = (spawnpos_1g.global_position + spawnpos_1h.global_position) / 2.0

	
	if ball2b_res:
		var b = ball2b_res.instantiate()
		b.global_position = spawnpos_2b.global_position
		add_child(b)
		b.set_team(2)
		p2b["BALL"] = b
		if !ball2a_res:
			b.global_position =(spawnpos_2a.global_position+spawnpos_2b.global_position)/2.0

	if ball2c_res:
		var b = ball2c_res.instantiate()
		b.global_position = spawnpos_2c.global_position
		add_child(b)
		b.set_team(2)
		p2c["BALL"] = b
		if !ball2d_res:
			b.global_position = (spawnpos_2c.global_position + spawnpos_2d.global_position) / 2.0

	if ball2d_res:
		var b = ball2d_res.instantiate()
		b.global_position = spawnpos_2d.global_position
		add_child(b)
		b.set_team(2)
		p2d["BALL"] = b
		if !ball2c_res:
			b.global_position = (spawnpos_2c.global_position + spawnpos_2d.global_position) / 2.0

	if ball2e_res:
		var b = ball2e_res.instantiate()
		b.global_position = spawnpos_2e.global_position
		add_child(b)
		b.set_team(2)
		p2e["BALL"] = b
		if !ball2f_res:
			b.global_position = (spawnpos_2e.global_position + spawnpos_2f.global_position) / 2.0

	if ball2f_res:
		var b = ball2f_res.instantiate()
		b.global_position = spawnpos_2f.global_position
		add_child(b)
		b.set_team(2)
		p2f["BALL"] = b
		if !ball2e_res:
			b.global_position = (spawnpos_2e.global_position + spawnpos_2f.global_position) / 2.0

	if ball2g_res:
		var b = ball2g_res.instantiate()
		b.global_position = spawnpos_2g.global_position
		add_child(b)
		b.set_team(2)
		p2g["BALL"] = b
		if !ball2h_res:
			b.global_position = (spawnpos_2g.global_position + spawnpos_2h.global_position) / 2.0

	if ball2h_res:
		var b = ball2h_res.instantiate()
		b.global_position = spawnpos_2h.global_position
		add_child(b)
		b.set_team(2)
		p2h["BALL"] = b
		if !ball2g_res:
			b.global_position = (spawnpos_2g.global_position + spawnpos_2h.global_position) / 2.0


func setup_stats():
	var counter := 0
	var list = get_tree().get_nodes_in_group("BStats")
	
	
	if team1_is_solo():
		list.insert(1,null)
		
	for i in list.size():
		if list[i]==null:
			counter+=1
			continue
		
		var dont_hide=false
		if i<2:
			if team1_is_solo():
				dont_hide=true
		else:
			if team2_is_solo():
				dont_hide=true
				
		if dont_hide==false:
			list[i].box.get_node("DescriptionBox").visible = false
		
		bstat[i].set_target(list[i].box)


func setup_splash_arts(arts):
	var team1_res := [ball1a_res, ball1b_res, ball1c_res, ball1d_res, ball1e_res, ball1f_res, ball1g_res, ball1h_res]
	var team2_res := [ball2a_res, ball2b_res, ball2c_res, ball2d_res, ball2e_res, ball2f_res, ball2g_res, ball2h_res]

	# Team 1 side
	var idx := 0
	for i in team1_res.size():
		if team1_res[i] == null:
			continue
		if idx >= arts.size():
			break

		var art = arts[idx]
		idx += 1

		art.reparent(flame_left)
		art.rotation = -flame_left.rotation
		art.global_position = vs_spawns_1[i].global_position

		if team1_is_solo():
			art.global_position += Vector2(0, 110)
			if art.alignment_chart:
				art.alignment_chart.global_position = $VS/Left/ACMarker.global_position
		else:
			art.scale=Vector2(0.7,0.7)

	# Team 2 side
	for i in team2_res.size():
		if team2_res[i] == null:
			continue
		if idx >= arts.size():
			break

		var art = arts[idx]
		idx += 1

		art.reparent(flame_right)
		art.rotation = -flame_right.rotation
		art.global_position = vs_spawns_2[i].global_position

		if team2_is_solo():
			if art.alignment_chart:
				art.alignment_chart.global_position = $VS/Right/ACMarker.global_position
		else:
			art.scale=Vector2(0.7,0.7)

	for art in arts:
		if art.alignment_chart:
			art.alignment_chart.queue_free()



func setup_names(arts):
	# Solo side: use the character's own name_text just like VSBase does
	if team1_is_solo():
		$VS/Left/SplashName.text = arts[0].name_text.to_upper()
	else:
		$VS/Left/SplashName.text = team1_name.to_upper()

	var t2_offset = 1 if team1_is_solo() else 2
	if team2_is_solo():
		$VS/Right/SplashName.text = arts[t2_offset].name_text.to_upper()
	else:
		$VS/Right/SplashName.text = team2_name.to_upper()


func setup_quotes():
	var team1_data = null
	if team1_is_solo():
		team1_data = null
	else:
		team1_data=find_team_data(ball1a_res.resource_path, ball1b_res.resource_path)

	var team2_data = null 
	if team2_is_solo():
		team2_data = null 
	else:
		team2_data = find_team_data(ball2a_res.resource_path, ball2b_res.resource_path)

	## Team 1 quote
	if team1_is_solo():
		# VSBase behaviour: WinQuote nodes are already in the scene, nothing to instantiate
		var solo_quotes = get_tree().get_nodes_in_group("WinQuote")
		if solo_quotes.size() > 0:
			solo_quotes[0].global_position = $WinQuoteRight.global_position
			quotes.append(solo_quotes[0])
	elif team1_data != null:
		var team_quote = _build_team_quote(team1_data)
		team1_audio = team1_data.get("team_audio", "")
		team1_name  = team1_data.get("team_name", team1_name)
		$WinQuoteRight.add_child(team_quote)
		team_quote.position-=team_quote.size/2.0
		quotes.append(team_quote)
	else:
		quotes.append(null)
	## Team 2 quote
	if team2_is_solo():
		var solo_quotes = get_tree().get_nodes_in_group("WinQuote")
		# The second solo quote is index 1 if team1 is also solo, otherwise index 0
		var idx = 1 if team1_is_solo() else 0
		if solo_quotes.size() > idx:
			solo_quotes[idx].global_position = $WinQuoteLeft.global_position
			quotes.append(solo_quotes[idx])
	elif team2_data != null:
		var team_quote = _build_team_quote(team2_data)
		team2_audio = team2_data.get("team_audio", "")
		team2_name  = team2_data.get("team_name", team2_name)
		$WinQuoteLeft.add_child(team_quote)
		team_quote.position-=team_quote.size/2.0
		quotes.append(team_quote)
	else:
		quotes.append(null)

func _build_team_quote(data: Dictionary) -> MarginContainer:
	var team_quote: MarginContainer = WIN_BUBBLE_TEAM.instantiate()
	var lines: Array = data["lines"]

	var vbox: VBoxContainer = team_quote.get_node("MarginContainer/VBoxContainer")
	var template: Label = vbox.get_node("Description")

	# get rid of the second hardcoded label — duplication handles any line count now
	var description2 := vbox.get_node_or_null("Description2")
	if description2:
		description2.queue_free()

	for i in range(lines.size()):
		var line_node: Label = template if i == 0 else template.duplicate()
		if i > 0:
			vbox.add_child(line_node)
		line_node.text     = lines[i]["line"]
		line_node.modulate = TeamDictionary.colorInfo[lines[i]["color"]]

	return team_quote


func find_team_data(ball1_path, ball2_path):
	## Get name ids of each character
	var b1_name = TeamDictionary.ballInfo.get(ball1_path,null)
	if b1_name == null:
		return null
	#b1_name = b1_name[1]
	
	var b2_name = TeamDictionary.ballInfo.get(ball2_path,null)
	if b2_name == null:
		return null
	#b2_name = b2_name[1]
	
	## Get team data combinations based off ids
	return TeamDictionary.get_team_data(b1_name,b2_name)
	


func intro_sequence():
	await get_tree().create_timer(0.2).timeout

	Global.quake_trigger.emit(1.8)
	SoundQueue.play("res://Sounds/SSBINTRO.mp3", 0.76, 0.6)

	await get_tree().create_timer(1.16).timeout
	await sound_names()

	slide_out_and_back($VS/Left,  $VS/Left.global_position  + Vector2(-offsetter, 0))
	slide_out_and_back($VS/Right, $VS/Right.global_position + Vector2(offsetter,  0))

	sliding = true
	SoundQueue.play("res://Sounds/short-riser_125bpm.wav", 0.8, 0.8)

	await get_tree().create_timer(0.55).timeout
	sliding = false
	EventManager.start_music()

	await get_tree().create_timer(1.65).timeout


func sound_names():
	audio_stream_player.stream = _10V_10
	audio_stream_player.play()
	await get_tree().create_timer(2).timeout

const RED_TEAM = preload("uid://cxuerfs4bsnp5")
const BLUE_TEAM = preload("uid://665kulfub2la")

func team1_name_sfx():
	audio_stream_player.stream = RED_TEAM
	audio_stream_player.play()
	await get_tree().create_timer(1.2).timeout

func team2_name_sfx():
	audio_stream_player.stream = BLUE_TEAM
	audio_stream_player.play()
	await get_tree().create_timer(1.2).timeout


func winner_audio(p):
	if p == 1:
		if team1_is_solo():
			# VSBase path: play name then "wins"
			audio_stream_player.stream = p1["SFX_NAME"]
			audio_stream_player.play()
			await get_tree().create_timer(1).timeout
		else:
			await team1_name_sfx()
	else:
		if team2_is_solo():
			audio_stream_player.stream = p2["SFX_NAME"]
			audio_stream_player.play()
			await get_tree().create_timer(1).timeout
		else:
			await team2_name_sfx()
	await get_tree().create_timer(0.2).timeout
	audio_stream_player.stream = TTS_WINS
	audio_stream_player.play()


func winner_display():
	$VS/Left/FlameLeft/VS.visible  = false
	$VS/Right/FlameRight/VS.visible = false

	SoundQueue.play("res://Sounds/victory-sound_130bpm_F_major.wav", 1, 0.7)

	await get_tree().create_timer(0.8).timeout
	EventManager.win_stinger()
	await get_tree().create_timer(2.65).timeout

	var nodes  = get_tree().get_nodes_in_group("Main")
	var winner = get_winner(nodes)
	var delay  = 0.85

	vs.winner_display(winner)

	if winner == null:
		audio_stream_player.stream = TIE
		audio_stream_player.play()
	
	elif is_p1_winner(winner):
		$VS/Left.visible = true

		if quotes.get(0)!=null:
			quotes[0].fade_in()

		var tween = get_tree().create_tween()
		tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).tween_property($VS/Left, "global_position", $VS/Left.global_position + Vector2(offsetter, 0), delay)

		await get_tree().create_timer(1.1).timeout
		SoundQueue.play("res://Sounds/children-yay-sfx.wav", 1, 0.5)
		await get_tree().create_timer(1.5).timeout
		winner_audio(1)

	elif is_p2_winner(winner):
		$VS/Right.visible = true

		if quotes.get(1)!=null:
			quotes[1].fade_in()

		var tween = get_tree().create_tween()
		tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC).tween_property($VS/Right, "global_position", $VS/Right.global_position + Vector2(-offsetter, 0), delay)

		await get_tree().create_timer(1.1).timeout
		SoundQueue.play("res://Sounds/children-yay-sfx.wav", 1, 0.5)
		await get_tree().create_timer(1.5).timeout
		winner_audio(2)

	await get_tree().create_timer(2.7).timeout


func is_p1_winner(winner):
	return winner == p1a.get("BALL") or winner == p1b.get("BALL") or winner == p1c.get("BALL") or winner == p1d.get("BALL") or winner == p1e.get("BALL") or winner == p1f.get("BALL") or winner == p1g.get("BALL") or winner == p1h.get("BALL")

func is_p2_winner(winner):
	return winner == p2a.get("BALL") or winner == p2b.get("BALL") or winner == p2c.get("BALL") or winner == p2d.get("BALL") or winner == p2e.get("BALL") or winner == p2f.get("BALL") or winner == p2g.get("BALL") or winner == p2h.get("BALL")
