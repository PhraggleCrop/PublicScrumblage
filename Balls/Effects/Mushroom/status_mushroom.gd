extends StatusEffect
var delay=1.0

@export var gpu_particles_2d:CPUParticles2D
var exploded=false


func on_leave():
	super()
	if !is_instance_valid(baller):
		return
	baller.stat_controller.remove_modifier("MUSHSLOW")


func set_target(ball,value,data):
	if exploded:
		return
	super(ball,value,data)
	
	
	set_counter(min(value,10))
	
	burn(ball)
	if gpu_particles_2d.emitting!=true:
		gpu_particles_2d.emitting=true
	scale_flames()

func set_source(source):

	ball_source=source


func update(value,data):
	if exploded:
		return
	
	set_counter(min(counter+value,10))
	set_icon(icon_effect,counter)
	scale_flames()
	return self
	

func check_apply(ball)->bool:
	
	if !super(ball):
		return false
	if ball.is_in_group("AntiBurn"):
		return false
	return true
	
func burn(ball):
	if exploded:
		return
	baller=ball
	if counter<=0:
		queue_free()
		return
	set_counter(counter)
	await STimer.delay(1)
	if exploded:
		return
	if !is_instance_valid(ball):
		return
	
	set_counter(counter-1)
	set_icon(icon_effect,counter)
	burn(ball)
	scale_flames()
	
func _physics_process(delta):
	if baller!=null and is_instance_valid(baller):
		gpu_particles_2d.global_position=baller.global_position
		
		update_slow()

	

func scale_flames():
	var scale_val=pow(min(1.0,counter/10.0),1)
	gpu_particles_2d.speed_scale=0.3+4*pow(scale_val,1.4)
	gpu_particles_2d.color.a=0.2+pow(scale_val*0.8,0.6)

func scaler():
	return min(1.0, counter / 10.0)
	
func update_slow():
	baller.stat_controller.remove_modifier("MUSHSLOW")
	baller.stat_controller.add_modifier("Ball.velocity", 1, 1.0 - (0.8 * scaler()), "MUSHSLOW")
