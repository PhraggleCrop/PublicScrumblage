extends BehaviourScript
@onready var hitbox = $"../Scaler/BulletHitbox"
@onready var hit_gain: Node = %HitGain
const VIRA_BULLET_TINY = preload("uid://ba76pwywb270r")

signal connected
var fb_dmg=2
var meter_gain :float = 6.5
func _ready():
	super()
	ball.bounce_wall.connect(split_delete.unbind(1))
	

func split_delete():
	var opposite_direction = ball.get_velocity().normalized()
	for i in range(3):
		var bullet = creator_script.spawn_thing(VIRA_BULLET_TINY)
		bullet.set_velocity(opposite_direction.rotated(deg_to_rad(-45+30*i))*1000)
		bullet.global_position=ball.global_position
	
	ball.queue_free()
