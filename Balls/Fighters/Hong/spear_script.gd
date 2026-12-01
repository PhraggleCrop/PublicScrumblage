extends BehaviourScript

var rocktimer = 0
func _physics_process(delta):
	if rocktimer < 10:
		ball.scale = Vector2(0.5 + 0.15*rocktimer,0.5 + 0.15*rocktimer)
	else:
		ball.scale.x = max(1.0,ball.scale.x - 0.05)
		ball.scale.y = max(1.0,ball.scale.y - 0.05)
	if rocktimer == 0:
		%TFlash.emitting = true
	rocktimer += 1
