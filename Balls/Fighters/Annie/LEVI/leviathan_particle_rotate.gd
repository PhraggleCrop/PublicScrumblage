extends Node

@onready var particle: CPUParticles2D = $".."
@export var ball:BallBodyBase

@onready var speed_scale:float = 1.0

func _ready() -> void:
	await get_tree().process_frame
	#print(rad_to_deg(ball.global_rotation))
	particle.angle_min = -rad_to_deg(ball.global_rotation)
	particle.angle_max = -rad_to_deg(ball.global_rotation)
	speed_scale = particle.speed_scale

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		particle.speed_scale = 0.0
	else:
		particle.speed_scale = speed_scale
