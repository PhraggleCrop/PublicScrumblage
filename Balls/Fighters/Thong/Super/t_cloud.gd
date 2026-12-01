extends BehaviourScript

var duration=0.0
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	duration+=delta
	if sc.get_stat("Ball.ball_scale")<=0.05:
		ball.queue_free()
	sc.set_base_stat("Ball.ball_scale",max(0,sc.get_stat("Ball.ball_scale")-(1.2*pow(clamp(max(duration,1.5)/4,0,1),1.8)*delta)))                
	%Overlay.modulate.a-=delta
	
func hit_process(data:Dictionary):
	if data["ID"]=="Cloud" and data["ATTACKER"]==ball:
		StatusEffectManager.set_effect(ball.get_root_creator(),data["VICTIM"],"ELECTRO",0.5)
		ball.queue_free()
