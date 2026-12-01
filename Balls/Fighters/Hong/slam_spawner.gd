extends Node2D
var ball:BallBodyBase
var slam = load("res://Balls/Fighters/Hong/slam_mini.tscn")
var dir:Vector2
var counter:float=0.0
var spawned_count=0

func _physics_process(delta):
	if !is_instance_valid(ball):
		queue_free()
		return
	global_position+=dir*delta*550
	counter+=delta
	if counter>0.55:
		spawned_count+=1
		if spawned_count>=3:
			queue_free()
		else:
			counter=0.0
			var new_slam = slam.instantiate()
			new_slam.global_position=global_position
			new_slam.ball=ball
			get_parent().add_child(new_slam)
