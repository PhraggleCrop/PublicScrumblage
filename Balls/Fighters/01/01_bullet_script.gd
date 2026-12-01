extends BehaviourScript
@onready var hitbox = $"../Scaler/BulletHitbox"
signal connected

var i_see_you:bool = false

var bounce_count = 2

var amber_line_gradient : Dictionary = {
	0.0 : Color("2876d3"),
	0.2 : Color("aad4ff"),
	0.66 : Color("aad4ff"),
	1.0 : Color("ffffffff")
}

var target_ball = null

var homing_lifetime : float = 1.0

func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
	if creator_script.target_marked:
		i_see_you = true
	if ball.skin == "Amber":
		$"../Scaler/BulletHitbox/FireballHitProjectile".damage = 2.0
		$"../Visuals/Default/Default".offset.x = -24.0
		$"../Visuals/TeamColor".offset.x = -24.0
		var gradient : Gradient = Gradient.new()
		gradient.offsets = amber_line_gradient.keys()
		gradient.colors = amber_line_gradient.values()
		$"../Node/Trail".default_color = Color("aad4ff")
		$"../Node/Trail".gradient = gradient
	if ball.skin == "Halloween":
		$"../Visuals/BallMovementSync".enabled = false
		$"../Node/Trail".gradient = null
		$"../Node/Trail".default_color = Color("FFFFFF")
	
	if creator_script.target_marker.target_ball !=null:
		target_ball = creator_script.target_marker.target_ball
		
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		ball.set_wall_collide(false)
var turn_speed=5

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped: return
	
	if ball.skin == "Halloween":
		$"../Visuals/Default/Default".rotation += (30.0 * delta)
		$"../Visuals/TeamColor".rotation += (30.0 * delta)
	
	if i_see_you and %BulletHitbox:
		%BulletHitbox.anti_dodge = true
	
	if target_ball != null and i_see_you:
		var current_dir = ball.get_velocity().normalized()
		var desired_dir = (target_ball.global_position - ball.global_position).normalized()
		
		var current_angle = current_dir.angle()
		var desired_angle = desired_dir.angle()
		var new_angle = lerp_angle(current_angle, desired_angle, (homing_lifetime/1.5)*turn_speed * delta)
		
		var new_dir = Vector2.RIGHT.rotated(new_angle)
		ball.set_velocity(new_dir * ball.get_velocity().length())
		
		homing_lifetime -= delta
	
		
func hit_process(data):
	var attacker=data["ATTACKER"]
	if attacker==ball:
		delete()

func delete():
	ball.queue_free()
