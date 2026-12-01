extends Node2D
@export var length:int=1
@export var drag:float=1
@export var jiggle:float=1
@export var groups:Array[String]=["Main"]
var tail : bool = false
var target
@onready var cpu_particles_2d = $Default/CPUParticles2D
@onready var team_color = $TeamColor

const SERPANT_TAIL_TEAM = preload("uid://crp21vdsv24j6")



func _ready():
	SoundQueue.play("res://Balls/Fighters/Hones/Hones_End/dragons/flame/segment_spawn.ogg", 1.0, 0.6)
	cpu_particles_2d.emitting = true
	if tail:
		$Default.set_visual("Tail")
		team_color.texture = SERPANT_TAIL_TEAM
		team_color.position.x = -57.5

func set_up_ball(ball : BallBodyBase):
	$BulletHitbox.ball = ball
	$BulletHitbox/HitboxDamager.ball = ball
	$BulletHitbox/HitboxDamager.attacker_export = ball
	$TeamColor.ball = ball
	$TeamColor.set_team(ball.team)
	

func move_segment():
	var parentPos = target.global_position
	var distTo = global_position.distance_to(parentPos)
	look_at(parentPos)
	if distTo > length:
		var dir = parentPos.direction_to(global_position)
		global_position = parentPos + dir * length
