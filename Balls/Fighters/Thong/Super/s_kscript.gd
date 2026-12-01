extends BehaviourScript

func hit_process(data:Dictionary):
	if data["ID"]=="KISS" and data["ATTACKER"]==ball and !data["VICTIM"].is_in_group("AntiInteract"):
		StatusEffectManager.set_effect(ball.get_root_creator(),data["VICTIM"],"TOXIC",1.5*data["VICTIM"].get_value_scale())
		StatusEffectManager.set_effect(ball.get_root_creator(),ball.get_root_creator(),"HEALING",1.5*data["VICTIM"].get_value_scale())
		kiss(data["VICTIM"])
		ball.queue_free()

func _physics_process(delta: float) -> void:
	%Orbiter.orbit_radius+=100*delta
	
	
func kiss(b:BallBodyBase):
	
	var kiss_sprite=Sprite2D.new()
	
	kiss_sprite.texture=load("res://Balls/Fighters/Thong/Super/superorbkiss.png")
	if b.get_node("Visuals")!=null:
		b.get_node("Visuals").add_child(kiss_sprite)
		var random_dir = Vector2.RIGHT.rotated(randf() * TAU)
		var random_dist = sqrt(randf()) * 60
		var offset = random_dir * random_dist
		kiss_sprite.position=offset
		kiss_sprite.rotation = deg_to_rad(randf_range(-25, 25))
	
	if b.scene_file_path=="res://Balls/Fighters/Phil/ball_phil.tscn":
		b.data_transfer.emit({"ID":"KISSED"})
		kiss_sprite.position=Vector2(50,40)
	
	return
