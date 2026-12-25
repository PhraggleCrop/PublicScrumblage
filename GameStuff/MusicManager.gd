extends Node

## Two players for crossfading
var player_a: AudioStreamPlayer
var player_b: AudioStreamPlayer

var active_player: AudioStreamPlayer
var inactive_player: AudioStreamPlayer

var current_track: AudioStream = null
var fade_tween: Tween = null

var player_c: AudioStreamSynchronized

func _ready():
	player_a = AudioStreamPlayer.new()
	player_b = AudioStreamPlayer.new()
	player_c = AudioStreamSynchronized.new()	
	
	add_child(player_a)
	add_child(player_b)
	
	player_a.bus = "Music"
	player_b.bus = "Music"

	player_a.volume_db = 0
	player_b.volume_db = -80

	active_player = player_a
	inactive_player = player_b

var adaptive:bool = false
func play_music(track: AudioStream, fade_time: float = 1.0, loop: bool = true, volume_db: float = 1.0):
	if track == null:
		return

	if current_track == track and active_player.playing:
		return

	current_track = track

	inactive_player.stream = track
	inactive_player.volume_db = -80
	inactive_player.play()

	inactive_player.stream_paused = false
	if !adaptive:
		inactive_player.stream.loop = loop

	if fade_tween != null:
		fade_tween.kill()

	fade_tween = create_tween()

	fade_tween.tween_property(active_player, "volume_db", -80, fade_time)
	fade_tween.tween_property(inactive_player, "volume_db", linear_to_db(volume_db), fade_time)

	fade_tween.finished.connect(_swap_players)


func stop_music(fade_time: float = 1.0):
	if fade_tween != null:
		fade_tween.kill()

	fade_tween = create_tween()
	fade_tween.tween_property(active_player, "volume_db", -80, fade_time)

	await fade_tween.finished
	active_player.stop()
	current_track = null


func pause_music():
	active_player.stream_paused = true


func resume_music():
	active_player.stream_paused = false


func is_playing() -> bool:
	return active_player.playing



func _swap_players():
	active_player.stop()

	var temp = active_player
	active_player = inactive_player
	inactive_player = temp

var adaptive_layer: int = -1
var layer_tween: Tween = null

var adaptive_paths: Array[String] = []

func add_adaptive(layers: Array[AudioStream], start_layer: int = -1, loop: bool = true):
	adaptive = true
	var paths: Array[String] = []
	for i in layers:
		paths.append(i.resource_path)

	if player_c != null and paths == adaptive_paths:
		return player_c

	adaptive_paths = paths
	player_c = AudioStreamSynchronized.new()
	player_c.stream_count = layers.size()

	for i in layers.size():
		layers[i].loop = loop
		player_c.set_sync_stream(i, layers[i])
		var audible := start_layer == -1 or i == start_layer
		player_c.set_sync_stream_volume(i, 0.0 if audible else -20.0)

	return player_c

func set_adaptive_layer(index: int, fade_time: float = 1.0):
	if player_c == null or index == adaptive_layer:
		return
	if index < 0 or index >= player_c.stream_count:
		return

	adaptive_layer = index

	if layer_tween != null:
		layer_tween.kill()

	layer_tween = create_tween().set_parallel(true)

	for i in player_c.stream_count:
		var target_db := 0.0 if i == index else -20.0
		var from_db := player_c.get_sync_stream_volume(i)
		layer_tween.tween_method(
			func(db: float): player_c.set_sync_stream_volume(i, db),
			from_db, target_db, fade_time/2 if i == index else fade_time 
		)

func play_all_layers(fade_time:float):
	if player_c == null:
		return
	if layer_tween != null:
		layer_tween.kill()
	
	adaptive_layer = -1
	layer_tween = create_tween().set_parallel(true)

	for i in player_c.stream_count:
		var from_db := player_c.get_sync_stream_volume(i)
		if from_db != 0.0:
			layer_tween.tween_method(
				func(db: float): player_c.set_sync_stream_volume(i, db), from_db, 0.0, fade_time/2
			)
		else:
			layer_tween.tween_method(
				func(db: float): player_c.set_sync_stream_volume(i, db), from_db, -20.0, fade_time
			)
