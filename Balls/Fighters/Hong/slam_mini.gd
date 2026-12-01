extends Area2D
var ball:BallBodyBase

func _ready():
	await get_tree().physics_frame
	if is_instance_valid(ball):
		var hit = ball.get_node("HongScript").slam( get_overlapping_bodies())
		await get_tree().physics_frame
	queue_free()
		
