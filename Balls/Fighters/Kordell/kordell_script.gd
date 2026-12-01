extends BehaviourScript

@onready var contact_damager = $"../ContactDamager"
@onready var hit_processor = $"../HitProcessor"
@onready var health_manager:HealthManager = $"../HealthManager"
@onready var visuals = $"../Visuals"
@onready var meter_manager:MeterManager = $"../MeterManager"
@onready var cast = $"../Ability/RayCast2D"
@onready var line = $"../Ability/Line2D"
@onready var scast = $"../Ability/ShapeCast2D"

var time: float = 0.0
var point_paths = []
var zip_targets = []
var exit_position
var exit_direction

var zip_data = {
	"ID":"BLITZ",
	"TYPE":["BLITZ"],
	"CRIT_CHANCE":1.0,
	"CRIT_MULTIPLIER":1,
	"DAMAGE":5,
	"HITSTOP_SCALE":0.45
}

var blitz_count: int = 5
var in_a_row = 0
var hit_confirm = false

func _ready():
	super()
	zip_data["ATTACKER"] = ball
	sc = ball.stat_controller

func hit_process(data):
	
	if !ball.is_in_group("Super"):
		if ball.skin == "Halloween":
			if data["VICTIM"] == ball and data["DAMAGE"] >= 10.0:
				$"../Visuals/HalloweenRings".emitting = true
				SoundQueue.play("res://Sounds/LoseRings.wav")
	
	if data["ATTACKER"] != ball:
		return
	
	if data["ID"] != "BLITZ":
		return
	
	var victim = data["VICTIM"]
	if victim.team == ball.team:
		return
	if victim.is_in_group("AntiInteract"):
		return
		
	if victim.is_in_group("Main"):
		meter_manager.meter = 75
		in_a_row += 1
		hit_confirm = true
	else:
		meter_manager.meter = min(75,meter_manager.meter+4*15*victim.get_value_scale())
	
	update_scale()

func update_scale():
	sc.set_base_stat("Ball.velocity", 900.0 + 2050.0 * pow(scale_val(), 1.5))
	sc.set_base_stat("Ball.mass", 1 - 0.9 * pow(scale_val(), 1.5))
	var dodge_val=base_dodge+max_dodge * pow(scale_val(),1.5)
	sc.set_base_stat("Ball.dodge_rate",dodge_val)

var max_dodge = 0.65
var base_dodge=0

func scale_val():
	return pow(min(1.0, float(meter_manager.meter) / float(meter_manager.max_meter)), 1.5)

func activate():
	meter_manager.clear_meter()
	pre_calc_path()

func end():
	return

func _physics_process(delta):
	if ball.freezed:
		return
	meter_manager.gain_meter(10*delta)
	update_scale()
	
	if meter_manager.is_full():
		activate()

func _process(delta):
	
	if ball.freezed:
		return
	time += delta
	if time > 0.00 and ball.linear_velocity.length() > 700:
		time = 0.0
		
		var visual = $"../Visuals/TeamColor".duplicate()
		visual.modulate=Color(0.136, 0.485, 0.91, 1.0)
		visual.visible=true
		visual.set_script(null)
		get_parent().get_parent().add_child(visual)
		visual.z_index = -1
		visual.position = ball.global_position
		visual.scale=Vector2(0.5,0.5)
		var tween = get_tree().create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_IN)
		
		visual.modulate.a = 1.0
		var dur = 0.3 * pow(scale_val(), 2)
		
		tween.tween_property(visual, "modulate:a", 0.0, dur)
		tween.parallel().tween_property(visual, "scale", Vector2(0.01, 0.01), dur)
		tween.finished.connect(visual.queue_free)



func pre_calc_path():
	point_paths.clear()
	zip_targets.clear()
	hit_confirm = false
	print(max(3, blitz_count-in_a_row))
	calc_loop(ball.global_position, ball.get_velocity().normalized(), max(3, blitz_count-in_a_row))
	
	line.clear_points()
	for p in point_paths:
		line.add_point(line.to_local(p))
	
	ball.global_position = exit_position
	ball.set_velocity(exit_direction * ball.get_velocity().length())
	
	bloop_line()
	
	if ball.is_in_group("Super") or ball.skin == "Default":
		SoundQueue.play("res://Sounds/blitz.wav", 1, 1)
	else:
		if ball.skin == "Halloween":
			SoundQueue.play("res://Sounds/PeelRelease.wav")
		else:
			SoundQueue.play("res://Sounds/blitz.wav", 1, 1)
	HitstopManager.set_histop(0.3)
	
	
	var main_targets = []
	
	for i in zip_targets:
		var data = zip_data.duplicate()
		data["VICTIM"] = i
		
		if i.is_in_group("Main"):
			main_targets.append(i)
		else:
			data["CRIT_CHANCE"] = 0.0
			data["DAMAGE"] = 5
		
		EventManager.hit.emit(data)
	
	if main_targets.size() > 0:
		await get_tree().physics_frame
		await get_tree().physics_frame
		
		if !hit_confirm:
			in_a_row = 0
	else:
		in_a_row = 0


func calc_loop(position: Vector2, direction: Vector2, count: int):
	point_paths.append(position)
	
	cast.global_position = position
	cast.target_position = direction * 1500
	cast.force_raycast_update()
	
	var hit_point: Vector2
	var normal: Vector2
	
	if cast.is_colliding():
		hit_point = cast.get_collision_point()
		normal = cast.get_collision_normal().normalized()
		
		var to_center = hit_point.direction_to(Global.center)
		var wall_bias = abs(normal.dot(to_center))
		var offset_strength = 12.0 * wall_bias
		hit_point += to_center * offset_strength
	else:
		exit_position = position + direction * 1500
		exit_direction = direction
		point_paths.append(exit_position)
		return
	
	collect_hits_along_segment(position, direction, hit_point)
	
	var new_dir = direction.bounce(normal).normalized()
	
	count -= 1
	if count >= 0:
		calc_loop(hit_point, new_dir, count)
	else:
		exit_position = hit_point
		exit_direction = direction
		point_paths.append(exit_position)

func collect_hits_along_segment(start: Vector2, direction: Vector2, end_point: Vector2):
	var space = get_viewport().world_2d.direct_space_state
	
	var total_dist = start.distance_to(end_point)
	var steps = clamp(int(total_dist / 300.0), 3, 10)
	var step_len = total_dist / steps
	
	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = scast.shape
	query.collision_mask = scast.collision_mask
	query.exclude = [ball]
	
	var current_pos = start
	
	for i in range(steps):
		query.transform = Transform2D(0, current_pos)
		query.motion = direction * step_len
		
		var results = space.intersect_shape(query)
		
		for result in results:
			var collided = result.collider
			
			if !(collided is BallBodyBase):
				continue
			if collided.team == ball.team:
				continue
			if zip_targets.has(collided):
				continue
			
			zip_targets.append(collided)
		
		current_pos += direction * step_len

func bloop_line():
	line.visible = true
	line.width = 0
	
	var tween = create_tween()
	tween.tween_property(line, "width", 55.0, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(line, "width", 2.0, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(line, "modulate:a", 0.0, 0.2)
	tween.tween_callback(func():
		line.visible = false
		line.modulate.a = 1.0
	)
