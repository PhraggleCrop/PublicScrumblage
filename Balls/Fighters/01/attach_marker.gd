extends Marker2D

@export var parent_ball: BallBodyBase

var target_ball : BallBodyBase = null

func apply_tag(tagged:BallBodyBase) -> void:
	target_ball = tagged
	target_ball.stat_controller.add_modifier("Ball.dodge_rate", 1, 0, "01TAG", 99)
	target_ball.stat_controller.add_modifier("Ball.dodge_rate", 2, 0, "01TAG", 99)
	
func _process(delta: float) -> void:
	if target_ball != null and is_instance_valid(target_ball):
		global_position = target_ball.global_position
		%Target.visible = true
		var particle_scale = target_ball.stat_controller.get_stat("Ball.ball_scale")
		%Target.scale = Vector2(particle_scale, particle_scale)
	else:
		%Target.visible = false
		if is_instance_valid(parent_ball): parent_ball.behaviour_script.target_marked = false

func remove_tag() -> void:
	if is_instance_valid(target_ball):
		target_ball.stat_controller.remove_modifier("01TAG")
		target_ball = null
